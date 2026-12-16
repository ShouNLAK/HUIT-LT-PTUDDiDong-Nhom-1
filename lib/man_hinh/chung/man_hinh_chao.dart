import 'package:flutter/material.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/nguoi_dung.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/hang_so.dart';
import '../nha_tuyen_dung/khung_nha_tuyen_dung.dart';
import '../ung_vien/khung_ung_vien.dart';
import '../xac_thuc/man_hinh_dang_nhap.dart';

class ManHinhChao extends StatefulWidget {
  final bool boQuaTuDongChuyen;

  const ManHinhChao({super.key, this.boQuaTuDongChuyen = false});

  @override
  State<ManHinhChao> createState() => _ManHinhChaoState();
}

class _ManHinhChaoState extends State<ManHinhChao>
    with SingleTickerProviderStateMixin {
  late final AnimationController _boDieuKhienHieuUng;
  late final Animation<double> _doMo;
  late final Animation<double> _tyLe;
  bool _loiTaiHoSo = false;

  @override
  void initState() {
    super.initState();
    _boDieuKhienHieuUng = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _doMo = CurvedAnimation(
      parent: _boDieuKhienHieuUng,
      curve: Curves.easeOut,
    );
    _tyLe = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _boDieuKhienHieuUng, curve: Curves.easeOutBack),
    );
    _boDieuKhienHieuUng.forward();

    if (!widget.boQuaTuDongChuyen) {
      _kiemTraPhienDangNhap();
    }
  }

  Future<void> _kiemTraPhienDangNhap() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    bool daDangNhap;
    try {
      daDangNhap = await DieuKhienXacThuc.instance.khoiPhucPhienDangNhap();
    } catch (_) {
      if (mounted) {
        setState(() => _loiTaiHoSo = true);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    if (daDangNhap && DieuKhienXacThuc.instance.nguoiDungHienTai != null) {
      NguoiDung nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai!;
      if (nguoiDung.vaiTro == VaiTroNguoiDung.nhaTuyenDung) {
        ChuyenTrang.thayTheManHinh(context, const KhungChinhNhaTuyenDung());
      } else {
        ChuyenTrang.thayTheManHinh(context, const KhungChinhUngVien());
      }
      return;
    }
    ChuyenTrang.thayTheManHinh(context, const ManHinhDangNhap());
  }

  @override
  void dispose() {
    _boDieuKhienHieuUng.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: GiaoDienChung.gradientChinh),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _doMo,
              child: ScaleTransition(
                scale: _tyLe,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.work_outline_rounded,
                          size: 44,
                          color: GiaoDienChung.mauChinh,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        DuLieuHangSo.tenUngDung,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        DuLieuHangSo.khauHieu,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.5,
                          color: Colors.white,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 36),
                      if (_loiTaiHoSo) ...[
                        const Text(
                          'Chưa tải được hồ sơ của bạn. Kiểm tra kết nối mạng rồi thử lại.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.white),
                        ),
                        const SizedBox(height: 14),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: GiaoDienChung.mauChinh,
                          ),
                          onPressed: () {
                            setState(() => _loiTaiHoSo = false);
                            _kiemTraPhienDangNhap();
                          },
                          child: const Text('Thử lại'),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => ChuyenTrang.thayTheManHinh(
                            context,
                            const ManHinhDangNhap(),
                          ),
                          child: const Text('Về màn đăng nhập'),
                        ),
                      ] else
                        const SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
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
