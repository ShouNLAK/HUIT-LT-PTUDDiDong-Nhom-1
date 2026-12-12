import 'package:flutter/material.dart';
import '../tien_ich/giao_dien_chung.dart';

class KhungXuongTaiDuLieu extends StatefulWidget {
  final Widget child;
  final bool dangTai;

  const KhungXuongTaiDuLieu({
    super.key,
    required this.child,
    this.dangTai = true,
  });

  @override
  State<KhungXuongTaiDuLieu> createState() => _KhungXuongTaiDuLieuState();
}

class _KhungXuongTaiDuLieuState extends State<KhungXuongTaiDuLieu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _boDieuKhien;

  @override
  void initState() {
    super.initState();
    _boDieuKhien = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _boDieuKhien.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.dangTai) {
      return widget.child;
    }
    bool toi = GiaoDienChung.laCheDoToi(context);
    Color mauCoBan = toi ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    Color mauSang = toi ? const Color(0xFF334155) : const Color(0xFFF8FAFC);

    return AnimatedBuilder(
      animation: _boDieuKhien,
      builder: (context, child) {
        double viTri = _boDieuKhien.value * 2 - 0.5;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [mauCoBan, mauSang, mauCoBan],
              stops: const [0.1, 0.5, 0.9],
              begin: Alignment(viTri - 0.8, -0.2),
              end: Alignment(viTri + 0.8, 0.2),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class KhoiXuong extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const KhoiXuong({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 10,
  });

  @override
  Widget build(BuildContext context) {
    bool toi = GiaoDienChung.laCheDoToi(context);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: toi ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

class DanhSachXuongViecLam extends StatelessWidget {
  final int soLuong;

  const DanhSachXuongViecLam({super.key, this.soLuong = 4});

  @override
  Widget build(BuildContext context) {
    return KhungXuongTaiDuLieu(
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: soLuong,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: GiaoDienChung.khungTheTheoTheme(context),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    KhoiXuong(width: 48, height: 48, borderRadius: 12),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          KhoiXuong(width: 180, height: 15),
                          SizedBox(height: 8),
                          KhoiXuong(width: 120, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    KhoiXuong(width: 84, height: 24, borderRadius: 12),
                    SizedBox(width: 8),
                    KhoiXuong(width: 96, height: 24, borderRadius: 12),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

