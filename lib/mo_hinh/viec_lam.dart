import '../dich_vu/dich_vu_khoi_phuc_firebase.dart';
import '../tien_ich/dinh_dang.dart';
import '../tien_ich/hang_so.dart';

enum TrangThaiViecLam {
  dangMo('dang_mo', 'Đang mở'),
  daDong('da_dong', 'Đã đóng');

  final String ma;
  final String tenHienThi;
  const TrangThaiViecLam(this.ma, this.tenHienThi);

  static TrangThaiViecLam tuMa(String? ma) {
    if (ma == daDong.ma || ma == 'closed') {
      return TrangThaiViecLam.daDong;
    }
    return TrangThaiViecLam.dangMo;
  }
}

class ViecLam {
  final String maViecLam;
  final String maNhaTuyenDung;
  final String tieuDe;
  final String tenCongTy;
  final String diaDiem;
  final String diaChiCuThe;
  final String nganhNghe;
  final String capBac;
  final String hinhThucLamViec;
  final double luongToiThieu;
  final double luongToiDa;
  final String moTa;
  final String yeuCau;
  final String phucLoi;
  final List<String> kyNangYeuCau;
  final DateTime hanNop;
  final DateTime ngayTao;
  final TrangThaiViecLam trangThai;
  final int soLuongUngVien;

  final int soLuongTuyen;

  final int soLuongDaTuyen;
  final double viDo;
  final double kinhDo;
  final String logoCongTyUrl;

  const ViecLam({
    required this.maViecLam,
    required this.maNhaTuyenDung,
    required this.tieuDe,
    required this.tenCongTy,
    required this.diaDiem,
    this.diaChiCuThe = '',
    required this.nganhNghe,
    required this.capBac,
    required this.hinhThucLamViec,
    required this.luongToiThieu,
    required this.luongToiDa,
    required this.moTa,
    required this.yeuCau,
    this.phucLoi = '',
    this.kyNangYeuCau = const [],
    required this.hanNop,
    required this.ngayTao,
    this.trangThai = TrangThaiViecLam.dangMo,
    this.soLuongUngVien = 0,
    this.soLuongTuyen = 0,
    this.soLuongDaTuyen = 0,
    this.viDo = DuLieuHangSo.viDoMacDinh,
    this.kinhDo = DuLieuHangSo.kinhDoMacDinh,
    this.logoCongTyUrl = '',
  });

  bool get daHetHan {
    DateTime homNay = DateTime.now();
    DateTime cuoiNgayHanNop = DateTime(
      hanNop.year,
      hanNop.month,
      hanNop.day,
      23,
      59,
      59,
    );
    return homNay.isAfter(cuoiNgayHanNop);
  }

  bool get daTuyenDu => soLuongTuyen > 0 && soLuongDaTuyen >= soLuongTuyen;

  int get soChoConLai => daTuyenDu ? 0 : soLuongTuyen - soLuongDaTuyen;

  String get chuoiSoCho =>
      soLuongTuyen > 0 ? 'Còn $soChoConLai/$soLuongTuyen chỗ' : '';

  bool get dangNhanHoSo =>
      trangThai == TrangThaiViecLam.dangMo && !daHetHan && !daTuyenDu;

  String get nhanTinhTrang {
    if (trangThai == TrangThaiViecLam.daDong) return 'Đã đóng';
    if (daTuyenDu) return 'Đã tuyển đủ';
    if (daHetHan) return 'Hết hạn';
    return 'Đang mở';
  }

  bool get laLuongThoaThuan => luongToiThieu <= 0 && luongToiDa <= 0;

  double get luongThamChieuSapXep => luongToiDa > 0 ? luongToiDa : luongToiThieu;

  int get soNgayConLai {
    DateTime homNay = DateTime.now();
    DateTime dauNgayHomNay = DateTime(homNay.year, homNay.month, homNay.day);
    DateTime dauNgayHan = DateTime(hanNop.year, hanNop.month, hanNop.day);
    return dauNgayHan.difference(dauNgayHomNay).inDays;
  }

  bool get sapHetHan => !daHetHan && soNgayConLai <= 3;

  String get chuoiMucLuong =>
      DinhDang.dinhDangMucLuong(luongToiThieu, luongToiDa);

  ViecLam copyWith({
    String? tieuDe,
    String? tenCongTy,
    String? diaDiem,
    String? diaChiCuThe,
    String? nganhNghe,
    String? capBac,
    String? hinhThucLamViec,
    double? luongToiThieu,
    double? luongToiDa,
    String? moTa,
    String? yeuCau,
    String? phucLoi,
    List<String>? kyNangYeuCau,
    DateTime? hanNop,
    DateTime? ngayTao,
    TrangThaiViecLam? trangThai,
    int? soLuongUngVien,
    int? soLuongTuyen,
    int? soLuongDaTuyen,
    double? viDo,
    double? kinhDo,
    String? logoCongTyUrl,
  }) {
    return ViecLam(
      maViecLam: maViecLam,
      maNhaTuyenDung: maNhaTuyenDung,
      tieuDe: tieuDe ?? this.tieuDe,
      tenCongTy: tenCongTy ?? this.tenCongTy,
      diaDiem: diaDiem ?? this.diaDiem,
      diaChiCuThe: diaChiCuThe ?? this.diaChiCuThe,
      nganhNghe: nganhNghe ?? this.nganhNghe,
      capBac: capBac ?? this.capBac,
      hinhThucLamViec: hinhThucLamViec ?? this.hinhThucLamViec,
      luongToiThieu: luongToiThieu ?? this.luongToiThieu,
      luongToiDa: luongToiDa ?? this.luongToiDa,
      moTa: moTa ?? this.moTa,
      yeuCau: yeuCau ?? this.yeuCau,
      phucLoi: phucLoi ?? this.phucLoi,
      kyNangYeuCau: kyNangYeuCau ?? this.kyNangYeuCau,
      hanNop: hanNop ?? this.hanNop,
      ngayTao: ngayTao ?? this.ngayTao,
      trangThai: trangThai ?? this.trangThai,
      soLuongUngVien: soLuongUngVien ?? this.soLuongUngVien,
      soLuongTuyen: soLuongTuyen ?? this.soLuongTuyen,
      soLuongDaTuyen: soLuongDaTuyen ?? this.soLuongDaTuyen,
      viDo: viDo ?? this.viDo,
      kinhDo: kinhDo ?? this.kinhDo,
      logoCongTyUrl: logoCongTyUrl ?? this.logoCongTyUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'maViecLam': maViecLam,
      'maNhaTuyenDung': maNhaTuyenDung,
      'tieuDe': tieuDe,
      'tenCongTy': tenCongTy,
      'diaDiem': diaDiem,
      'diaChiCuThe': diaChiCuThe,
      'nganhNghe': nganhNghe,
      'capBac': capBac,
      'hinhThucLamViec': hinhThucLamViec,
      'luongToiThieu': luongToiThieu,
      'luongToiDa': luongToiDa,
      'moTa': moTa,
      'yeuCau': yeuCau,
      'phucLoi': phucLoi,
      'kyNangYeuCau': kyNangYeuCau,
      'hanNop': hanNop.toIso8601String(),
      'ngayTao': ngayTao.toIso8601String(),
      'trangThai': trangThai.ma,
      'soLuongUngVien': soLuongUngVien,
      'soLuongTuyen': soLuongTuyen,
      'soLuongDaTuyen': soLuongDaTuyen,
      'viDo': viDo,
      'kinhDo': kinhDo,
      'logoCongTyUrl': logoCongTyUrl,
    };
  }

  factory ViecLam.fromMap(Map<String, dynamic> duLieu) {
    String diaDiem = DuLieuHangSo.chuanHoaGiaTriDanhMuc(
      (duLieu['diaDiem'] ?? 'TP. Hồ Chí Minh').toString(),
      DuLieuHangSo.danhSachDiaDiemDangTin,
      macDinh: 'TP. Hồ Chí Minh',
    );
    List<double> toaDoMacDinh = DuLieuHangSo.layToaDoMacDinhTheoDiaDiem(diaDiem);
    return ViecLam(
      maViecLam: (duLieu['maViecLam'] ?? '').toString(),
      maNhaTuyenDung: (duLieu['maNhaTuyenDung'] ?? '').toString(),
      tieuDe: (duLieu['tieuDe'] ?? '').toString(),
      tenCongTy: (duLieu['tenCongTy'] ?? '').toString(),
      diaDiem: diaDiem,
      diaChiCuThe: (duLieu['diaChiCuThe'] ?? '').toString(),
      nganhNghe: DuLieuHangSo.chuanHoaGiaTriDanhMuc(
        (duLieu['nganhNghe'] ?? 'Công nghệ thông tin').toString(),
        DuLieuHangSo.danhSachNganhNghe,
        macDinh: 'Công nghệ thông tin',
      ),
      capBac: DuLieuHangSo.chuanHoaGiaTriDanhMuc(
        (duLieu['capBac'] ?? 'Nhân viên').toString(),
        DuLieuHangSo.danhSachCapBac,
        macDinh: 'Nhân viên',
      ),
      hinhThucLamViec: DuLieuHangSo.chuanHoaGiaTriDanhMuc(
        (duLieu['hinhThucLamViec'] ?? 'Toàn thời gian').toString(),
        DuLieuHangSo.danhSachHinhThucLamViec,
        macDinh: 'Toàn thời gian',
      ),
      luongToiThieu: _docSoKhongAm(duLieu['luongToiThieu']),
      luongToiDa: _docSoKhongAm(duLieu['luongToiDa']),
      moTa: (duLieu['moTa'] ?? '').toString(),
      yeuCau: (duLieu['yeuCau'] ?? '').toString(),
      phucLoi: (duLieu['phucLoi'] ?? '').toString(),
      kyNangYeuCau: _docDanhSachChuoi(duLieu['kyNangYeuCau']),
      hanNop: DinhDang.docNgayAnToan(
        duLieu['hanNop'],
        macDinh: DateTime.now().add(const Duration(days: 30)),
      ),
      ngayTao: DinhDang.docNgayAnToan(duLieu['ngayTao']),
      trangThai: TrangThaiViecLam.tuMa(duLieu['trangThai']?.toString()),
      soLuongUngVien: _docSoLuongAnToan(duLieu['soLuongUngVien']),
      soLuongTuyen: _docSoLuongAnToan(duLieu['soLuongTuyen']),
      soLuongDaTuyen: _docSoLuongAnToan(duLieu['soLuongDaTuyen']),
      viDo: _docToaDo(duLieu['viDo'], toaDoMacDinh[0], -90, 90),
      kinhDo: _docToaDo(duLieu['kinhDo'], toaDoMacDinh[1], -180, 180),
      logoCongTyUrl: DichVuKhoiPhucFirebase.instance.chonLogoCongTy(
        duLieu['maNhaTuyenDung'],
        duLieu['logoCongTyUrl'],
      ),
    );
  }

  static double _docSoThuc(dynamic giaTri, {double macDinh = 0}) {
    double? so;
    if (giaTri is num) {
      so = giaTri.toDouble();
    } else {
      so = double.tryParse(giaTri?.toString() ?? '');
    }
    if (so == null || !so.isFinite) {
      return macDinh;
    }
    return so;
  }

  static double _docSoKhongAm(dynamic giaTri) {
    double so = _docSoThuc(giaTri);
    return so < 0 ? 0 : so;
  }

  static double _docToaDo(
    dynamic giaTri,
    double macDinh,
    double min,
    double max,
  ) {
    double so = _docSoThuc(giaTri, macDinh: macDinh);
    if (so < min || so > max) {
      return macDinh;
    }
    return so;
  }

  static int _docSoLuongAnToan(dynamic giaTri) {
    int? so;
    if (giaTri is num) {
      so = giaTri.toInt();
    } else {
      so = int.tryParse(giaTri?.toString() ?? '');
    }
    if (so == null || so < 0) {
      return 0;
    }
    return so;
  }

  static List<String> _docDanhSachChuoi(dynamic giaTri) {
    if (giaTri is List) {
      return giaTri
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }
}
