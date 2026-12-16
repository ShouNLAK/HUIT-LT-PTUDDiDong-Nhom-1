import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../dich_vu/dich_vu_tep_va_anh.dart';
import '../mo_hinh/don_ung_tuyen.dart';
import '../tien_ich/dinh_dang.dart';
import '../tien_ich/giao_dien_chung.dart';
import 'nut_bam_xu_ly.dart';

class ThongBaoSnackbar {
  static void hienThi(
    BuildContext context,
    String noiDung, {
    bool laLoi = false,
    bool laThanhCong = false,
  }) {
    if (!context.mounted) {
      return;
    }
    Color mauNen = GiaoDienChung.laCheDoToi(context)
        ? GiaoDienChung.mauBeMatToiNhat
        : GiaoDienChung.mauChuChinh;
    if (laLoi) {
      mauNen = GiaoDienChung.mauLoi;
    } else if (laThanhCong) {
      mauNen = GiaoDienChung.mauThanhCong;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(noiDung, style: const TextStyle(color: Colors.white)),
          backgroundColor: mauNen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }
}

class KhungTrong extends StatelessWidget {
  final String tieuDe;
  final String moTa;
  final IconData bieuTuong;
  final String? nhanNut;
  final VoidCallback? khiBamNut;

  const KhungTrong({
    super.key,
    required this.tieuDe,
    required this.moTa,
    this.bieuTuong = Icons.inbox_outlined,
    this.nhanNut,
    this.khiBamNut,
  });

  @override
  Widget build(BuildContext context) {
    bool toi = GiaoDienChung.laCheDoToi(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: GiaoDienChung.mauChinh.withValues(alpha: toi ? 0.16 : 0.08),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: GiaoDienChung.gradientChinh,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: GiaoDienChung.mauChinh.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  bieuTuong,
                  size: 30,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              tieuDe,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: GiaoDienChung.mauChuChinhTheoTheme(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              moTa,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: GiaoDienChung.mauChuPhuTheoTheme(context),
                height: 1.45,
              ),
            ),
            if (nhanNut != null && khiBamNut != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: khiBamNut, child: Text(nhanNut!)),
            ],
          ],
        ),
      ),
    );
  }
}

class AnhDaiDienWidget extends StatelessWidget {
  final String ten;
  final String? duongDanUrl;
  final String? duongDanNoiBo;
  final double banKinh;
  final bool dangVuong;

  static const List<List<Color>> _bangGradient = [
    [Color(0xFF1D4ED8), Color(0xFF0EA5E9)],
    [Color(0xFF0F766E), Color(0xFF14B8A6)],
    [Color(0xFF4338CA), Color(0xFF6366F1)],
    [Color(0xFFB45309), Color(0xFFF59E0B)],
    [Color(0xFF0369A1), Color(0xFF38BDF8)],
    [Color(0xFF7C2D12), Color(0xFFEA580C)],
  ];

  const AnhDaiDienWidget({
    super.key,
    required this.ten,
    this.duongDanUrl,
    this.duongDanNoiBo,
    this.banKinh = 24,
    this.dangVuong = false,
  });

  @override
  Widget build(BuildContext context) {
    double kichThuoc = banKinh * 2;
    int chiSoMau = ten.trim().isEmpty
        ? 0
        : ten.codeUnits.fold<int>(0, (a, b) => a + b) % _bangGradient.length;
    List<Color> capMau = _bangGradient[chiSoMau];
    Widget noiDungMacDinh = Container(
      width: kichThuoc,
      height: kichThuoc,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: capMau,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: dangVuong ? BorderRadius.circular(12) : null,
        shape: dangVuong ? BoxShape.rectangle : BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: capMau.first.withValues(alpha: 0.22),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        DinhDang.layChuCaiDau(ten),
        style: TextStyle(
          fontSize: banKinh * 0.72,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 0.3,
        ),
      ),
    );

    BoxFit kieuFit = dangVuong ? BoxFit.contain : BoxFit.cover;
    Widget? anh;
    Uint8List? duLieuAnh = DichVuTepVaAnh.giaiMaAnhDataUri(duongDanUrl);
    if (duongDanNoiBo != null &&
        duongDanNoiBo!.isNotEmpty &&
        File(duongDanNoiBo!).existsSync()) {
      anh = Image.file(
        File(duongDanNoiBo!),
        width: kichThuoc,
        height: kichThuoc,
        fit: kieuFit,
        errorBuilder: (context, error, stack) => noiDungMacDinh,
      );
    } else if (duLieuAnh != null) {
      anh = Image.memory(
        duLieuAnh,
        width: kichThuoc,
        height: kichThuoc,
        fit: kieuFit,
        gaplessPlayback: true,
        errorBuilder: (context, error, stack) => noiDungMacDinh,
      );
    } else if (duongDanUrl != null && duongDanUrl!.startsWith('http')) {
      anh = Image.network(
        duongDanUrl!,
        width: kichThuoc,
        height: kichThuoc,
        fit: kieuFit,
        errorBuilder: (context, error, stack) => noiDungMacDinh,
      );
    }

    if (anh == null) {
      return noiDungMacDinh;
    }

    if (dangVuong) {
      bool toi = GiaoDienChung.laCheDoToi(context);
      return Container(
        width: kichThuoc,
        height: kichThuoc,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: toi ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: anh,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(banKinh),
      child: anh,
    );
  }
}

NhanTrangThai taoNhanTrangThaiDon(TrangThaiDon trangThai, [BuildContext? context]) {
  switch (trangThai) {
    case TrangThaiDon.daNop:
      return NhanTrangThai(
        nhan: trangThai.tenHienThi,
        mauChu: context != null
            ? GiaoDienChung.mauThongTinTheoTheme(context)
            : GiaoDienChung.mauThongTin,
        mauNen: context != null
            ? GiaoDienChung.mauThongTinNenTheoTheme(context)
            : GiaoDienChung.mauThongTinNen,
      );
    case TrangThaiDon.phongVan:
      return NhanTrangThai(
        nhan: trangThai.tenHienThi,
        mauChu: context != null
            ? GiaoDienChung.mauCanhBaoTheoTheme(context)
            : GiaoDienChung.mauCanhBao,
        mauNen: context != null
            ? GiaoDienChung.mauCanhBaoNenTheoTheme(context)
            : GiaoDienChung.mauCanhBaoNen,
      );
    case TrangThaiDon.trungTuyen:
    case TrangThaiDon.daNhanViec:
      return NhanTrangThai(
        nhan: trangThai.tenHienThi,
        mauChu: context != null
            ? GiaoDienChung.mauThanhCongTheoTheme(context)
            : GiaoDienChung.mauThanhCong,
        mauNen: context != null
            ? GiaoDienChung.mauThanhCongNenTheoTheme(context)
            : GiaoDienChung.mauThanhCongNen,
      );
    case TrangThaiDon.tuChoi:
    case TrangThaiDon.tuChoiNhanViec:
      return NhanTrangThai(
        nhan: trangThai.tenHienThi,
        mauChu: context != null
            ? GiaoDienChung.mauLoiTheoTheme(context)
            : GiaoDienChung.mauLoi,
        mauNen: context != null
            ? GiaoDienChung.mauLoiNenTheoTheme(context)
            : GiaoDienChung.mauLoiNen,
      );
    case TrangThaiDon.daRut:
      return NhanTrangThai(
        nhan: trangThai.tenHienThi,
        mauChu: context != null
            ? GiaoDienChung.mauChuPhuTheoTheme(context)
            : GiaoDienChung.mauChuPhu,
        mauNen: context != null
            ? GiaoDienChung.mauNenChipTheoTheme(context)
            : const Color(0xFFF1F5F9),
      );
  }
}
