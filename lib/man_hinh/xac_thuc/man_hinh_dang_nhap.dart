import 'package:flutter/material.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/nguoi_dung.dart';
import '../../thanh_phan/hieu_ung_xuat_hien.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/hang_so.dart';
import '../../tien_ich/kiem_tra_du_lieu.dart';
import '../nha_tuyen_dung/khung_nha_tuyen_dung.dart';
import '../ung_vien/khung_ung_vien.dart';
import 'man_hinh_chon_vai_tro.dart';
import 'man_hinh_dang_ky.dart';

class ManHinhDangNhap extends StatefulWidget {
  const ManHinhDangNhap({super.key});

  @override
  State<ManHinhDangNhap> createState() => _ManHinhDangNhapState();
}

class _ManHinhDangNhapState extends State<ManHinhDangNhap> {
  final GlobalKey<FormState> _khoaBieuMau = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _matKhau = TextEditingController();
  bool _anMatKhau = true;
  bool _dangXuLy = false;
  VaiTroNguoiDung _vaiTroChon = VaiTroNguoiDung.ungVien;
  bool _nguoiDungDaChonVaiTro = false;

  @override
  void dispose() {
    _email.dispose();
    _matKhau.dispose();
    super.dispose();
  }

  Future<void> _chuyenSauDangNhap(KetQuaXacThuc ketQua) async {
    if (!mounted) {
      return;
    }
    if (!ketQua.thanhCong) {
      ThongBaoSnackbar.hienThi(context, ketQua.thongBaoLoi, laLoi: true);
      return;
    }
    if (ketQua.canBoSungVaiTro && ketQua.nguoiDung != null) {
      ChuyenTrang.moManHinh(
        context,
        ManHinhChonVaiTro(
          nguoiDungTam: ketQua.nguoiDung!,
          vaiTroMacDinh: _vaiTroChon,
        ),
      );
      return;
    }
    NguoiDung? nguoiDung = ketQua.nguoiDung;
    if (nguoiDung != null &&
        _nguoiDungDaChonVaiTro &&
        nguoiDung.vaiTro != _vaiTroChon) {
      String? loiChuyen = await DieuKhienXacThuc.instance.chuyenVaiTro(
        vaiTroMoi: _vaiTroChon,
      );
      if (!mounted) {
        return;
      }
      if (loiChuyen != null) {
        ThongBaoSnackbar.hienThi(context, loiChuyen, laLoi: true);
        return;
      }
      nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    }
    if (nguoiDung?.vaiTro == VaiTroNguoiDung.nhaTuyenDung) {
      ChuyenTrang.datLamManHinhGoc(context, const KhungChinhNhaTuyenDung());
    } else {
      ChuyenTrang.datLamManHinhGoc(context, const KhungChinhUngVien());
    }
  }

  Future<void> _dangNhapEmail() async {
    if (!_khoaBieuMau.currentState!.validate() || _dangXuLy) {
      return;
    }
    setState(() => _dangXuLy = true);
    KetQuaXacThuc ketQua = await DieuKhienXacThuc.instance.dangNhapEmail(
      email: _email.text,
      matKhau: _matKhau.text,
    );
    if (!mounted) {
      return;
    }
    setState(() => _dangXuLy = false);
    await _chuyenSauDangNhap(ketQua);
  }

  Future<void> _dangNhapMangXaHoi(KenhDangNhap kenh) async {
    if (_dangXuLy) {
      return;
    }
    setState(() => _dangXuLy = true);
    KetQuaXacThuc ketQua = await DieuKhienXacThuc.instance.dangNhapMangXaHoi(
      kenh,
    );
    if (!mounted) {
      return;
    }
    setState(() => _dangXuLy = false);
    await _chuyenSauDangNhap(ketQua);
  }

  Future<void> _moHopThoaiQuenMatKhau() async {
    FocusScope.of(context).unfocus();
    _KetQuaQuenMatKhau? ketQua = await showDialog<_KetQuaQuenMatKhau>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _HopThoaiQuenMatKhau(emailMacDinh: _email.text.trim()),
    );
    if (ketQua == null || !ketQua.gui || !mounted) {
      return;
    }
    if (ketQua.loi != null) {
      ThongBaoSnackbar.hienThi(context, ketQua.loi!, laLoi: true);
    } else {
      ThongBaoSnackbar.hienThi(
        context,
        'Đã gửi email khôi phục mật khẩu.',
        laThanhCong: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HieuUngXuatHien(
                    chiSo: 0,
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: GiaoDienChung.gradientChinh,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.work_outline_rounded,
                              color: GiaoDienChung.mauChinh,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DuLieuHangSo.tenUngDung,
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  DuLieuHangSo.khauHieu,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  HieuUngXuatHien(
                    chiSo: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Chọn vai trò sử dụng',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: GiaoDienChung.mauChuChinhTheoTheme(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _theChonVaiTro(
                                vaiTro: VaiTroNguoiDung.ungVien,
                                tieuDe: 'Ứng viên',
                                moTa: 'Tìm việc & CV',
                                bieuTuong: Icons.person_search_outlined,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _theChonVaiTro(
                                vaiTro: VaiTroNguoiDung.nhaTuyenDung,
                                tieuDe: 'Nhà tuyển dụng',
                                moTa: 'Đăng tin & duyệt',
                                bieuTuong: Icons.business_center_outlined,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  HieuUngXuatHien(
                    chiSo: 2,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _khoaBieuMau,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  hintText: 'tenban@example.com',
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                                validator: KiemTraDuLieu.kiemTraEmail,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _matKhau,
                                obscureText: _anMatKhau,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _dangNhapEmail(),
                                decoration: InputDecoration(
                                  labelText: 'Mật khẩu',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _anMatKhau
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                    onPressed: () {
                                      setState(() => _anMatKhau = !_anMatKhau);
                                    },
                                  ),
                                ),
                                validator: KiemTraDuLieu.kiemTraMatKhau,
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _dangXuLy
                                      ? null
                                      : _moHopThoaiQuenMatKhau,
                                  child: const Text('Quên mật khẩu?'),
                                ),
                              ),
                              const SizedBox(height: 6),
                              NutChinhXuLy(
                                nhan: 'Đăng nhập bằng Email',
                                dangTai: _dangXuLy,
                                khiBam: _dangNhapEmail,
                              ),
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  const Expanded(child: Divider()),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    child: Text(
                                      'Hoặc đăng nhập nhanh với',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color:
                                            GiaoDienChung.mauChuPhuTheoTheme(
                                              context,
                                            ),
                                      ),
                                    ),
                                  ),
                                  const Expanded(child: Divider()),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _dangXuLy
                                          ? null
                                          : () => _dangNhapMangXaHoi(
                                              KenhDangNhap.google,
                                            ),
                                      icon: const Icon(
                                        Icons.g_mobiledata,
                                        size: 24,
                                      ),
                                      label: const Text('Google'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _dangXuLy
                                          ? null
                                          : () => _dangNhapMangXaHoi(
                                              KenhDangNhap.facebook,
                                            ),
                                      icon: const Icon(
                                        Icons.facebook,
                                        size: 20,
                                      ),
                                      label: const Text('Facebook'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Chưa có tài khoản? ',
                        style: TextStyle(
                          color: GiaoDienChung.mauChuPhuTheoTheme(context),
                        ),
                      ),
                      TextButton(
                        onPressed: _dangXuLy
                            ? null
                            : () => ChuyenTrang.moManHinh(
                                context,
                                ManHinhDangKy(vaiTroMacDinh: _vaiTroChon),
                              ),
                        child: Text('Đăng ký ${_vaiTroChon.tenHienThi}'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _theChonVaiTro({
    required VaiTroNguoiDung vaiTro,
    required String tieuDe,
    required String moTa,
    required IconData bieuTuong,
  }) {
    bool dangChon = _vaiTroChon == vaiTro;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: _dangXuLy
          ? null
          : () => setState(() {
              _vaiTroChon = vaiTro;
              _nguoiDungDaChonVaiTro = true;
            }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: dangChon
              ? GiaoDienChung.mauChinhNenTheoTheme(context)
              : GiaoDienChung.mauBeMatTheoTheme(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: dangChon
                ? GiaoDienChung.mauChinhTheoTheme(context)
                : GiaoDienChung.mauVienTheoTheme(context),
            width: dangChon ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: dangChon
                    ? GiaoDienChung.mauChinh
                    : GiaoDienChung.mauNenChipTheoTheme(context),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                bieuTuong,
                size: 18,
                color: dangChon
                    ? Colors.white
                    : GiaoDienChung.mauChuPhuTheoTheme(context),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tieuDe,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: dangChon
                          ? GiaoDienChung.mauChinhTheoTheme(context)
                          : GiaoDienChung.mauChuChinhTheoTheme(context),
                    ),
                  ),
                  Text(
                    moTa,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: GiaoDienChung.mauChuPhuTheoTheme(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HopThoaiQuenMatKhau extends StatefulWidget {
  final String emailMacDinh;

  const _HopThoaiQuenMatKhau({required this.emailMacDinh});

  @override
  State<_HopThoaiQuenMatKhau> createState() => _HopThoaiQuenMatKhauState();
}

class _HopThoaiQuenMatKhauState extends State<_HopThoaiQuenMatKhau> {
  late final TextEditingController _nhapEmail;
  final GlobalKey<FormState> _khoaForm = GlobalKey<FormState>();
  bool _dangGui = false;

  @override
  void initState() {
    super.initState();
    _nhapEmail = TextEditingController(text: widget.emailMacDinh);
  }

  @override
  void dispose() {
    _nhapEmail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dangGui,
      child: AlertDialog(
        title: const Text('Quên mật khẩu'),
        content: Form(
          key: _khoaForm,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Nhập email đã đăng ký để nhận liên kết đặt lại mật khẩu.',
                style: TextStyle(fontSize: 13.5),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nhapEmail,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: KiemTraDuLieu.kiemTraEmail,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _dangGui ? null : () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: _dangGui
                ? null
                : () async {
                    if (!_khoaForm.currentState!.validate()) {
                      return;
                    }
                    final NavigatorState nav = Navigator.of(context);
                    setState(() => _dangGui = true);
                    String? loi = await DieuKhienXacThuc.instance
                        .guiEmailQuenMatKhau(_nhapEmail.text);
                    if (!mounted) {
                      return;
                    }
                    nav.pop(_KetQuaQuenMatKhau(gui: true, loi: loi));
                  },
            child: Text(_dangGui ? 'Đang gửi...' : 'Gửi email'),
          ),
        ],
      ),
    );
  }
}

class _KetQuaQuenMatKhau {
  final bool gui;
  final String? loi;

  const _KetQuaQuenMatKhau({this.gui = false, this.loi});
}
