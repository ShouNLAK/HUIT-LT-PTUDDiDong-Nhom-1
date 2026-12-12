import 'package:flutter/material.dart';
import '../tien_ich/hang_so.dart';
import 'danh_sach_rut_gon.dart';

class ChonNhieuViTri extends StatelessWidget {
  final List<String> danhSachDaChon;
  final ValueChanged<List<String>> khiThayDoi;
  final String tieuDe;

  const ChonNhieuViTri({
    super.key,
    required this.danhSachDaChon,
    required this.khiThayDoi,
    this.tieuDe = 'Vị trí việc làm mong muốn (chọn nhiều)',
  });

  @override
  Widget build(BuildContext context) {
    return DanhSachChonRutGon(
      tieuDe: tieuDe,
      danhSachGoiY: DuLieuHangSo.danhSachViTriTuyenDung,
      danhSachDaChon: danhSachDaChon,
      khiThayDoi: khiThayDoi,
      soHienThiKhiThuGon: 6,
      goiYNhanThem: 'Thêm vị trí khác (vd: Chuyên viên Cloud)',
      goiYTimKiem: 'Tìm vị trí việc làm...',
      nhanDonVi: 'vị trí',
      toiDaMuc: 30,
    );
  }
}
