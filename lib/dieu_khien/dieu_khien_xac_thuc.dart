import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../dich_vu/dich_vu_ai_cv.dart';
import '../dich_vu/dich_vu_khoi_phuc_firebase.dart';
import '../dich_vu/dich_vu_sql_noi_bo.dart';
import '../dich_vu/dich_vu_tep_va_anh.dart';
import '../mo_hinh/cv_ung_vien.dart';
import '../mo_hinh/ho_so_cong_ty.dart';
import '../mo_hinh/ho_so_ung_vien.dart';
import '../mo_hinh/nguoi_dung.dart';
import '../tien_ich/kiem_tra_du_lieu.dart';
import '../tien_ich/luong_du_lieu.dart';

class KetQuaXacThuc {
  final bool thanhCong;
  final NguoiDung? nguoiDung;
  final bool canBoSungVaiTro;
  final String thongBaoLoi;

  const KetQuaXacThuc({
    this.thanhCong = false,
    this.nguoiDung,
    this.canBoSungVaiTro = false,
    this.thongBaoLoi = '',
  });
}

class DieuKhienXacThuc {
  DieuKhienXacThuc._();
  static final DieuKhienXacThuc instance = DieuKhienXacThuc._();

  static bool firebaseSanSang = false;
  static final ValueNotifier<ThemeMode> cheDoGiaoDien = ValueNotifier(
    ThemeMode.light,
  );
  static final ValueNotifier<int> boDemCapNhatHoSo = ValueNotifier(0);
  static final List<VoidCallback> _langNgheDangXuat = [];

  static void dangKyDonDepKhiDangXuat(VoidCallback hamDonDep) {
    if (!_langNgheDangXuat.contains(hamDonDep)) {
      _langNgheDangXuat.add(hamDonDep);
    }
  }

  final KhoLuongTheoKhoa<String, List<CvUngVien>> _khoLuongCv =
      KhoLuongTheoKhoa();

  NguoiDung? nguoiDungHienTai;
  HoSoUngVien? hoSoUngVienHienTai;
  HoSoCongTy? hoSoCongTyHienTai;
  bool _daKhoiTaoGoogle = false;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<void> taiCheDoGiaoDien() async {
    String? giaTri = await DichVuSqlNoiBo.instance.layCauHinh('theme_mode');
    cheDoGiaoDien.value = giaTri == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> chuyenCheDoGiaoDien(ThemeMode cheDo) async {
    cheDoGiaoDien.value = cheDo;
    await DichVuSqlNoiBo.instance.luuCauHinh(
      'theme_mode',
      cheDo == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<bool> khoiPhucPhienDangNhap() async {
    if (!firebaseSanSang) {
      return false;
    }
    User? taiKhoan = _auth.currentUser;
    if (taiKhoan == null) {
      return false;
    }
    return await taiDuLieuNguoiDung(taiKhoan.uid);
  }

  Future<Map<String, dynamic>?> _docTaiLieuChacChan(
    String boSuuTap,
    String maTaiLieu,
  ) async {
    DocumentSnapshot<Map<String, dynamic>> snap = await _db
        .collection(boSuuTap)
        .doc(maTaiLieu)
        .get();
    if (!snap.exists && snap.metadata.isFromCache) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    return snap.data();
  }

  Future<bool> taiDuLieuNguoiDung(String maNguoiDung) async {
    await DichVuKhoiPhucFirebase.instance.dongBoCauHinhTuFirebase(
      firebaseSanSang: firebaseSanSang,
    );
    Map<String, dynamic>? duLieu = await _docTaiLieuChacChan(
      'nguoi_dung',
      maNguoiDung,
    );
    if (duLieu == null) {
      return false;
    }
    NguoiDung nguoiDung = NguoiDung.fromMap(duLieu);
    HoSoUngVien? hoSoUngVien;
    HoSoCongTy? hoSoCongTy;
    if (nguoiDung.vaiTro == VaiTroNguoiDung.ungVien) {
      Map<String, dynamic>? hoSo = await _docTaiLieuChacChan(
        'ho_so_ung_vien',
        maNguoiDung,
      );
      hoSoUngVien = hoSo != null
          ? HoSoUngVien.fromMap(hoSo)
          : HoSoUngVien(maNguoiDung: maNguoiDung);
    } else {
      Map<String, dynamic>? congTy = await _docTaiLieuChacChan(
        'ho_so_cong_ty',
        maNguoiDung,
      );
      hoSoCongTy = congTy != null
          ? HoSoCongTy.fromMap(congTy)
          : HoSoCongTy(maNguoiDung: maNguoiDung, tenCongTy: nguoiDung.hoTen);
    }
    nguoiDungHienTai = nguoiDung;
    hoSoUngVienHienTai = hoSoUngVien;
    hoSoCongTyHienTai = hoSoCongTy;
    await taoDuLieuMauNeuTrong();
    return true;
  }

  static String _loiTaiHoSo(FirebaseException loi) =>
      'Chưa tải được hồ sơ (${loi.code}). Kiểm tra kết nối mạng rồi thử lại.';

  Future<KetQuaXacThuc> dangNhapEmail({
    required String email,
    required String matKhau,
  }) async {
    if (!firebaseSanSang) {
      return const KetQuaXacThuc(
        thongBaoLoi: 'Chưa kết nối được Firebase trên thiết bị này.',
      );
    }
    try {
      UserCredential ketQua = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: matKhau,
      );
      User? user = ketQua.user;
      if (user == null) {
        return const KetQuaXacThuc(thongBaoLoi: 'Đăng nhập thất bại.');
      }
      bool coHoSo = await taiDuLieuNguoiDung(user.uid);
      if (!coHoSo) {
        return KetQuaXacThuc(
          thanhCong: true,
          canBoSungVaiTro: true,
          nguoiDung: NguoiDung(
            maNguoiDung: user.uid,
            email: user.email ?? email.trim(),
            hoTen: user.displayName ?? email.split('@').first,
            vaiTro: VaiTroNguoiDung.ungVien,
            ngayTao: DateTime.now(),
          ),
        );
      }
      return KetQuaXacThuc(thanhCong: true, nguoiDung: nguoiDungHienTai);
    } on FirebaseAuthException catch (loi) {
      return KetQuaXacThuc(thongBaoLoi: _dichLoiFirebaseAuth(loi.code));
    } on FirebaseException catch (loi) {
      return KetQuaXacThuc(thongBaoLoi: _loiTaiHoSo(loi));
    } catch (loi) {
      return KetQuaXacThuc(thongBaoLoi: 'Lỗi đăng nhập: $loi');
    }
  }

  Future<KetQuaXacThuc> dangKyEmail({
    required String email,
    required String matKhau,
    required String hoTen,
    required VaiTroNguoiDung vaiTro,
    String soDienThoai = '',
    List<String> viTriMongMuon = const [],
    String tenCongTy = '',
    String diaChiCongTy = '',
  }) async {
    if (!firebaseSanSang) {
      return const KetQuaXacThuc(
        thongBaoLoi: 'Chưa kết nối được Firebase trên thiết bị này.',
      );
    }
    String hoTenSach = hoTen.trim();
    if (hoTenSach.isEmpty || hoTenSach.length > 120) {
      return const KetQuaXacThuc(
        thongBaoLoi: 'Họ tên cần từ 1 đến 120 ký tự.',
      );
    }
    String? loiSdt = KiemTraDuLieu.kiemTraSoDienThoai(
      soDienThoai,
      batBuoc: false,
    );
    if (loiSdt != null) {
      return KetQuaXacThuc(thongBaoLoi: loiSdt);
    }
    if (viTriMongMuon.length > 30) {
      return const KetQuaXacThuc(
        thongBaoLoi: 'Chọn tối đa 30 vị trí mong muốn.',
      );
    }
    if (tenCongTy.trim().length > 200 || diaChiCongTy.trim().length > 300) {
      return const KetQuaXacThuc(
        thongBaoLoi: 'Thông tin doanh nghiệp vượt quá độ dài cho phép.',
      );
    }
    try {
      UserCredential ketQua = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: matKhau,
      );
      User? user = ketQua.user;
      if (user == null) {
        return const KetQuaXacThuc(thongBaoLoi: 'Không tạo được tài khoản.');
      }
      await user.updateDisplayName(hoTenSach);

      NguoiDung moi = NguoiDung(
        maNguoiDung: user.uid,
        email: email.trim(),
        hoTen: hoTenSach,
        vaiTro: vaiTro,
        kenhDangNhap: KenhDangNhap.email,
        ngayTao: DateTime.now(),
      );
      await _luuHoSoKhoiTao(
        nguoiDung: moi,
        soDienThoai: soDienThoai,
        viTriMongMuon: viTriMongMuon,
        tenCongTy: tenCongTy,
        diaChiCongTy: diaChiCongTy,
      );
      try {
        await taiDuLieuNguoiDung(user.uid);
      } catch (_) {
        return const KetQuaXacThuc(
          thongBaoLoi:
              'Đã tạo tài khoản nhưng chưa tải được hồ sơ. Hãy quay lại màn đăng nhập để đăng nhập.',
        );
      }
      return KetQuaXacThuc(thanhCong: true, nguoiDung: nguoiDungHienTai);
    } on FirebaseAuthException catch (loi) {
      return KetQuaXacThuc(thongBaoLoi: _dichLoiFirebaseAuth(loi.code));
    } catch (loi) {
      return KetQuaXacThuc(thongBaoLoi: 'Không thể đăng ký: $loi');
    }
  }

  Future<void> _baoDamKhoiTaoGoogle() async {
    if (!_daKhoiTaoGoogle) {
      await GoogleSignIn.instance.initialize();
      _daKhoiTaoGoogle = true;
    }
  }

  Future<KetQuaXacThuc> dangNhapMangXaHoi(KenhDangNhap kenh) async {
    if (!firebaseSanSang) {
      return const KetQuaXacThuc(
        thongBaoLoi: 'Chưa kết nối được Firebase trên thiết bị này.',
      );
    }
    try {
      UserCredential ketQua;
      if (kenh == KenhDangNhap.google) {
        await _baoDamKhoiTaoGoogle();
        GoogleSignInAccount taiKhoanGoogle = await GoogleSignIn.instance
            .authenticate();
        String? maIdToken = taiKhoanGoogle.authentication.idToken;
        if (maIdToken == null || maIdToken.isEmpty) {
          return const KetQuaXacThuc(
            thongBaoLoi: 'Không lấy được mã xác thực Google (idToken).',
          );
        }
        OAuthCredential chungThuc = GoogleAuthProvider.credential(
          idToken: maIdToken,
        );
        ketQua = await _auth.signInWithCredential(chungThuc);
      } else {
        ketQua = await _auth.signInWithProvider(FacebookAuthProvider());
      }

      User? user = ketQua.user;
      if (user == null) {
        return const KetQuaXacThuc(thongBaoLoi: 'Đăng nhập thất bại.');
      }

      bool daCoHoSo = await taiDuLieuNguoiDung(user.uid);
      if (daCoHoSo) {
        return KetQuaXacThuc(thanhCong: true, nguoiDung: nguoiDungHienTai);
      }

      String tenHienThi = (user.displayName ?? '').trim().isNotEmpty
          ? user.displayName!.trim()
          : 'Người dùng ${kenh.tenHienThi}';
      if (tenHienThi.length > 120) {
        tenHienThi = tenHienThi.substring(0, 120);
      }
      NguoiDung tam = NguoiDung(
        maNguoiDung: user.uid,
        email: user.email ?? '${user.uid}@mangxahoi.jobconnect',
        hoTen: tenHienThi,
        vaiTro: VaiTroNguoiDung.ungVien,
        kenhDangNhap: kenh,
        anhDaiDienUrl: user.photoURL,
        ngayTao: DateTime.now(),
      );
      return KetQuaXacThuc(
        thanhCong: true,
        canBoSungVaiTro: true,
        nguoiDung: tam,
      );
    } on GoogleSignInException catch (loi) {
      return KetQuaXacThuc(thongBaoLoi: _dichLoiGoogleSignIn(loi));
    } on FirebaseAuthException catch (loi) {
      return KetQuaXacThuc(thongBaoLoi: _dichLoiFirebaseAuth(loi.code));
    } on FirebaseException catch (loi) {
      return KetQuaXacThuc(thongBaoLoi: _loiTaiHoSo(loi));
    } catch (loi) {
      return KetQuaXacThuc(
        thongBaoLoi: 'Không thể đăng nhập ${kenh.tenHienThi}: $loi',
      );
    }
  }

  Future<String?> hoanTatHoSoMangXaHoi({
    required NguoiDung nguoiDungTam,
    required VaiTroNguoiDung vaiTro,
    required String hoTen,
    String soDienThoai = '',
    List<String> viTriMongMuon = const [],
    String tenCongTy = '',
    String diaChiCongTy = '',
  }) async {
    String hoTenSach = hoTen.trim();
    if (hoTenSach.isEmpty || hoTenSach.length > 120) {
      return 'Họ tên cần từ 1 đến 120 ký tự.';
    }
    String? loiSdt = KiemTraDuLieu.kiemTraSoDienThoai(
      soDienThoai,
      batBuoc: false,
    );
    if (loiSdt != null) {
      return loiSdt;
    }
    if (viTriMongMuon.length > 30) {
      return 'Chọn tối đa 30 vị trí mong muốn.';
    }
    if (tenCongTy.trim().length > 200 || diaChiCongTy.trim().length > 300) {
      return 'Thông tin doanh nghiệp vượt quá độ dài cho phép.';
    }
    try {
      NguoiDung hoanChinh = nguoiDungTam.copyWith(
        vaiTro: vaiTro,
        hoTen: hoTenSach,
      );
      await _luuHoSoKhoiTao(
        nguoiDung: hoanChinh,
        soDienThoai: soDienThoai,
        viTriMongMuon: viTriMongMuon,
        tenCongTy: tenCongTy,
        diaChiCongTy: diaChiCongTy,
      );
      try {
        await taiDuLieuNguoiDung(hoanChinh.maNguoiDung);
      } catch (_) {
        return 'Đã lưu hồ sơ nhưng chưa tải lại được. Kiểm tra kết nối mạng rồi thử lại.';
      }
      return null;
    } catch (loi) {
      return 'Không thể lưu hồ sơ: $loi';
    }
  }

  Future<String?> chuyenVaiTro({
    required VaiTroNguoiDung vaiTroMoi,
    String tenCongTy = '',
    String diaChiCongTy = '',
  }) async {
    NguoiDung? hienTai = nguoiDungHienTai;
    String? uid = _auth.currentUser?.uid;
    if (!firebaseSanSang || hienTai == null || uid != hienTai.maNguoiDung) {
      return 'Vui lòng đăng nhập lại để chuyển vai trò.';
    }
    String tenCtySach = tenCongTy.trim();
    String diaChiSach = diaChiCongTy.trim();
    if (tenCtySach.length > 200 || diaChiSach.length > 300) {
      return 'Thông tin công ty vượt quá giới hạn ký tự cho phép.';
    }
    try {
      if (vaiTroMoi == VaiTroNguoiDung.nhaTuyenDung) {
        DocumentSnapshot<Map<String, dynamic>> ctyDoc = await _db
            .collection('ho_so_cong_ty')
            .doc(hienTai.maNguoiDung)
            .get();
        if (!ctyDoc.exists || ctyDoc.data() == null) {
          String tenMacDinh = tenCtySach.isNotEmpty
              ? tenCtySach
              : 'Doanh nghiệp ${hienTai.hoTen}';
          if (tenMacDinh.length > 200) {
            tenMacDinh = tenMacDinh.substring(0, 200);
          }
          HoSoCongTy congTy = HoSoCongTy(
            maNguoiDung: hienTai.maNguoiDung,
            tenCongTy: tenMacDinh,
            diaChi: diaChiSach,
            logoUrl: hienTai.anhDaiDienUrl ?? '',
          );
          await _db
              .collection('ho_so_cong_ty')
              .doc(hienTai.maNguoiDung)
              .set(congTy.toMap());
        }
      } else {
        DocumentSnapshot<Map<String, dynamic>> uvDoc = await _db
            .collection('ho_so_ung_vien')
            .doc(hienTai.maNguoiDung)
            .get();
        if (!uvDoc.exists || uvDoc.data() == null) {
          HoSoUngVien hoSo = HoSoUngVien(
            maNguoiDung: hienTai.maNguoiDung,
            anhDaiDienUrl: hienTai.anhDaiDienUrl ?? '',
          );
          await _db
              .collection('ho_so_ung_vien')
              .doc(hienTai.maNguoiDung)
              .set(hoSo.toMap());
        }
      }
      await _db.collection('nguoi_dung').doc(hienTai.maNguoiDung).update({
        'vaiTro': vaiTroMoi.ma,
      });
      try {
        await taiDuLieuNguoiDung(hienTai.maNguoiDung);
      } catch (_) {
        return 'Đã đổi vai trò nhưng chưa tải được hồ sơ mới. Kiểm tra kết nối mạng rồi thử lại.';
      }
      return null;
    } catch (loi) {
      return 'Không thể chuyển vai trò: $loi';
    }
  }

  Future<void> _luuHoSoKhoiTao({
    required NguoiDung nguoiDung,
    String soDienThoai = '',
    List<String> viTriMongMuon = const [],
    String tenCongTy = '',
    String diaChiCongTy = '',
  }) async {
    await _db
        .collection('nguoi_dung')
        .doc(nguoiDung.maNguoiDung)
        .set(nguoiDung.toMap());
    if (nguoiDung.vaiTro == VaiTroNguoiDung.ungVien) {
      HoSoUngVien hoSo = HoSoUngVien(
        maNguoiDung: nguoiDung.maNguoiDung,
        soDienThoai: KiemTraDuLieu.chuanHoaSoDienThoai(soDienThoai),
        viTriMongMuon: viTriMongMuon.take(30).toList(),
        anhDaiDienUrl: nguoiDung.anhDaiDienUrl ?? '',
      );
      await _db
          .collection('ho_so_ung_vien')
          .doc(nguoiDung.maNguoiDung)
          .set(hoSo.toMap());
    } else {
      HoSoCongTy congTy = HoSoCongTy(
        maNguoiDung: nguoiDung.maNguoiDung,
        tenCongTy: tenCongTy.trim().isNotEmpty
            ? tenCongTy.trim()
            : nguoiDung.hoTen,
        diaChi: diaChiCongTy.trim(),
        logoUrl: nguoiDung.anhDaiDienUrl ?? '',
      );
      await _db
          .collection('ho_so_cong_ty')
          .doc(nguoiDung.maNguoiDung)
          .set(congTy.toMap());
    }
  }

  Future<String?> guiEmailQuenMatKhau(String email) async {
    if (!firebaseSanSang) {
      return 'Chưa kết nối được Firebase.';
    }
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (loi) {
      return _dichLoiFirebaseAuth(loi.code);
    } catch (loi) {
      return 'Không thể gửi email khôi phục: $loi';
    }
  }

  Future<String?> doiMatKhau({
    required String matKhauCu,
    required String matKhauMoi,
  }) async {
    User? user = _auth.currentUser;
    if (user == null || user.email == null) {
      return 'Phiên đăng nhập không hợp lệ.';
    }
    try {
      AuthCredential chungThuc = EmailAuthProvider.credential(
        email: user.email!,
        password: matKhauCu,
      );
      await user.reauthenticateWithCredential(chungThuc);
      await user.updatePassword(matKhauMoi);
      return null;
    } on FirebaseAuthException catch (loi) {
      return _dichLoiFirebaseAuth(loi.code);
    } catch (loi) {
      return 'Không thể đổi mật khẩu: $loi';
    }
  }

  Future<String?> capNhatHoSoUngVien(
    HoSoUngVien hoSoMoi, {
    String? hoTenMoi,
  }) async {
    String? uid = _auth.currentUser?.uid;
    if (!firebaseSanSang || uid == null || uid != hoSoMoi.maNguoiDung) {
      return 'Phiên đăng nhập không hợp lệ để cập nhật hồ sơ.';
    }
    String sdtSach = KiemTraDuLieu.chuanHoaSoDienThoai(hoSoMoi.soDienThoai);
    String? loiSdt = KiemTraDuLieu.kiemTraSoDienThoai(sdtSach, batBuoc: false);
    if (loiSdt != null) {
      return loiSdt;
    }
    if (hoTenMoi != null && hoTenMoi.trim().length > 120) {
      return 'Họ tên không vượt quá 120 ký tự.';
    }
    if (hoSoMoi.viTriMongMuon.length > 30) {
      return 'Chọn tối đa 30 vị trí mong muốn.';
    }
    if (hoSoMoi.kyNang.length > 50) {
      return 'Hồ sơ chỉ lưu tối đa 50 kỹ năng.';
    }
    if (hoSoMoi.kinhNghiem.trim().length > 3000 ||
        hoSoMoi.hocVan.trim().length > 2000 ||
        hoSoMoi.mucTieuNgheNghiep.trim().length > 2000) {
      return 'Nội dung hồ sơ vượt quá giới hạn ký tự cho phép.';
    }
    double luongHopLe = hoSoMoi.luongKyVong.isFinite
        ? hoSoMoi.luongKyVong.clamp(0, 1000).toDouble()
        : 0;
    HoSoUngVien banLuu = hoSoMoi.copyWith(
      soDienThoai: sdtSach,
      kinhNghiem: hoSoMoi.kinhNghiem.trim(),
      hocVan: hoSoMoi.hocVan.trim(),
      mucTieuNgheNghiep: hoSoMoi.mucTieuNgheNghiep.trim(),
      luongKyVong: luongHopLe,
    );
    try {
      await _db
          .collection('ho_so_ung_vien')
          .doc(banLuu.maNguoiDung)
          .set(banLuu.toMap(), SetOptions(merge: true));
      hoSoUngVienHienTai = banLuu;
      if (hoTenMoi != null &&
          hoTenMoi.trim().isNotEmpty &&
          nguoiDungHienTai != null) {
        String hoTenSach = hoTenMoi.trim();
        await _db
            .collection('nguoi_dung')
            .doc(banLuu.maNguoiDung)
            .update({'hoTen': hoTenSach});
        nguoiDungHienTai = nguoiDungHienTai!.copyWith(hoTen: hoTenSach);
      }
      boDemCapNhatHoSo.value++;
      return null;
    } catch (loi) {
      return 'Lỗi lưu hồ sơ ứng viên: $loi';
    }
  }

  Future<String?> themNhanhKyNangUngVien(String kyNang) async {
    HoSoUngVien? hienTai = hoSoUngVienHienTai;
    String? uid = _auth.currentUser?.uid;
    String sach = kyNang.trim();
    if (!firebaseSanSang || uid == null || hienTai == null || sach.isEmpty) {
      return 'Không thể thêm kỹ năng lúc này.';
    }
    bool daCo = hienTai.kyNang.any(
      (k) => k.trim().toLowerCase() == sach.toLowerCase(),
    );
    if (daCo) {
      return null;
    }
    if (hienTai.kyNang.length >= 50) {
      return 'Hồ sơ chỉ lưu tối đa 50 kỹ năng.';
    }
    HoSoUngVien moi = hienTai.copyWith(kyNang: [...hienTai.kyNang, sach]);
    return await capNhatHoSoUngVien(moi);
  }

  Future<String?> capNhatHoSoCongTy(
    HoSoCongTy congTyMoi, {
    String? hoTenMoi,
  }) async {
    String? uid = _auth.currentUser?.uid;
    if (!firebaseSanSang || uid == null || uid != congTyMoi.maNguoiDung) {
      return 'Phiên đăng nhập không hợp lệ để cập nhật công ty.';
    }
    String tenCtySach = congTyMoi.tenCongTy.trim();
    if (tenCtySach.isEmpty || tenCtySach.length > 200) {
      return 'Tên công ty cần từ 1 đến 200 ký tự.';
    }
    if (congTyMoi.diaChi.trim().length > 300 ||
        congTyMoi.website.trim().length > 300 ||
        congTyMoi.moTa.trim().length > 3000) {
      return 'Thông tin công ty vượt quá độ dài cho phép.';
    }
    if (hoTenMoi != null && hoTenMoi.trim().length > 120) {
      return 'Họ tên không vượt quá 120 ký tự.';
    }
    HoSoCongTy? truocDo = hoSoCongTyHienTai;
    HoSoCongTy banLuu = congTyMoi.copyWith(
      tenCongTy: tenCtySach,
      diaChi: congTyMoi.diaChi.trim(),
      website: congTyMoi.website.trim(),
      moTa: congTyMoi.moTa.trim(),
      viDo: congTyMoi.viDo.isFinite ? congTyMoi.viDo.clamp(-90, 90).toDouble() : 10.7769,
      kinhDo: congTyMoi.kinhDo.isFinite
          ? congTyMoi.kinhDo.clamp(-180, 180).toDouble()
          : 106.7009,
    );
    try {
      await _db
          .collection('ho_so_cong_ty')
          .doc(banLuu.maNguoiDung)
          .set(banLuu.toMap(), SetOptions(merge: true));
      hoSoCongTyHienTai = banLuu;
      if (hoTenMoi != null &&
          hoTenMoi.trim().isNotEmpty &&
          nguoiDungHienTai != null) {
        String hoTenSach = hoTenMoi.trim();
        await _db
            .collection('nguoi_dung')
            .doc(banLuu.maNguoiDung)
            .update({'hoTen': hoTenSach});
        nguoiDungHienTai = nguoiDungHienTai!.copyWith(hoTen: hoTenSach);
      }

      if (banLuu.tenCongTy.isNotEmpty &&
          (truocDo == null || truocDo.tenCongTy.trim() != banLuu.tenCongTy)) {
        try {
          List<DocumentReference<Map<String, dynamic>>> dsRef = [];
          QuerySnapshot<Map<String, dynamic>> viecSnap = await _db
              .collection('viec_lam')
              .where('maNhaTuyenDung', isEqualTo: uid)
              .get();
          for (QueryDocumentSnapshot<Map<String, dynamic>> doc in viecSnap.docs) {
            if ((doc.data()['tenCongTy'] ?? '').toString() != banLuu.tenCongTy) {
              dsRef.add(doc.reference);
            }
          }
          QuerySnapshot<Map<String, dynamic>> donSnap = await _db
              .collection('don_ung_tuyen')
              .where('maNhaTuyenDung', isEqualTo: uid)
              .get();
          for (QueryDocumentSnapshot<Map<String, dynamic>> doc in donSnap.docs) {
            if ((doc.data()['tenCongTy'] ?? '').toString() != banLuu.tenCongTy) {
              dsRef.add(doc.reference);
            }
          }
          for (int i = 0; i < dsRef.length; i += 400) {
            int cuoi = (i + 400 < dsRef.length) ? i + 400 : dsRef.length;
            WriteBatch lo = _db.batch();
            for (int j = i; j < cuoi; j++) {
              lo.update(dsRef[j], {'tenCongTy': banLuu.tenCongTy});
            }
            await lo.commit();
          }
        } catch (_) {}
      }
      boDemCapNhatHoSo.value++;
      return null;
    } catch (loi) {
      return 'Lỗi lưu hồ sơ công ty: $loi';
    }
  }

  Future<String?> capNhatAnhNguoiDung({
    required String urlCloud,
    required String duongDanNoiBo,
  }) async {
    NguoiDung? hienTai = nguoiDungHienTai;
    String? uid = _auth.currentUser?.uid;
    if (!firebaseSanSang || hienTai == null || uid != hienTai.maNguoiDung) {
      return 'Phiên đăng nhập không hợp lệ để cập nhật ảnh.';
    }
    try {
      NguoiDung nguoiDungMoi = hienTai.copyWith(
        anhDaiDienUrl: urlCloud.isNotEmpty ? urlCloud : hienTai.anhDaiDienUrl,
        anhDaiDienNoiBo: duongDanNoiBo,
      );
      await _db.collection('nguoi_dung').doc(hienTai.maNguoiDung).update({
        if (urlCloud.isNotEmpty) 'anhDaiDienUrl': urlCloud,
        'anhDaiDienNoiBo': duongDanNoiBo,
      });
      nguoiDungHienTai = nguoiDungMoi;

      if (hienTai.vaiTro == VaiTroNguoiDung.ungVien &&
          hoSoUngVienHienTai != null) {
        HoSoUngVien ungVienMoi = hoSoUngVienHienTai!.copyWith(
          anhDaiDienUrl: urlCloud.isNotEmpty
              ? urlCloud
              : hoSoUngVienHienTai!.anhDaiDienUrl,
          anhDaiDienNoiBo: duongDanNoiBo,
        );
        await _db
            .collection('ho_so_ung_vien')
            .doc(hienTai.maNguoiDung)
            .set(ungVienMoi.toMap(), SetOptions(merge: true));
        hoSoUngVienHienTai = ungVienMoi;
      } else if (hoSoCongTyHienTai != null) {
        HoSoCongTy congTyMoi = hoSoCongTyHienTai!.copyWith(
          logoUrl: urlCloud.isNotEmpty ? urlCloud : hoSoCongTyHienTai!.logoUrl,
          logoNoiBo: duongDanNoiBo,
        );
        await _db
            .collection('ho_so_cong_ty')
            .doc(hienTai.maNguoiDung)
            .set(congTyMoi.toMap(), SetOptions(merge: true));
        hoSoCongTyHienTai = congTyMoi;
        if (urlCloud.isNotEmpty) {
          try {
            QuerySnapshot<Map<String, dynamic>> tinDang = await _db
                .collection('viec_lam')
                .where('maNhaTuyenDung', isEqualTo: hienTai.maNguoiDung)
                .get();
            for (int i = 0; i < tinDang.docs.length; i += 400) {
              int cuoi = (i + 400 < tinDang.docs.length)
                  ? i + 400
                  : tinDang.docs.length;
              WriteBatch lo = _db.batch();
              for (int j = i; j < cuoi; j++) {
                lo.update(tinDang.docs[j].reference, {
                  'logoCongTyUrl': urlCloud,
                });
              }
              await lo.commit();
            }
          } catch (_) {}
        }
      }
      boDemCapNhatHoSo.value++;
      return null;
    } catch (loi) {
      return 'Không thể cập nhật ảnh hồ sơ: $loi';
    }
  }

  List<CvUngVien>? cvDaTai(String maUngVien) =>
      _khoLuongCv.layGiaTriHienTai('${maUngVien}_$firebaseSanSang');

  Stream<List<CvUngVien>> luongCvCuaUngVien(String maUngVien) {
    return _khoLuongCv.layLuong('${maUngVien}_$firebaseSanSang', () {
      if (!firebaseSanSang || maUngVien.isEmpty) {
        return Stream.value([]);
      }
      return _db
          .collection('cv_ung_vien')
          .where('maUngVien', isEqualTo: maUngVien)
          .snapshots()
          .map((snap) {
            List<CvUngVien> danhSach = snap.docs
                .map((doc) => CvUngVien.fromMap(doc.data()))
                .toList();
            danhSach.sort((a, b) => b.ngayTaiLen.compareTo(a.ngayTaiLen));
            return danhSach;
          });
    });
  }

  Future<List<CvUngVien>> layDanhSachCv(String maUngVien) async {
    if (!firebaseSanSang || maUngVien.isEmpty) {
      return [];
    }
    try {
      QuerySnapshot<Map<String, dynamic>> snap = await _db
          .collection('cv_ung_vien')
          .where('maUngVien', isEqualTo: maUngVien)
          .get();
      List<CvUngVien> danhSach = snap.docs
          .map((doc) => CvUngVien.fromMap(doc.data()))
          .toList();
      danhSach.sort((a, b) => b.ngayTaiLen.compareTo(a.ngayTaiLen));
      return danhSach;
    } catch (_) {
      return [];
    }
  }

  Future<String?> luuCvMoi(CvUngVien cv) async {
    String? uid = _auth.currentUser?.uid;
    if (!firebaseSanSang || uid == null || uid != cv.maUngVien) {
      return 'Không có quyền lưu CV vào tài khoản này.';
    }
    if (cv.maCv.trim().isEmpty || cv.tenCv.trim().isEmpty) {
      return 'Thông tin CV không hợp lệ.';
    }
    if (cv.kichThuocByte < 0 ||
        cv.kichThuocByte > KiemTraDuLieu.dungLuongTepToiDa) {
      return 'Dung lượng tệp CV không hợp lệ.';
    }
    CvUngVien cvHopLe = cv.copyWith(
      tenCv: KiemTraDuLieu.rutGonTenTep(cv.tenCv, toiDa: 200),
      tenTep: KiemTraDuLieu.rutGonTenTep(cv.tenTep, toiDa: 255),
    );
    try {
      if (cvHopLe.laMacDinh) {
        QuerySnapshot<Map<String, dynamic>> cu = await _db
            .collection('cv_ung_vien')
            .where('maUngVien', isEqualTo: cvHopLe.maUngVien)
            .get();
        for (int i = 0; i < cu.docs.length; i += 400) {
          int cuoi = (i + 400 < cu.docs.length) ? i + 400 : cu.docs.length;
          WriteBatch loCu = _db.batch();
          for (int j = i; j < cuoi; j++) {
            loCu.update(cu.docs[j].reference, {'laMacDinh': false});
          }
          await loCu.commit();
        }
      }
      await _db
          .collection('cv_ung_vien')
          .doc(cvHopLe.maCv)
          .set(cvHopLe.toMap());
      return null;
    } catch (loi) {
      return 'Không thể lưu CV: $loi';
    }
  }

  Future<String?> datCvMacDinh(String maUngVien, String maCv) async {
    String? uid = _auth.currentUser?.uid;
    if (!firebaseSanSang || uid == null || uid != maUngVien || maCv.isEmpty) {
      return 'Không có quyền cập nhật CV mặc định.';
    }
    try {
      QuerySnapshot<Map<String, dynamic>> snap = await _db
          .collection('cv_ung_vien')
          .where('maUngVien', isEqualTo: maUngVien)
          .get();
      if (snap.docs.isEmpty) {
        return 'Không tìm thấy danh sách CV.';
      }
      for (int i = 0; i < snap.docs.length; i += 400) {
        int cuoi = (i + 400 < snap.docs.length) ? i + 400 : snap.docs.length;
        WriteBatch lo = _db.batch();
        for (int j = i; j < cuoi; j++) {
          QueryDocumentSnapshot<Map<String, dynamic>> doc = snap.docs[j];
          lo.update(doc.reference, {'laMacDinh': doc.id == maCv});
        }
        await lo.commit();
      }
      return null;
    } catch (loi) {
      return 'Không thể đặt CV mặc định: $loi';
    }
  }

  Future<String?> xoaCv(String maCv) async {
    String? uid = _auth.currentUser?.uid;
    if (!firebaseSanSang || uid == null || maCv.trim().isEmpty) {
      return 'Không thể xóa CV lúc này.';
    }
    try {
      DocumentReference<Map<String, dynamic>> ref = _db
          .collection('cv_ung_vien')
          .doc(maCv);
      DocumentSnapshot<Map<String, dynamic>> doc = await ref.get();
      if (!doc.exists || doc.data() == null) {
        return 'CV không còn tồn tại.';
      }
      if ((doc.data()!['maUngVien'] ?? '').toString() != uid) {
        return 'Bạn không có quyền xóa CV này.';
      }
      String duongDanTaiXuong = (doc.data()?['duongDanTaiXuong'] ?? '')
          .toString();
      await ref.delete();
      if (duongDanTaiXuong.startsWith(DichVuTepVaAnh.tienToTepFirestore)) {
        String maTep = duongDanTaiXuong
            .substring(DichVuTepVaAnh.tienToTepFirestore.length)
            .trim();
        if (maTep.isNotEmpty) {
          try {
            QuerySnapshot<Map<String, dynamic>> dsDon = await _db
                .collection('don_ung_tuyen')
                .where('maUngVien', isEqualTo: uid)
                .get();
            bool dangDuocDung = dsDon.docs.any(
              (d) => d.data()['duongDanCvTaiXuong'] == duongDanTaiXuong,
            );
            if (!dangDuocDung) {
              await _db.collection('tep_cv').doc(maTep).delete();
            }
          } catch (_) {}
        }
      }
      return null;
    } catch (loi) {
      return 'Không thể xóa CV: $loi';
    }
  }

  Future<HoSoCongTy?> layHoSoCongTyTheoMa(String maNhaTuyenDung) async {
    if (!firebaseSanSang || maNhaTuyenDung.isEmpty) {
      return null;
    }
    try {
      DocumentSnapshot<Map<String, dynamic>> doc = await _db
          .collection('ho_so_cong_ty')
          .doc(maNhaTuyenDung)
          .get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return HoSoCongTy.fromMap(doc.data()!);
    } catch (_) {
      return null;
    }
  }

  Future<NguoiDung?> layNguoiDungTheoMa(String maNguoiDung) async {
    if (!firebaseSanSang || maNguoiDung.isEmpty) {
      return null;
    }
    try {
      DocumentSnapshot<Map<String, dynamic>> doc = await _db
          .collection('nguoi_dung')
          .doc(maNguoiDung)
          .get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return NguoiDung.fromMap(doc.data()!);
    } catch (_) {
      return null;
    }
  }

  Future<void> dangXuat() async {
    for (final VoidCallback hamDonDep in List.of(_langNgheDangXuat)) {
      hamDonDep();
    }
    _khoLuongCv.datLaiTatCa();
    DichVuAiCv.xoaBoNhoTam();
    KenhDangNhap? kenhCu = nguoiDungHienTai?.kenhDangNhap;
    nguoiDungHienTai = null;
    hoSoUngVienHienTai = null;
    hoSoCongTyHienTai = null;
    boDemCapNhatHoSo.value++;
    if (firebaseSanSang) {
      if (_daKhoiTaoGoogle || kenhCu == KenhDangNhap.google) {
        try {
          await _baoDamKhoiTaoGoogle();
          await GoogleSignIn.instance.signOut();
        } catch (_) {}
      }
      await _auth.signOut();
    }
  }

  Future<void> taoDuLieuMauNeuTrong() async {
    try {
      await DichVuKhoiPhucFirebase.instance.khoiPhucDuLieuLenFirebase(
        ghiDe: false,
      );
    } catch (_) {}
  }

  String _dichLoiGoogleSignIn(GoogleSignInException loi) {
    switch (loi.code) {
      case GoogleSignInExceptionCode.canceled:
        return 'Bạn đã hủy đăng nhập Google.';
      case GoogleSignInExceptionCode.interrupted:
        return 'Quá trình đăng nhập Google bị gián đoạn. Vui lòng thử lại.';
      case GoogleSignInExceptionCode.clientConfigurationError:
        return 'Cấu hình Google OAuth chưa hợp lệ trong google-services.json.';
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Thiết bị thiếu Google Play Services hoặc chưa đăng nhập tài khoản Google.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Không mở được giao diện chọn tài khoản Google.';
      case GoogleSignInExceptionCode.userMismatch:
        return 'Tài khoản Google được chọn không khớp phiên hiện tại.';
      case GoogleSignInExceptionCode.unknownError:
        return loi.description?.isNotEmpty == true
            ? 'Đăng nhập Google thất bại: ${loi.description}'
            : 'Đăng nhập Google thất bại.';
    }
  }

  String _dichLoiFirebaseAuth(String maLoi) {
    switch (maLoi) {
      case 'invalid-email':
        return 'Địa chỉ email không hợp lệ.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email hoặc mật khẩu không chính xác.';
      case 'email-already-in-use':
        return 'Email này đã được đăng ký tài khoản.';
      case 'weak-password':
        return 'Mật khẩu quá yếu, cần ít nhất 6 ký tự.';
      case 'operation-not-allowed':
        return 'Phương thức đăng nhập này chưa được bật trên Firebase Console.';
      case 'network-request-failed':
        return 'Không có kết nối mạng. Vui lòng thử lại.';
      case 'too-many-requests':
        return 'Bạn thao tác quá nhiều lần. Vui lòng đợi ít phút.';
      case 'web-context-canceled':
      case 'canceled':
        return 'Bạn đã hủy quá trình đăng nhập.';
      case 'account-exists-with-different-credential':
        return 'Email đã tồn tại với phương thức đăng nhập khác.';
      default:
        return 'Xác thực thất bại ($maLoi).';
    }
  }
}
