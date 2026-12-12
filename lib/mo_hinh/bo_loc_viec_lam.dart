import '../tien_ich/dinh_dang.dart';

enum KieuSapXepViec {
  moiNhat('Mới nhất'),
  luongCaoNhat('Lương cao nhất'),
  nhieuUngVien('Phổ biến nhất');

  final String tenHienThi;
  const KieuSapXepViec(this.tenHienThi);

  static KieuSapXepViec tuTen(String? ten) {
    for (KieuSapXepViec kieu in KieuSapXepViec.values) {
      if (kieu.name == ten || kieu.tenHienThi == ten) {
        return kieu;
      }
    }
    return KieuSapXepViec.moiNhat;
  }
}

class BoLocViecLam {
  final String diaDiem;
  final String nganhNghe;
  final String hinhThucLamViec;
  final String capBac;
  final double luongToiThieu;
  final KieuSapXepViec kieuSapXep;
  final bool baoGomLuongThoaThuan;
  final double banKinhKm;
  final String khoangThoiGianDang;

  const BoLocViecLam({
    this.diaDiem = 'Tất cả',
    this.nganhNghe = 'Tất cả',
    this.hinhThucLamViec = 'Tất cả',
    this.capBac = 'Tất cả',
    this.luongToiThieu = 0,
    this.kieuSapXep = KieuSapXepViec.moiNhat,
    this.baoGomLuongThoaThuan = true,
    this.banKinhKm = 0,
    this.khoangThoiGianDang = 'tat_ca',
  });

  bool get coBoLoc =>
      !DinhDang.laTatCa(diaDiem) ||
      !DinhDang.laTatCa(nganhNghe) ||
      !DinhDang.laTatCa(hinhThucLamViec) ||
      !DinhDang.laTatCa(capBac) ||
      luongToiThieu > 0 ||
      !baoGomLuongThoaThuan ||
      banKinhKm > 0 ||
      khoangThoiGianDang != 'tat_ca';

  int get soBoLocDangBat {
    int dem = 0;
    if (!DinhDang.laTatCa(diaDiem)) dem++;
    if (!DinhDang.laTatCa(nganhNghe)) dem++;
    if (!DinhDang.laTatCa(hinhThucLamViec)) dem++;
    if (!DinhDang.laTatCa(capBac)) dem++;
    if (luongToiThieu > 0) dem++;
    if (!baoGomLuongThoaThuan) dem++;
    if (banKinhKm > 0) dem++;
    if (khoangThoiGianDang != 'tat_ca') dem++;
    return dem;
  }

  BoLocViecLam copyWith({
    String? diaDiem,
    String? nganhNghe,
    String? hinhThucLamViec,
    String? capBac,
    double? luongToiThieu,
    KieuSapXepViec? kieuSapXep,
    bool? baoGomLuongThoaThuan,
    double? banKinhKm,
    String? khoangThoiGianDang,
  }) {
    return BoLocViecLam(
      diaDiem: diaDiem ?? this.diaDiem,
      nganhNghe: nganhNghe ?? this.nganhNghe,
      hinhThucLamViec: hinhThucLamViec ?? this.hinhThucLamViec,
      capBac: capBac ?? this.capBac,
      luongToiThieu: luongToiThieu ?? this.luongToiThieu,
      kieuSapXep: kieuSapXep ?? this.kieuSapXep,
      baoGomLuongThoaThuan: baoGomLuongThoaThuan ?? this.baoGomLuongThoaThuan,
      banKinhKm: banKinhKm ?? this.banKinhKm,
      khoangThoiGianDang: khoangThoiGianDang ?? this.khoangThoiGianDang,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'diaDiem': diaDiem,
      'nganhNghe': nganhNghe,
      'hinhThucLamViec': hinhThucLamViec,
      'capBac': capBac,
      'luongToiThieu': luongToiThieu,
      'kieuSapXep': kieuSapXep.name,
      'baoGomLuongThoaThuan': baoGomLuongThoaThuan,
      'banKinhKm': banKinhKm,
      'khoangThoiGianDang': khoangThoiGianDang,
    };
  }

  factory BoLocViecLam.fromMap(Map<String, dynamic> duLieu) {
    return BoLocViecLam(
      diaDiem: (duLieu['diaDiem'] ?? 'Tất cả').toString(),
      nganhNghe: (duLieu['nganhNghe'] ?? 'Tất cả').toString(),
      hinhThucLamViec: (duLieu['hinhThucLamViec'] ?? 'Tất cả').toString(),
      capBac: (duLieu['capBac'] ?? 'Tất cả').toString(),
      luongToiThieu: _docSoKhongAm(duLieu['luongToiThieu']),
      kieuSapXep: KieuSapXepViec.tuTen(duLieu['kieuSapXep']?.toString()),
      baoGomLuongThoaThuan: duLieu['baoGomLuongThoaThuan'] != false,
      banKinhKm: _docSoKhongAm(duLieu['banKinhKm']),
      khoangThoiGianDang: (duLieu['khoangThoiGianDang'] ?? 'tat_ca').toString(),
    );
  }

  static double _docSoKhongAm(dynamic giaTri) {
    if (giaTri is num) {
      double so = giaTri.toDouble();
      if (so.isFinite && so >= 0) {
        return so;
      }
    }
    return 0;
  }
}

