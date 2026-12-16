import 'package:flutter/material.dart';
import '../dich_vu/dich_vu_thoi_tiet.dart';
import '../tien_ich/giao_dien_chung.dart';

class HuyHieuThoiTiet extends StatefulWidget {
  final double viDo;
  final double kinhDo;

  const HuyHieuThoiTiet({
    super.key,
    required this.viDo,
    required this.kinhDo,
  });

  @override
  State<HuyHieuThoiTiet> createState() => _HuyHieuThoiTietState();
}

class _HuyHieuThoiTietState extends State<HuyHieuThoiTiet> {
  ThongTinThoiTiet? _thoiTiet;
  bool _dangTai = false;

  @override
  void initState() {
    super.initState();
    _taiThoiTiet();
  }

  @override
  void didUpdateWidget(covariant HuyHieuThoiTiet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.viDo - widget.viDo).abs() > 0.01 ||
        (oldWidget.kinhDo - widget.kinhDo).abs() > 0.01) {
      _taiThoiTiet();
    }
  }

  Future<void> _taiThoiTiet() async {
    if (_dangTai) {
      return;
    }
    setState(() => _dangTai = true);
    ThongTinThoiTiet? kq = await DichVuThoiTiet.instance.layThoiTietHienTai(
      viDo: widget.viDo,
      kinhDo: widget.kinhDo,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _dangTai = false;
      _thoiTiet = kq;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_thoiTiet == null) {
      return const SizedBox.shrink();
    }
    ThongTinThoiTiet tt = _thoiTiet!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: GiaoDienChung.khungTheTheoTheme(
        context,
        mauNenThe: GiaoDienChung.mauBeMatTheoTheme(
          context,
        ).withValues(alpha: 0.95),
        doBongNhe: true,
      ).copyWith(borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            tt.bieuTuong,
            size: 16,
            color: GiaoDienChung.mauCanhBaoTheoTheme(context),
          ),
          const SizedBox(width: 6),
          Text(
            '${tt.chuoiNhietDo} • ${tt.moTa}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: GiaoDienChung.mauChuChinhTheoTheme(context),
            ),
          ),
        ],
      ),
    );
  }
}

class TheThoiTietKhuVuc extends StatefulWidget {
  final double viDo;
  final double kinhDo;

  const TheThoiTietKhuVuc({
    super.key,
    required this.viDo,
    required this.kinhDo,
  });

  @override
  State<TheThoiTietKhuVuc> createState() => _TheThoiTietKhuVucState();
}

class _TheThoiTietKhuVucState extends State<TheThoiTietKhuVuc> {
  ThongTinThoiTiet? _thoiTiet;
  bool _daTaiXong = false;

  @override
  void initState() {
    super.initState();
    _taiThoiTiet();
  }

  @override
  void didUpdateWidget(covariant TheThoiTietKhuVuc oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.viDo - widget.viDo).abs() > 0.01 ||
        (oldWidget.kinhDo - widget.kinhDo).abs() > 0.01) {
      _taiThoiTiet();
    }
  }

  Future<void> _taiThoiTiet() async {
    ThongTinThoiTiet? kq = await DichVuThoiTiet.instance.layThoiTietHienTai(
      viDo: widget.viDo,
      kinhDo: widget.kinhDo,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _thoiTiet = kq;
      _daTaiXong = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_daTaiXong || _thoiTiet == null) {
      return const SizedBox.shrink();
    }
    ThongTinThoiTiet tt = _thoiTiet!;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: GiaoDienChung.mauChinhNenTheoTheme(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: GiaoDienChung.mauChinhTheoTheme(
            context,
          ).withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: GiaoDienChung.mauBeMatTheoTheme(context),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              tt.bieuTuong,
              size: 20,
              color: GiaoDienChung.mauCanhBaoTheoTheme(context),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Thời tiết khu vực: ${tt.chuoiNhietDo} • ${tt.moTa}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: GiaoDienChung.mauChuChinhTheoTheme(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Độ ẩm ${tt.doAmPhanTram}% • Gió ${tt.chuoiGio} • Nguồn: ${tt.nguonApi}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: GiaoDienChung.mauChuPhuTheoTheme(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
