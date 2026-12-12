import '../tien_ich/dinh_dang.dart';

class LichSuTimKiem {
  final int? id;
  final String maNguoiDung;
  final String tuKhoa;
  final DateTime ngayTim;

  const LichSuTimKiem({
    this.id,
    required this.maNguoiDung,
    required this.tuKhoa,
    required this.ngayTim,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'maNguoiDung': maNguoiDung,
      'tuKhoa': tuKhoa,
      'ngayTim': ngayTim.toIso8601String(),
    };
  }

  factory LichSuTimKiem.fromMap(Map<String, dynamic> duLieu) {
    dynamic rawId = duLieu['id'];
    int? idHopLe = rawId is num
        ? rawId.toInt()
        : int.tryParse(rawId?.toString() ?? '');
    return LichSuTimKiem(
      id: idHopLe,
      maNguoiDung: (duLieu['maNguoiDung'] ?? '').toString(),
      tuKhoa: (duLieu['tuKhoa'] ?? '').toString(),
      ngayTim: DinhDang.docNgayAnToan(duLieu['ngayTim']),
    );
  }
}

class ViecDaXem {
  final String maViecLam;
  final String maNguoiDung;
  final String tieuDe;
  final String tenCongTy;
  final String diaDiem;
  final String mucLuong;
  final DateTime ngayXem;

  const ViecDaXem({
    required this.maViecLam,
    required this.maNguoiDung,
    required this.tieuDe,
    required this.tenCongTy,
    required this.diaDiem,
    required this.mucLuong,
    required this.ngayXem,
  });

  Map<String, dynamic> toMap() {
    return {
      'maViecLam': maViecLam,
      'maNguoiDung': maNguoiDung,
      'tieuDe': tieuDe,
      'tenCongTy': tenCongTy,
      'diaDiem': diaDiem,
      'mucLuong': mucLuong,
      'ngayXem': ngayXem.toIso8601String(),
    };
  }

  factory ViecDaXem.fromMap(Map<String, dynamic> duLieu) {
    return ViecDaXem(
      maViecLam: (duLieu['maViecLam'] ?? '').toString(),
      maNguoiDung: (duLieu['maNguoiDung'] ?? '').toString(),
      tieuDe: (duLieu['tieuDe'] ?? '').toString(),
      tenCongTy: (duLieu['tenCongTy'] ?? '').toString(),
      diaDiem: (duLieu['diaDiem'] ?? '').toString(),
      mucLuong: (duLieu['mucLuong'] ?? '').toString(),
      ngayXem: DinhDang.docNgayAnToan(duLieu['ngayXem']),
    );
  }
}

