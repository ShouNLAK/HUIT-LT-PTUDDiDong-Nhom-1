import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/don_ung_tuyen.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/viec_lam.dart';

final DateTime bayGio = DateTime(2026, 12, 16, 9);

ViecLam taoViec({
  int soLuongTuyen = 2,
  int soLuongDaTuyen = 0,
  TrangThaiViecLam trangThai = TrangThaiViecLam.dangMo,
  DateTime? hanNop,
}) {
  return ViecLam(
    maViecLam: 'viec_1',
    maNhaTuyenDung: 'ntd_1',
    tieuDe: 'Lập trình viên Flutter',
    tenCongTy: 'Công ty ABC',
    diaDiem: 'TP. Hồ Chí Minh',
    nganhNghe: 'Công nghệ thông tin',
    capBac: 'Nhân viên',
    hinhThucLamViec: 'Toàn thời gian',
    luongToiThieu: 12,
    luongToiDa: 20,
    moTa: 'Mô tả công việc',
    yeuCau: 'Yêu cầu',
    hanNop: hanNop ?? DateTime.now().add(const Duration(days: 10)),
    ngayTao: DateTime.now(),
    trangThai: trangThai,
    soLuongTuyen: soLuongTuyen,
    soLuongDaTuyen: soLuongDaTuyen,
  );
}

DonUngTuyen taoDon(
  TrangThaiDon trangThai, {
  String ma = 'don_1',
  DateTime? ngayPhongVan,
  KetQuaPhongVan ketQua = KetQuaPhongVan.chuaGhi,
}) {
  return DonUngTuyen(
    maDon: ma,
    maViecLam: 'viec_1',
    maNhaTuyenDung: 'ntd_1',
    maUngVien: 'uv_1',
    tieuDeViecLam: 'Lập trình viên Flutter',
    tenCongTy: 'Công ty ABC',
    diaDiemViecLam: 'TP. Hồ Chí Minh',
    mucLuongHienThi: '12 - 20 triệu',
    hinhThucLamViec: 'Toàn thời gian',
    tenUngVien: 'Nguyễn Văn An',
    emailUngVien: 'an@test.com',
    soDienThoaiUngVien: '0901234567',
    tenCv: 'CV',
    tenTepCv: 'cv.pdf',
    ngayNop: bayGio.subtract(const Duration(days: 3)),
    trangThai: trangThai,
    ngayPhongVan: ngayPhongVan,
    ketQuaPhongVan: ketQua,
  );
}
