import 'package:flutter/material.dart';
import '../tien_ich/dinh_dang.dart';
import '../tien_ich/giao_dien_chung.dart';
import '../tien_ich/hang_so.dart';

class ChonTinhThanhTruong extends StatelessWidget {
  final String nhan;
  final String giaTri;
  final bool baoGomTatCa;
  final ValueChanged<String> khiChon;
  final IconData bieuTuong;

  const ChonTinhThanhTruong({
    super.key,
    required this.nhan,
    required this.giaTri,
    required this.khiChon,
    this.baoGomTatCa = false,
    this.bieuTuong = Icons.location_on_outlined,
  });

  Future<void> _moBangChon(BuildContext context) async {
    String? ketQua = await ChonTinhThanhSheet.hienThi(
      context,
      giaTriHienTai: giaTri,
      baoGomTatCa: baoGomTatCa,
      tieuDe: nhan,
    );
    if (ketQua != null && ketQua != giaTri) {
      khiChon(ketQua);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(GiaoDienChung.boGocNho),
      onTap: () => _moBangChon(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: nhan,
          prefixIcon: Icon(bieuTuong),
          suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
        ),
        child: Text(
          giaTri,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: GiaoDienChung.mauChuChinhTheoTheme(context),
          ),
        ),
      ),
    );
  }
}

class ChonTinhThanhSheet extends StatefulWidget {
  final String giaTriHienTai;
  final bool baoGomTatCa;
  final String tieuDe;

  const ChonTinhThanhSheet({
    super.key,
    required this.giaTriHienTai,
    this.baoGomTatCa = false,
    this.tieuDe = 'Chọn tỉnh/thành phố',
  });

  static Future<String?> hienThi(
    BuildContext context, {
    required String giaTriHienTai,
    bool baoGomTatCa = false,
    String tieuDe = 'Chọn khu vực làm việc',
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChonTinhThanhSheet(
        giaTriHienTai: giaTriHienTai,
        baoGomTatCa: baoGomTatCa,
        tieuDe: tieuDe,
      ),
    );
  }

  @override
  State<ChonTinhThanhSheet> createState() => _ChonTinhThanhSheetState();
}

class _ChonTinhThanhSheetState extends State<ChonTinhThanhSheet> {
  final TextEditingController _boDieuKhienTim = TextEditingController();

  static const List<String> _thanhPhoNoiBat = [
    'TP. Hồ Chí Minh',
    'TP. Hà Nội',
    'TP. Đà Nẵng',
    'TP. Hải Phòng',
    'TP. Cần Thơ',
    'TP. Huế',
    'Làm từ xa',
  ];

  @override
  void dispose() {
    _boDieuKhienTim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<String> nguonDanhSach = widget.baoGomTatCa
        ? DuLieuHangSo.danhSachDiaDiem
        : DuLieuHangSo.danhSachDiaDiemDangTin;

    double chieuCaoToiDa = MediaQuery.of(context).size.height * 0.82;

    return Material(
      color: GiaoDienChung.mauBeMatTheoTheme(context),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: chieuCaoToiDa),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: GiaoDienChung.mauVienTheoTheme(context),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 10, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.tieuDe,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: GiaoDienChung.mauChuChinhTheoTheme(
                                context,
                              ),
                            ),
                          ),
                          Text(
                            'Đầy đủ ${DuLieuHangSo.danhSach34TinhThanh.length} tỉnh, thành phố Việt Nam',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: GiaoDienChung.mauChuPhuTheoTheme(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _boDieuKhienTim,
                  decoration: InputDecoration(
                    hintText: 'Tìm nhanh tỉnh/thành phố (vd: Cần Thơ, Lâm Đồng...)',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _boDieuKhienTim,
                      builder: (context, giaTri, _) {
                        if (giaTri.text.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return IconButton(
                          onPressed: _boDieuKhienTim.clear,
                          icon: const Icon(Icons.clear),
                        );
                      },
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _boDieuKhienTim,
                  builder: (context, giaTri, _) {
                    String tuKhoaSach = DinhDang.chuanHoaChuoiTimKiem(
                      giaTri.text,
                    );
                    List<String> ketQuaLoc = nguonDanhSach.where((tinh) {
                      if (tuKhoaSach.isEmpty) {
                        return true;
                      }
                      return DinhDang.chuanHoaChuoiTimKiem(
                        tinh,
                      ).contains(tuKhoaSach);
                    }).toList();

                    return Column(
                      children: [
                        if (tuKhoaSach.isEmpty) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 36,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              children: [
                                if (widget.baoGomTatCa)
                                  _theChonNhanh('Tất cả'),
                                ..._thanhPhoNoiBat.map(_theChonNhanh),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        const Divider(height: 1),
                        Expanded(
                          child: ketQuaLoc.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Text(
                                      'Không tìm thấy tỉnh/thành phố phù hợp.',
                                      style: TextStyle(
                                        color:
                                            GiaoDienChung.mauChuPhuTheoTheme(
                                              context,
                                            ),
                                      ),
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  itemCount: ketQuaLoc.length,
                                  separatorBuilder: (context, index) =>
                                      const Divider(
                                        height: 1,
                                        indent: 16,
                                        endIndent: 16,
                                      ),
                                  itemBuilder: (context, viTri) {
                                    String tenTinh = ketQuaLoc[viTri];
                                    bool dangChon =
                                        DinhDang.chuanHoaChuoiTimKiem(
                                          tenTinh,
                                        ) ==
                                        DinhDang.chuanHoaChuoiTimKiem(
                                          widget.giaTriHienTai,
                                        );
                                    Color mauChinh =
                                        GiaoDienChung.mauChinhTheoTheme(
                                          context,
                                        );
                                    return ListTile(
                          leading: Icon(
                            tenTinh == 'Làm từ xa'
                                ? Icons.laptop_mac_outlined
                                : tenTinh == 'Tất cả'
                                    ? Icons.public_outlined
                                    : Icons.location_city_outlined,
                            color: dangChon
                                ? mauChinh
                                : GiaoDienChung.mauChuPhuTheoTheme(context),
                          ),
                          title: Text(
                            tenTinh,
                            style: TextStyle(
                              fontWeight: dangChon
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: dangChon
                                  ? mauChinh
                                  : GiaoDienChung.mauChuChinhTheoTheme(context),
                            ),
                          ),
                          trailing: dangChon
                              ? Icon(Icons.check_circle, color: mauChinh)
                              : null,
                          onTap: () => Navigator.pop(context, tenTinh),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _theChonNhanh(String giaTri) {
    bool dangChon =
        DinhDang.chuanHoaChuoiTimKiem(giaTri) ==
        DinhDang.chuanHoaChuoiTimKiem(widget.giaTriHienTai);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(giaTri),
        selected: dangChon,
        onSelected: (_) => Navigator.pop(context, giaTri),
      ),
    );
  }
}
