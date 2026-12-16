import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../mo_hinh/viec_lam.dart';
import '../tien_ich/dinh_dang.dart';
import '../tien_ich/giao_dien_chung.dart';
import 'hieu_ung_xuat_hien.dart';
import 'huy_hieu_phu_hop.dart';
import 'khung_trong.dart';
import 'nut_bam_xu_ly.dart';

class TheViecLam extends StatefulWidget {
  final ViecLam viecLam;
  final bool daLuu;
  final bool hienThiPhuHop;
  final int? phanTramPhuHop;
  final VoidCallback khiBamVao;
  final VoidCallback? khiBamLuu;
  final int chiSoHieuUng;
  final bool batHero;

  const TheViecLam({
    super.key,
    required this.viecLam,
    this.daLuu = false,
    this.hienThiPhuHop = false,
    this.phanTramPhuHop,
    required this.khiBamVao,
    this.khiBamLuu,
    this.chiSoHieuUng = 0,
    this.batHero = false,
  });

  @override
  State<TheViecLam> createState() => _TheViecLamState();
}

class _TheViecLamState extends State<TheViecLam> {
  bool _dangNhan = false;

  @override
  Widget build(BuildContext context) {
    ViecLam viecLam = widget.viecLam;
    bool hetHan = viecLam.daHetHan;
    bool tinMoi =
        viecLam.dangNhanHoSo &&
        DateTime.now().difference(viecLam.ngayTao).inHours <= 48;
    int ngayConLai = viecLam.soNgayConLai;
    bool sapHetHan = viecLam.dangNhanHoSo && ngayConLai >= 0 && ngayConLai <= 5;
    int soKyNangDu = viecLam.kyNangYeuCau.length > 3
        ? viecLam.kyNangYeuCau.length - 3
        : 0;
    bool coDiemPhuHop =
        widget.phanTramPhuHop != null && widget.phanTramPhuHop! > 0;

    Widget the = AnimatedScale(
      scale: _dangNhan ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(GiaoDienChung.boGocVua),
          onHighlightChanged: (v) {
            if (_dangNhan != v) {
              setState(() => _dangNhan = v);
            }
          },
          onTap: () {
            HapticFeedback.lightImpact();
            widget.khiBamVao();
          },
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (coDiemPhuHop ||
                    widget.hienThiPhuHop ||
                    tinMoi ||
                    sapHetHan) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (coDiemPhuHop)
                        HuyHieuPhuHop(phanTram: widget.phanTramPhuHop!)
                      else if (widget.hienThiPhuHop)
                        NhanTrangThai(
                          nhan: 'Phù hợp hồ sơ',
                          mauChu: GiaoDienChung.mauNhanTheoTheme(context),
                          mauNen: GiaoDienChung.mauNhanNenTheoTheme(context),
                        ),
                      if (tinMoi)
                        NhanTrangThai(
                          nhan: 'Mới đăng',
                          mauChu: GiaoDienChung.mauChinhTheoTheme(context),
                          mauNen: GiaoDienChung.mauChinhNenTheoTheme(context),
                        ),
                      if (sapHetHan)
                        NhanTrangThai(
                          nhan: ngayConLai == 0
                              ? 'Hết hạn hôm nay'
                              : 'Còn $ngayConLai ngày',
                          mauChu: GiaoDienChung.mauCanhBaoTheoTheme(context),
                          mauNen: GiaoDienChung.mauCanhBaoNenTheoTheme(context),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnhDaiDienWidget(
                      ten: viecLam.tenCongTy,
                      duongDanUrl: viecLam.logoCongTyUrl,
                      banKinh: 25,
                      dangVuong: true,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          widget.batHero
                              ? Hero(
                                  tag: 'viec_${viecLam.maViecLam}',
                                  child: Material(
                                    color: Colors.transparent,
                                    child: Text(
                                      viecLam.tieuDe,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        color:
                                            GiaoDienChung.mauChuChinhTheoTheme(
                                              context,
                                            ),
                                        height: 1.25,
                                      ),
                                    ),
                                  ),
                                )
                              : Text(
                                  viecLam.tieuDe,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: GiaoDienChung.mauChuChinhTheoTheme(
                                      context,
                                    ),
                                    height: 1.25,
                                  ),
                                ),
                          const SizedBox(height: 4),
                          Text(
                            viecLam.tenCongTy,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: GiaoDienChung.mauChuPhuTheoTheme(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.khiBamLuu != null)
                      IconButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          widget.khiBamLuu!();
                        },
                        tooltip: widget.daLuu ? 'Bỏ lưu' : 'Lưu việc làm',
                        visualDensity: VisualDensity.compact,
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          transitionBuilder: (child, anim) => ScaleTransition(
                            scale: anim,
                            child: child,
                          ),
                          child: Icon(
                            widget.daLuu
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            key: ValueKey<bool>(widget.daLuu),
                            color: widget.daLuu
                                ? GiaoDienChung.mauChinhTheoTheme(context)
                                : GiaoDienChung.mauChuPhuTheoTheme(context),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _theNhoThongTin(
                      context,
                      viecLam.chuoiMucLuong,
                      bieuTuong: Icons.payments_outlined,
                      laNhanNoiBat: true,
                    ),
                    _theNhoThongTin(
                      context,
                      viecLam.diaDiem,
                      bieuTuong: Icons.location_on_outlined,
                    ),
                    _theNhoThongTin(context, viecLam.hinhThucLamViec),
                    _theNhoThongTin(context, viecLam.capBac),
                    if (viecLam.dangNhanHoSo && viecLam.chuoiSoCho.isNotEmpty)
                      _theNhoThongTin(
                        context,
                        viecLam.chuoiSoCho,
                        bieuTuong: Icons.group_outlined,
                      ),
                    if (!viecLam.dangNhanHoSo)
                      NhanTrangThai(
                        nhan: viecLam.nhanTinhTrang,
                        mauChu: GiaoDienChung.mauLoiTheoTheme(context),
                        mauNen: GiaoDienChung.mauLoiNenTheoTheme(context),
                      ),
                  ],
                ),
                if (viecLam.kyNangYeuCau.isNotEmpty) ...[
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      ...viecLam.kyNangYeuCau.take(3).map((kn) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: GiaoDienChung.mauChinhNenTheoTheme(context),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            kn,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: GiaoDienChung.mauChinhTheoTheme(context),
                            ),
                          ),
                        );
                      }),
                      if (soKyNangDu > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: GiaoDienChung.mauNenChipTheoTheme(context),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '+$soKyNangDu',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: GiaoDienChung.mauChuPhuTheoTheme(context),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                const Divider(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        hetHan
                            ? 'Đã hết hạn (${DinhDang.dinhDangNgay(viecLam.hanNop)})'
                            : 'Đăng ${DinhDang.thoiGianTuongDoi(viecLam.ngayTao)} • Hạn ${DinhDang.dinhDangNgay(viecLam.hanNop)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: hetHan
                              ? GiaoDienChung.mauLoiTheoTheme(context)
                              : (sapHetHan
                                    ? GiaoDienChung.mauCanhBaoTheoTheme(context)
                                    : GiaoDienChung.mauChuPhuTheoTheme(
                                        context,
                                      )),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${viecLam.soLuongUngVien} ứng viên',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: GiaoDienChung.mauChuPhuTheoTheme(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return HieuUngXuatHien(chiSo: widget.chiSoHieuUng, child: the);
  }

  Widget _theNhoThongTin(
    BuildContext context,
    String noiDung, {
    IconData? bieuTuong,
    bool laNhanNoiBat = false,
  }) {
    Color mauChu = laNhanNoiBat
        ? GiaoDienChung.mauNhanTheoTheme(context)
        : GiaoDienChung.mauChuChinhTheoTheme(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: laNhanNoiBat
            ? GiaoDienChung.mauNhanNenTheoTheme(context)
            : GiaoDienChung.mauNenChipTheoTheme(context),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (bieuTuong != null) ...[
            Icon(bieuTuong, size: 13.5, color: mauChu),
            const SizedBox(width: 4),
          ],
          Text(
            noiDung,
            style: TextStyle(
              fontSize: 12,
              fontWeight: laNhanNoiBat ? FontWeight.w700 : FontWeight.w500,
              color: mauChu,
            ),
          ),
        ],
      ),
    );
  }
}
