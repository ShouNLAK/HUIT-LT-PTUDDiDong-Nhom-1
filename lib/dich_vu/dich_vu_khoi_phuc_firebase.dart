import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path_lib;
import 'package:path_provider/path_provider.dart';
import '../tien_ich/hang_so.dart';

class DichVuKhoiPhucFirebase {
  DichVuKhoiPhucFirebase._();
  static final DichVuKhoiPhucFirebase instance = DichVuKhoiPhucFirebase._();

  static const String duongDanTepKhoiPhuc =
      'assets/du_lieu_khoi_phuc_firebase.json';

  final Map<String, String> _logoCongTyMau = {};

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  String layLogoCongTyMau(String maCongTy) => _logoCongTyMau[maCongTy] ?? '';

  String chonLogoCongTy(dynamic maCongTy, dynamic logoHienTai) {
    String ma = (maCongTy ?? '').toString();
    String logo = (logoHienTai ?? '').toString().trim();
    String logoMau = layLogoCongTyMau(ma);
    if (ma.startsWith('cong_ty_mau_') && logoMau.isNotEmpty) {
      return logoMau;
    }
    return logo.isNotEmpty ? logo : logoMau;
  }

  Future<Map<String, dynamic>> docTepKhoiPhucMacDinh() async {
    String noiDung = await rootBundle.loadString(duongDanTepKhoiPhuc);
    dynamic giaiMa = jsonDecode(noiDung);
    if (giaiMa is Map<String, dynamic>) {
      dynamic dsCongTy = giaiMa['hoSoCongTy'];
      if (dsCongTy is List) {
        for (dynamic muc in dsCongTy) {
          if (muc is Map<String, dynamic>) {
            String ma = (muc['maNguoiDung'] ?? '').toString();
            String logo = (muc['logoUrl'] ?? '').toString();
            if (ma.isNotEmpty && logo.isNotEmpty) {
              _logoCongTyMau[ma] = logo;
            }
          }
        }
      }
      return giaiMa;
    }
    return {};
  }

  Future<void> dongBoCauHinhTuFirebase({required bool firebaseSanSang}) async {
    try {
      Map<String, dynamic> banSaoMacDinh = await docTepKhoiPhucMacDinh();
      dynamic cauHinhMacDinh = banSaoMacDinh['cauHinhDanhMuc'];

      if (firebaseSanSang) {
        DocumentReference<Map<String, dynamic>> ref = _db
            .collection('cau_hinh_he_thong')
            .doc('danh_muc');
        DocumentSnapshot<Map<String, dynamic>> snap = await ref.get();
        if (snap.exists && snap.data() != null && snap.data()!.isNotEmpty) {
          DuLieuHangSo.capNhatTuFirebase(snap.data()!);
          return;
        }
        if (cauHinhMacDinh is Map<String, dynamic>) {
          DuLieuHangSo.capNhatTuFirebase(cauHinhMacDinh);
          try {
            await ref.set(cauHinhMacDinh);
          } catch (_) {}
          return;
        }
      }

      if (cauHinhMacDinh is Map<String, dynamic>) {
        DuLieuHangSo.capNhatTuFirebase(cauHinhMacDinh);
      }
    } catch (_) {}
  }

  Future<String> khoiPhucDuLieuLenFirebase({bool ghiDe = false}) async {
    if (FirebaseAuth.instance.currentUser == null) {
      return 'Vui lòng đăng nhập trước khi đồng bộ dữ liệu lên Firebase.';
    }
    Map<String, dynamic> duLieu = await docTepKhoiPhucMacDinh();
    if (duLieu.isEmpty) {
      throw Exception('Không đọc được dữ liệu từ $duongDanTepKhoiPhuc');
    }

    try {
      List<WriteBatch> danhSachLo = [_db.batch()];
      int demTrongLo = 0;
      int soBanGhi = 0;

      void themVaoLo(void Function(WriteBatch lo) hanhDong) {
        if (demTrongLo >= 400) {
          danhSachLo.add(_db.batch());
          demTrongLo = 0;
        }
        hanhDong(danhSachLo.last);
        demTrongLo++;
        soBanGhi++;
      }

      dynamic cauHinh = duLieu['cauHinhDanhMuc'];
      if (cauHinh is Map<String, dynamic>) {
        DocumentReference<Map<String, dynamic>> cauHinhRef = _db
            .collection('cau_hinh_he_thong')
            .doc('danh_muc');
        if (ghiDe) {
          themVaoLo((lo) => lo.set(cauHinhRef, cauHinh));
        } else {
          DocumentSnapshot<Map<String, dynamic>> cauHinhSnap = await cauHinhRef
              .get();
          if (!cauHinhSnap.exists) {
            themVaoLo((lo) => lo.set(cauHinhRef, cauHinh));
          }
        }
        DuLieuHangSo.capNhatTuFirebase(cauHinh);
      }

      dynamic dsCongTy = duLieu['hoSoCongTy'];
      if (dsCongTy is List) {
        for (dynamic muc in dsCongTy) {
          if (muc is Map<String, dynamic>) {
            String ma = (muc['maNguoiDung'] ?? '').toString();
            if (ma.isEmpty) continue;
            DocumentReference<Map<String, dynamic>> ref = _db
                .collection('ho_so_cong_ty')
                .doc(ma);
            if (ghiDe) {
              themVaoLo((lo) => lo.set(ref, muc));
            } else {
              DocumentSnapshot<Map<String, dynamic>> kiemTra = await ref.get();
              if (!kiemTra.exists) {
                themVaoLo((lo) => lo.set(ref, muc));
              } else {
                String logoHienTai = (kiemTra.data()?['logoUrl'] ?? '')
                    .toString();
                String logoMoi = (muc['logoUrl'] ?? '').toString();
                if (logoMoi.isNotEmpty && logoHienTai != logoMoi) {
                  themVaoLo((lo) => lo.update(ref, {'logoUrl': logoMoi}));
                }
              }
            }
          }
        }
      }

      dynamic dsViec = duLieu['viecLam'];
      DateTime bayGio = DateTime.now();
      if (dsViec is List) {
        for (dynamic muc in dsViec) {
          if (muc is Map<String, dynamic>) {
            String ma = (muc['maViecLam'] ?? '').toString();
            if (ma.isEmpty) continue;
            Map<String, dynamic> banLuu = Map<String, dynamic>.from(muc);
            int hanSauNgay = (banLuu.remove('hanNopSauNgay') is num)
                ? (muc['hanNopSauNgay'] as num).toInt()
                : 35;
            int taoTruGio = (banLuu.remove('ngayTaoTruGio') is num)
                ? (muc['ngayTaoTruGio'] as num).toInt()
                : 12;
            banLuu['hanNop'] ??= bayGio
                .add(Duration(days: hanSauNgay))
                .toIso8601String();
            banLuu['ngayTao'] ??= bayGio
                .subtract(Duration(hours: taoTruGio))
                .toIso8601String();

            DocumentReference<Map<String, dynamic>> ref = _db
                .collection('viec_lam')
                .doc(ma);
            if (ghiDe) {
              themVaoLo((lo) => lo.set(ref, banLuu));
            } else {
              DocumentSnapshot<Map<String, dynamic>> kiemTra = await ref.get();
              if (!kiemTra.exists) {
                themVaoLo((lo) => lo.set(ref, banLuu));
              } else {
                String logoHienTai = (kiemTra.data()?['logoCongTyUrl'] ?? '')
                    .toString();
                String logoMoi = (banLuu['logoCongTyUrl'] ?? '').toString();
                if (logoMoi.isNotEmpty && logoHienTai != logoMoi) {
                  themVaoLo(
                    (lo) => lo.update(ref, {'logoCongTyUrl': logoMoi}),
                  );
                }
              }
            }
          }
        }
      }

      if (soBanGhi == 0) {
        return 'Dữ liệu Cloud Firestore đã đầy đủ, chưa cần khôi phục thêm.';
      }
      for (WriteBatch lo in danhSachLo) {
        await lo.commit();
      }
      return 'Đã khôi phục đồng bộ $soBanGhi mục dữ liệu lên Cloud Firestore.';
    } on FirebaseException catch (loi) {
      if (loi.code == 'permission-denied') {
        return 'Quy tắc Production bảo vệ dữ liệu mẫu hiện có: bạn chỉ có thể bổ sung mục chưa tồn tại từ ứng dụng hoặc khôi phục ghi đè trên Firebase Console.';
      }
      return 'Lỗi đồng bộ Cloud Firestore (${loi.code}): ${loi.message ?? ''}';
    }
  }

  Future<String> xuatBanSaoLuuRaMay() async {
    DocumentSnapshot<Map<String, dynamic>> cauHinhSnap = await _db
        .collection('cau_hinh_he_thong')
        .doc('danh_muc')
        .get();
    QuerySnapshot<Map<String, dynamic>> congTySnap = await _db
        .collection('ho_so_cong_ty')
        .get();
    QuerySnapshot<Map<String, dynamic>> viecSnap = await _db
        .collection('viec_lam')
        .get();

    Map<String, dynamic> banSao = {
      'ngaySaoLuu': DateTime.now().toIso8601String(),
      'cauHinhDanhMuc': cauHinhSnap.data() ?? {},
      'hoSoCongTy': congTySnap.docs.map((d) => d.data()).toList(),
      'viecLam': viecSnap.docs.map((d) => d.data()).toList(),
    };

    Directory thuMuc = await getApplicationDocumentsDirectory();
    String tenTep =
        'sao_luu_firebase_${DateTime.now().millisecondsSinceEpoch}.json';
    File tep = File(path_lib.join(thuMuc.path, tenTep));
    await tep.writeAsString(const JsonEncoder.withIndent('  ').convert(banSao));
    return tep.path;
  }
}
