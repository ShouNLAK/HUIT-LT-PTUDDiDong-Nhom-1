import 'package:flutter/material.dart';
import '../tien_ich/giao_dien_chung.dart';

class HuyHieuPhuHop extends StatelessWidget {
  final int phanTram;
  final bool dangVongTron;
  final double kichThuoc;

  const HuyHieuPhuHop({
    super.key,
    required this.phanTram,
    this.dangVongTron = false,
    this.kichThuoc = 56,
  });

  Color _mauChinhTheoDiem(BuildContext context) {
    if (phanTram >= 75) return GiaoDienChung.mauThanhCongTheoTheme(context);
    if (phanTram >= 50) return GiaoDienChung.mauChinhTheoTheme(context);
    return GiaoDienChung.mauCanhBaoTheoTheme(context);
  }

  Color _mauNenTheoDiem(BuildContext context) {
    if (phanTram >= 75) return GiaoDienChung.mauThanhCongNenTheoTheme(context);
    if (phanTram >= 50) return GiaoDienChung.mauChinhNenTheoTheme(context);
    return GiaoDienChung.mauCanhBaoNenTheoTheme(context);
  }

  @override
  Widget build(BuildContext context) {
    int anToan = phanTram.clamp(0, 100);
    Color mauChinh = _mauChinhTheoDiem(context);
    Color mauNen = _mauNenTheoDiem(context);
    if (!dangVongTron) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: anToan.toDouble()),
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
        builder: (context, giaTri, child) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: mauNen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome, size: 12, color: mauChinh),
                const SizedBox(width: 4),
                Text(
                  'Phù hợp ${giaTri.round()}%',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: mauChinh,
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: anToan / 100.0),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, tiLe, child) {
        return SizedBox(
          width: kichThuoc,
          height: kichThuoc,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: kichThuoc,
                height: kichThuoc,
                child: CircularProgressIndicator(
                  value: tiLe,
                  strokeWidth: 6,
                  backgroundColor: mauChinh.withValues(alpha: 0.16),
                  valueColor: AlwaysStoppedAnimation<Color>(mauChinh),
                ),
              ),
              Text(
                '${(tiLe * 100).round()}%',
                style: TextStyle(
                  fontSize: kichThuoc * 0.25,
                  fontWeight: FontWeight.w800,
                  color: mauChinh,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

