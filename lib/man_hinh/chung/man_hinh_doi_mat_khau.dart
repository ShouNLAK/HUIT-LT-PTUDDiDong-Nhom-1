import 'package:flutter/material.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/kiem_tra_du_lieu.dart';

class ManHinhDoiMatKhau extends StatefulWidget {
  const ManHinhDoiMatKhau({super.key});

  @override
  State<ManHinhDoiMatKhau> createState() => _ManHinhDoiMatKhauState();
}

class _ManHinhDoiMatKhauState extends State<ManHinhDoiMatKhau> {
  final GlobalKey<FormState> _khoaBieuMau = GlobalKey<FormState>();
  final TextEditingController _matKhauCu = TextEditingController();
  final TextEditingController _matKhauMoi = TextEditingController();
  final TextEditingController _xacNhanMoi = TextEditingController();
  bool _anMatKhau = true;
  bool _dangTai = false;

  @override
  void dispose() {
    _matKhauCu.dispose();
    _matKhauMoi.dispose();
    _xacNhanMoi.dispose();
    super.dispose();
  }

  Future<void> _xuLyDoiMatKhau() async {
    if (!_khoaBieuMau.currentState!.validate() || _dangTai) {
      return;
    }
    setState(() => _dangTai = true);
    String? loi = await DieuKhienXacThuc.instance.doiMatKhau(
      matKhauCu: _matKhauCu.text,
      matKhauMoi: _matKhauMoi.text,
    );
    if (!mounted) {
      return;
    }
    setState(() => _dangTai = false);
    if (loi != null) {
      ThongBaoSnackbar.hienThi(context, loi, laLoi: true);
      return;
    }
    ThongBaoSnackbar.hienThi(
      context,
      'Đổi mật khẩu thành công.',
      laThanhCong: true,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đổi mật khẩu')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _khoaBieuMau,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _matKhauCu,
                    obscureText: _anMatKhau,
                    decoration: InputDecoration(
                      labelText: 'Mật khẩu hiện tại',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _anMatKhau ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () =>
                            setState(() => _anMatKhau = !_anMatKhau),
                      ),
                    ),
                    validator: (v) => KiemTraDuLieu.kiemTraBatBuoc(
                      v,
                      'mật khẩu hiện tại',
                      toiDa: 128,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _matKhauMoi,
                    obscureText: _anMatKhau,
                    decoration: const InputDecoration(labelText: 'Mật khẩu mới'),
                    validator: (v) {
                      String? loi = KiemTraDuLieu.kiemTraMatKhau(v);
                      if (loi != null) {
                        return loi;
                      }
                      if (v == _matKhauCu.text) {
                        return 'Mật khẩu mới phải khác mật khẩu hiện tại';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _xacNhanMoi,
                    obscureText: _anMatKhau,
                    decoration: const InputDecoration(
                      labelText: 'Xác nhận mật khẩu mới',
                    ),
                    validator: (v) => KiemTraDuLieu.kiemTraXacNhanMatKhau(
                      v,
                      _matKhauMoi.text,
                    ),
                  ),
                  const SizedBox(height: 22),
                  NutChinhXuLy(
                    nhan: 'Cập nhật mật khẩu',
                    dangTai: _dangTai,
                    khiBam: _xuLyDoiMatKhau,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

