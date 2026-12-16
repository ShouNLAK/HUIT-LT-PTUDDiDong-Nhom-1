import '../tien_ich/dinh_dang.dart';

class CvUngVien {
  final String maCv;
  final String maUngVien;
  final String tenCv;
  final String tenTep;
  final String duongDanNoiBo;
  final String duongDanTaiXuong;
  final int kichThuocByte;
  final bool laMacDinh;
  final DateTime ngayTaiLen;

  const CvUngVien({
    required this.maCv,
    required this.maUngVien,
    required this.tenCv,
    required this.tenTep,
    this.duongDanNoiBo = '',
    this.duongDanTaiXuong = '',
    this.kichThuocByte = 0,
    this.laMacDinh = false,
    required this.ngayTaiLen,
  });

  String get chuoiKichThuoc {
    if (kichThuocByte <= 0) {
      return 'Không rõ dung lượng';
    }
    double kb = kichThuocByte / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(1)} KB';
    }
    return '${(kb / 1024).toStringAsFixed(2)} MB';
  }

  CvUngVien copyWith({
    String? tenCv,
    String? tenTep,
    String? duongDanNoiBo,
    String? duongDanTaiXuong,
    int? kichThuocByte,
    bool? laMacDinh,
    DateTime? ngayTaiLen,
  }) {
    return CvUngVien(
      maCv: maCv,
      maUngVien: maUngVien,
      tenCv: tenCv ?? this.tenCv,
      tenTep: tenTep ?? this.tenTep,
      duongDanNoiBo: duongDanNoiBo ?? this.duongDanNoiBo,
      duongDanTaiXuong: duongDanTaiXuong ?? this.duongDanTaiXuong,
      kichThuocByte: kichThuocByte ?? this.kichThuocByte,
      laMacDinh: laMacDinh ?? this.laMacDinh,
      ngayTaiLen: ngayTaiLen ?? this.ngayTaiLen,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'maCv': maCv,
      'maUngVien': maUngVien,
      'tenCv': tenCv,
      'tenTep': tenTep,
      'duongDanNoiBo': duongDanNoiBo,
      'duongDanTaiXuong': duongDanTaiXuong,
      'kichThuocByte': kichThuocByte,
      'laMacDinh': laMacDinh,
      'ngayTaiLen': ngayTaiLen.toIso8601String(),
    };
  }

  factory CvUngVien.fromMap(Map<String, dynamic> duLieu) {
    return CvUngVien(
      maCv: (duLieu['maCv'] ?? '').toString(),
      maUngVien: (duLieu['maUngVien'] ?? '').toString(),
      tenCv: (duLieu['tenCv'] ?? '').toString(),
      tenTep: (duLieu['tenTep'] ?? '').toString(),
      duongDanNoiBo: (duLieu['duongDanNoiBo'] ?? '').toString(),
      duongDanTaiXuong: (duLieu['duongDanTaiXuong'] ?? '').toString(),
      kichThuocByte: _docKichThuocAnToan(duLieu['kichThuocByte']),
      laMacDinh: duLieu['laMacDinh'] == true,
      ngayTaiLen: DinhDang.docNgayAnToan(duLieu['ngayTaiLen']),
    );
  }

  static int _docKichThuocAnToan(dynamic giaTri) {
    int? so = giaTri is num
        ? giaTri.toInt()
        : int.tryParse(giaTri?.toString() ?? '');
    if (so == null || so < 0) {
      return 0;
    }
    return so;
  }
}

