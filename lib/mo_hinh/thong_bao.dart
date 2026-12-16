import '../tien_ich/dinh_dang.dart';

enum LoaiThongBao {
  ungTuyenMoi('ung_tuyen_moi'),
  moiPhongVan('moi_phong_van'),
  trungTuyen('trung_tuyen'),
  tuChoi('tu_choi'),
  phanHoiPhongVan('phan_hoi_phong_van'),
  phanHoiNhanViec('phan_hoi_nhan_viec'),
  tinNhanDon('tin_nhan_don'),
  heThong('he_thong');

  final String ma;
  const LoaiThongBao(this.ma);

  static LoaiThongBao tuMa(String? ma) {
    for (LoaiThongBao item in LoaiThongBao.values) {
      if (item.ma == ma) {
        return item;
      }
    }
    return LoaiThongBao.heThong;
  }
}

class ThongBaoUngDung {
  final String maThongBao;
  final String maNguoiNhan;
  final String tieuDe;
  final String noiDung;
  final LoaiThongBao loai;
  final String? maLienKet;
  final bool daDoc;
  final DateTime ngayTao;

  const ThongBaoUngDung({
    required this.maThongBao,
    required this.maNguoiNhan,
    required this.tieuDe,
    required this.noiDung,
    this.loai = LoaiThongBao.heThong,
    this.maLienKet,
    this.daDoc = false,
    required this.ngayTao,
  });

  String get vaiTroNguoiNhan {
    String td = tieuDe.trim();
    if (td.startsWith('[Nhà tuyển dụng]')) {
      return 'Nhà tuyển dụng';
    }
    if (td.startsWith('[Ứng viên]')) {
      return 'Ứng viên';
    }
    switch (loai) {
      case LoaiThongBao.ungTuyenMoi:
      case LoaiThongBao.phanHoiPhongVan:
      case LoaiThongBao.phanHoiNhanViec:
        return 'Nhà tuyển dụng';
      case LoaiThongBao.moiPhongVan:
      case LoaiThongBao.trungTuyen:
      case LoaiThongBao.tuChoi:
        return 'Ứng viên';
      case LoaiThongBao.tinNhanDon:
      case LoaiThongBao.heThong:
        String lower = td.toLowerCase();
        if (lower.startsWith('ứng viên ')) {
          return 'Nhà tuyển dụng';
        }
        if (lower.startsWith('nộp hồ sơ') ||
            lower.startsWith('kết quả phỏng vấn')) {
          return 'Ứng viên';
        }
        return 'Chung';
    }
  }

  String get tieuDeKhongNhan {
    return tieuDe
        .replaceFirst(RegExp(r'^\[(Nhà tuyển dụng|Ứng viên)\]\s*'), '')
        .trim();
  }

  String get tieuDeDayDuVaiTro {
    String td = tieuDe.trim();
    if (td.startsWith('[Nhà tuyển dụng]') || td.startsWith('[Ứng viên]')) {
      return td;
    }
    String vaiTro = vaiTroNguoiNhan;
    if (vaiTro == 'Nhà tuyển dụng' || vaiTro == 'Ứng viên') {
      return '[$vaiTro] $td';
    }
    return td;
  }

  ThongBaoUngDung copyWith({bool? daDoc}) {
    return ThongBaoUngDung(
      maThongBao: maThongBao,
      maNguoiNhan: maNguoiNhan,
      tieuDe: tieuDe,
      noiDung: noiDung,
      loai: loai,
      maLienKet: maLienKet,
      daDoc: daDoc ?? this.daDoc,
      ngayTao: ngayTao,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'maThongBao': maThongBao,
      'maNguoiNhan': maNguoiNhan,
      'tieuDe': tieuDe,
      'noiDung': noiDung,
      'loai': loai.ma,
      'maLienKet': maLienKet,
      'daDoc': daDoc,
      'ngayTao': ngayTao.toIso8601String(),
    };
  }

  factory ThongBaoUngDung.fromMap(Map<String, dynamic> duLieu) {
    return ThongBaoUngDung(
      maThongBao: (duLieu['maThongBao'] ?? '').toString(),
      maNguoiNhan: (duLieu['maNguoiNhan'] ?? '').toString(),
      tieuDe: (duLieu['tieuDe'] ?? '').toString(),
      noiDung: (duLieu['noiDung'] ?? '').toString(),
      loai: LoaiThongBao.tuMa(duLieu['loai']?.toString()),
      maLienKet: duLieu['maLienKet']?.toString(),
      daDoc: duLieu['daDoc'] == true,
      ngayTao: DinhDang.docNgayAnToan(duLieu['ngayTao']),
    );
  }
}
