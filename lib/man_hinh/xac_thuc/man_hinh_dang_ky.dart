import 'package:flutter/material.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/nguoi_dung.dart';
import '../../thanh_phan/chon_nhieu_vi_tri.dart';
import '../../thanh_phan/chon_tinh_thanh_sheet.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/kiem_tra_du_lieu.dart';
import '../nha_tuyen_dung/khung_nha_tuyen_dung.dart';
import '../ung_vien/khung_ung_vien.dart';

class ManHinhDangKy extends StatefulWidget {
  final VaiTroNguoiDung vaiTroMacDinh;

  const ManHinhDangKy({
    super.key,
    this.vaiTroMacDinh = VaiTroNguoiDung.ungVien,
  });

  @override
  State<ManHinhDangKy> createState() => _ManHinhDangKyState();
}

class _ManHinhDangKyState extends State<ManHinhDangKy> {
  final GlobalKey<FormState> _khoaBieuMau = GlobalKey<FormState>();
  final TextEditingController _hoTen = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _soDienThoai = TextEditingController();
  final TextEditingController _matKhau = TextEditingController();
  final TextEditingController _xacNhanMatKhau = TextEditingController();
  final TextEditingController _tenCongTy = TextEditingController();
  final TextEditingController _diaChiCongTy = TextEditingController();

  late VaiTroNguoiDung _vaiTro;
  String _tinhThanhCongTy = 'TP. Hồ Chí Minh';
  List<String> _viTriMongMuon = [];
  bool _anMatKhau = true;
  bool _dangXuLy = false;

  @override
  void initState() {
    super.initState();
    _vaiTro = widget.vaiTroMacDinh;
  }

  @override
  void dispose() {
    _hoTen.dispose();
    _email.dispose();
    _soDienThoai.dispose();
    _matKhau.dispose();
    _xacNhanMatKhau.dispose();
    _tenCongTy.dispose();
    _diaChiCongTy.dispose();
    super.dispose();
  }

  Future<void> _xuLyDangKy() async {
    if (!_khoaBieuMau.currentState!.validate() || _dangXuLy) {
      return;
    }
    if (_vaiTro == VaiTroNguoiDung.ungVien && _viTriMongMuon.isEmpty) {
      ThongBaoSnackbar.hienThi(
        context,
        'Vui lòng chọn ít nhất 1 vị trí việc làm mong muốn.',
        laLoi: true,
      );
      return;
    }
    if (_vaiTro == VaiTroNguoiDung.ungVien && _viTriMongMuon.length > 30) {
      ThongBaoSnackbar.hienThi(
        context,
        'Vui lòng chọn tối đa 30 vị trí việc làm mong muốn.',
        laLoi: true,
      );
      return;
    }

    String diaChiDayDu = _diaChiCongTy.text.trim().isNotEmpty
        ? '${_diaChiCongTy.text.trim()}, $_tinhThanhCongTy'
        : _tinhThanhCongTy;
    if (diaChiDayDu.length > 300) {
      diaChiDayDu = diaChiDayDu.substring(0, 300);
    }

    setState(() => _dangXuLy = true);
    KetQuaXacThuc ketQua = await DieuKhienXacThuc.instance.dangKyEmail(
      email: _email.text,
      matKhau: _matKhau.text,
      hoTen: _hoTen.text,
      vaiTro: _vaiTro,
      soDienThoai: _soDienThoai.text,
      viTriMongMuon: _viTriMongMuon,
      tenCongTy: _tenCongTy.text,
      diaChiCongTy: diaChiDayDu,
    );
    if (!mounted) {
      return;
    }
    setState(() => _dangXuLy = false);
    if (!ketQua.thanhCong) {
      ThongBaoSnackbar.hienThi(context, ketQua.thongBaoLoi, laLoi: true);
      return;
    }
    if (_vaiTro == VaiTroNguoiDung.nhaTuyenDung) {
      ChuyenTrang.datLamManHinhGoc(context, const KhungChinhNhaTuyenDung());
    } else {
      ChuyenTrang.datLamManHinhGoc(context, const KhungChinhUngVien());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tạo tài khoản')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _khoaBieuMau,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Bạn tham gia với vai trò nào?',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SegmentedButton<VaiTroNguoiDung>(
                        segments: const [
                          ButtonSegment(
                            value: VaiTroNguoiDung.ungVien,
                            label: Text('Ứng viên'),
                            icon: Icon(Icons.person_outline),
                          ),
                          ButtonSegment(
                            value: VaiTroNguoiDung.nhaTuyenDung,
                            label: Text('Nhà tuyển dụng'),
                            icon: Icon(Icons.business_outlined),
                          ),
                        ],
                        selected: {_vaiTro},
                        onSelectionChanged: (tapChon) {
                          setState(() => _vaiTro = tapChon.first);
                        },
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: _hoTen,
                        decoration: const InputDecoration(
                          labelText: 'Họ và tên',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiThieu(
                          v,
                          'họ tên',
                          2,
                          toiDa: 120,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: KiemTraDuLieu.kiemTraEmail,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _matKhau,
                        obscureText: _anMatKhau,
                        decoration: InputDecoration(
                          labelText: 'Mật khẩu',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _anMatKhau
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () =>
                                setState(() => _anMatKhau = !_anMatKhau),
                          ),
                        ),
                        validator: KiemTraDuLieu.kiemTraMatKhau,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _xacNhanMatKhau,
                        obscureText: _anMatKhau,
                        decoration: const InputDecoration(
                          labelText: 'Xác nhận mật khẩu',
                          prefixIcon: Icon(Icons.lock_reset_outlined),
                        ),
                        validator: (v) => KiemTraDuLieu.kiemTraXacNhanMatKhau(
                          v,
                          _matKhau.text,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _vaiTro == VaiTroNguoiDung.ungVien
                            ? Column(
                                key: const ValueKey('ung_vien'),
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  TextFormField(
                                    controller: _soDienThoai,
                                    keyboardType: TextInputType.phone,
                                    decoration: const InputDecoration(
                                      labelText: 'Số điện thoại',
                                      prefixIcon: Icon(Icons.phone_outlined),
                                    ),
                                    validator: (v) =>
                                        KiemTraDuLieu.kiemTraSoDienThoai(
                                          v,
                                          batBuoc: true,
                                        ),
                                  ),
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: GiaoDienChung.khungTheTheoTheme(
                                      context,
                                      mauNenThe:
                                          GiaoDienChung.mauBeMatPhuTheoTheme(
                                            context,
                                          ),
                                    ),
                                    child: ChonNhieuViTri(
                                      danhSachDaChon: _viTriMongMuon,
                                      khiThayDoi: (ds) => setState(
                                        () => _viTriMongMuon = ds,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                key: const ValueKey('nha_tuyen_dung'),
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  TextFormField(
                                    controller: _tenCongTy,
                                    decoration: const InputDecoration(
                                      labelText: 'Tên công ty / Doanh nghiệp',
                                      prefixIcon: Icon(
                                        Icons.apartment_outlined,
                                      ),
                                    ),
                                    validator: (v) =>
                                        KiemTraDuLieu.kiemTraDoDaiToiThieu(
                                          v,
                                          'tên công ty',
                                          2,
                                          toiDa: 200,
                                        ),
                                  ),
                                  const SizedBox(height: 18),
                                  ChonTinhThanhTruong(
                                    nhan: 'Tỉnh / Thành phố công ty',
                                    giaTri: _tinhThanhCongTy,
                                    khiChon: (gt) => setState(
                                      () => _tinhThanhCongTy = gt,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _diaChiCongTy,
                                    decoration: const InputDecoration(
                                      labelText: 'Địa chỉ cụ thể',
                                      hintText: 'Số nhà, tên đường, phường...',
                                      prefixIcon: Icon(
                                        Icons.location_on_outlined,
                                      ),
                                    ),
                                    validator: (v) =>
                                        KiemTraDuLieu.kiemTraBatBuoc(
                                          v,
                                          'địa chỉ công ty',
                                          toiDa: 250,
                                        ),
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(height: 22),
                      NutChinhXuLy(
                        nhan: 'Hoàn tất đăng ký',
                        dangTai: _dangXuLy,
                        khiBam: _xuLyDangKy,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
