import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../dich_vu/dich_vu_ban_do.dart';
import '../dich_vu/dich_vu_sql_noi_bo.dart';
import '../mo_hinh/bo_loc_viec_lam.dart';
import '../mo_hinh/ho_so_ung_vien.dart';
import '../mo_hinh/viec_lam.dart';
import '../nghiep_vu/quy_tac_tuyen_dung.dart';
import '../tien_ich/dinh_dang.dart';
import '../tien_ich/luong_du_lieu.dart';
import 'dieu_khien_xac_thuc.dart';

class KetQuaPhanTichPhuHop {
  final int phanTram;
  final List<String> kyNangKhop;
  final List<String> kyNangThieu;
  final bool khopViTri;
  final bool khopDiaDiem;
  final bool khopLuong;
  final String lyDoTomTat;

  const KetQuaPhanTichPhuHop({
    required this.phanTram,
    this.kyNangKhop = const [],
    this.kyNangThieu = const [],
    this.khopViTri = false,
    this.khopDiaDiem = false,
    this.khopLuong = false,
    this.lyDoTomTat = '',
  });
}

class DieuKhienViecLam {
  DieuKhienViecLam._() {
    DieuKhienXacThuc.dangKyDonDepKhiDangXuat(datLaiBoDemLuong);
  }
  static final DieuKhienViecLam instance = DieuKhienViecLam._();

  final KhoLuongTheoKhoa<String, List<ViecLam>> _khoLuongTatCaViec =
      KhoLuongTheoKhoa();
  final KhoLuongTheoKhoa<String, List<ViecLam>> _khoLuongViecNtd =
      KhoLuongTheoKhoa();
  final KhoLuongTheoKhoa<String, Set<String>> _khoLuongDaLuu =
      KhoLuongTheoKhoa();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  String _khoaTheoNguoiDung(String ma) =>
      '${ma}_${DieuKhienXacThuc.firebaseSanSang}';

  void datLaiBoDemLuong() {
    _khoLuongTatCaViec.datLaiTatCa();
    _khoLuongViecNtd.datLaiTatCa();
    _khoLuongDaLuu.datLaiTatCa();
  }

  List<ViecLam>? get danhSachViecDaTai =>
      _khoLuongTatCaViec.layGiaTriHienTai(_khoaTheoNguoiDung('tat_ca'));

  List<ViecLam>? viecTheoNhaTuyenDungDaTai(String maNhaTuyenDung) =>
      _khoLuongViecNtd.layGiaTriHienTai(_khoaTheoNguoiDung(maNhaTuyenDung));

  Set<String>? maViecDaLuuDaTai(String maUngVien) =>
      _khoLuongDaLuu.layGiaTriHienTai(_khoaTheoNguoiDung(maUngVien));

  Stream<List<ViecLam>> luongTatCaViecLam() {
    return _khoLuongTatCaViec.layLuong(_khoaTheoNguoiDung('tat_ca'), () {
      if (!DieuKhienXacThuc.firebaseSanSang) {
        return Stream.value([]);
      }
      return _db.collection('viec_lam').snapshots().map((snap) {
        List<ViecLam> danhSach = snap.docs
            .map((doc) => ViecLam.fromMap(doc.data()))
            .toList();
        danhSach.sort((a, b) => b.ngayTao.compareTo(a.ngayTao));
        return danhSach;
      });
    });
  }

  Stream<List<ViecLam>> luongViecTheoNhaTuyenDung(String maNhaTuyenDung) {
    return _khoLuongViecNtd.layLuong(_khoaTheoNguoiDung(maNhaTuyenDung), () {
      if (!DieuKhienXacThuc.firebaseSanSang || maNhaTuyenDung.isEmpty) {
        return Stream.value([]);
      }
      return _db
          .collection('viec_lam')
          .where('maNhaTuyenDung', isEqualTo: maNhaTuyenDung)
          .snapshots()
          .map((snap) {
            List<ViecLam> danhSach = snap.docs
                .map((doc) => ViecLam.fromMap(doc.data()))
                .toList();
            danhSach.sort((a, b) => b.ngayTao.compareTo(a.ngayTao));
            return danhSach;
          });
    });
  }

  Stream<Set<String>> luongMaViecDaLuu(String maUngVien) {
    return _khoLuongDaLuu.layLuong(_khoaTheoNguoiDung(maUngVien), () {
      if (!DieuKhienXacThuc.firebaseSanSang || maUngVien.isEmpty) {
        return Stream.value(<String>{});
      }
      return _db
          .collection('viec_da_luu')
          .where('maUngVien', isEqualTo: maUngVien)
          .snapshots()
          .map((snap) {
            return snap.docs
                .map((doc) => (doc.data()['maViecLam'] ?? '').toString())
                .where((ma) => ma.isNotEmpty)
                .toSet();
          });
    });
  }

  Future<bool?> chuyenTrangThaiLuuViec({
    required String maUngVien,
    required String maViecLam,
    required bool dangLuu,
  }) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang ||
        uid == null ||
        uid != maUngVien ||
        maViecLam.trim().isEmpty) {
      return null;
    }
    String maTaiLieu = '${maUngVien}_$maViecLam';
    try {
      if (dangLuu) {
        await _db.collection('viec_da_luu').doc(maTaiLieu).delete();
        return false;
      } else {
        await _db.collection('viec_da_luu').doc(maTaiLieu).set({
          'maUngVien': maUngVien,
          'maViecLam': maViecLam,
          'ngayLuu': DateTime.now().toIso8601String(),
        });
        return true;
      }
    } catch (_) {
      return null;
    }
  }

  Future<String?> luuViecLam(ViecLam viec) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang ||
        uid == null ||
        uid != viec.maNhaTuyenDung) {
      return 'Bạn không có quyền đăng hoặc sửa tin tuyển dụng này.';
    }
    if (viec.maViecLam.trim().isEmpty ||
        viec.tieuDe.trim().length < 4 ||
        viec.tieuDe.trim().length > 200 ||
        viec.tenCongTy.trim().isEmpty ||
        viec.tenCongTy.trim().length > 200 ||
        viec.diaChiCuThe.trim().length > 300 ||
        viec.moTa.trim().length < 10 ||
        viec.moTa.trim().length > 5000 ||
        viec.yeuCau.trim().length < 5 ||
        viec.yeuCau.trim().length > 5000 ||
        viec.phucLoi.trim().length > 3000) {
      return 'Thông tin tin tuyển dụng chưa hợp lệ hoặc vượt quá giới hạn ký tự.';
    }
    if (viec.soLuongTuyen < 1 ||
        viec.soLuongTuyen > QuyTacTuyenDung.soLuongTuyenToiDa) {
      return 'Số lượng cần tuyển phải từ 1 đến ${QuyTacTuyenDung.soLuongTuyenToiDa}.';
    }
    if (viec.kyNangYeuCau.length > 30) {
      return 'Chọn tối đa 30 kỹ năng yêu cầu cho mỗi tin.';
    }
    if (!viec.luongToiThieu.isFinite ||
        !viec.luongToiDa.isFinite ||
        viec.luongToiThieu < 0 ||
        viec.luongToiDa > 1000 ||
        viec.luongToiDa < viec.luongToiThieu) {
      return 'Khoảng lương không hợp lệ (0 - 1000 triệu VNĐ).';
    }
    if (!viec.viDo.isFinite ||
        !viec.kinhDo.isFinite ||
        viec.viDo < -90 ||
        viec.viDo > 90 ||
        viec.kinhDo < -180 ||
        viec.kinhDo > 180) {
      return 'Tọa độ vị trí làm việc không hợp lệ.';
    }
    try {
      DocumentReference<Map<String, dynamic>> ref = _db
          .collection('viec_lam')
          .doc(viec.maViecLam);
      DocumentSnapshot<Map<String, dynamic>> tonTai = await ref.get();
      if (tonTai.exists && tonTai.data() != null) {
        if ((tonTai.data()!['maNhaTuyenDung'] ?? '').toString() != uid) {
          return 'Bạn không phải chủ sở hữu tin tuyển dụng này.';
        }
        String? loiSoLuong = QuyTacTuyenDung.kiemTraSoLuongTuyen(
          '${viec.soLuongTuyen}',
          daTuyen: ViecLam.fromMap(tonTai.data()!).soLuongDaTuyen,
        );
        if (loiSoLuong != null) {
          return loiSoLuong;
        }
        Map<String, dynamic> capNhat = viec.toMap()
          ..remove('maViecLam')
          ..remove('maNhaTuyenDung')
          ..remove('ngayTao')
          ..remove('soLuongUngVien')
          ..remove('soLuongDaTuyen');
        await ref.update(capNhat);
      } else {
        await ref.set(
          viec.copyWith(soLuongUngVien: 0, soLuongDaTuyen: 0).toMap(),
        );
      }
      return null;
    } catch (loi) {
      return 'Không thể lưu tin tuyển dụng: $loi';
    }
  }

  String? _loiMoLaiTinDaDu(ViecLam viec) => viec.daTuyenDu
      ? 'Tin đã tuyển đủ ${viec.soLuongTuyen} người. Hãy tăng số lượng cần tuyển để nhận thêm hồ sơ.'
      : null;

  Future<String?> doiTrangThaiViecLam(
    String maViecLam,
    TrangThaiViecLam trangThaiMoi,
  ) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang ||
        uid == null ||
        maViecLam.trim().isEmpty) {
      return 'Không thể cập nhật trạng thái tin lúc này.';
    }
    try {
      DocumentReference<Map<String, dynamic>> ref = _db
          .collection('viec_lam')
          .doc(maViecLam);
      DocumentSnapshot<Map<String, dynamic>> snap = await ref.get();
      if (!snap.exists || snap.data() == null) {
        return 'Tin tuyển dụng không còn tồn tại.';
      }
      if ((snap.data()!['maNhaTuyenDung'] ?? '').toString() != uid) {
        return 'Bạn không có quyền đổi trạng thái tin này.';
      }
      if (trangThaiMoi == TrangThaiViecLam.dangMo) {
        ViecLam viec = ViecLam.fromMap(snap.data()!);
        if (viec.daHetHan) {
          return 'Tin đã hết hạn nộp hồ sơ. Vui lòng gia hạn hoặc chỉnh sửa hạn nộp trước khi mở lại.';
        }
        String? loi = _loiMoLaiTinDaDu(viec);
        if (loi != null) {
          return loi;
        }
      }
      await ref.update({'trangThai': trangThaiMoi.ma});
      return null;
    } catch (loi) {
      return 'Không thể cập nhật trạng thái tin: $loi';
    }
  }

  Future<String?> giaHanViecLam(String maViecLam, {int soNgay = 15}) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang ||
        uid == null ||
        maViecLam.trim().isEmpty) {
      return 'Không thể gia hạn tin tuyển dụng lúc này.';
    }
    try {
      DocumentReference<Map<String, dynamic>> ref = _db
          .collection('viec_lam')
          .doc(maViecLam);
      DocumentSnapshot<Map<String, dynamic>> snap = await ref.get();
      if (!snap.exists || snap.data() == null) {
        return 'Tin tuyển dụng không tồn tại.';
      }
      if ((snap.data()!['maNhaTuyenDung'] ?? '').toString() != uid) {
        return 'Bạn không có quyền gia hạn tin này.';
      }
      ViecLam viec = ViecLam.fromMap(snap.data()!);
      String? loiDaDu = _loiMoLaiTinDaDu(viec);
      if (loiDaDu != null) {
        return loiDaDu;
      }
      DateTime bayGio = DateTime.now();
      DateTime mocGoc = viec.hanNop.isAfter(bayGio) ? viec.hanNop : bayGio;
      DateTime hanMoi = mocGoc.add(Duration(days: soNgay));
      await ref.update({
        'hanNop': hanMoi.toIso8601String(),
        'trangThai': TrangThaiViecLam.dangMo.ma,
      });
      return null;
    } catch (loi) {
      return 'Không thể gia hạn tin tuyển dụng: $loi';
    }
  }

  Future<String?> xoaViecLam(
    String maViecLam, {
    bool xacNhanXoaNeuCoDon = false,
  }) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang ||
        uid == null ||
        maViecLam.trim().isEmpty) {
      return 'Không thể xóa tin tuyển dụng lúc này.';
    }
    try {
      DocumentReference<Map<String, dynamic>> ref = _db
          .collection('viec_lam')
          .doc(maViecLam);
      DocumentSnapshot<Map<String, dynamic>> snap = await ref.get();
      if (!snap.exists || snap.data() == null) {
        return 'Tin tuyển dụng không tồn tại.';
      }
      if ((snap.data()!['maNhaTuyenDung'] ?? '').toString() != uid) {
        return 'Bạn không có quyền xóa tin tuyển dụng này.';
      }

      QuerySnapshot<Map<String, dynamic>> donSnap = await _db
          .collection('don_ung_tuyen')
          .where('maNhaTuyenDung', isEqualTo: uid)
          .get();
      List<String> trangThaiCacDon = donSnap.docs
          .where((d) => (d.data()['maViecLam'] ?? '').toString() == maViecLam)
          .map((d) => (d.data()['trangThai'] ?? '').toString())
          .toList();
      int soDangMoi = trangThaiCacDon.where((tt) => tt == 'trung_tuyen').length;
      if (soDangMoi > 0) {
        return 'Còn $soDangMoi ứng viên chờ trả lời lời mời nhận việc nên chưa xóa được tin. Hãy chọn "Đóng tuyển dụng".';
      }
      int soDonDangHoatDong = trangThaiCacDon
          .where((tt) => tt == 'da_nop' || tt == 'phong_van')
          .length;
      if (soDonDangHoatDong > 0 && !xacNhanXoaNeuCoDon) {
        return 'Tin đang có $soDonDangHoatDong đơn chờ xử lý/phỏng vấn. Bạn nên chọn "Đóng tin" để giữ lịch sử cho ứng viên, hoặc xác nhận xóa nếu thực sự cần.';
      }

      try {
        QuerySnapshot<Map<String, dynamic>> daLuuSnap = await _db
            .collection('viec_da_luu')
            .where('maViecLam', isEqualTo: maViecLam)
            .get();
        for (int i = 0; i < daLuuSnap.docs.length; i += 400) {
          int cuoi = (i + 400 < daLuuSnap.docs.length)
              ? i + 400
              : daLuuSnap.docs.length;
          WriteBatch lo = _db.batch();
          for (int j = i; j < cuoi; j++) {
            lo.delete(daLuuSnap.docs[j].reference);
          }
          await lo.commit();
        }
      } catch (_) {}

      await ref.delete();
      await DichVuSqlNoiBo.instance.xoaViecDaXemTheoMa(maViecLam);
      return null;
    } catch (loi) {
      return 'Không thể xóa tin tuyển dụng: $loi';
    }
  }

  List<ViecLam> locVaSapXepViecLam({
    required List<ViecLam> danhSachGoc,
    String tuKhoa = '',
    required BoLocViecLam boLoc,
    bool chiLayDangNhanHoSo = true,
    double? viDoNguoiDung,
    double? kinhDoNguoiDung,
  }) {
    String tuKhoaSach = DinhDang.chuanHoaChuoiTimKiem(tuKhoa);
    DateTime bayGio = DateTime.now();
    List<ViecLam> ketQua = danhSachGoc.where((viec) {
      if (chiLayDangNhanHoSo && !viec.dangNhanHoSo) {
        return false;
      }
      if (tuKhoaSach.isNotEmpty) {
        String noiDung = DinhDang.chuanHoaChuoiTimKiem(
          '${viec.tieuDe} ${viec.tenCongTy} ${viec.diaDiem} ${viec.nganhNghe} ${viec.kyNangYeuCau.join(' ')}',
        );
        if (!noiDung.contains(tuKhoaSach)) {
          return false;
        }
      }
      if (!DinhDang.laTatCa(boLoc.diaDiem) &&
          !DinhDang.chuanHoaChuoiTimKiem(
            viec.diaDiem,
          ).contains(DinhDang.chuanHoaChuoiTimKiem(boLoc.diaDiem))) {
        return false;
      }
      if (!DinhDang.laTatCa(boLoc.nganhNghe) &&
          DinhDang.chuanHoaChuoiTimKiem(viec.nganhNghe) !=
              DinhDang.chuanHoaChuoiTimKiem(boLoc.nganhNghe)) {
        return false;
      }
      if (!DinhDang.laTatCa(boLoc.hinhThucLamViec) &&
          DinhDang.chuanHoaChuoiTimKiem(viec.hinhThucLamViec) !=
              DinhDang.chuanHoaChuoiTimKiem(boLoc.hinhThucLamViec)) {
        return false;
      }
      if (!DinhDang.laTatCa(boLoc.capBac) &&
          DinhDang.chuanHoaChuoiTimKiem(viec.capBac) !=
              DinhDang.chuanHoaChuoiTimKiem(boLoc.capBac)) {
        return false;
      }
      if (boLoc.luongToiThieu > 0) {
        if (viec.laLuongThoaThuan) {
          if (!boLoc.baoGomLuongThoaThuan) {
            return false;
          }
        } else if (viec.luongThamChieuSapXep < boLoc.luongToiThieu) {
          return false;
        }
      } else if (!boLoc.baoGomLuongThoaThuan && viec.laLuongThoaThuan) {
        return false;
      }
      if (boLoc.khoangThoiGianDang == '24h' &&
          bayGio.difference(viec.ngayTao).inHours > 24) {
        return false;
      } else if (boLoc.khoangThoiGianDang == '7_ngay' &&
          bayGio.difference(viec.ngayTao).inDays > 7) {
        return false;
      } else if (boLoc.khoangThoiGianDang == 'sap_het_han' &&
          !viec.sapHetHan) {
        return false;
      }
      if (boLoc.banKinhKm > 0 &&
          viDoNguoiDung != null &&
          kinhDoNguoiDung != null) {
        double khoangCachKm = DichVuBanDo.tinhKhoangCachToaDoKm(
          viDoNguoiDung,
          kinhDoNguoiDung,
          viec.viDo,
          viec.kinhDo,
        );
        if (khoangCachKm > boLoc.banKinhKm) {
          return false;
        }
      }
      return true;
    }).toList();

    switch (boLoc.kieuSapXep) {
      case KieuSapXepViec.luongCaoNhat:
        ketQua.sort(
          (a, b) => b.luongThamChieuSapXep.compareTo(a.luongThamChieuSapXep),
        );
      case KieuSapXepViec.nhieuUngVien:
        ketQua.sort((a, b) => b.soLuongUngVien.compareTo(a.soLuongUngVien));
      case KieuSapXepViec.moiNhat:
        ketQua.sort((a, b) => b.ngayTao.compareTo(a.ngayTao));
    }
    return ketQua;
  }

  KetQuaPhanTichPhuHop phanTichMucDoPhuHop(ViecLam viec, HoSoUngVien? hoSo) {
    if (hoSo == null || !viec.dangNhanHoSo) {
      return const KetQuaPhanTichPhuHop(phanTram: 0);
    }

    double diemViTri = 0;
    bool khopViTri = false;
    String tieuDeSach = DinhDang.chuanHoaChuoiTimKiem(
      '${viec.tieuDe} ${viec.nganhNghe} ${viec.capBac}',
    );
    for (String viTri in hoSo.viTriMongMuon) {
      String viTriSach = DinhDang.chuanHoaChuoiTimKiem(viTri);
      if (viTriSach.isEmpty) continue;
      if (tieuDeSach.contains(viTriSach)) {
        diemViTri = 35;
        khopViTri = true;
        break;
      }
      List<String> tu = viTriSach
          .split(RegExp(r'\s+'))
          .where((e) => e.length >= 2)
          .toList();
      if (tu.isNotEmpty) {
        int soTuKhop = tu.where((k) => tieuDeSach.contains(k)).length;
        if (soTuKhop > 0) {
          double tam = 15 + (soTuKhop / tu.length) * 18;
          if (tam > diemViTri) {
            diemViTri = tam;
            khopViTri = true;
          }
        }
      }
    }

    List<String> kyNangKhop = [];
    List<String> kyNangThieu = [];
    List<String> knUngVienSach = hoSo.kyNang
        .map(DinhDang.chuanHoaChuoiTimKiem)
        .where((e) => e.isNotEmpty)
        .toList();

    for (String yeuCauKn in viec.kyNangYeuCau) {
      String ySach = DinhDang.chuanHoaChuoiTimKiem(yeuCauKn);
      bool daCo = knUngVienSach.any(
        (u) => u == ySach || u.contains(ySach) || ySach.contains(u),
      );
      if (daCo) {
        kyNangKhop.add(yeuCauKn);
      } else {
        kyNangThieu.add(yeuCauKn);
      }
    }

    double diemKyNang = 0;
    if (viec.kyNangYeuCau.isNotEmpty) {
      diemKyNang = (kyNangKhop.length / viec.kyNangYeuCau.length) * 40;
    } else if (knUngVienSach.isNotEmpty) {
      String yeuCauVanBan = DinhDang.chuanHoaChuoiTimKiem(viec.yeuCau);
      int dem = knUngVienSach.where((u) => yeuCauVanBan.contains(u)).length;
      diemKyNang = (dem > 0 ? 32 : 18).toDouble();
    }

    double diemDiaDiem = 0;
    bool khopDiaDiem = false;
    String diaDiemSach = DinhDang.chuanHoaChuoiTimKiem(viec.diaDiem);
    String diaDiemUvSach = DinhDang.chuanHoaChuoiTimKiem(hoSo.diaDiemMongMuon);
    if (diaDiemSach.contains('lam tu xa') ||
        (diaDiemUvSach.isNotEmpty && diaDiemSach.contains(diaDiemUvSach))) {
      diemDiaDiem = 15;
      khopDiaDiem = true;
    } else if (diaDiemUvSach.isEmpty || diaDiemUvSach == 'tat ca') {
      diemDiaDiem = 10;
      khopDiaDiem = true;
    }

    double diemLuong = 0;
    bool khopLuong = false;
    if (hoSo.luongKyVong <= 0 || viec.laLuongThoaThuan) {
      diemLuong = 10;
      khopLuong = true;
    } else if (viec.luongThamChieuSapXep >= hoSo.luongKyVong) {
      diemLuong = 10;
      khopLuong = true;
    } else if (viec.luongThamChieuSapXep >= hoSo.luongKyVong * 0.8) {
      diemLuong = 5;
      khopLuong = true;
    }

    int tongPhanTram = (diemViTri + diemKyNang + diemDiaDiem + diemLuong)
        .round()
        .clamp(0, 100);

    List<String> lyDo = [];
    if (khopViTri) lyDo.add('Đúng định hướng');
    if (kyNangKhop.isNotEmpty) {
      lyDo.add('Khớp ${kyNangKhop.length}/${viec.kyNangYeuCau.isEmpty ? kyNangKhop.length : viec.kyNangYeuCau.length} kỹ năng');
    }
    if (khopDiaDiem) lyDo.add('Phù hợp khu vực');

    return KetQuaPhanTichPhuHop(
      phanTram: tongPhanTram,
      kyNangKhop: kyNangKhop,
      kyNangThieu: kyNangThieu,
      khopViTri: khopViTri,
      khopDiaDiem: khopDiaDiem,
      khopLuong: khopLuong,
      lyDoTomTat: lyDo.join(' • '),
    );
  }

  int tinhDiemPhuHop(ViecLam viec, HoSoUngVien? hoSo) {
    return phanTichMucDoPhuHop(viec, hoSo).phanTram;
  }

  List<ViecLam> goiYViecLamPhuHop(List<ViecLam> tatCa, HoSoUngVien? hoSo) {
    List<ViecLam> dangMo = tatCa.where((v) => v.dangNhanHoSo).toList();
    if (hoSo == null ||
        (hoSo.viTriMongMuon.isEmpty && hoSo.kyNang.isEmpty)) {
      return dangMo.take(6).toList();
    }
    List<MapEntry<ViecLam, int>> chamDiem = dangMo
        .map((v) => MapEntry(v, tinhDiemPhuHop(v, hoSo)))
        .where((e) => e.value > 0)
        .toList();
    chamDiem.sort((a, b) => b.value.compareTo(a.value));
    if (chamDiem.isEmpty) {
      return dangMo.take(6).toList();
    }
    return chamDiem.map((e) => e.key).take(8).toList();
  }
}
