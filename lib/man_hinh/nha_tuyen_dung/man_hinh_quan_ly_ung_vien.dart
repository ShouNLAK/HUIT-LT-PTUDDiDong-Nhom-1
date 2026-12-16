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

  @override
  void dispose() {
    _timKiem.dispose();
    _maViecLoc.dispose();
    _trangThaiLoc.dispose();
    _kieuSapXep.dispose();
    super.dispose();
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

                      return ListView.separated(
                        key: const PageStorageKey('quan_ly_ung_vien_danh_sach'),
                        padding: const EdgeInsets.all(16),
                        itemCount: hienThi.length,
                        separatorBuilder: (context, i) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          DonUngTuyen don = hienThi[index];
                          ViecLam? viec = banDoViec[don.maViecLam];
                          int phanTramKn = _tinhPhanTramKyNang(don, viec);

                          return HieuUngXuatHien(
                            key: ValueKey<String>(don.maDon),
                            chiSo: index,
                            child: Card(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(
                                    GiaoDienChung.boGocVua,
                                  ),
                                  onTap: () {
                                    ChuyenTrang.moManHinh(
                                      context,
                                      ManHinhXemCvUngVien(donUngTuyen: don),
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
                                              duongDanUrl: don.anhUngVienUrl,
                                              banKinh: 23,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    don.tenUngVien,
                                                    style: const TextStyle(
                                                      fontSize: 15.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                  Text(
                                                    don.tieuDeViecLam,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 13.5,
                                                      color: GiaoDienChung
                                                          .mauChinh,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            taoNhanTrangThaiDon(don.trangThai),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            if (viec != null &&
                                                viec.kyNangYeuCau.isNotEmpty)
                                              HuyHieuPhuHop(
                                                phanTram: phanTramKn,
                                              ),
                                            if (don.diemDanhGiaTrungBinh > 0)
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
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    const Icon(
                                                      Icons.star,
                                                      size: 13,
                                                      color: GiaoDienChung
                                                          .mauCanhBao,
                                                    ),
                                                    const SizedBox(width: 3),
                                                    Text(
                                                      don.diemDanhGiaTrungBinh
                                                          .toStringAsFixed(1),
                                                      style: const TextStyle(
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: GiaoDienChung
                                                            .mauCanhBao,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            if (don.trangThai ==
                                                    TrangThaiDon.phongVan &&
                                                don.phanHoiPhongVan !=
                                                    PhanHoiPhongVan.chuaPhanHoi)
                                              NhanTrangThai(
                                                nhan: don
                                                    .phanHoiPhongVan
                                                    .tenHienThi,
                                                mauChu:
                                                    don.phanHoiPhongVan ==
                                                        PhanHoiPhongVan
                                                            .xacNhanThamGia
                                                    ? GiaoDienChung
                                                          .mauThanhCongTheoTheme(
                                                        context,
                                                      )
                                                    : GiaoDienChung
                                                          .mauCanhBaoTheoTheme(
                                                        context,
                                                      ),
                                                mauNen:
                                                    don.phanHoiPhongVan ==
                                                        PhanHoiPhongVan
                                                            .xacNhanThamGia
                                                    ? GiaoDienChung
                                                          .mauThanhCongNenTheoTheme(
                                                        context,
                                                      )
                                                    : GiaoDienChung
                                                          .mauCanhBaoNenTheoTheme(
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
                                        if (don.kyNangUngVien.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 4,
                                            children: don.kyNangUngVien
                                                .take(4)
                                                .map(
                                                  (kn) => Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 3,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: GiaoDienChung
                                                          .mauNenChipTheoTheme(
                                                        context,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      kn,
                                                      style: const TextStyle(
                                                        fontSize: 11.5,
                                                      ),
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                        ],
                                        const SizedBox(height: 8),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                            'Chạm để xem CV và xử lý  ›',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                              color: GiaoDienChung
                                                  .mauChinhTheoTheme(context),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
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
