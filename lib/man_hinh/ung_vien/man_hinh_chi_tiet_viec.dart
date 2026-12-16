import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../dieu_khien/dieu_khien_ung_tuyen.dart';
import '../../dieu_khien/dieu_khien_viec_lam.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/don_ung_tuyen.dart';
import '../../mo_hinh/ho_so_cong_ty.dart';
import '../../mo_hinh/ho_so_ung_vien.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../thanh_phan/danh_sach_rut_gon.dart';
import '../../thanh_phan/huy_hieu_phu_hop.dart';
import '../../thanh_phan/huy_hieu_thoi_tiet.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../chung/man_hinh_ban_do.dart';
import 'man_hinh_nop_don.dart';

class ManHinhChiTietViecLam extends StatefulWidget {
  final ViecLam viecLam;

  const ManHinhChiTietViecLam({super.key, required this.viecLam});

  @override
  State<ManHinhChiTietViecLam> createState() => _ManHinhChiTietViecLamState();
}

class _ManHinhChiTietViecLamState extends State<ManHinhChiTietViecLam> {
  DonUngTuyen? _donHoatDong;
  bool _dangKiemTraDon = true;

  @override
  void initState() {
    super.initState();
    _kiemTraTrangThaiUngTuyen();
  }

  Future<void> _kiemTraTrangThaiUngTuyen() async {
    String maUngVien =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    DonUngTuyen? don = await DieuKhienUngTuyen.instance.timDonHoatDong(
      maUngVien: maUngVien,
      maViecLam: widget.viecLam.maViecLam,
    );
    if (mounted) {
      setState(() {
        _donHoatDong = don;
        _dangKiemTraDon = false;
      });
    }
  }

  Future<void> _xuLyLuuViec(ViecLam viec, String maUngVien, bool daLuu) async {
    bool? moi = await DieuKhienViecLam.instance.chuyenTrangThaiLuuViec(
      maUngVien: maUngVien,
      maViecLam: viec.maViecLam,
      dangLuu: daLuu,
    );
    if (!mounted) {
      return;
    }
    if (moi == null) {
      ThongBaoSnackbar.hienThi(
        context,
        'Không thể cập nhật trạng thái lưu việc.',
        laLoi: true,
      );
      return;
    }
    ThongBaoSnackbar.hienThi(
      context,
      moi ? 'Đã lưu việc làm.' : 'Đã bỏ lưu việc làm.',
    );
  }

  Future<void> _themNhanhKyNang(String kyNang) async {
    HapticFeedback.lightImpact();
    String? loi = await DieuKhienXacThuc.instance.themNhanhKyNangUngVien(
      kyNang,
    );
    if (!mounted) return;
    if (loi != null) {
      ThongBaoSnackbar.hienThi(context, loi, laLoi: true);
      return;
    }
    ThongBaoSnackbar.hienThi(
      context,
      'Đã thêm "$kyNang" vào hồ sơ kỹ năng của bạn.',
      laThanhCong: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    ViecLam viec = widget.viecLam;
    String maUngVien =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    int ngayConLai = viec.soNgayConLai;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết việc làm'),
        actions: [
          StreamBuilder<Set<String>>(
            initialData: DieuKhienViecLam.instance.maViecDaLuuDaTai(maUngVien),
            stream: DieuKhienViecLam.instance.luongMaViecDaLuu(maUngVien),
            builder: (context, snapshot) {
              bool daLuu = (snapshot.data ?? <String>{}).contains(
                viec.maViecLam,
              );
              return IconButton(
                tooltip: daLuu ? 'Bỏ lưu việc làm' : 'Lưu việc làm',
                icon: Icon(
                  daLuu ? Icons.bookmark : Icons.bookmark_border,
                  color: daLuu ? GiaoDienChung.mauChinh : null,
                ),
                onPressed: () => _xuLyLuuViec(viec, maUngVien, daLuu),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnhDaiDienWidget(
                        ten: viec.tenCongTy,
                        duongDanUrl: viec.logoCongTyUrl,
                        banKinh: 28,
                        dangVuong: true,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Hero(
                              tag: 'viec_${viec.maViecLam}',
                              child: Material(
                                color: Colors.transparent,
                                child: Text(
                                  viec.tieuDe,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: GiaoDienChung.mauChuChinhTheoTheme(
                                      context,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            InkWell(
                              onTap: () {
                                ChuyenTrang.moManHinh(
                                  context,
                                  ManHinhXemCongTy(
                                    maNhaTuyenDung: viec.maNhaTuyenDung,
                                    tenCongTyDuPhong: viec.tenCongTy,
                                  ),
                                );
                              },
                              child: Text(
                                '${viec.tenCongTy}  ›',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: GiaoDienChung.mauChinhTheoTheme(
                                    context,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                NhanTrangThai(
                                  nhan: !viec.dangNhanHoSo
                                      ? viec.nhanTinhTrang
                                      : (ngayConLai <= 5
                                            ? 'Còn ${ngayConLai < 0 ? 0 : ngayConLai} ngày'
                                            : 'Còn $ngayConLai ngày nộp'),
                                  mauChu: !viec.dangNhanHoSo
                                      ? GiaoDienChung.mauLoiTheoTheme(context)
                                      : (ngayConLai <= 5
                                            ? GiaoDienChung.mauCanhBaoTheoTheme(
                                                context,
                                              )
                                            : GiaoDienChung
                                                  .mauThanhCongTheoTheme(
                                                context,
                                              )),
                                  mauNen: !viec.dangNhanHoSo
                                      ? GiaoDienChung.mauLoiNenTheoTheme(
                                          context,
                                        )
                                      : (ngayConLai <= 5
                                            ? GiaoDienChung
                                                  .mauCanhBaoNenTheoTheme(
                                                context,
                                              )
                                            : GiaoDienChung
                                                  .mauThanhCongNenTheoTheme(
                                                context,
                                              )),
                                ),
                                Text(
                                  'Đăng ${DinhDang.thoiGianTuongDoi(viec.ngayTao)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: GiaoDienChung.mauChuPhuTheoTheme(
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      ValueListenableBuilder<int>(
                        valueListenable: DieuKhienXacThuc.boDemCapNhatHoSo,
                        builder: (context, capNhat, child) {
                          HoSoUngVien? hoSo =
                              DieuKhienXacThuc.instance.hoSoUngVienHienTai;
                          if (hoSo == null || !viec.dangNhanHoSo) {
                            return const SizedBox.shrink();
                          }
                          KetQuaPhanTichPhuHop phanTich = DieuKhienViecLam
                              .instance
                              .phanTichMucDoPhuHop(viec, hoSo);
                          return Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: HuyHieuPhuHop(
                              phanTram: phanTich.phanTram,
                              dangVongTron: true,
                              kichThuoc: 52,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      double oRong = (constraints.maxWidth - 10) / 2;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _oTomTatThongTin(
                            oRong,
                            'Mức lương',
                            viec.chuoiMucLuong,
                            Icons.payments_outlined,
                            laNhanNoiBat: true,
                          ),
                          _oTomTatThongTin(
                            oRong,
                            'Khu vực',
                            viec.diaDiem,
                            Icons.location_on_outlined,
                          ),
                          _oTomTatThongTin(
                            oRong,
                            'Hình thức',
                            viec.hinhThucLamViec,
                            Icons.schedule_outlined,
                          ),
                          _oTomTatThongTin(
                            oRong,
                            'Cấp bậc',
                            viec.capBac,
                            Icons.workspace_premium_outlined,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 6),
                  _dongThongTin('Ngành nghề', viec.nganhNghe),
                  _dongThongTin(
                    'Hạn nộp hồ sơ',
                    DinhDang.dinhDangNgay(viec.hanNop),
                  ),
                  if (viec.soLuongTuyen > 0)
                    _dongThongTin('Số lượng tuyển', viec.chuoiSoCho),
                  _dongThongTin(
                    'Lượt ứng tuyển',
                    '${viec.soLuongUngVien} ứng viên',
                  ),
                ],
              ),
            ),
          ),
          ValueListenableBuilder<int>(
            valueListenable: DieuKhienXacThuc.boDemCapNhatHoSo,
            builder: (context, capNhat, child) {
              HoSoUngVien? hoSo = DieuKhienXacThuc.instance.hoSoUngVienHienTai;
              if (hoSo == null || !viec.dangNhanHoSo) {
                return const SizedBox.shrink();
              }
              KetQuaPhanTichPhuHop phanTich = DieuKhienViecLam.instance
                  .phanTichMucDoPhuHop(viec, hoSo);
              return Padding(
                padding: const EdgeInsets.only(top: 14),
                child: _xayDungThePhanTichPhuHop(phanTich),
              );
            },
          ),
          if (viec.kyNangYeuCau.isNotEmpty) ...[
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kỹ năng chuyên môn yêu cầu',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ValueListenableBuilder<int>(
                      valueListenable: DieuKhienXacThuc.boDemCapNhatHoSo,
                      builder: (context, capNhat, child) {
                        HoSoUngVien? hoSo =
                            DieuKhienXacThuc.instance.hoSoUngVienHienTai;
                        KetQuaPhanTichPhuHop? phanTich = hoSo == null
                            ? null
                            : DieuKhienViecLam.instance.phanTichMucDoPhuHop(
                                viec,
                                hoSo,
                              );
                        return DanhSachNhanRutGon(
                          danhSach: viec.kyNangYeuCau,
                          soHienThiMacDinh: 5,
                          bieuTuongMacDinh: Icons.bolt_outlined,
                          nhanPhuMuc: (k) {
                            bool daCo =
                                phanTich != null &&
                                phanTich.kyNangKhop.contains(k);
                            return daCo ? 'Đã có' : '';
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          _khungMucNoiDung('Mô tả công việc', viec.moTa),
          const SizedBox(height: 14),
          _khungMucNoiDung('Yêu cầu ứng viên', viec.yeuCau),
          if (viec.phucLoi.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            _khungMucNoiDung('Quyền lợi & Phúc lợi', viec.phucLoi),
          ],
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Vị trí làm việc',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          ChuyenTrang.moManHinh(
                            context,
                            ManHinhBanDoViecLam(danhSachViecLam: [viec]),
                          );
                        },
                        icon: const Icon(Icons.open_in_new, size: 16),
                        label: const Text('Mở bản đồ'),
                      ),
                    ],
                  ),
                  if (viec.diaChiCuThe.isNotEmpty) ...[
                    Text(
                      viec.diaChiCuThe,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: GiaoDienChung.mauChuPhuTheoTheme(context),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  TheThoiTietKhuVuc(viDo: viec.viDo, kinhDo: viec.kinhDo),
                  _BanDoThuNho(viDo: viec.viDo, kinhDo: viec.kinhDo),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: GiaoDienChung.mauBeMatTheoTheme(context),
            border: Border(
              top: BorderSide(color: GiaoDienChung.mauVienTheoTheme(context)),
            ),
          ),
          child: Row(
            children: [
              StreamBuilder<Set<String>>(
                initialData: DieuKhienViecLam.instance.maViecDaLuuDaTai(
                  maUngVien,
                ),
                stream: DieuKhienViecLam.instance.luongMaViecDaLuu(maUngVien),
                builder: (context, snapshot) {
                  bool daLuu = (snapshot.data ?? <String>{}).contains(
                    viec.maViecLam,
                  );
                  return Container(
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: daLuu
                            ? GiaoDienChung.mauChinhTheoTheme(context)
                            : GiaoDienChung.mauVienTheoTheme(context),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      tooltip: daLuu ? 'Bỏ lưu việc' : 'Lưu việc làm',
                      onPressed: () => _xuLyLuuViec(viec, maUngVien, daLuu),
                      icon: Icon(
                        daLuu ? Icons.bookmark : Icons.bookmark_border,
                        color: daLuu
                            ? GiaoDienChung.mauChinhTheoTheme(context)
                            : GiaoDienChung.mauChuPhuTheoTheme(context),
                      ),
                    ),
                  );
                },
              ),
              Expanded(child: _xayDungThanhTacVu(viec, maUngVien)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _xayDungThePhanTichPhuHop(KetQuaPhanTichPhuHop phanTich) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Phân tích mức độ phù hợp (Skill Gap)',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                HuyHieuPhuHop(phanTram: phanTich.phanTram),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              phanTich.lyDoTomTat,
              style: TextStyle(
                fontSize: 13,
                color: GiaoDienChung.mauChuPhuTheoTheme(context),
              ),
            ),
            if (phanTich.kyNangKhop.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text(
                'Kỹ năng bạn đã đáp ứng:',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: GiaoDienChung.mauThanhCong,
                ),
              ),
              const SizedBox(height: 6),
              DanhSachNhanRutGon(
                danhSach: phanTich.kyNangKhop,
                soHienThiMacDinh: 4,
                bieuTuongMacDinh: Icons.check_circle_outline,
                mauChu: GiaoDienChung.mauThanhCongTheoTheme(context),
                mauNen: GiaoDienChung.mauThanhCongNenTheoTheme(context),
                mauVien: GiaoDienChung.mauThanhCongTheoTheme(
                  context,
                ).withValues(alpha: 0.35),
              ),
            ],
            if (phanTich.kyNangThieu.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Kỹ năng còn thiếu (chạm để thêm nhanh vào hồ sơ nếu bạn đã có):',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: GiaoDienChung.mauCanhBaoTheoTheme(context),
                ),
              ),
              const SizedBox(height: 6),
              DanhSachNhanRutGon(
                danhSach: phanTich.kyNangThieu,
                soHienThiMacDinh: 4,
                bieuTuongMacDinh: Icons.add_circle_outline,
                mauChu: GiaoDienChung.mauCanhBaoTheoTheme(context),
                mauNen: GiaoDienChung.mauCanhBaoNenTheoTheme(context),
                mauVien: GiaoDienChung.mauCanhBaoTheoTheme(
                  context,
                ).withValues(alpha: 0.35),
                nhanPhuMuc: (_) => 'Thêm',
                khiBamMuc: _themNhanhKyNang,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _oTomTatThongTin(
    double chieuRong,
    String nhan,
    String giaTri,
    IconData bieuTuong, {
    bool laNhanNoiBat = false,
  }) {
    Color mauChinh = laNhanNoiBat
        ? GiaoDienChung.mauNhanTheoTheme(context)
        : GiaoDienChung.mauChinhTheoTheme(context);
    return Container(
      width: chieuRong,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: laNhanNoiBat
            ? GiaoDienChung.mauNhanNenTheoTheme(context)
            : GiaoDienChung.mauBeMatPhuTheoTheme(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: laNhanNoiBat
              ? mauChinh.withValues(alpha: 0.3)
              : GiaoDienChung.mauVienTheoTheme(context),
        ),
      ),
      child: Row(
        children: [
          Icon(bieuTuong, size: 18, color: mauChinh),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nhan,
                  style: TextStyle(
                    fontSize: 11,
                    color: GiaoDienChung.mauChuPhuTheoTheme(context),
                  ),
                ),
                Text(
                  giaTri,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: laNhanNoiBat
                        ? mauChinh
                        : GiaoDienChung.mauChuChinhTheoTheme(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _xayDungThanhTacVu(ViecLam viec, String maNguoiHienTai) {
    if (maNguoiHienTai.isNotEmpty && viec.maNhaTuyenDung == maNguoiHienTai) {
      return const FilledButton(
        onPressed: null,
        child: Text('Tin tuyển dụng do bạn đăng'),
      );
    }
    if (_dangKiemTraDon) {
      return const SizedBox(
        height: 48,
        child: Center(child: LinearProgressIndicator()),
      );
    }
    if (_donHoatDong != null) {
      return FilledButton(
        onPressed: null,
        child: Text('Đã ứng tuyển (${_donHienTaiTrangThaiNhan()})'),
      );
    }
    if (!viec.dangNhanHoSo) {
      return FilledButton(
        onPressed: null,
        child: Text(viec.nhanTinhTrang),
      );
    }
    return NutChinhXuLy(
      nhan: 'Ứng tuyển ngay',
      khiBam: () async {
        bool? daNop = await ChuyenTrang.moManHinh<bool>(
          context,
          ManHinhNopDon(viecLam: viec),
        );
        if (daNop == true && mounted) {
          _kiemTraTrangThaiUngTuyen();
        }
      },
    );
  }

  String _donHienTaiTrangThaiNhan() => _donHoatDong?.trangThai.tenHienThi ?? '';

  Widget _dongThongTin(String nhan, String giaTri) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              nhan,
              style: TextStyle(
                fontSize: 13.5,
                color: GiaoDienChung.mauChuPhuTheoTheme(context),
              ),
            ),
          ),
          Expanded(
            child: Text(
              giaTri,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: GiaoDienChung.mauChuChinhTheoTheme(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _khungMucNoiDung(String tieuDe, String noiDung) {
    String sach = noiDung.trim();
    List<String> cacDong = sach.isEmpty
        ? <String>[]
        : sach
              .split('\n')
              .map((d) => d.trim())
              .where((d) => d.isNotEmpty)
              .toList();
    bool laDangGachDauDong =
        cacDong.length > 1 ||
        (cacDong.isNotEmpty &&
            (cacDong.first.startsWith('- ') || cacDong.first.startsWith('• ')));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tieuDe,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (cacDong.isEmpty)
              Text(
                'Chưa cập nhật',
                style: TextStyle(
                  fontSize: 14,
                  color: GiaoDienChung.mauChuPhuTheoTheme(context),
                ),
              )
            else if (!laDangGachDauDong)
              Text(
                sach,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.55,
                  color: GiaoDienChung.mauChuChinhTheoTheme(context),
                ),
              )
            else
              ...cacDong.map((dong) {
                String noiDungDong = dong
                    .replaceFirst(RegExp(r'^[-•*]\s*'), '')
                    .trim();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 7, right: 9),
                        child: Icon(
                          Icons.circle,
                          size: 6,
                          color: GiaoDienChung.mauChinh,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          noiDungDong,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: GiaoDienChung.mauChuChinhTheoTheme(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _BanDoThuNho extends StatelessWidget {
  final double viDo;
  final double kinhDo;

  const _BanDoThuNho({required this.viDo, required this.kinhDo});

  @override
  Widget build(BuildContext context) {
    double latHopLe =
        viDo.isFinite && viDo >= -90 && viDo <= 90 ? viDo : 10.7769;
    double lngHopLe =
        kinhDo.isFinite && kinhDo >= -180 && kinhDo <= 180 ? kinhDo : 106.7009;
    LatLng diem = LatLng(latHopLe, lngHopLe);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 150,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: diem,
            initialZoom: 14.5,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.huit_lt_ptuddidong_nhom_1',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: diem,
                  width: 40,
                  height: 40,
                  child: const Icon(
                    Icons.location_on,
                    color: GiaoDienChung.mauLoi,
                    size: 36,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ManHinhXemCongTy extends StatefulWidget {
  final String maNhaTuyenDung;
  final String tenCongTyDuPhong;

  const ManHinhXemCongTy({
    super.key,
    required this.maNhaTuyenDung,
    required this.tenCongTyDuPhong,
  });

  @override
  State<ManHinhXemCongTy> createState() => _ManHinhXemCongTyState();
}

class _ManHinhXemCongTyState extends State<ManHinhXemCongTy> {
  late Future<HoSoCongTy?> _taiHoSoCongTy;

  @override
  void initState() {
    super.initState();
    _taiHoSoCongTy = DieuKhienXacThuc.instance.layHoSoCongTyTheoMa(
      widget.maNhaTuyenDung,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thông tin công ty')),
      body: FutureBuilder<HoSoCongTy?>(
        future: _taiHoSoCongTy,
        builder: (context, snapshot) {
          if (!snapshot.hasData &&
              snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          HoSoCongTy congTy =
              snapshot.data ??
              HoSoCongTy(
                maNguoiDung: widget.maNhaTuyenDung,
                tenCongTy: widget.tenCongTyDuPhong,
              );

          return StreamBuilder<List<ViecLam>>(
            initialData: DieuKhienViecLam.instance.viecTheoNhaTuyenDungDaTai(
              widget.maNhaTuyenDung,
            ),
            stream: DieuKhienViecLam.instance.luongViecTheoNhaTuyenDung(
              widget.maNhaTuyenDung,
            ),
            builder: (context, viecSnap) {
              List<ViecLam> viecDangMo = (viecSnap.data ?? [])
                  .where((v) => v.dangNhanHoSo)
                  .toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AnhDaiDienWidget(
                                ten: congTy.tenCongTy.isNotEmpty
                                    ? congTy.tenCongTy
                                    : widget.tenCongTyDuPhong,
                                duongDanUrl: congTy.logoUrl,
                                duongDanNoiBo: congTy.logoNoiBo,
                                banKinh: 30,
                                dangVuong: true,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      congTy.tenCongTy.isNotEmpty
                                          ? congTy.tenCongTy
                                          : widget.tenCongTyDuPhong,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${congTy.linhVuc} • ${congTy.quyMo}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: GiaoDienChung.mauChuPhuTheoTheme(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          if (congTy.diaChi.isNotEmpty) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 17,
                                  color: GiaoDienChung.mauChuPhuTheoTheme(
                                    context,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    congTy.diaChi,
                                    style: const TextStyle(fontSize: 13.5),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],
                          if (congTy.website.isNotEmpty) ...[
                            InkWell(
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: congTy.website),
                                );
                                ThongBaoSnackbar.hienThi(
                                  context,
                                  'Đã sao chép website: ${congTy.website}',
                                );
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.language_outlined,
                                    size: 17,
                                    color: GiaoDienChung.mauChinhTheoTheme(
                                      context,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      congTy.website,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: GiaoDienChung.mauChinhTheoTheme(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.copy_outlined,
                                    size: 15,
                                    color: GiaoDienChung.mauChuPhuTheoTheme(
                                      context,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          Text(
                            congTy.moTa.isNotEmpty
                                ? congTy.moTa
                                : 'Doanh nghiệp đang tuyển dụng trên JobConnect.',
                            style: const TextStyle(height: 1.5),
                          ),
                          if (congTy.diaChi.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            _BanDoThuNho(
                              viDo: congTy.viDo,
                              kinhDo: congTy.kinhDo,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Việc làm đang tuyển (${viecDangMo.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...viecDangMo.map(
                    (v) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(
                          v.tieuDe,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text('${v.chuoiMucLuong} • ${v.diaDiem}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          ChuyenTrang.moManHinh(
                            context,
                            ManHinhChiTietViecLam(viecLam: v),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
