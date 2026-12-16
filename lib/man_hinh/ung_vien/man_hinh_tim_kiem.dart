import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import '../../dich_vu/dich_vu_ban_do.dart';
import '../../dich_vu/dich_vu_sql_noi_bo.dart';
import '../../dieu_khien/dieu_khien_viec_lam.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/bo_loc_viec_lam.dart';
import '../../mo_hinh/ho_so_ung_vien.dart';
import '../../mo_hinh/lich_su_tim_kiem.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../thanh_phan/chon_tinh_thanh_sheet.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/khung_xuong_tai_du_lieu.dart';
import '../../thanh_phan/the_viec_lam.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/hang_so.dart';
import '../../tien_ich/kiem_tra_du_lieu.dart';
import '../chung/man_hinh_ban_do.dart';
import 'man_hinh_chi_tiet_viec.dart';

class ManHinhTimKiem extends StatefulWidget {
  const ManHinhTimKiem({super.key});

  @override
  State<ManHinhTimKiem> createState() => _ManHinhTimKiemState();
}

class _ManHinhTimKiemState extends State<ManHinhTimKiem> {
  final TextEditingController _boDieuKhienTuKhoa = TextEditingController();
  final ScrollController _cuonKetQua = ScrollController();
  final ValueNotifier<BoLocViecLam> _boLoc = ValueNotifier(
    const BoLocViecLam(),
  );
  final ValueNotifier<List<LichSuTimKiem>> _lichSuTim = ValueNotifier(const []);
  final ValueNotifier<List<Map<String, dynamic>>> _boLocYeuThich =
      ValueNotifier(const []);
  final ValueNotifier<String> _tuKhoaLoc = ValueNotifier('');
  Timer? _boDemTimKiem;
  LatLng? _viTriNguoiDung;

  @override
  void initState() {
    super.initState();
    _taiLichSuTimKiem();
    _taiBoLocYeuThich();
  }

  @override
  void dispose() {
    _boDemTimKiem?.cancel();
    _boDieuKhienTuKhoa.dispose();
    _cuonKetQua.dispose();
    _boLoc.dispose();
    _lichSuTim.dispose();
    _boLocYeuThich.dispose();
    _tuKhoaLoc.dispose();
    super.dispose();
  }

  void _lenLichTimKiem(String giaTri) {
    _boDemTimKiem?.cancel();
    _boDemTimKiem = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _tuKhoaLoc.value = giaTri;
    });
  }

  Future<void> _taiLichSuTimKiem() async {
    String maNguoiDung =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    List<LichSuTimKiem> ds = await DichVuSqlNoiBo.instance.layLichSuTimKiem(
      maNguoiDung,
    );
    if (mounted) {
      _lichSuTim.value = ds;
    }
  }

  Future<void> _taiBoLocYeuThich() async {
    String maNguoiDung =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    List<Map<String, dynamic>> ds = await DichVuSqlNoiBo.instance
        .layDanhSachBoLocYeuThich(maNguoiDung);
    if (mounted) {
      _boLocYeuThich.value = ds;
    }
  }

  Future<void> _luuBoLocYeuThichHienTai() async {
    String maNguoiDung =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    if (maNguoiDung.isEmpty) return;
    BoLocViecLam boLocHienTai = _boLoc.value;
    List<String> phan = [
      if (boLocHienTai.nganhNghe != 'Tất cả') boLocHienTai.nganhNghe,
      if (boLocHienTai.diaDiem != 'Tất cả') boLocHienTai.diaDiem,
      if (boLocHienTai.luongToiThieu > 0)
        '>=${boLocHienTai.luongToiThieu.toInt()}tr',
      if (boLocHienTai.banKinhKm > 0) '<=${boLocHienTai.banKinhKm.toInt()}km',
    ];
    String goiY = phan.isEmpty ? 'Bộ lọc đã lưu' : phan.join(' • ');
    String? ten = await showDialog<String>(
      context: context,
      builder: (_) => _HopThoaiLuuBoLoc(goiY: goiY),
    );
    if (ten == null || ten.isEmpty || !mounted) return;
    await DichVuSqlNoiBo.instance.luuBoLocYeuThich(
      maNguoiDung,
      ten,
      boLocHienTai.toMap(),
    );
    await _taiBoLocYeuThich();
    if (!mounted) return;
    ThongBaoSnackbar.hienThi(
      context,
      'Đã lưu bộ lọc "$ten".',
      laThanhCong: true,
    );
  }

  Future<void> _apDungBoLoc(BoLocViecLam boLocMoi) async {
    HapticFeedback.selectionClick();
    if (boLocMoi.banKinhKm > 0 && _viTriNguoiDung == null) {
      LatLng? viTri = await DichVuBanDo.instance.layViTriHienTai();
      if (!mounted) return;
      if (viTri == null) {
        ThongBaoSnackbar.hienThi(
          context,
          'Chưa lấy được tọa độ GPS để lọc theo bán kính.',
          laLoi: true,
        );
        _boLoc.value = boLocMoi.copyWith(banKinhKm: 0);
        return;
      }
      _viTriNguoiDung = viTri;
      _boLoc.value = boLocMoi;
      return;
    }
    _boLoc.value = boLocMoi;
  }

  Future<void> _luuVaTim(String tuKhoa) async {
    _boDemTimKiem?.cancel();
    if (mounted && _tuKhoaLoc.value != tuKhoa) {
      _tuKhoaLoc.value = tuKhoa;
    }
    String maNguoiDung =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    if (tuKhoa.trim().isNotEmpty) {
      await DichVuSqlNoiBo.instance.luuTuKhoaTimKiem(maNguoiDung, tuKhoa);
      await _taiLichSuTimKiem();
    }
  }

  Future<void> _moBangLoc() async {
    BoLocViecLam? ketQua = await showModalBottomSheet<BoLocViecLam>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _BoLocNangCaoSheet(boLocHienTai: _boLoc.value),
    );
    if (ketQua != null && mounted) {
      await _apDungBoLoc(ketQua);
    }
  }

  List<ViecLam> _locKetQuaHienTai(List<ViecLam> tatCa) {
    return DieuKhienViecLam.instance.locVaSapXepViecLam(
      danhSachGoc: tatCa,
      tuKhoa: _tuKhoaLoc.value,
      boLoc: _boLoc.value,
      viDoNguoiDung: _viTriNguoiDung?.latitude,
      kinhDoNguoiDung: _viTriNguoiDung?.longitude,
    );
  }

  @override
  Widget build(BuildContext context) {
    String maUngVien =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';

    return Column(
      children: [
        Container(
          color: GiaoDienChung.mauBeMatTheoTheme(context),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _boDieuKhienTuKhoa,
                      textInputAction: TextInputAction.search,
                      onChanged: _lenLichTimKiem,
                      onSubmitted: _luuVaTim,
                      decoration: InputDecoration(
                        hintText: 'Tên việc, công ty, kỹ năng...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _boDieuKhienTuKhoa,
                          builder: (context, giaTri, _) {
                            if (giaTri.text.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _boDemTimKiem?.cancel();
                                _boDieuKhienTuKhoa.clear();
                                _tuKhoaLoc.value = '';
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ValueListenableBuilder<BoLocViecLam>(
                    valueListenable: _boLoc,
                    builder: (context, boLoc, _) => Badge(
                      isLabelVisible: boLoc.soBoLocDangBat > 0,
                      label: Text(boLoc.soBoLocDangBat.toString()),
                      child: IconButton.outlined(
                        onPressed: _moBangLoc,
                        tooltip: 'Bộ lọc nâng cao',
                        icon: const Icon(Icons.tune),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  StreamBuilder<List<ViecLam>>(
                    initialData: DieuKhienViecLam.instance.danhSachViecDaTai,
                    stream: DieuKhienViecLam.instance.luongTatCaViecLam(),
                    builder: (context, viecSnap) {
                      return ListenableBuilder(
                        listenable: Listenable.merge([_tuKhoaLoc, _boLoc]),
                        builder: (context, _) {
                          List<ViecLam> ketQua = _locKetQuaHienTai(
                            viecSnap.data ?? const [],
                          );
                          return IconButton.outlined(
                            tooltip: 'Xem kết quả trên bản đồ',
                            onPressed: ketQua.isEmpty
                                ? null
                                : () {
                                    ChuyenTrang.moManHinh(
                                      context,
                                      ManHinhBanDoViecLam(
                                        danhSachViecLam: ketQua,
                                        khiChonViecLam: (viec) {
                                          Navigator.pop(context);
                                          ChuyenTrang.moManHinh(
                                            context,
                                            ManHinhChiTietViecLam(
                                              viecLam: viec,
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                            icon: const Icon(Icons.map_outlined),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
              ValueListenableBuilder<List<LichSuTimKiem>>(
                valueListenable: _lichSuTim,
                builder: (context, lichSuTim, _) {
                  if (lichSuTim.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tìm kiếm gần đây (SQLite)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: GiaoDienChung.mauChuPhuTheoTheme(context),
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              await DichVuSqlNoiBo.instance
                                  .xoaTatCaLichSuTimKiem(maUngVien);
                              _taiLichSuTimKiem();
                            },
                            child: Text(
                              'Xóa hết',
                              style: TextStyle(
                                fontSize: 12,
                                color: GiaoDienChung.mauLoiTheoTheme(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 34,
                        child: ListView.separated(
                          key: const PageStorageKey('tim_kiem_lich_su'),
                          scrollDirection: Axis.horizontal,
                          itemCount: lichSuTim.length,
                          separatorBuilder: (context, i) =>
                              const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            LichSuTimKiem muc = lichSuTim[index];
                            return InputChip(
                              key: ValueKey('ls_${muc.id ?? muc.tuKhoa}'),
                              label: Text(
                                muc.tuKhoa,
                                style: const TextStyle(fontSize: 12),
                              ),
                              onPressed: () {
                                _boDemTimKiem?.cancel();
                                _boDieuKhienTuKhoa.text = muc.tuKhoa;
                                _tuKhoaLoc.value = muc.tuKhoa;
                              },
                              onDeleted: muc.id == null
                                  ? null
                                  : () async {
                                      await DichVuSqlNoiBo.instance
                                          .xoaMotLichSuTimKiem(muc.id!);
                                      _taiLichSuTimKiem();
                                    },
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
              ListenableBuilder(
                listenable: Listenable.merge([_boLocYeuThich, _boLoc]),
                builder: (context, _) {
                  List<Map<String, dynamic>> boLocYeuThich =
                      _boLocYeuThich.value;
                  BoLocViecLam boLoc = _boLoc.value;
                  if (boLocYeuThich.isEmpty && !boLoc.coBoLoc) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Bộ lọc đã lưu',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: GiaoDienChung.mauChuPhuTheoTheme(context),
                            ),
                          ),
                          if (boLoc.coBoLoc)
                            GestureDetector(
                              onTap: _luuBoLocYeuThichHienTai,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.bookmark_add_outlined,
                                    size: 14,
                                    color: GiaoDienChung.mauChinhTheoTheme(
                                      context,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Lưu bộ lọc này',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: GiaoDienChung.mauChinhTheoTheme(
                                        context,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      if (boLocYeuThich.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 34,
                          child: ListView.separated(
                            key: const PageStorageKey('tim_kiem_bo_loc_luu'),
                            scrollDirection: Axis.horizontal,
                            itemCount: boLocYeuThich.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              Map<String, dynamic> muc = boLocYeuThich[index];
                              String ten = (muc['tenBoLoc'] ?? '').toString();
                              Map<String, dynamic> duLieu =
                                  (muc['duLieu'] as Map<String, dynamic>?) ??
                                  const {};
                              dynamic rawId = muc['id'];
                              int? id = rawId is num
                                  ? rawId.toInt()
                                  : int.tryParse(rawId?.toString() ?? '');
                              return InputChip(
                                key: ValueKey('bl_${id ?? ten}_$index'),
                                avatar: Icon(
                                  Icons.tune,
                                  size: 14,
                                  color: GiaoDienChung.mauChinhTheoTheme(
                                    context,
                                  ),
                                ),
                                label: Text(
                                  ten,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                onPressed: () {
                                  _apDungBoLoc(BoLocViecLam.fromMap(duLieu));
                                },
                                onDeleted: id == null
                                    ? null
                                    : () async {
                                        await DichVuSqlNoiBo.instance
                                            .xoaBoLocYeuThich(id);
                                        _taiBoLocYeuThich();
                                      },
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<ViecLam>>(
            initialData: DieuKhienViecLam.instance.danhSachViecDaTai,
            stream: DieuKhienViecLam.instance.luongTatCaViecLam(),
            builder: (context, viecSnap) {
              if (viecSnap.hasError && !viecSnap.hasData) {
                return const KhungTrong(
                  tieuDe: 'Không tải được việc làm',
                  moTa: 'Vui lòng kiểm tra kết nối mạng hoặc thử lại sau.',
                  bieuTuong: Icons.cloud_off_outlined,
                );
              }
              return ListenableBuilder(
                listenable: Listenable.merge([
                  _tuKhoaLoc,
                  _boLoc,
                  DieuKhienXacThuc.boDemCapNhatHoSo,
                ]),
                builder: (context, _) {
                  List<ViecLam> tatCa = viecSnap.data ?? const [];
                  List<ViecLam> ketQua = _locKetQuaHienTai(tatCa);
                  BoLocViecLam boLoc = _boLoc.value;
                  HoSoUngVien? hoSo =
                      DieuKhienXacThuc.instance.hoSoUngVienHienTai;
                  final Map<String, int> viTriTheoMa = {
                    for (int i = 0; i < ketQua.length; i++)
                      ketQua[i].maViecLam: i,
                  };

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Tìm thấy ${ketQua.length} việc làm',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: GiaoDienChung.mauChuPhuTheoTheme(
                                    context,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            DropdownButton<KieuSapXepViec>(
                              value: boLoc.kieuSapXep,
                              underline: const SizedBox.shrink(),
                              isDense: true,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: GiaoDienChung.mauChinhTheoTheme(context),
                              ),
                              items: KieuSapXepViec.values
                                  .map(
                                    (k) => DropdownMenuItem(
                                      value: k,
                                      child: Text(k.tenHienThi),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  _boLoc.value = boLoc.copyWith(kieuSapXep: val);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child:
                            !viecSnap.hasData &&
                                viecSnap.connectionState ==
                                    ConnectionState.waiting
                            ? const DanhSachXuongViecLam()
                            : ketQua.isEmpty
                            ? KhungTrong(
                                tieuDe: 'Không tìm thấy việc làm phù hợp',
                                moTa:
                                    'Thử đổi từ khóa hoặc đặt lại bộ lọc để xem nhiều kết quả hơn.',
                                nhanNut: boLoc.coBoLoc ? 'Xóa bộ lọc' : null,
                                khiBamNut: boLoc.coBoLoc
                                    ? () => _boLoc.value = const BoLocViecLam()
                                    : null,
                              )
                            : StreamBuilder<Set<String>>(
                                initialData: DieuKhienViecLam.instance
                                    .maViecDaLuuDaTai(maUngVien),
                                stream: DieuKhienViecLam.instance
                                    .luongMaViecDaLuu(maUngVien),
                                builder: (context, luuSnap) {
                                  Set<String> tapDaLuu =
                                      luuSnap.data ?? <String>{};
                                  return ListView.builder(
                                    key: const PageStorageKey(
                                      'tim_kiem_ket_qua',
                                    ),
                                    controller: _cuonKetQua,
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      6,
                                      16,
                                      16,
                                    ),
                                    itemCount: ketQua.length,
                                    findChildIndexCallback: (Key khoa) {
                                      if (khoa is ValueKey<String>) {
                                        return viTriTheoMa[khoa.value];
                                      }
                                      return null;
                                    },
                                    itemBuilder: (context, index) {
                                      ViecLam viec = ketQua[index];
                                      bool daLuu = tapDaLuu.contains(
                                        viec.maViecLam,
                                      );
                                      int? phanTram = hoSo == null
                                          ? null
                                          : DieuKhienViecLam.instance
                                                .tinhDiemPhuHop(viec, hoSo);
                                      return TheViecLam(
                                        key: ValueKey<String>(viec.maViecLam),
                                        viecLam: viec,
                                        chiSoHieuUng: index,
                                        daLuu: daLuu,
                                        hienThiPhuHop:
                                            phanTram != null && phanTram >= 55,
                                        phanTramPhuHop: phanTram,
                                        khiBamVao: () async {
                                          await _luuVaTim(
                                            _boDieuKhienTuKhoa.text,
                                          );
                                          if (context.mounted) {
                                            ChuyenTrang.moManHinh(
                                              context,
                                              ManHinhChiTietViecLam(
                                                viecLam: viec,
                                              ),
                                            );
                                          }
                                        },
                                        khiBamLuu: () async {
                                          bool? ketQuaLuu =
                                              await DieuKhienViecLam.instance
                                                  .chuyenTrangThaiLuuViec(
                                                    maUngVien: maUngVien,
                                                    maViecLam: viec.maViecLam,
                                                    dangLuu: daLuu,
                                                  );
                                          if (ketQuaLuu == null &&
                                              context.mounted) {
                                            ThongBaoSnackbar.hienThi(
                                              context,
                                              'Không thể cập nhật việc đã lưu.',
                                              laLoi: true,
                                            );
                                          }
                                        },
                                      );
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BoLocNangCaoSheet extends StatefulWidget {
  final BoLocViecLam boLocHienTai;

  const _BoLocNangCaoSheet({required this.boLocHienTai});

  @override
  State<_BoLocNangCaoSheet> createState() => _BoLocNangCaoSheetState();
}

class _BoLocNangCaoSheetState extends State<_BoLocNangCaoSheet> {
  late final ValueNotifier<String> _diaDiem;
  late final ValueNotifier<String> _nganhNghe;
  late final ValueNotifier<String> _hinhThuc;
  late final ValueNotifier<String> _capBac;
  late final ValueNotifier<double> _luongToiThieu;
  late final ValueNotifier<bool> _baoGomLuongThoaThuan;
  late final ValueNotifier<double> _banKinhKm;
  late final ValueNotifier<String> _khoangThoiGianDang;

  @override
  void initState() {
    super.initState();
    _diaDiem = ValueNotifier(
      DuLieuHangSo.chuanHoaGiaTriDanhMuc(
        widget.boLocHienTai.diaDiem,
        DuLieuHangSo.danhSachDiaDiem,
        macDinh: 'Tất cả',
      ),
    );
    _nganhNghe = ValueNotifier(
      DuLieuHangSo.chuanHoaGiaTriDanhMuc(
        widget.boLocHienTai.nganhNghe,
        DuLieuHangSo.danhSachNganhNghe,
        macDinh: 'Tất cả',
      ),
    );
    _hinhThuc = ValueNotifier(
      DuLieuHangSo.chuanHoaGiaTriDanhMuc(
        widget.boLocHienTai.hinhThucLamViec,
        DuLieuHangSo.danhSachHinhThucLamViec,
        macDinh: 'Tất cả',
      ),
    );
    _capBac = ValueNotifier(
      DuLieuHangSo.chuanHoaGiaTriDanhMuc(
        widget.boLocHienTai.capBac,
        DuLieuHangSo.danhSachCapBac,
        macDinh: 'Tất cả',
      ),
    );
    _luongToiThieu = ValueNotifier(
      widget.boLocHienTai.luongToiThieu.isFinite
          ? widget.boLocHienTai.luongToiThieu.clamp(0.0, 50.0).toDouble()
          : 0.0,
    );
    _baoGomLuongThoaThuan = ValueNotifier(
      widget.boLocHienTai.baoGomLuongThoaThuan,
    );
    _banKinhKm = ValueNotifier(
      widget.boLocHienTai.banKinhKm.isFinite
          ? widget.boLocHienTai.banKinhKm.clamp(0.0, 20.0).toDouble()
          : 0.0,
    );
    _khoangThoiGianDang = ValueNotifier(widget.boLocHienTai.khoangThoiGianDang);
  }

  @override
  void dispose() {
    _diaDiem.dispose();
    _nganhNghe.dispose();
    _hinhThuc.dispose();
    _capBac.dispose();
    _luongToiThieu.dispose();
    _baoGomLuongThoaThuan.dispose();
    _banKinhKm.dispose();
    _khoangThoiGianDang.dispose();
    super.dispose();
  }

  void _datLaiMacDinh() {
    _diaDiem.value = 'Tất cả';
    _nganhNghe.value = 'Tất cả';
    _hinhThuc.value = 'Tất cả';
    _capBac.value = 'Tất cả';
    _luongToiThieu.value = 0;
    _baoGomLuongThoaThuan.value = true;
    _banKinhKm.value = 0;
    _khoangThoiGianDang.value = 'tat_ca';
  }

  @override
  Widget build(BuildContext context) {
    const List<_MocThoiGianDang> cacMocThoiGian = [
      _MocThoiGianDang('tat_ca', 'Tất cả'),
      _MocThoiGianDang('24h', '24 giờ qua'),
      _MocThoiGianDang('7_ngay', '7 ngày qua'),
      _MocThoiGianDang('sap_het_han', 'Sắp hết hạn'),
    ];
    const List<double> cacBanKinh = [0, 5, 10, 20];

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Bộ lọc việc làm',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _datLaiMacDinh,
                    child: const Text('Đặt lại'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<String>(
                valueListenable: _diaDiem,
                builder: (context, giaTri, _) => ChonTinhThanhTruong(
                  nhan: 'Địa điểm (34 tỉnh/thành)',
                  giaTri: giaTri,
                  baoGomTatCa: true,
                  khiChon: (v) => _diaDiem.value = v,
                ),
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<String>(
                valueListenable: _nganhNghe,
                builder: (context, giaTri, _) => DropdownButtonFormField<String>(
                  key: ValueKey<String>('loc_nganh_$giaTri'),
                  initialValue: giaTri,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Ngành nghề'),
                  items: DuLieuHangSo.danhSachNganhNghe
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => _nganhNghe.value = v ?? 'Tất cả',
                ),
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<String>(
                valueListenable: _hinhThuc,
                builder: (context, giaTri, _) => DropdownButtonFormField<String>(
                  key: ValueKey<String>('loc_hinhthuc_$giaTri'),
                  initialValue: giaTri,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Hình thức làm việc',
                  ),
                  items: DuLieuHangSo.danhSachHinhThucLamViec
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => _hinhThuc.value = v ?? 'Tất cả',
                ),
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<String>(
                valueListenable: _capBac,
                builder: (context, giaTri, _) => DropdownButtonFormField<String>(
                  key: ValueKey<String>('loc_capbac_$giaTri'),
                  initialValue: giaTri,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Cấp bậc'),
                  items: DuLieuHangSo.danhSachCapBac
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => _capBac.value = v ?? 'Tất cả',
                ),
              ),
              const SizedBox(height: 14),
              ValueListenableBuilder<double>(
                valueListenable: _luongToiThieu,
                builder: (context, luong, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Mức lương tối thiểu: ${luong == 0 ? 'Không giới hạn' : '${luong.toInt()} triệu/tháng'}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Slider(
                      value: luong,
                      min: 0,
                      max: 50,
                      divisions: 10,
                      label: '${luong.toInt()} tr',
                      onChanged: (val) => _luongToiThieu.value = val,
                    ),
                  ],
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: _baoGomLuongThoaThuan,
                builder: (context, giaTri, _) => SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Bao gồm việc làm lương Thỏa thuận',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Giữ lại tin chưa công bố khung lương khi lọc mức lương',
                    style: TextStyle(
                      fontSize: 12,
                      color: GiaoDienChung.mauChuPhuTheoTheme(context),
                    ),
                  ),
                  value: giaTri,
                  onChanged: (v) => _baoGomLuongThoaThuan.value = v,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Thời gian đăng & Hạn nộp',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ValueListenableBuilder<String>(
                valueListenable: _khoangThoiGianDang,
                builder: (context, giaTri, _) => Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: cacMocThoiGian
                      .map(
                        (m) => ChoiceChip(
                          label: Text(m.nhan),
                          selected: giaTri == m.ma,
                          onSelected: (_) => _khoangThoiGianDang.value = m.ma,
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Khoảng cách quanh vị trí GPS hiện tại',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ValueListenableBuilder<double>(
                valueListenable: _banKinhKm,
                builder: (context, banKinh, _) => Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: cacBanKinh
                      .map(
                        (bk) => ChoiceChip(
                          label: Text(
                            bk == 0 ? 'Tất cả' : '<= ${bk.toInt()} km',
                          ),
                          selected: banKinh == bk,
                          onSelected: (_) => _banKinhKm.value = bk,
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    widget.boLocHienTai.copyWith(
                      diaDiem: _diaDiem.value,
                      nganhNghe: _nganhNghe.value,
                      hinhThucLamViec: _hinhThuc.value,
                      capBac: _capBac.value,
                      luongToiThieu: _luongToiThieu.value,
                      baoGomLuongThoaThuan: _baoGomLuongThoaThuan.value,
                      banKinhKm: _banKinhKm.value,
                      khoangThoiGianDang: _khoangThoiGianDang.value,
                    ),
                  );
                },
                child: const Text('Áp dụng bộ lọc'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MocThoiGianDang {
  final String ma;
  final String nhan;

  const _MocThoiGianDang(this.ma, this.nhan);
}

class _HopThoaiLuuBoLoc extends StatefulWidget {
  final String goiY;

  const _HopThoaiLuuBoLoc({required this.goiY});

  @override
  State<_HopThoaiLuuBoLoc> createState() => _HopThoaiLuuBoLocState();
}

class _HopThoaiLuuBoLocState extends State<_HopThoaiLuuBoLoc> {
  final GlobalKey<FormState> _khoaForm = GlobalKey<FormState>();
  late final TextEditingController _nhapTen;

  @override
  void initState() {
    super.initState();
    _nhapTen = TextEditingController(text: widget.goiY);
  }

  @override
  void dispose() {
    _nhapTen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Lưu bộ lọc yêu thích'),
      content: Form(
        key: _khoaForm,
        child: TextFormField(
          controller: _nhapTen,
          decoration: const InputDecoration(
            labelText: 'Tên gợi nhớ',
            hintText: 'Ví dụ: Flutter TP.HCM >= 20tr',
          ),
          validator: (v) =>
              KiemTraDuLieu.kiemTraBatBuoc(v, 'tên bộ lọc', toiDa: 60),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () {
            if (!_khoaForm.currentState!.validate()) {
              return;
            }
            Navigator.pop(context, _nhapTen.text.trim());
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}

