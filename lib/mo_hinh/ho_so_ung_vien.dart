import '../tien_ich/hang_so.dart';

class HoSoUngVien {
  final String maNguoiDung;
  final String soDienThoai;
  final List<String> viTriMongMuon;
  final List<String> kyNang;
  final String kinhNghiem;
  final String hocVan;
  final String mucTieuNgheNghiep;
  final String diaDiemMongMuon;
  final double luongKyVong;
  final String anhDaiDienUrl;
  final String anhDaiDienNoiBo;

  const HoSoUngVien({
    required this.maNguoiDung,
    this.soDienThoai = '',
    this.viTriMongMuon = const [],
    this.kyNang = const [],
    this.kinhNghiem = '',
    this.hocVan = '',
    this.mucTieuNgheNghiep = '',
    this.diaDiemMongMuon = 'TP. Hồ Chí Minh',
    this.luongKyVong = 0,
    this.anhDaiDienUrl = '',
    this.anhDaiDienNoiBo = '',
  });

  int get phanTramHoanThien {
    int diem = 0;
    if (soDienThoai.trim().isNotEmpty) diem += 15;
    if (viTriMongMuon.isNotEmpty) diem += 20;
    if (kyNang.isNotEmpty) diem += 20;
    if (kinhNghiem.trim().isNotEmpty) diem += 15;
    if (hocVan.trim().isNotEmpty) diem += 15;
    if (mucTieuNgheNghiep.trim().isNotEmpty) diem += 15;
    return diem;
  }

  String get chuoiViTriMongMuon {
    if (viTriMongMuon.isEmpty) {
      return 'Chưa cập nhật vị trí mong muốn';
    }
    return viTriMongMuon.join(', ');
  }

  HoSoUngVien copyWith({
    String? soDienThoai,
    List<String>? viTriMongMuon,
    List<String>? kyNang,
    String? kinhNghiem,
    String? hocVan,
    String? mucTieuNgheNghiep,
    String? diaDiemMongMuon,
    double? luongKyVong,
    String? anhDaiDienUrl,
    String? anhDaiDienNoiBo,
  }) {
    return HoSoUngVien(
      maNguoiDung: maNguoiDung,
      soDienThoai: soDienThoai ?? this.soDienThoai,
      viTriMongMuon: viTriMongMuon ?? this.viTriMongMuon,
      kyNang: kyNang ?? this.kyNang,
      kinhNghiem: kinhNghiem ?? this.kinhNghiem,
      hocVan: hocVan ?? this.hocVan,
      mucTieuNgheNghiep: mucTieuNgheNghiep ?? this.mucTieuNgheNghiep,
      diaDiemMongMuon: diaDiemMongMuon ?? this.diaDiemMongMuon,
      luongKyVong: luongKyVong ?? this.luongKyVong,
      anhDaiDienUrl: anhDaiDienUrl ?? this.anhDaiDienUrl,
      anhDaiDienNoiBo: anhDaiDienNoiBo ?? this.anhDaiDienNoiBo,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'maNguoiDung': maNguoiDung,
      'soDienThoai': soDienThoai,
      'viTriMongMuon': viTriMongMuon,
      'kyNang': kyNang,
      'kinhNghiem': kinhNghiem,
      'hocVan': hocVan,
      'mucTieuNgheNghiep': mucTieuNgheNghiep,
      'diaDiemMongMuon': diaDiemMongMuon,
      'luongKyVong': luongKyVong,
      'anhDaiDienUrl': anhDaiDienUrl,
      'anhDaiDienNoiBo': anhDaiDienNoiBo,
    };
  }

  factory HoSoUngVien.fromMap(Map<String, dynamic> duLieu) {
    return HoSoUngVien(
      maNguoiDung: (duLieu['maNguoiDung'] ?? '').toString(),
      soDienThoai: (duLieu['soDienThoai'] ?? '').toString(),
      viTriMongMuon: _docDanhSachChuoi(duLieu['viTriMongMuon']),
      kyNang: _docDanhSachChuoi(duLieu['kyNang']),
      kinhNghiem: (duLieu['kinhNghiem'] ?? '').toString(),
      hocVan: (duLieu['hocVan'] ?? '').toString(),
      mucTieuNgheNghiep: (duLieu['mucTieuNgheNghiep'] ?? '').toString(),
      diaDiemMongMuon: DuLieuHangSo.chuanHoaGiaTriDanhMuc(
        (duLieu['diaDiemMongMuon'] ?? 'TP. Hồ Chí Minh').toString(),
        DuLieuHangSo.danhSachDiaDiemDangTin,
        macDinh: 'TP. Hồ Chí Minh',
      ),
      luongKyVong: _docSoThuc(duLieu['luongKyVong']),
      anhDaiDienUrl: (duLieu['anhDaiDienUrl'] ?? '').toString(),
      anhDaiDienNoiBo: (duLieu['anhDaiDienNoiBo'] ?? '').toString(),
    );
  }

  static List<String> _docDanhSachChuoi(dynamic giaTri) {
    if (giaTri is List) {
      return giaTri
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    if (giaTri is String && giaTri.trim().isNotEmpty) {
      return giaTri
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }

  static double _docSoThuc(dynamic giaTri) {
    double ketQua = 0;
    if (giaTri is num) {
      ketQua = giaTri.toDouble();
    } else {
      ketQua = double.tryParse(giaTri?.toString() ?? '') ?? 0;
    }
    if (!ketQua.isFinite || ketQua < 0) {
      return 0;
    }
    return ketQua;
  }
}

