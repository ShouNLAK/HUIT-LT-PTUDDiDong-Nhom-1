import '../dich_vu/dich_vu_khoi_phuc_firebase.dart';
import '../tien_ich/hang_so.dart';

class HoSoCongTy {
  final String maNguoiDung;
  final String tenCongTy;
  final String linhVuc;
  final String quyMo;
  final String diaChi;
  final String website;
  final String moTa;
  final String logoUrl;
  final String logoNoiBo;
  final double viDo;
  final double kinhDo;

  const HoSoCongTy({
    required this.maNguoiDung,
    this.tenCongTy = '',
    this.linhVuc = 'Công nghệ thông tin',
    this.quyMo = '50 - 150 nhân sự',
    this.diaChi = '',
    this.website = '',
    this.moTa = '',
    this.logoUrl = '',
    this.logoNoiBo = '',
    this.viDo = DuLieuHangSo.viDoMacDinh,
    this.kinhDo = DuLieuHangSo.kinhDoMacDinh,
  });

  HoSoCongTy copyWith({
    String? tenCongTy,
    String? linhVuc,
    String? quyMo,
    String? diaChi,
    String? website,
    String? moTa,
    String? logoUrl,
    String? logoNoiBo,
    double? viDo,
    double? kinhDo,
  }) {
    return HoSoCongTy(
      maNguoiDung: maNguoiDung,
      tenCongTy: tenCongTy ?? this.tenCongTy,
      linhVuc: linhVuc ?? this.linhVuc,
      quyMo: quyMo ?? this.quyMo,
      diaChi: diaChi ?? this.diaChi,
      website: website ?? this.website,
      moTa: moTa ?? this.moTa,
      logoUrl: logoUrl ?? this.logoUrl,
      logoNoiBo: logoNoiBo ?? this.logoNoiBo,
      viDo: viDo ?? this.viDo,
      kinhDo: kinhDo ?? this.kinhDo,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'maNguoiDung': maNguoiDung,
      'tenCongTy': tenCongTy,
      'linhVuc': linhVuc,
      'quyMo': quyMo,
      'diaChi': diaChi,
      'website': website,
      'moTa': moTa,
      'logoUrl': logoUrl,
      'logoNoiBo': logoNoiBo,
      'viDo': viDo,
      'kinhDo': kinhDo,
    };
  }

  factory HoSoCongTy.fromMap(Map<String, dynamic> duLieu) {
    return HoSoCongTy(
      maNguoiDung: (duLieu['maNguoiDung'] ?? '').toString(),
      tenCongTy: (duLieu['tenCongTy'] ?? '').toString(),
      linhVuc: DuLieuHangSo.chuanHoaGiaTriDanhMuc(
        (duLieu['linhVuc'] ?? 'Công nghệ thông tin').toString(),
        DuLieuHangSo.danhSachNganhNghe,
        macDinh: 'Công nghệ thông tin',
      ),
      quyMo: DuLieuHangSo.chuanHoaGiaTriDanhMuc(
        (duLieu['quyMo'] ?? '50 - 150 nhân sự').toString(),
        DuLieuHangSo.danhSachQuyMoCongTy,
        macDinh: '50 - 150 nhân sự',
      ),
      diaChi: (duLieu['diaChi'] ?? '').toString(),
      website: (duLieu['website'] ?? '').toString(),
      moTa: (duLieu['moTa'] ?? '').toString(),
      logoUrl: DichVuKhoiPhucFirebase.instance.chonLogoCongTy(
        duLieu['maNguoiDung'],
        duLieu['logoUrl'],
      ),
      logoNoiBo: (duLieu['logoNoiBo'] ?? '').toString(),
      viDo: _docToaDo(duLieu['viDo'], DuLieuHangSo.viDoMacDinh, -90, 90),
      kinhDo: _docToaDo(duLieu['kinhDo'], DuLieuHangSo.kinhDoMacDinh, -180, 180),
    );
  }

  static double _docToaDo(
    dynamic giaTri,
    double macDinh,
    double min,
    double max,
  ) {
    double? so;
    if (giaTri is num) {
      so = giaTri.toDouble();
    } else {
      so = double.tryParse(giaTri?.toString() ?? '');
    }
    if (so == null || !so.isFinite || so < min || so > max) {
      return macDinh;
    }
    return so;
  }
}

