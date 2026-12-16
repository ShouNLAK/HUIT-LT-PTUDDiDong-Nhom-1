import '../tien_ich/dinh_dang.dart';
import '../tien_ich/hang_so.dart';

enum TrangThaiDon {
  daNop('da_nop', 'Đã nộp'),
  phongVan('phong_van', 'Mời phỏng vấn'),
  trungTuyen('trung_tuyen', 'Mời nhận việc'),
  daNhanViec('da_nhan_viec', 'Đã nhận việc'),
  tuChoiNhanViec('tu_choi_nhan_viec', 'Từ chối nhận việc'),
  tuChoi('tu_choi', 'Từ chối'),
  daRut('da_rut', 'Đã rút đơn');

  final String ma;
  final String tenHienThi;
  const TrangThaiDon(this.ma, this.tenHienThi);

  static TrangThaiDon tuMa(String? ma) {
    for (TrangThaiDon item in TrangThaiDon.values) {
      if (item.ma == ma) {
        return item;
      }
    }
    return TrangThaiDon.daNop;
  }

  bool get dangXuLy =>
      this == TrangThaiDon.daNop || this == TrangThaiDon.phongVan;

  bool coTheChuyenSang(TrangThaiDon trangThaiMoi) {
    if (this == trangThaiMoi) return true;
    switch (this) {
      case TrangThaiDon.daNop:
        return trangThaiMoi == TrangThaiDon.phongVan ||
            trangThaiMoi == TrangThaiDon.trungTuyen ||
            trangThaiMoi == TrangThaiDon.tuChoi ||
            trangThaiMoi == TrangThaiDon.daRut;
      case TrangThaiDon.phongVan:
        return trangThaiMoi == TrangThaiDon.trungTuyen ||
            trangThaiMoi == TrangThaiDon.tuChoi ||
            trangThaiMoi == TrangThaiDon.daRut;
      case TrangThaiDon.trungTuyen:
        return trangThaiMoi == TrangThaiDon.daNhanViec ||
            trangThaiMoi == TrangThaiDon.tuChoiNhanViec;
      case TrangThaiDon.daNhanViec:
      case TrangThaiDon.tuChoiNhanViec:
      case TrangThaiDon.tuChoi:
      case TrangThaiDon.daRut:
        return false;
    }
  }
}

enum PhanHoiPhongVan {
  chuaPhanHoi('chua_phan_hoi', 'Chưa phản hồi'),
  xacNhanThamGia('xac_nhan', 'Xác nhận tham gia'),
  deXuatDoiLich('doi_lich', 'Đề xuất đổi lịch');

  final String ma;
  final String tenHienThi;
  const PhanHoiPhongVan(this.ma, this.tenHienThi);

  static PhanHoiPhongVan tuMa(String? ma) {
    for (PhanHoiPhongVan item in PhanHoiPhongVan.values) {
      if (item.ma == ma) {
        return item;
      }
    }
    return PhanHoiPhongVan.chuaPhanHoi;
  }
}

enum KetQuaPhongVan {
  chuaGhi('chua_ghi', 'Chưa ghi kết quả'),
  daPhongVan('da_phong_van', 'Đã phỏng vấn'),
  vangMat('vang_mat', 'Vắng mặt');

  final String ma;
  final String tenHienThi;
  const KetQuaPhongVan(this.ma, this.tenHienThi);

  static KetQuaPhongVan tuMa(String? ma) {
    for (KetQuaPhongVan item in KetQuaPhongVan.values) {
      if (item.ma == ma) {
        return item;
      }
    }
    return KetQuaPhongVan.chuaGhi;
  }
}

class MocLichSuTrangThai {
  final String maTrangThai;
  final String tieuDe;
  final String moTa;
  final String nguoiThucHien;
  final DateTime thoiGian;

  const MocLichSuTrangThai({
    required this.maTrangThai,
    required this.tieuDe,
    this.moTa = '',
    this.nguoiThucHien = '',
    required this.thoiGian,
  });

  Map<String, dynamic> toMap() {
    return {
      'maTrangThai': maTrangThai,
      'tieuDe': tieuDe,
      'moTa': moTa,
      'nguoiThucHien': nguoiThucHien,
      'thoiGian': thoiGian.toIso8601String(),
    };
  }

  factory MocLichSuTrangThai.fromMap(Map<String, dynamic> duLieu) {
    return MocLichSuTrangThai(
      maTrangThai: (duLieu['maTrangThai'] ?? '').toString(),
      tieuDe: (duLieu['tieuDe'] ?? '').toString(),
      moTa: (duLieu['moTa'] ?? '').toString(),
      nguoiThucHien: (duLieu['nguoiThucHien'] ?? '').toString(),
      thoiGian: DinhDang.docNgayAnToan(duLieu['thoiGian']),
    );
  }
}

class TinNhanDon {
  final String maTinNhan;
  final String maNguoiGui;
  final String tenNguoiGui;
  final String vaiTroNguoiGui;
  final String noiDung;
  final DateTime thoiGian;

  const TinNhanDon({
    required this.maTinNhan,
    required this.maNguoiGui,
    required this.tenNguoiGui,
    required this.vaiTroNguoiGui,
    required this.noiDung,
    required this.thoiGian,
  });

  Map<String, dynamic> toMap() {
    return {
      'maTinNhan': maTinNhan,
      'maNguoiGui': maNguoiGui,
      'tenNguoiGui': tenNguoiGui,
      'vaiTroNguoiGui': vaiTroNguoiGui,
      'noiDung': noiDung,
      'thoiGian': thoiGian.toIso8601String(),
    };
  }

  factory TinNhanDon.fromMap(Map<String, dynamic> duLieu) {
    return TinNhanDon(
      maTinNhan: (duLieu['maTinNhan'] ?? '').toString(),
      maNguoiGui: (duLieu['maNguoiGui'] ?? '').toString(),
      tenNguoiGui: (duLieu['tenNguoiGui'] ?? '').toString(),
      vaiTroNguoiGui: (duLieu['vaiTroNguoiGui'] ?? 'ung_vien').toString(),
      noiDung: (duLieu['noiDung'] ?? '').toString(),
      thoiGian: DinhDang.docNgayAnToan(duLieu['thoiGian']),
    );
  }
}

class DonUngTuyen {
  final String maDon;
  final String maViecLam;
  final String maNhaTuyenDung;
  final String maUngVien;
  final String tieuDeViecLam;
  final String tenCongTy;
  final String diaDiemViecLam;
  final String mucLuongHienThi;
  final String hinhThucLamViec;
  final String tenUngVien;
  final String emailUngVien;
  final String soDienThoaiUngVien;
  final String anhUngVienUrl;
  final List<String> viTriMongMuon;
  final List<String> kyNangUngVien;
  final String kinhNghiemUngVien;
  final String hocVanUngVien;
  final String mucTieuNgheNghiep;
  final String tenCv;
  final String tenTepCv;
  final String duongDanCvNoiBo;
  final String duongDanCvTaiXuong;
  final String thuGioiThieu;
  final DateTime ngayNop;
  final TrangThaiDon trangThai;
  final DateTime? ngayPhongVan;
  final String hinhThucPhongVan;
  final String diaDiemPhongVan;
  final String ghiChuNhaTuyenDung;
  final PhanHoiPhongVan phanHoiPhongVan;
  final String ghiChuPhanHoiPhongVan;
  final DateTime? deXuatNgayPhongVan;
  final KetQuaPhongVan ketQuaPhongVan;
  final double diemChuyenMon;
  final double diemKinhNghiem;
  final double diemThaiDo;
  final double diemDanhGiaTrungBinh;
  final List<MocLichSuTrangThai> lichSuTrangThai;
  final List<TinNhanDon> tinNhanTraoDoi;

  const DonUngTuyen({
    required this.maDon,
    required this.maViecLam,
    required this.maNhaTuyenDung,
    required this.maUngVien,
    required this.tieuDeViecLam,
    required this.tenCongTy,
    required this.diaDiemViecLam,
    required this.mucLuongHienThi,
    required this.hinhThucLamViec,
    required this.tenUngVien,
    required this.emailUngVien,
    required this.soDienThoaiUngVien,
    this.anhUngVienUrl = '',
    this.viTriMongMuon = const [],
    this.kyNangUngVien = const [],
    this.kinhNghiemUngVien = '',
    this.hocVanUngVien = '',
    this.mucTieuNgheNghiep = '',
    required this.tenCv,
    required this.tenTepCv,
    this.duongDanCvNoiBo = '',
    this.duongDanCvTaiXuong = '',
    this.thuGioiThieu = '',
    required this.ngayNop,
    this.trangThai = TrangThaiDon.daNop,
    this.ngayPhongVan,
    this.hinhThucPhongVan = '',
    this.diaDiemPhongVan = '',
    this.ghiChuNhaTuyenDung = '',
    this.phanHoiPhongVan = PhanHoiPhongVan.chuaPhanHoi,
    this.ghiChuPhanHoiPhongVan = '',
    this.deXuatNgayPhongVan,
    this.ketQuaPhongVan = KetQuaPhongVan.chuaGhi,
    this.diemChuyenMon = 0,
    this.diemKinhNghiem = 0,
    this.diemThaiDo = 0,
    this.diemDanhGiaTrungBinh = 0,
    this.lichSuTrangThai = const [],
    this.tinNhanTraoDoi = const [],
  });

  bool get laDonDangHoatDong =>
      trangThai == TrangThaiDon.daNop ||
      trangThai == TrangThaiDon.phongVan ||
      trangThai == TrangThaiDon.trungTuyen ||
      trangThai == TrangThaiDon.daNhanViec;

  bool get coTheRutDon => trangThai.dangXuLy;

  List<MocLichSuTrangThai> get lichSuHienThi {
    if (lichSuTrangThai.isNotEmpty) {
      return lichSuTrangThai;
    }
    List<MocLichSuTrangThai> tam = [
      MocLichSuTrangThai(
        maTrangThai: TrangThaiDon.daNop.ma,
        tieuDe: 'Ứng viên đã nộp hồ sơ',
        moTa: 'Hồ sơ $tenCv đã được gửi tới $tenCongTy.',
        nguoiThucHien: tenUngVien,
        thoiGian: ngayNop,
      ),
    ];
    if (trangThai == TrangThaiDon.phongVan ||
        trangThai == TrangThaiDon.trungTuyen) {
      tam.add(
        MocLichSuTrangThai(
          maTrangThai: TrangThaiDon.phongVan.ma,
          tieuDe: 'Nhà tuyển dụng mời phỏng vấn',
          moTa: ngayPhongVan != null
              ? 'Lịch hẹn lúc ${DinhDang.dinhDangNgayGio(ngayPhongVan!)}'
              : 'Đã chuyển sang vòng phỏng vấn.',
          nguoiThucHien: tenCongTy,
          thoiGian: ngayPhongVan ?? ngayNop,
        ),
      );
    }
    if (trangThai != TrangThaiDon.daNop &&
        trangThai != TrangThaiDon.phongVan) {
      tam.add(
        MocLichSuTrangThai(
          maTrangThai: trangThai.ma,
          tieuDe: 'Cập nhật trạng thái: ${trangThai.tenHienThi}',
          moTa: ghiChuNhaTuyenDung,
          nguoiThucHien: trangThai == TrangThaiDon.daRut
              ? tenUngVien
              : tenCongTy,
          thoiGian: ngayPhongVan ?? ngayNop,
        ),
      );
    }
    return tam;
  }

  DonUngTuyen copyWith({
    String? tenCongTy,
    TrangThaiDon? trangThai,
    DateTime? ngayPhongVan,
    String? hinhThucPhongVan,
    String? diaDiemPhongVan,
    String? ghiChuNhaTuyenDung,
    PhanHoiPhongVan? phanHoiPhongVan,
    String? ghiChuPhanHoiPhongVan,
    DateTime? deXuatNgayPhongVan,
    KetQuaPhongVan? ketQuaPhongVan,
    double? diemChuyenMon,
    double? diemKinhNghiem,
    double? diemThaiDo,
    double? diemDanhGiaTrungBinh,
    List<MocLichSuTrangThai>? lichSuTrangThai,
    List<TinNhanDon>? tinNhanTraoDoi,
  }) {
    return DonUngTuyen(
      maDon: maDon,
      maViecLam: maViecLam,
      maNhaTuyenDung: maNhaTuyenDung,
      maUngVien: maUngVien,
      tieuDeViecLam: tieuDeViecLam,
      tenCongTy: tenCongTy ?? this.tenCongTy,
      diaDiemViecLam: diaDiemViecLam,
      mucLuongHienThi: mucLuongHienThi,
      hinhThucLamViec: hinhThucLamViec,
      tenUngVien: tenUngVien,
      emailUngVien: emailUngVien,
      soDienThoaiUngVien: soDienThoaiUngVien,
      anhUngVienUrl: anhUngVienUrl,
      viTriMongMuon: viTriMongMuon,
      kyNangUngVien: kyNangUngVien,
      kinhNghiemUngVien: kinhNghiemUngVien,
      hocVanUngVien: hocVanUngVien,
      mucTieuNgheNghiep: mucTieuNgheNghiep,
      tenCv: tenCv,
      tenTepCv: tenTepCv,
      duongDanCvNoiBo: duongDanCvNoiBo,
      duongDanCvTaiXuong: duongDanCvTaiXuong,
      thuGioiThieu: thuGioiThieu,
      ngayNop: ngayNop,
      trangThai: trangThai ?? this.trangThai,
      ngayPhongVan: ngayPhongVan ?? this.ngayPhongVan,
      hinhThucPhongVan: hinhThucPhongVan ?? this.hinhThucPhongVan,
      diaDiemPhongVan: diaDiemPhongVan ?? this.diaDiemPhongVan,
      ghiChuNhaTuyenDung: ghiChuNhaTuyenDung ?? this.ghiChuNhaTuyenDung,
      phanHoiPhongVan: phanHoiPhongVan ?? this.phanHoiPhongVan,
      ghiChuPhanHoiPhongVan:
          ghiChuPhanHoiPhongVan ?? this.ghiChuPhanHoiPhongVan,
      deXuatNgayPhongVan: deXuatNgayPhongVan ?? this.deXuatNgayPhongVan,
      ketQuaPhongVan: ketQuaPhongVan ?? this.ketQuaPhongVan,
      diemChuyenMon: diemChuyenMon ?? this.diemChuyenMon,
      diemKinhNghiem: diemKinhNghiem ?? this.diemKinhNghiem,
      diemThaiDo: diemThaiDo ?? this.diemThaiDo,
      diemDanhGiaTrungBinh: diemDanhGiaTrungBinh ?? this.diemDanhGiaTrungBinh,
      lichSuTrangThai: lichSuTrangThai ?? this.lichSuTrangThai,
      tinNhanTraoDoi: tinNhanTraoDoi ?? this.tinNhanTraoDoi,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'maDon': maDon,
      'maViecLam': maViecLam,
      'maNhaTuyenDung': maNhaTuyenDung,
      'maUngVien': maUngVien,
      'tieuDeViecLam': tieuDeViecLam,
      'tenCongTy': tenCongTy,
      'diaDiemViecLam': diaDiemViecLam,
      'mucLuongHienThi': mucLuongHienThi,
      'hinhThucLamViec': hinhThucLamViec,
      'tenUngVien': tenUngVien,
      'emailUngVien': emailUngVien,
      'soDienThoaiUngVien': soDienThoaiUngVien,
      'anhUngVienUrl': anhUngVienUrl,
      'viTriMongMuon': viTriMongMuon,
      'kyNangUngVien': kyNangUngVien,
      'kinhNghiemUngVien': kinhNghiemUngVien,
      'hocVanUngVien': hocVanUngVien,
      'mucTieuNgheNghiep': mucTieuNgheNghiep,
      'tenCv': tenCv,
      'tenTepCv': tenTepCv,
      'duongDanCvNoiBo': duongDanCvNoiBo,
      'duongDanCvTaiXuong': duongDanCvTaiXuong,
      'thuGioiThieu': thuGioiThieu,
      'ngayNop': ngayNop.toIso8601String(),
      'trangThai': trangThai.ma,
      'ngayPhongVan': ngayPhongVan?.toIso8601String(),
      'hinhThucPhongVan': hinhThucPhongVan,
      'diaDiemPhongVan': diaDiemPhongVan,
      'ghiChuNhaTuyenDung': ghiChuNhaTuyenDung,
      'phanHoiPhongVan': phanHoiPhongVan.ma,
      'ghiChuPhanHoiPhongVan': ghiChuPhanHoiPhongVan,
      'deXuatNgayPhongVan': deXuatNgayPhongVan?.toIso8601String(),
      'ketQuaPhongVan': ketQuaPhongVan.ma,
      'diemChuyenMon': diemChuyenMon,
      'diemKinhNghiem': diemKinhNghiem,
      'diemThaiDo': diemThaiDo,
      'diemDanhGiaTrungBinh': diemDanhGiaTrungBinh,
      'lichSuTrangThai': lichSuTrangThai.map((e) => e.toMap()).toList(),
      'tinNhanTraoDoi': tinNhanTraoDoi.map((e) => e.toMap()).toList(),
    };
  }

  factory DonUngTuyen.fromMap(Map<String, dynamic> duLieu) {
    return DonUngTuyen(
      maDon: (duLieu['maDon'] ?? '').toString(),
      maViecLam: (duLieu['maViecLam'] ?? '').toString(),
      maNhaTuyenDung: (duLieu['maNhaTuyenDung'] ?? '').toString(),
      maUngVien: (duLieu['maUngVien'] ?? '').toString(),
      tieuDeViecLam: (duLieu['tieuDeViecLam'] ?? '').toString(),
      tenCongTy: (duLieu['tenCongTy'] ?? '').toString(),
      diaDiemViecLam: (duLieu['diaDiemViecLam'] ?? '').toString(),
      mucLuongHienThi: (duLieu['mucLuongHienThi'] ?? 'Thỏa thuận')
                  .toString() ==
              'Thoa thuan'
          ? 'Thỏa thuận'
          : (duLieu['mucLuongHienThi'] ?? 'Thỏa thuận').toString(),
      hinhThucLamViec: DuLieuHangSo.chuanHoaGiaTriDanhMuc(
        (duLieu['hinhThucLamViec'] ?? 'Toàn thời gian').toString(),
        DuLieuHangSo.danhSachHinhThucLamViec,
        macDinh: 'Toàn thời gian',
      ),
      tenUngVien: (duLieu['tenUngVien'] ?? '').toString(),
      emailUngVien: (duLieu['emailUngVien'] ?? '').toString(),
      soDienThoaiUngVien: (duLieu['soDienThoaiUngVien'] ?? '').toString(),
      anhUngVienUrl: (duLieu['anhUngVienUrl'] ?? '').toString(),
      viTriMongMuon: _docDanhSachChuoi(duLieu['viTriMongMuon']),
      kyNangUngVien: _docDanhSachChuoi(duLieu['kyNangUngVien']),
      kinhNghiemUngVien: (duLieu['kinhNghiemUngVien'] ?? '').toString(),
      hocVanUngVien: (duLieu['hocVanUngVien'] ?? '').toString(),
      mucTieuNgheNghiep: (duLieu['mucTieuNgheNghiep'] ?? '').toString(),
      tenCv: (duLieu['tenCv'] ?? 'Hồ sơ CV').toString(),
      tenTepCv: (duLieu['tenTepCv'] ?? '').toString(),
      duongDanCvNoiBo: (duLieu['duongDanCvNoiBo'] ?? '').toString(),
      duongDanCvTaiXuong: (duLieu['duongDanCvTaiXuong'] ?? '').toString(),
      thuGioiThieu: (duLieu['thuGioiThieu'] ?? '').toString(),
      ngayNop: DinhDang.docNgayAnToan(duLieu['ngayNop']),
      trangThai: TrangThaiDon.tuMa(duLieu['trangThai']?.toString()),
      ngayPhongVan: DinhDang.docNgayTuyChon(duLieu['ngayPhongVan']),
      hinhThucPhongVan: (duLieu['hinhThucPhongVan'] ?? '').toString(),
      diaDiemPhongVan: (duLieu['diaDiemPhongVan'] ?? '').toString(),
      ghiChuNhaTuyenDung: (duLieu['ghiChuNhaTuyenDung'] ?? '').toString(),
      phanHoiPhongVan: PhanHoiPhongVan.tuMa(
        duLieu['phanHoiPhongVan']?.toString(),
      ),
      ghiChuPhanHoiPhongVan: (duLieu['ghiChuPhanHoiPhongVan'] ?? '').toString(),
      deXuatNgayPhongVan: DinhDang.docNgayTuyChon(duLieu['deXuatNgayPhongVan']),
      ketQuaPhongVan: KetQuaPhongVan.tuMa(duLieu['ketQuaPhongVan']?.toString()),
      diemChuyenMon: _docSoThuc(duLieu['diemChuyenMon']),
      diemKinhNghiem: _docSoThuc(duLieu['diemKinhNghiem']),
      diemThaiDo: _docSoThuc(duLieu['diemThaiDo']),
      diemDanhGiaTrungBinh: _docSoThuc(duLieu['diemDanhGiaTrungBinh']),
      lichSuTrangThai: _docLichSu(duLieu['lichSuTrangThai']),
      tinNhanTraoDoi: _docTinNhan(duLieu['tinNhanTraoDoi']),
    );
  }

  static double _docSoThuc(dynamic giaTri) {
    if (giaTri is num && giaTri.isFinite) {
      return giaTri.toDouble().clamp(0, 5);
    }
    return 0;
  }

  static List<MocLichSuTrangThai> _docLichSu(dynamic giaTri) {
    if (giaTri is List) {
      return giaTri
          .whereType<Map>()
          .map(
            (e) => MocLichSuTrangThai.fromMap(Map<String, dynamic>.from(e)),
          )
          .toList();
    }
    return [];
  }

  static List<TinNhanDon> _docTinNhan(dynamic giaTri) {
    if (giaTri is List) {
      return giaTri
          .whereType<Map>()
          .map((e) => TinNhanDon.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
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
