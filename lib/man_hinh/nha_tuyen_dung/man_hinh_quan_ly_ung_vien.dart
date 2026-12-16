import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../dieu_khien/dieu_khien_ung_tuyen.dart';
import '../../dieu_khien/dieu_khien_viec_lam.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/don_ung_tuyen.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../thanh_phan/hieu_ung_xuat_hien.dart';
import '../../thanh_phan/huy_hieu_phu_hop.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/khung_xuong_tai_du_lieu.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import 'man_hinh_xem_cv_ung_vien.dart';

class ManHinhQuanLyUngVien extends StatefulWidget {
  const ManHinhQuanLyUngVien({super.key});

  @override
  State<ManHinhQuanLyUngVien> createState() => _ManHinhQuanLyUngVienState();
}

class _ManHinhQuanLyUngVienState extends State<ManHinhQuanLyUngVien> {
  final TextEditingController _timKiem = TextEditingController();
  final ValueNotifier<String> _maViecLoc = ValueNotifier('tat_ca');
  final ValueNotifier<TrangThaiDon?> _trangThaiLoc = ValueNotifier(null);
  final ValueNotifier<String> _kieuSapXep = ValueNotifier('moi_nhat');
  final ValueNotifier<bool> _cheDoSoSanh = ValueNotifier(false);
  final ValueNotifier<Set<String>> _maDonSoSanh = ValueNotifier(<String>{});

  @override
  void dispose() {
    _timKiem.dispose();
    _maViecLoc.dispose();
    _trangThaiLoc.dispose();
    _kieuSapXep.dispose();
    _cheDoSoSanh.dispose();
    _maDonSoSanh.dispose();
    super.dispose();
  }

  void _chuyenChonSoSanh(String maDon) {
    HapticFeedback.selectionClick();
    Set<String> moi = Set<String>.from(_maDonSoSanh.value);
    if (moi.contains(maDon)) {
      moi.remove(maDon);
    } else {
      if (moi.length >= 3) {
        ThongBaoSnackbar.hienThi(
          context,
          'Chỉ có thể so sánh tối đa 3 ứng viên cùng lúc.',
        );
        return;
      }
      moi.add(maDon);
    }
    _maDonSoSanh.value = moi;
  }

  void _moBangSoSanhUngVien(
    List<DonUngTuyen> danhSach,
    Map<String, ViecLam> banDoViec,
    Map<String, List<DonUngTuyen>> banDoDonKhac,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => BangSoSanhUngVienSheet(
        danhSach: danhSach,
        banDoViec: banDoViec,
        banDoDonKhac: banDoDonKhac,
        tinhPhanTramKyNang: _tinhPhanTramKyNang,
        khiXemCv: (don) {
          Navigator.pop(ctx);
          ChuyenTrang.moManHinh(
            context,
            ManHinhXemCvUngVien(donUngTuyen: don),
          );
        },
      ),
    );
  }

  int _tinhPhanTramKyNang(DonUngTuyen don, ViecLam? viec) {
    if (viec == null || viec.kyNangYeuCau.isEmpty) {
      return (don.kyNangUngVien.length * 15).clamp(0, 100);
    }
    List<String> knUv = don.kyNangUngVien
        .map(DinhDang.chuanHoaChuoiTimKiem)
        .where((e) => e.isNotEmpty)
        .toList();
    int khop = 0;
    for (String yc in viec.kyNangYeuCau) {
      String ycSach = DinhDang.chuanHoaChuoiTimKiem(yc);
      if (knUv.any(
        (u) => u == ycSach || u.contains(ycSach) || ycSach.contains(u),
      )) {
        khop++;
      }
    }
    return ((khop / viec.kyNangYeuCau.length) * 100).round().clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    String maNtd =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';

    return Column(
      children: [
        Container(
          color: GiaoDienChung.mauBeMatTheoTheme(context),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Column(
            children: [
              TextField(
                controller: _timKiem,
                decoration: InputDecoration(
                  hintText: 'Tìm tên ứng viên, kỹ năng, vị trí...',
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _timKiem,
                    builder: (context, giaTri, _) => giaTri.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: _timKiem.clear,
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: StreamBuilder<List<ViecLam>>(
                      initialData: DieuKhienViecLam.instance
                          .viecTheoNhaTuyenDungDaTai(maNtd),
                      stream: DieuKhienViecLam.instance
                          .luongViecTheoNhaTuyenDung(maNtd),
                      builder: (context, viecSnap) {
                        List<ViecLam> danhSachViec = viecSnap.data ?? [];
                        return ValueListenableBuilder<String>(
                          valueListenable: _maViecLoc,
                          builder: (context, maViecHienTai, _) {
                            String giaTriHopLe =
                                (maViecHienTai != 'tat_ca' &&
                                    !danhSachViec.any(
                                      (v) => v.maViecLam == maViecHienTai,
                                    ))
                                ? 'tat_ca'
                                : maViecHienTai;
                            return DropdownButtonFormField<String>(
                              key: ValueKey<String>(
                                'ntd_viec_${giaTriHopLe}_${danhSachViec.length}',
                              ),
                              initialValue: giaTriHopLe,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Tin tuyển dụng',
                                isDense: true,
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: 'tat_ca',
                                  child: Text('Tất cả tin tuyển dụng'),
                                ),
                                ...danhSachViec.map(
                                  (v) => DropdownMenuItem(
                                    value: v.maViecLam,
                                    child: Text(
                                      v.tieuDe,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (val) =>
                                  _maViecLoc.value = val ?? 'tat_ca',
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ValueListenableBuilder<String>(
                      valueListenable: _kieuSapXep,
                      builder: (context, kieuSapXep, _) =>
                          DropdownButtonFormField<String>(
                            initialValue: kieuSapXep,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Sắp xếp',
                              isDense: true,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'moi_nhat',
                                child: Text('Mới nộp nhất'),
                              ),
                              DropdownMenuItem(
                                value: 'ky_nang',
                                child: Text('Kỹ năng khớp nhất'),
                              ),
                              DropdownMenuItem(
                                value: 'danh_gia',
                                child: Text('Điểm HR cao nhất'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                HapticFeedback.selectionClick();
                                _kieuSapXep.value = val;
                              }
                            },
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: StreamBuilder<List<DonUngTuyen>>(
                  initialData: DieuKhienUngTuyen.instance
                      .donCuaNhaTuyenDungDaTai(maNtd),
                  stream: DieuKhienUngTuyen.instance.luongDonCuaNhaTuyenDung(
                    maNtd,
                  ),
                  builder: (context, donDemSnap) {
                    int tongDon = donDemSnap.data?.length ?? 0;
                    return ValueListenableBuilder<TrangThaiDon?>(
                      valueListenable: _trangThaiLoc,
                      builder: (context, trangThaiHienTai, _) => ListView(
                        key: const PageStorageKey('quan_ly_ung_vien_chips'),
                        scrollDirection: Axis.horizontal,
                        children: [
                          ChoiceChip(
                            label: Text('Tất cả ($tongDon)'),
                            selected: trangThaiHienTai == null,
                            onSelected: (_) => _trangThaiLoc.value = null,
                          ),
                          const SizedBox(width: 8),
                          ...[
                            TrangThaiDon.daNop,
                            TrangThaiDon.phongVan,
                            TrangThaiDon.trungTuyen,
                            TrangThaiDon.daNhanViec,
                            TrangThaiDon.tuChoiNhanViec,
                            TrangThaiDon.tuChoi,
                          ].map(
                            (tt) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(tt.tenHienThi),
                                selected: trangThaiHienTai == tt,
                                onSelected: (_) => _trangThaiLoc.value = tt,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<ViecLam>>(
            initialData: DieuKhienViecLam.instance.viecTheoNhaTuyenDungDaTai(
              maNtd,
            ),
            stream: DieuKhienViecLam.instance.luongViecTheoNhaTuyenDung(maNtd),
            builder: (context, viecSnap) {
              List<ViecLam> danhSachViec = viecSnap.data ?? [];
              Map<String, ViecLam> banDoViec = {
                for (ViecLam v in danhSachViec) v.maViecLam: v,
              };

              return StreamBuilder<List<DonUngTuyen>>(
                initialData: DieuKhienUngTuyen.instance.donCuaNhaTuyenDungDaTai(
                  maNtd,
                ),
                stream: DieuKhienUngTuyen.instance.luongDonCuaNhaTuyenDung(
                  maNtd,
                ),
                builder: (context, donSnap) {
                  if (!donSnap.hasData &&
                      donSnap.connectionState == ConnectionState.waiting) {
                    return const DanhSachXuongViecLam();
                  }
                  if ((donSnap.hasError && !donSnap.hasData) ||
                      (viecSnap.hasError && !viecSnap.hasData)) {
                    return const KhungTrong(
                      tieuDe: 'Không tải được hồ sơ ứng viên',
                      moTa: 'Vui lòng kiểm tra kết nối mạng hoặc thử lại sau.',
                      bieuTuong: Icons.cloud_off_outlined,
                    );
                  }
                  List<DonUngTuyen> tatCa = donSnap.data ?? [];

                  return ListenableBuilder(
                    listenable: Listenable.merge([
                      _timKiem,
                      _maViecLoc,
                      _trangThaiLoc,
                      _kieuSapXep,
                    ]),
                    builder: (context, _) {
                      String tuKhoa = DinhDang.chuanHoaChuoiTimKiem(
                        _timKiem.text,
                      );
                      String maViecLoc =
                          (_maViecLoc.value != 'tat_ca' &&
                              !danhSachViec.any(
                                (v) => v.maViecLam == _maViecLoc.value,
                              ))
                          ? 'tat_ca'
                          : _maViecLoc.value;
                      TrangThaiDon? trangThaiLoc = _trangThaiLoc.value;
                      String kieuSapXep = _kieuSapXep.value;

                      List<DonUngTuyen> hienThi = tatCa.where((don) {
                        if (maViecLoc != 'tat_ca' &&
                            don.maViecLam != maViecLoc) {
                          return false;
                        }
                        if (trangThaiLoc != null &&
                            don.trangThai != trangThaiLoc) {
                          return false;
                        }
                        if (tuKhoa.isNotEmpty) {
                          String noiDung = DinhDang.chuanHoaChuoiTimKiem(
                            '${don.tenUngVien} ${don.emailUngVien} ${don.tieuDeViecLam} ${don.kyNangUngVien.join(' ')}',
                          );
                          if (!noiDung.contains(tuKhoa)) {
                            return false;
                          }
                        }
                        return true;
                      }).toList();

                      if (kieuSapXep == 'ky_nang') {
                        hienThi.sort(
                          (a, b) => _tinhPhanTramKyNang(
                            b,
                            banDoViec[b.maViecLam],
                          ).compareTo(
                            _tinhPhanTramKyNang(a, banDoViec[a.maViecLam]),
                          ),
                        );
                      } else if (kieuSapXep == 'danh_gia') {
                        hienThi.sort(
                          (a, b) => b.diemDanhGiaTrungBinh.compareTo(
                            a.diemDanhGiaTrungBinh,
                          ),
                        );
                      } else {
                        hienThi.sort((a, b) => b.ngayNop.compareTo(a.ngayNop));
                      }

                      if (hienThi.isEmpty) {
                        return const KhungTrong(
                          tieuDe: 'Không có hồ sơ ứng viên phù hợp',
                          moTa:
                              'Các hồ sơ ứng viên nộp vào tin của bạn sẽ hiển thị tại đây để xem CV và phỏng vấn.',
                          bieuTuong: Icons.people_outline,
                        );
                      }

                      Map<String, List<DonUngTuyen>> banDoDonKhac =
                          DieuKhienUngTuyen.timDonKhacCuaCungUngVien(tatCa);

                      return Column(
                        children: [
                          ListenableBuilder(
                            listenable: Listenable.merge([
                              _cheDoSoSanh,
                              _maDonSoSanh,
                            ]),
                            builder: (context, _) {
                              bool cheDoSoSanh = _cheDoSoSanh.value;
                              if (hienThi.length < 2 && !cheDoSoSanh) {
                                return const SizedBox.shrink();
                              }
                              Set<String> daChon = _maDonSoSanh.value;
                              List<DonUngTuyen> dsSoSanh = hienThi
                                  .where((d) => daChon.contains(d.maDon))
                                  .toList();
                              return Container(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  8,
                                ),
                                color: GiaoDienChung.mauBeMatTheoTheme(context),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        cheDoSoSanh
                                            ? 'Đã chọn ${dsSoSanh.length}/3 ứng viên'
                                            : '${hienThi.length} hồ sơ ứng viên',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              GiaoDienChung.mauChuPhuTheoTheme(
                                                context,
                                              ),
                                        ),
                                      ),
                                    ),
                                    if (cheDoSoSanh &&
                                        dsSoSanh.length >= 2) ...[
                                      FilledButton.icon(
                                        onPressed: () => _moBangSoSanhUngVien(
                                          dsSoSanh,
                                          banDoViec,
                                          banDoDonKhac,
                                        ),
                                        icon: const Icon(
                                          Icons.compare_arrows,
                                          size: 17,
                                        ),
                                        label: const Text('So sánh'),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    OutlinedButton(
                                      onPressed: () {
                                        bool moi = !cheDoSoSanh;
                                        _cheDoSoSanh.value = moi;
                                        if (!moi) {
                                          _maDonSoSanh.value = <String>{};
                                        }
                                      },
                                      child: Text(
                                        cheDoSoSanh ? 'Xong' : 'So sánh',
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          Expanded(
                            child: ListView.separated(
                              key: const PageStorageKey(
                                'quan_ly_ung_vien_danh_sach',
                              ),
                              padding: const EdgeInsets.all(16),
                              itemCount: hienThi.length,
                              separatorBuilder: (context, i) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                DonUngTuyen don = hienThi[index];
                                ViecLam? viec = banDoViec[don.maViecLam];
                                int phanTramKn = _tinhPhanTramKyNang(don, viec);
                                int soDonKhac =
                                    banDoDonKhac[don.maDon]?.length ?? 0;

                                return HieuUngXuatHien(
                                  key: ValueKey<String>(don.maDon),
                                  chiSo: index,
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ListenableBuilder(
                                        listenable: Listenable.merge([
                                          _cheDoSoSanh,
                                          _maDonSoSanh,
                                        ]),
                                        builder: (context, _) {
                                          if (!_cheDoSoSanh.value) {
                                            return const SizedBox.shrink();
                                          }
                                          bool daChon = _maDonSoSanh.value
                                              .contains(don.maDon);
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 14,
                                              right: 4,
                                            ),
                                            child: Checkbox(
                                              value: daChon,
                                              onChanged: (_) =>
                                                  _chuyenChonSoSanh(don.maDon),
                                            ),
                                          );
                                        },
                                      ),
                                      Expanded(
                                        child: Card(
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(
                                              GiaoDienChung.boGocVua,
                                            ),
                                            onTap: () {
                                              if (_cheDoSoSanh.value) {
                                                _chuyenChonSoSanh(don.maDon);
                                                return;
                                              }
                                              ChuyenTrang.moManHinh(
                                                context,
                                                ManHinhXemCvUngVien(
                                                  donUngTuyen: don,
                                                ),
                                              );
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.all(14),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      AnhDaiDienWidget(
                                                        ten: don.tenUngVien,
                                                        duongDanUrl:
                                                            don.anhUngVienUrl,
                                                        banKinh: 23,
                                                      ),
                                                      const SizedBox(width: 12),
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              don.tenUngVien,
                                                              style:
                                                                  const TextStyle(
                                                                    fontSize:
                                                                        15.5,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700,
                                                                  ),
                                                            ),
                                                            Text(
                                                              don.tieuDeViecLam,
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: const TextStyle(
                                                                fontSize: 13.5,
                                                                color:
                                                                    GiaoDienChung
                                                                        .mauChinh,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      taoNhanTrangThaiDon(
                                                        don.trangThai,
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Wrap(
                                                    spacing: 6,
                                                    runSpacing: 6,
                                                    crossAxisAlignment:
                                                        WrapCrossAlignment
                                                            .center,
                                                    children: [
                                                      if (viec != null &&
                                                          viec
                                                              .kyNangYeuCau
                                                              .isNotEmpty)
                                                        HuyHieuPhuHop(
                                                          phanTram: phanTramKn,
                                                        ),
                                                      if (soDonKhac > 0)
                                                        NhanTrangThai(
                                                          nhan:
                                                              'Đã nộp $soDonKhac tin khác',
                                                          mauChu:
                                                              GiaoDienChung.mauCanhBaoTheoTheme(
                                                                context,
                                                              ),
                                                          mauNen:
                                                              GiaoDienChung.mauCanhBaoNenTheoTheme(
                                                                context,
                                                              ),
                                                        ),
                                                      if (don.diemDanhGiaTrungBinh >
                                                          0)
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 8,
                                                                vertical: 4,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: GiaoDienChung
                                                                .mauCanhBaoNen,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  12,
                                                                ),
                                                          ),
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              const Icon(
                                                                Icons.star,
                                                                size: 13,
                                                                color: GiaoDienChung
                                                                    .mauCanhBao,
                                                              ),
                                                              const SizedBox(
                                                                width: 3,
                                                              ),
                                                              Text(
                                                                don.diemDanhGiaTrungBinh
                                                                    .toStringAsFixed(
                                                                      1,
                                                                    ),
                                                                style: const TextStyle(
                                                                  fontSize:
                                                                      11.5,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  color: GiaoDienChung
                                                                      .mauCanhBao,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      if (don.trangThai ==
                                                              TrangThaiDon
                                                                  .phongVan &&
                                                          don.phanHoiPhongVan !=
                                                              PhanHoiPhongVan
                                                                  .chuaPhanHoi)
                                                        NhanTrangThai(
                                                          nhan: don
                                                              .phanHoiPhongVan
                                                              .tenHienThi,
                                                          mauChu:
                                                              don.phanHoiPhongVan ==
                                                                  PhanHoiPhongVan
                                                                      .xacNhanThamGia
                                                              ? GiaoDienChung.mauThanhCongTheoTheme(
                                                                  context,
                                                                )
                                                              : GiaoDienChung.mauCanhBaoTheoTheme(
                                                                  context,
                                                                ),
                                                          mauNen:
                                                              don.phanHoiPhongVan ==
                                                                  PhanHoiPhongVan
                                                                      .xacNhanThamGia
                                                              ? GiaoDienChung.mauThanhCongNenTheoTheme(
                                                                  context,
                                                                )
                                                              : GiaoDienChung.mauCanhBaoNenTheoTheme(
                                                                  context,
                                                                ),
                                                        ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    'CV đính kèm: ${don.tenCv} • ${DinhDang.dinhDangNgay(don.ngayNop)}',
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      color:
                                                          GiaoDienChung.mauChuPhuTheoTheme(
                                                            context,
                                                          ),
                                                    ),
                                                  ),
                                                  if (don
                                                      .kyNangUngVien
                                                      .isNotEmpty) ...[
                                                    const SizedBox(height: 8),
                                                    Wrap(
                                                      spacing: 6,
                                                      runSpacing: 4,
                                                      children: don
                                                          .kyNangUngVien
                                                          .take(4)
                                                          .map(
                                                            (kn) => Container(
                                                              padding:
                                                                  const EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        8,
                                                                    vertical: 3,
                                                                  ),
                                                              decoration: BoxDecoration(
                                                                color:
                                                                    GiaoDienChung.mauNenChipTheoTheme(
                                                                      context,
                                                                    ),
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      8,
                                                                    ),
                                                              ),
                                                              child: Text(
                                                                kn,
                                                                style:
                                                                    const TextStyle(
                                                                      fontSize:
                                                                          11.5,
                                                                    ),
                                                              ),
                                                            ),
                                                          )
                                                          .toList(),
                                                    ),
                                                  ],
                                                  const SizedBox(height: 8),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerRight,
                                                    child: Text(
                                                      'Chạm để xem CV và xử lý  ›',
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color:
                                                            GiaoDienChung.mauChinhTheoTheme(
                                                              context,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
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

class BangSoSanhUngVienSheet extends StatelessWidget {
  final List<DonUngTuyen> danhSach;
  final Map<String, ViecLam> banDoViec;
  final Map<String, List<DonUngTuyen>> banDoDonKhac;
  final int Function(DonUngTuyen don, ViecLam? viec) tinhPhanTramKyNang;
  final ValueChanged<DonUngTuyen> khiXemCv;

  const BangSoSanhUngVienSheet({
    super.key,
    required this.danhSach,
    required this.banDoViec,
    required this.banDoDonKhac,
    required this.tinhPhanTramKyNang,
    required this.khiXemCv,
  });

  DataRow _dongSoSanh(
    BuildContext context,
    String tieuChi,
    String Function(DonUngTuyen) layGiaTri, {
    bool noiBat = false,
  }) {
    return DataRow(
      cells: [
        DataCell(
          Text(tieuChi, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        ...danhSach.map(
          (d) => DataCell(
            SizedBox(
              width: 150,
              child: Text(
                layGiaTri(d),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: noiBat ? FontWeight.w700 : FontWeight.w500,
                  color: noiBat
                      ? GiaoDienChung.mauNhanTheoTheme(context)
                      : null,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollCtrl) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'So sánh ${danhSach.length} ứng viên',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollCtrl,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowHeight: 74,
                      dataRowMinHeight: 48,
                      dataRowMaxHeight: 112,
                      columnSpacing: 18,
                      columns: [
                        const DataColumn(
                          label: Text(
                            'Tiêu chí',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        ...danhSach.map(
                          (d) => DataColumn(
                            label: SizedBox(
                              width: 150,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    d.tenUngVien,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: GiaoDienChung.mauChinhTheoTheme(
                                        context,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    d.tieuDeViecLam,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                      rows: [
                        _dongSoSanh(
                          context,
                          'Trạng thái',
                          (d) => d.trangThai.tenHienThi,
                          noiBat: true,
                        ),
                        _dongSoSanh(
                          context,
                          'Khớp kỹ năng',
                          (d) {
                            ViecLam? v = banDoViec[d.maViecLam];
                            if (v == null || v.kyNangYeuCau.isEmpty) {
                              return 'Không yêu cầu';
                            }
                            return '${tinhPhanTramKyNang(d, v)}%';
                          },
                          noiBat: true,
                        ),
                        _dongSoSanh(
                          context,
                          'Điểm HR',
                          (d) => d.diemDanhGiaTrungBinh > 0
                              ? '${d.diemDanhGiaTrungBinh.toStringAsFixed(1)}/5'
                              : 'Chưa chấm',
                          noiBat: true,
                        ),
                        _dongSoSanh(
                          context,
                          'Kỹ năng',
                          (d) => d.kyNangUngVien.isEmpty
                              ? 'Chưa cập nhật'
                              : d.kyNangUngVien.take(5).join(', '),
                        ),
                        _dongSoSanh(
                          context,
                          'Kinh nghiệm',
                          (d) => d.kinhNghiemUngVien.trim().isEmpty
                              ? 'Chưa cập nhật'
                              : d.kinhNghiemUngVien.trim(),
                        ),
                        _dongSoSanh(
                          context,
                          'Học vấn',
                          (d) => d.hocVanUngVien.trim().isEmpty
                              ? 'Chưa cập nhật'
                              : d.hocVanUngVien.trim(),
                        ),
                        _dongSoSanh(
                          context,
                          'Lịch phỏng vấn',
                          (d) => d.ngayPhongVan == null
                              ? 'Chưa đặt lịch'
                              : DinhDang.dinhDangNgayGio(d.ngayPhongVan),
                        ),
                        _dongSoSanh(
                          context,
                          'Ngày nộp',
                          (d) => DinhDang.dinhDangNgay(d.ngayNop),
                        ),
                        _dongSoSanh(
                          context,
                          'Đơn khác cùng UV',
                          (d) {
                            int soDon = banDoDonKhac[d.maDon]?.length ?? 0;
                            return soDon == 0 ? 'Không' : '$soDon đơn khác';
                          },
                        ),
                        DataRow(
                          cells: [
                            const DataCell(Text('Hành động')),
                            ...danhSach.map(
                              (d) => DataCell(
                                TextButton(
                                  onPressed: () => khiXemCv(d),
                                  child: const Text('Xem CV'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
