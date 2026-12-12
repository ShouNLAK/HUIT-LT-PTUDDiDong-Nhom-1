import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tien_ich/dinh_dang.dart';
import '../tien_ich/giao_dien_chung.dart';
import 'khung_trong.dart';

/// Thành phần chọn nhiều mục (Vị trí việc làm, Kỹ năng chuyên môn...) ở dạng
/// danh sách rút gọn, có thể mở rộng thành ListView cuộn có tìm kiếm nhanh
/// để tránh làm dài giao diện.
class DanhSachChonRutGon extends StatefulWidget {
  final String tieuDe;
  final List<String> danhSachGoiY;
  final List<String> danhSachDaChon;
  final ValueChanged<List<String>> khiThayDoi;
  final int soHienThiKhiThuGon;
  final bool choPhepThemTuDo;
  final String goiYNhanThem;
  final String goiYTimKiem;
  final String nhanDonVi;
  final int? toiDaMuc;

  const DanhSachChonRutGon({
    super.key,
    required this.tieuDe,
    required this.danhSachGoiY,
    required this.danhSachDaChon,
    required this.khiThayDoi,
    this.soHienThiKhiThuGon = 6,
    this.choPhepThemTuDo = true,
    this.goiYNhanThem = 'Thêm mục mới...',
    this.goiYTimKiem = 'Tìm nhanh trong danh sách...',
    this.nhanDonVi = 'mục',
    this.toiDaMuc,
  });

  @override
  State<DanhSachChonRutGon> createState() => _DanhSachChonRutGonState();
}

class _DanhSachChonRutGonState extends State<DanhSachChonRutGon> {
  final TextEditingController _boDieuKhienThem = TextEditingController();
  final TextEditingController _boDieuKhienTim = TextEditingController();
  final ValueNotifier<bool> _moRongDanhSach = ValueNotifier(false);
  final ValueNotifier<String> _tuKhoaTim = ValueNotifier('');

  @override
  void dispose() {
    _boDieuKhienThem.dispose();
    _boDieuKhienTim.dispose();
    _moRongDanhSach.dispose();
    _tuKhoaTim.dispose();
    super.dispose();
  }

  void _chuyenTrangThai(String giaTri) {
    HapticFeedback.selectionClick();
    List<String> moi = List<String>.from(widget.danhSachDaChon);
    if (moi.contains(giaTri)) {
      moi.remove(giaTri);
    } else {
      if (widget.toiDaMuc != null && moi.length >= widget.toiDaMuc!) {
        ThongBaoSnackbar.hienThi(
          context,
          'Chọn tối đa ${widget.toiDaMuc} ${widget.nhanDonVi}.',
          laLoi: true,
        );
        return;
      }
      moi.add(giaTri);
    }
    widget.khiThayDoi(moi);
  }

  void _themTuNhap() {
    String giaTri = _boDieuKhienThem.text.trim();
    if (giaTri.isEmpty) {
      return;
    }
    if (giaTri.length > 80) {
      ThongBaoSnackbar.hienThi(
        context,
        'Mỗi ${widget.nhanDonVi} không vượt quá 80 ký tự.',
        laLoi: true,
      );
      return;
    }
    bool daCo = widget.danhSachDaChon.any(
      (e) => e.toLowerCase() == giaTri.toLowerCase(),
    );
    if (!daCo) {
      if (widget.toiDaMuc != null &&
          widget.danhSachDaChon.length >= widget.toiDaMuc!) {
        ThongBaoSnackbar.hienThi(
          context,
          'Chọn tối đa ${widget.toiDaMuc} ${widget.nhanDonVi}.',
          laLoi: true,
        );
        return;
      }
      widget.khiThayDoi(<String>[...widget.danhSachDaChon, giaTri]);
    }
    _boDieuKhienThem.clear();
  }

  List<String> _layDanhSachRutGon(List<String> tatCa) {
    List<String> ketQua = [];
    void themKhongTrung(String giaTri) {
      if (!ketQua.contains(giaTri)) {
        ketQua.add(giaTri);
      }
    }

    for (String daChon in widget.danhSachDaChon.take(widget.soHienThiKhiThuGon)) {
      themKhongTrung(daChon);
    }
    for (String goiY in widget.danhSachGoiY.take(widget.soHienThiKhiThuGon)) {
      themKhongTrung(goiY);
    }
    if (ketQua.length < widget.soHienThiKhiThuGon) {
      for (String muc in tatCa) {
        if (ketQua.length >= widget.soHienThiKhiThuGon) break;
        themKhongTrung(muc);
      }
    }
    return ketQua;
  }

  @override
  Widget build(BuildContext context) {
    List<String> tatCaMuc = <String>{
      ...widget.danhSachDaChon,
      ...widget.danhSachGoiY,
    }.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.tieuDe,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: GiaoDienChung.mauChuChinhTheoTheme(context),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: GiaoDienChung.mauChinhNenTheoTheme(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Đã chọn: ${widget.danhSachDaChon.length}',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: GiaoDienChung.mauChinhTheoTheme(context),
                ),
              ),
            ),
          ],
        ),
        if (widget.choPhepThemTuDo) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _boDieuKhienThem,
                  decoration: InputDecoration(
                    hintText: widget.goiYNhanThem,
                    isDense: true,
                  ),
                  onSubmitted: (_) => _themTuNhap(),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: _themTuNhap,
                  child: const Text('Thêm'),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        ValueListenableBuilder<bool>(
          valueListenable: _moRongDanhSach,
          builder: (context, moRong, _) {
            List<String> danhSachThuGon = _layDanhSachRutGon(tatCaMuc);
            int soAn = tatCaMuc.length - danhSachThuGon.length;
            int soDaChonAn = widget.danhSachDaChon.length >
                    widget.soHienThiKhiThuGon
                ? widget.danhSachDaChon.length - widget.soHienThiKhiThuGon
                : 0;

            return AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: moRong
                  ? _xayDungKhungDanhSachCuon(context, tatCaMuc)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          decoration: GiaoDienChung.khungTheTheoTheme(
                            context,
                            mauNenThe: GiaoDienChung.mauBeMatPhuTheoTheme(
                              context,
                            ),
                          ),
                          child: Column(
                            children: [
                              for (
                                int i = 0;
                                i < danhSachThuGon.length;
                                i++
                              ) ...[
                                _dongChonMuc(
                                  context,
                                  danhSachThuGon[i],
                                  widget.danhSachDaChon.contains(
                                    danhSachThuGon[i],
                                  ),
                                ),
                                if (i < danhSachThuGon.length - 1)
                                  const Divider(height: 1),
                              ],
                            ],
                          ),
                        ),
                        if (soAn > 0 || soDaChonAn > 0) ...[
                          const SizedBox(height: 6),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => _moRongDanhSach.value = true,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: GiaoDienChung.mauChinhNenTheoTheme(
                                  context,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.view_list_outlined,
                                    size: 16,
                                    color: GiaoDienChung.mauChinhTheoTheme(
                                      context,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      soDaChonAn > 0
                                          ? 'Xem đầy đủ danh sách (+$soAn ${widget.nhanDonVi}, +$soDaChonAn đã chọn)'
                                          : 'Xem đầy đủ danh sách (+$soAn ${widget.nhanDonVi})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: GiaoDienChung.mauChinhTheoTheme(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.expand_more,
                                    size: 18,
                                    color: GiaoDienChung.mauChinhTheoTheme(
                                      context,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
            );
          },
        ),
      ],
    );
  }

  Widget _dongChonMuc(BuildContext context, String muc, bool daChon) {
    return InkWell(
      onTap: () => _chuyenTrangThai(muc),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          children: [
            Icon(
              daChon
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 20,
              color: daChon
                  ? GiaoDienChung.mauChinhTheoTheme(context)
                  : GiaoDienChung.mauChuPhuTheoTheme(context),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                muc,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: daChon ? FontWeight.w600 : FontWeight.w400,
                  color: daChon
                      ? GiaoDienChung.mauChinhTheoTheme(context)
                      : GiaoDienChung.mauChuChinhTheoTheme(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _xayDungKhungDanhSachCuon(
    BuildContext context,
    List<String> tatCaMuc,
  ) {
    return Container(
      decoration: GiaoDienChung.khungTheTheoTheme(
        context,
        mauNenThe: GiaoDienChung.mauBeMatPhuTheoTheme(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
            child: TextField(
              controller: _boDieuKhienTim,
              decoration: InputDecoration(
                hintText: widget.goiYTimKiem,
                prefixIcon: const Icon(Icons.search, size: 18),
                suffixIcon: ValueListenableBuilder<String>(
                  valueListenable: _tuKhoaTim,
                  builder: (context, kw, _) => kw.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          icon: const Icon(Icons.close, size: 17),
                          onPressed: () {
                            _boDieuKhienTim.clear();
                            _tuKhoaTim.value = '';
                          },
                        ),
                ),
                isDense: true,
              ),
              onChanged: (v) => _tuKhoaTim.value = v,
            ),
          ),
          ValueListenableBuilder<String>(
            valueListenable: _tuKhoaTim,
            builder: (context, tuKhoa, _) {
              String chuan = DinhDang.chuanHoaChuoiTimKiem(tuKhoa);
              List<String> ketQuaLoc = chuan.isEmpty
                  ? tatCaMuc
                  : tatCaMuc
                        .where(
                          (e) =>
                              DinhDang.chuanHoaChuoiTimKiem(e).contains(chuan),
                        )
                        .toList();
              if (ketQuaLoc.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    'Không tìm thấy "${tuKhoa.trim()}". Bạn có thể gõ ở ô phía trên để thêm mới.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: GiaoDienChung.mauChuPhuTheoTheme(context),
                    ),
                  ),
                );
              }
              return ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: ketQuaLoc.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    String muc = ketQuaLoc[index];
                    bool daChon = widget.danhSachDaChon.contains(muc);
                    return _dongChonMuc(context, muc, daChon);
                  },
                ),
              );
            },
          ),
          const Divider(height: 1),
          InkWell(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(14),
            ),
            onTap: () => _moRongDanhSach.value = false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.expand_less,
                    size: 18,
                    color: GiaoDienChung.mauChinhTheoTheme(context),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Thu gọn danh sách',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: GiaoDienChung.mauChinhTheoTheme(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DanhSachNhanRutGon extends StatefulWidget {
  final List<String> danhSach;
  final int soHienThiMacDinh;
  final IconData bieuTuongMacDinh;
  final Color? mauChu;
  final Color? mauNen;
  final Color? mauVien;
  final ValueChanged<String>? khiBamMuc;
  final String Function(String)? nhanPhuMuc;

  const DanhSachNhanRutGon({
    super.key,
    required this.danhSach,
    this.soHienThiMacDinh = 4,
    this.bieuTuongMacDinh = Icons.check_circle_outline,
    this.mauChu,
    this.mauNen,
    this.mauVien,
    this.khiBamMuc,
    this.nhanPhuMuc,
  });

  @override
  State<DanhSachNhanRutGon> createState() => _DanhSachNhanRutGonState();
}

class _DanhSachNhanRutGonState extends State<DanhSachNhanRutGon> {
  final ValueNotifier<bool> _moRong = ValueNotifier(false);

  @override
  void dispose() {
    _moRong.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.danhSach.isEmpty) {
      return const SizedBox.shrink();
    }
    return ValueListenableBuilder<bool>(
      valueListenable: _moRong,
      builder: (context, moRong, _) {
        bool coTheThuGon = widget.danhSach.length > widget.soHienThiMacDinh;
        List<String> hienThi = (!coTheThuGon || moRong)
            ? widget.danhSach
            : widget.danhSach.take(widget.soHienThiMacDinh).toList();
        int conLai = widget.danhSach.length - hienThi.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: GiaoDienChung.khungTheTheoTheme(
                context,
                mauNenThe:
                    widget.mauNen ??
                    GiaoDienChung.mauBeMatPhuTheoTheme(context),
                mauVienThe:
                    widget.mauVien ?? GiaoDienChung.mauVienTheoTheme(context),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < hienThi.length; i++) ...[
                    InkWell(
                      onTap: widget.khiBamMuc == null
                          ? null
                          : () => widget.khiBamMuc!(hienThi[i]),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              widget.bieuTuongMacDinh,
                              size: 16,
                              color:
                                  widget.mauChu ??
                                  GiaoDienChung.mauChinhTheoTheme(context),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                hienThi[i],
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: GiaoDienChung.mauChuChinhTheoTheme(
                                    context,
                                  ),
                                ),
                              ),
                            ),
                            if (widget.nhanPhuMuc != null)
                              Text(
                                widget.nhanPhuMuc!(hienThi[i]),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      widget.mauChu ??
                                      GiaoDienChung.mauChinhTheoTheme(context),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (i < hienThi.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
            if (coTheThuGon) ...[
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                  onPressed: () => _moRong.value = !moRong,
                  icon: Icon(
                    moRong ? Icons.expand_less : Icons.expand_more,
                    size: 17,
                  ),
                  label: Text(
                    moRong ? 'Thu gọn' : 'Xem thêm $conLai mục khác',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
