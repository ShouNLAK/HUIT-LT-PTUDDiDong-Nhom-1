import '../tien_ich/dinh_dang.dart';

enum VaiTroNguoiDung {
  ungVien('ung_vien', 'Ứng viên'),
  nhaTuyenDung('nha_tuyen_dung', 'Nhà tuyển dụng');

  final String ma;
  final String tenHienThi;
  const VaiTroNguoiDung(this.ma, this.tenHienThi);

  static VaiTroNguoiDung tuMa(String? ma) {
    if (ma == nhaTuyenDung.ma) {
      return VaiTroNguoiDung.nhaTuyenDung;
    }
    return VaiTroNguoiDung.ungVien;
  }
}

enum KenhDangNhap {
  email('email', 'Email'),
  google('google', 'Google'),
  facebook('facebook', 'Facebook');

  final String ma;
  final String tenHienThi;
  const KenhDangNhap(this.ma, this.tenHienThi);

  static KenhDangNhap tuMa(String? ma) {
    for (KenhDangNhap item in KenhDangNhap.values) {
      if (item.ma == ma) {
        return item;
      }
    }
    return KenhDangNhap.email;
  }
}

class NguoiDung {
  final String maNguoiDung;
  final String email;
  final String hoTen;
  final VaiTroNguoiDung vaiTro;
  final KenhDangNhap kenhDangNhap;
  final String? anhDaiDienUrl;
  final String? anhDaiDienNoiBo;
  final DateTime ngayTao;

  const NguoiDung({
    required this.maNguoiDung,
    required this.email,
    required this.hoTen,
    required this.vaiTro,
    this.kenhDangNhap = KenhDangNhap.email,
    this.anhDaiDienUrl,
    this.anhDaiDienNoiBo,
    required this.ngayTao,
  });

  NguoiDung copyWith({
    String? email,
    String? hoTen,
    VaiTroNguoiDung? vaiTro,
    KenhDangNhap? kenhDangNhap,
    String? anhDaiDienUrl,
    String? anhDaiDienNoiBo,
    DateTime? ngayTao,
  }) {
    return NguoiDung(
      maNguoiDung: maNguoiDung,
      email: email ?? this.email,
      hoTen: hoTen ?? this.hoTen,
      vaiTro: vaiTro ?? this.vaiTro,
      kenhDangNhap: kenhDangNhap ?? this.kenhDangNhap,
      anhDaiDienUrl: anhDaiDienUrl ?? this.anhDaiDienUrl,
      anhDaiDienNoiBo: anhDaiDienNoiBo ?? this.anhDaiDienNoiBo,
      ngayTao: ngayTao ?? this.ngayTao,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'maNguoiDung': maNguoiDung,
      'email': email,
      'hoTen': hoTen,
      'vaiTro': vaiTro.ma,
      'kenhDangNhap': kenhDangNhap.ma,
      'anhDaiDienUrl': anhDaiDienUrl,
      'anhDaiDienNoiBo': anhDaiDienNoiBo,
      'ngayTao': ngayTao.toIso8601String(),
    };
  }

  factory NguoiDung.fromMap(Map<String, dynamic> duLieu) {
    return NguoiDung(
      maNguoiDung: (duLieu['maNguoiDung'] ?? '').toString(),
      email: (duLieu['email'] ?? '').toString(),
      hoTen: (duLieu['hoTen'] ?? '').toString(),
      vaiTro: VaiTroNguoiDung.tuMa(duLieu['vaiTro']?.toString()),
      kenhDangNhap: KenhDangNhap.tuMa(duLieu['kenhDangNhap']?.toString()),
      anhDaiDienUrl: duLieu['anhDaiDienUrl']?.toString(),
      anhDaiDienNoiBo: duLieu['anhDaiDienNoiBo']?.toString(),
      ngayTao: DinhDang.docNgayAnToan(duLieu['ngayTao']),
    );
  }
}

