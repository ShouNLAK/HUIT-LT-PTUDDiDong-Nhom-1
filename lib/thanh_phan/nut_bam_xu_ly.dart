import 'package:flutter/material.dart';
import '../tien_ich/giao_dien_chung.dart';

class NutChinhXuLy extends StatelessWidget {
  final String nhan;
  final VoidCallback? khiBam;
  final bool dangTai;
  final Color? mauNen;

  const NutChinhXuLy({
    super.key,
    required this.nhan,
    required this.khiBam,
    this.dangTai = false,
    this.mauNen,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        onPressed: dangTai ? null : khiBam,
        style: mauNen != null
            ? FilledButton.styleFrom(backgroundColor: mauNen)
            : null,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: dangTai
              ? const SizedBox(
                  key: ValueKey('tai'),
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : Text(nhan, key: const ValueKey('nhan')),
        ),
      ),
    );
  }
}

Color _tuongThichMauNoiBatToi(BuildContext context, Color mauGoc) {
  if (!GiaoDienChung.laCheDoToi(context)) return mauGoc;
  if (mauGoc == GiaoDienChung.mauChinh || mauGoc == GiaoDienChung.mauThongTin) {
    return GiaoDienChung.mauChinhToi;
  }
  if (mauGoc == GiaoDienChung.mauNhan) return GiaoDienChung.mauNhanToi;
  if (mauGoc == GiaoDienChung.mauThanhCong) return GiaoDienChung.mauThanhCongToi;
  if (mauGoc == GiaoDienChung.mauCanhBao) return GiaoDienChung.mauCanhBaoToi;
  if (mauGoc == GiaoDienChung.mauLoi) return GiaoDienChung.mauLoiToi;
  if (mauGoc == GiaoDienChung.mauChuPhu) return GiaoDienChung.mauChuPhuToi;
  return mauGoc;
}

class NutPhu extends StatelessWidget {
  final String nhan;
  final VoidCallback? khiBam;
  final IconData? bieuTuong;
  final Color? mauVien;

  const NutPhu({
    super.key,
    required this.nhan,
    required this.khiBam,
    this.bieuTuong,
    this.mauVien,
  });

  @override
  Widget build(BuildContext context) {
    Color? mauThucTe = mauVien != null
        ? _tuongThichMauNoiBatToi(context, mauVien!)
        : null;
    ButtonStyle? style = mauThucTe != null
        ? OutlinedButton.styleFrom(
            foregroundColor: mauThucTe,
            side: BorderSide(color: mauThucTe, width: 1.2),
          )
        : null;

    if (bieuTuong != null) {
      return OutlinedButton.icon(
        onPressed: khiBam,
        style: style,
        icon: Icon(bieuTuong, size: 18),
        label: Text(nhan),
      );
    }
    return OutlinedButton(onPressed: khiBam, style: style, child: Text(nhan));
  }
}

class NhanTrangThai extends StatelessWidget {
  final String nhan;
  final Color mauChu;
  final Color mauNen;

  const NhanTrangThai({
    super.key,
    required this.nhan,
    required this.mauChu,
    required this.mauNen,
  });

  @override
  Widget build(BuildContext context) {
    bool toi = GiaoDienChung.laCheDoToi(context);
    Color mauChuHienThi = _tuongThichMauNoiBatToi(context, mauChu);
    Color mauNenHienThi = mauNen;
    if (toi) {
      if (mauNen == GiaoDienChung.mauChinhNhat ||
          mauNen == GiaoDienChung.mauThongTinNen ||
          mauNen == GiaoDienChung.mauNhanNhat ||
          mauNen == GiaoDienChung.mauThanhCongNen ||
          mauNen == GiaoDienChung.mauCanhBaoNen ||
          mauNen == GiaoDienChung.mauLoiNen) {
        mauNenHienThi = mauChuHienThi.withValues(alpha: 0.16);
      } else if (mauNen == const Color(0xFFF1F5F9)) {
        mauNenHienThi = GiaoDienChung.mauBeMatToiNhat;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: mauNenHienThi,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: mauChuHienThi.withValues(alpha: toi ? 0.35 : 0.2)),
      ),
      child: Text(
        nhan,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: mauChuHienThi,
        ),
      ),
    );
  }
}

