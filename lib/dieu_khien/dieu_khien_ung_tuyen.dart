import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart' as path_lib;
import 'package:path_provider/path_provider.dart';
import '../dich_vu/dich_vu_sql_noi_bo.dart';
import '../dich_vu/dich_vu_tep_va_anh.dart';
import '../dich_vu/dich_vu_thong_bao.dart';
import '../mo_hinh/don_ung_tuyen.dart';
import '../mo_hinh/thong_bao.dart';
import '../mo_hinh/viec_lam.dart';
import '../nghiep_vu/quy_tac_tuyen_dung.dart';
import '../tien_ich/dinh_dang.dart';
import '../tien_ich/kiem_tra_du_lieu.dart';
import '../tien_ich/luong_du_lieu.dart';
import 'dieu_khien_thong_bao.dart';
import 'dieu_khien_xac_thuc.dart';

class DieuKhienUngTuyen {
  DieuKhienUngTuyen._() {
    DieuKhienXacThuc.dangKyDonDepKhiDangXuat(datLaiBoDemLuong);
  }
  static final DieuKhienUngTuyen instance = DieuKhienUngTuyen._();

  final KhoLuongTheoKhoa<String, List<DonUngTuyen>> _khoLuongDonUngVien =
      KhoLuongTheoKhoa();
  final KhoLuongTheoKhoa<String, List<DonUngTuyen>> _khoLuongDonNtd =
      KhoLuongTheoKhoa();
  final KhoLuongTheoKhoa<String, List<DonUngTuyen>> _khoLuongDonViec =
      KhoLuongTheoKhoa();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  String _khoa(String ma) => '${ma}_${DieuKhienXacThuc.firebaseSanSang}';

  void datLaiBoDemLuong() {
    _khoLuongDonUngVien.datLaiTatCa();
    _khoLuongDonNtd.datLaiTatCa();
    _khoLuongDonViec.datLaiTatCa();
  }

  List<DonUngTuyen>? donCuaUngVienDaTai(String maUngVien) =>
      _khoLuongDonUngVien.layGiaTriHienTai(_khoa(maUngVien));

  List<DonUngTuyen>? donCuaNhaTuyenDungDaTai(String maNhaTuyenDung) =>
      _khoLuongDonNtd.layGiaTriHienTai(_khoa(maNhaTuyenDung));

  List<DonUngTuyen>? donTheoViecLamDaTai(
    String maViecLam, {
    String? maNhaTuyenDung,
  }) {
    String maNtd =
        maNhaTuyenDung ??
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ??
        '';
    return _khoLuongDonViec.layGiaTriHienTai(_khoa('${maNtd}_$maViecLam'));
  }

  Stream<List<DonUngTuyen>> luongDonCuaUngVien(String maUngVien) {
    return _khoLuongDonUngVien.layLuong(_khoa(maUngVien), () {
      if (!DieuKhienXacThuc.firebaseSanSang || maUngVien.isEmpty) {
        return Stream.value([]);
      }
      return _db
          .collection('don_ung_tuyen')
          .where('maUngVien', isEqualTo: maUngVien)
          .snapshots()
          .map((snap) {
            List<DonUngTuyen> danhSach = snap.docs
                .map((doc) => DonUngTuyen.fromMap(doc.data()))
                .toList();
            danhSach.sort((a, b) => b.ngayNop.compareTo(a.ngayNop));
            return danhSach;
          });
    });
  }

  Stream<List<DonUngTuyen>> luongDonCuaNhaTuyenDung(String maNhaTuyenDung) {
    return _khoLuongDonNtd.layLuong(_khoa(maNhaTuyenDung), () {
      if (!DieuKhienXacThuc.firebaseSanSang || maNhaTuyenDung.isEmpty) {
        return Stream.value([]);
      }
      return _db
          .collection('don_ung_tuyen')
          .where('maNhaTuyenDung', isEqualTo: maNhaTuyenDung)
          .snapshots()
          .map((snap) {
            List<DonUngTuyen> danhSach = snap.docs
                .map((doc) => DonUngTuyen.fromMap(doc.data()))
                .toList();
            danhSach.sort((a, b) => b.ngayNop.compareTo(a.ngayNop));
            return danhSach;
          });
    });
  }

  Stream<List<DonUngTuyen>> luongDonTheoViecLam(
    String maViecLam, {
    String? maNhaTuyenDung,
  }) {
    String maNtd =
        maNhaTuyenDung ??
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ??
        '';
    return _khoLuongDonViec.layLuong(_khoa('${maNtd}_$maViecLam'), () {
      if (!DieuKhienXacThuc.firebaseSanSang ||
          maViecLam.isEmpty ||
          maNtd.isEmpty) {
        return Stream.value([]);
      }
      return _db
          .collection('don_ung_tuyen')
          .where('maNhaTuyenDung', isEqualTo: maNtd)
          .snapshots()
          .map((snap) {
            List<DonUngTuyen> danhSach = snap.docs
                .map((doc) => DonUngTuyen.fromMap(doc.data()))
                .where((don) => don.maViecLam == maViecLam)
                .toList();
            danhSach.sort((a, b) => b.ngayNop.compareTo(a.ngayNop));
            return danhSach;
          });
    });
  }

  Future<DonUngTuyen?> timDonHoatDong({
    required String maUngVien,
    required String maViecLam,
  }) async {
    if (!DieuKhienXacThuc.firebaseSanSang ||
        maUngVien.isEmpty ||
        maViecLam.isEmpty) {
      return null;
    }
    try {
      QuerySnapshot<Map<String, dynamic>> snap = await _db
          .collection('don_ung_tuyen')
          .where('maUngVien', isEqualTo: maUngVien)
          .get();
      for (QueryDocumentSnapshot<Map<String, dynamic>> doc in snap.docs) {
        DonUngTuyen don = DonUngTuyen.fromMap(doc.data());
        if (don.maViecLam == maViecLam && don.laDonDangHoatDong) {
          return don;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<DonUngTuyen?> layDonTheoMa(String maDon) async {
    if (!DieuKhienXacThuc.firebaseSanSang || maDon.trim().isEmpty) {
      return null;
    }
    try {
      DocumentSnapshot<Map<String, dynamic>> snap = await _db
          .collection('don_ung_tuyen')
          .doc(maDon)
          .get();
      if (!snap.exists || snap.data() == null) {
        return null;
      }
      return DonUngTuyen.fromMap(snap.data()!);
    } catch (_) {
      return null;
    }
  }

  static List<MocLichSuTrangThai> themMocLichSuAnToan(
    List<MocLichSuTrangThai> goc,
    MocLichSuTrangThai mocMoi, {
    int toiDa = 30,
  }) {
    List<MocLichSuTrangThai> ketQua = [...goc, mocMoi];
    if (ketQua.length > toiDa) {
      ketQua = ketQua.sublist(ketQua.length - toiDa);
    }
    return ketQua;
  }

  static Map<String, List<DonUngTuyen>> timDonKhacCuaCungUngVien(
    List<DonUngTuyen> danhSach,
  ) {
    Map<String, List<DonUngTuyen>> ketQua = {};
    for (DonUngTuyen don in danhSach) {
      String maUv = don.maUngVien.trim();
      String email = don.emailUngVien.trim().toLowerCase();
      String sdt = KiemTraDuLieu.chuanHoaSoDienThoai(don.soDienThoaiUngVien);
      List<DonUngTuyen> khac = [];
      Set<String> daThem = {};
      for (DonUngTuyen ung in danhSach) {
        if (ung.maDon == don.maDon || daThem.contains(ung.maDon)) {
          continue;
        }
        String maUv2 = ung.maUngVien.trim();
        String email2 = ung.emailUngVien.trim().toLowerCase();
        String sdt2 = KiemTraDuLieu.chuanHoaSoDienThoai(ung.soDienThoaiUngVien);
        bool trung =
            (maUv.isNotEmpty && maUv == maUv2) ||
            (email.isNotEmpty && email == email2) ||
            (sdt.isNotEmpty && sdt == sdt2);
        if (trung) {
          daThem.add(ung.maDon);
          khac.add(ung);
        }
      }
      if (khac.isNotEmpty) {
        ketQua[don.maDon] = khac;
      }
    }
    return ketQua;
  }

  Future<String?> nopDonUngTuyen(DonUngTuyen don) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang || uid == null) {
      return 'Vui lòng đăng nhập lại để nộp đơn ứng tuyển.';
    }
    if (uid != don.maUngVien ||
        don.maDon.trim().isEmpty ||
        don.maViecLam.trim().isEmpty) {
      return 'Thông tin đơn ứng tuyển không hợp lệ.';
    }
    if (don.maNhaTuyenDung == uid) {
      return 'Bạn không thể tự ứng tuyển vào tin tuyển dụng của chính mình.';
    }
    String tenUngVienSach = don.tenUngVien.trim();
    String emailSach = don.emailUngVien.trim();
    String sdtSach = KiemTraDuLieu.chuanHoaSoDienThoai(
      don.soDienThoaiUngVien,
    );
    String tenCvSach = KiemTraDuLieu.rutGonTenTep(don.tenCv, toiDa: 200);
    String thuSach = don.thuGioiThieu.trim();
    if (tenUngVienSach.isEmpty || tenCvSach.isEmpty) {
      return 'Vui lòng điền đầy đủ họ tên, số điện thoại và CV.';
    }
    if (tenUngVienSach.length > 120 ||
        emailSach.length > 200 ||
        thuSach.length > 3000) {
      return 'Thông tin đơn ứng tuyển vượt quá giới hạn ký tự cho phép.';
    }
    String? loiSdt = KiemTraDuLieu.kiemTraSoDienThoai(sdtSach);
    if (loiSdt != null) {
      return loiSdt;
    }
    DocumentReference<Map<String, dynamic>>? tepRef = _tepCvCuaDon(
      don.duongDanCvTaiXuong,
    );
    try {
      DonUngTuyen? donTrung = await timDonHoatDong(
        maUngVien: don.maUngVien,
        maViecLam: don.maViecLam,
      );
      if (donTrung != null) {
        return 'Bạn đã có đơn đang hoạt động cho công việc này.';
      }

      DocumentReference<Map<String, dynamic>> viecRef = _db
          .collection('viec_lam')
          .doc(don.maViecLam);
      DocumentReference<Map<String, dynamic>> donRef = _db
          .collection('don_ung_tuyen')
          .doc(don.maDon);

      String maNhaTuyenDungThucTe = don.maNhaTuyenDung;
      String tenCongTyThucTe = don.tenCongTy;

      await _chayGiaoDich((giaoDich) async {
        DocumentSnapshot<Map<String, dynamic>> viecSnap = await giaoDich.get(
          viecRef,
        );
        if (!viecSnap.exists || viecSnap.data() == null) {
          throw StateError('Tin tuyển dụng không tồn tại hoặc đã bị xóa.');
        }
        ViecLam viec = ViecLam.fromMap(viecSnap.data()!);
        if (viec.maNhaTuyenDung == uid) {
          throw StateError(
            'Bạn không thể tự ứng tuyển vào tin tuyển dụng của chính mình.',
          );
        }
        if (!viec.dangNhanHoSo) {
          throw StateError(
            'Tin này không còn nhận hồ sơ (${viec.nhanTinhTrang}).',
          );
        }
        maNhaTuyenDungThucTe = viec.maNhaTuyenDung;
        tenCongTyThucTe = viec.tenCongTy;
        List<MocLichSuTrangThai> lichSuDau = don.lichSuTrangThai.isNotEmpty
            ? don.lichSuTrangThai
            : [
                MocLichSuTrangThai(
                  maTrangThai: TrangThaiDon.daNop.ma,
                  tieuDe: 'Ứng viên đã nộp hồ sơ',
                  moTa: 'Hồ sơ $tenCvSach đã gửi tới ${viec.tenCongTy}.',
                  nguoiThucHien: tenUngVienSach,
                  thoiGian: don.ngayNop,
                ),
              ];
        if (lichSuDau.length > 30) {
          lichSuDau = lichSuDau.sublist(lichSuDau.length - 30);
        }
        Map<String, dynamic> duLieuDon = don
            .copyWith(
              tenCongTy: viec.tenCongTy,
              trangThai: TrangThaiDon.daNop,
              lichSuTrangThai: lichSuDau,
            )
            .toMap();
        duLieuDon['maNhaTuyenDung'] = viec.maNhaTuyenDung;
        duLieuDon['tenUngVien'] = tenUngVienSach;
        duLieuDon['emailUngVien'] = emailSach;
        duLieuDon['soDienThoaiUngVien'] = sdtSach;
        duLieuDon['tenCv'] = tenCvSach;
        duLieuDon['thuGioiThieu'] = thuSach;
        giaoDich.set(donRef, duLieuDon);

        int hienTai = viec.soLuongUngVien < 0 ? 0 : viec.soLuongUngVien;
        giaoDich.update(viecRef, {'soLuongUngVien': hienTai + 1});
        if (tepRef != null) {
          giaoDich.update(tepRef, {
            'nhaTuyenDungDuocXem': FieldValue.arrayUnion([
              viec.maNhaTuyenDung,
            ]),
          });
        }
      });

      try {
        await DieuKhienThongBao.instance.guiThongBao(
          maNguoiNhan: maNhaTuyenDungThucTe,
          tieuDe: '[Nhà tuyển dụng] Có ứng viên mới ứng tuyển',
          noiDung:
              '$tenUngVienSach vừa nộp CV vào vị trí ${don.tieuDeViecLam}.',
          loai: LoaiThongBao.ungTuyenMoi,
          maLienKet: don.maDon,
        );

        await DieuKhienThongBao.instance.guiThongBao(
          maNguoiNhan: uid,
          tieuDe: '[Ứng viên] Nộp hồ sơ thành công',
          noiDung:
              'Bạn đã ứng tuyển ${don.tieuDeViecLam} tại $tenCongTyThucTe.',
          loai: LoaiThongBao.heThong,
          maLienKet: don.maDon,
        );
      } catch (_) {}
      return null;
    } on StateError catch (loi) {
      return loi.message;
    } catch (loi) {
      if (tepRef != null && await _tepCvDaMat(tepRef, loi)) {
        return 'Tệp CV không còn trên hệ thống, vui lòng chọn hoặc tải lại CV.';
      }
      return _thongBaoLoiFirestore('Không thể nộp đơn ứng tuyển', loi);
    }
  }

  DocumentReference<Map<String, dynamic>>? _tepCvCuaDon(String duongDan) {
    if (!duongDan.startsWith(DichVuTepVaAnh.tienToTepFirestore)) {
      return null;
    }
    String maTep = duongDan
        .substring(DichVuTepVaAnh.tienToTepFirestore.length)
        .trim();
    return maTep.isEmpty ? null : _db.collection('tep_cv').doc(maTep);
  }

  Future<bool> _tepCvDaMat(
    DocumentReference<Map<String, dynamic>> tepRef,
    Object loi,
  ) async {
    if (!_laLoiQuyen(loi) && !loi.toString().contains('not-found')) {
      return false;
    }
    try {
      DocumentSnapshot<Map<String, dynamic>> snap = await tepRef.get(
        const GetOptions(source: Source.server),
      );
      return !snap.exists;
    } catch (_) {
      return false;
    }
  }

  Future<void> capQuyenXemCvDonCu(String maUngVien) async {
    if (!DieuKhienXacThuc.firebaseSanSang || maUngVien.isEmpty) {
      return;
    }
    String khoa = 'da_cap_quyen_cv_$maUngVien';
    if (await DichVuSqlNoiBo.instance.layCauHinh(khoa) != null) {
      return;
    }
    try {
      QuerySnapshot<Map<String, dynamic>> snap = await _db
          .collection('don_ung_tuyen')
          .where('maUngVien', isEqualTo: maUngVien)
          .get(const GetOptions(source: Source.server));
      Map<String, Set<String>> nguoiXemTheoTep = {};
      for (QueryDocumentSnapshot<Map<String, dynamic>> doc in snap.docs) {
        DonUngTuyen don = DonUngTuyen.fromMap(doc.data());
        nguoiXemTheoTep
            .putIfAbsent(don.duongDanCvTaiXuong, () => {})
            .add(don.maNhaTuyenDung);
      }
      bool daXong = true;
      for (MapEntry<String, Set<String>> muc in nguoiXemTheoTep.entries) {
        DocumentReference<Map<String, dynamic>>? tepRef = _tepCvCuaDon(muc.key);
        if (tepRef == null) continue;
        try {
          await tepRef.update({
            'nhaTuyenDungDuocXem': FieldValue.arrayUnion(muc.value.toList()),
          });
        } catch (loi) {
          if (!await _tepCvDaMat(tepRef, loi)) {
            daXong = false;
          }
        }
      }
      if (daXong) {
        await DichVuSqlNoiBo.instance.luuCauHinh(khoa, '1');
      }
    } catch (_) {}
  }

  Future<String?> rutDonUngTuyen(DonUngTuyen don) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang ||
        uid == null ||
        uid != don.maUngVien ||
        don.maDon.trim().isEmpty) {
      return 'Bạn không có quyền rút đơn ứng tuyển này.';
    }
    try {
      DocumentReference<Map<String, dynamic>> donRef = _db
          .collection('don_ung_tuyen')
          .doc(don.maDon);
      DocumentReference<Map<String, dynamic>> viecRef = _db
          .collection('viec_lam')
          .doc(don.maViecLam);

      await _chayGiaoDich((giaoDich) async {
        DocumentSnapshot<Map<String, dynamic>> donSnap = await giaoDich.get(
          donRef,
        );
        DocumentSnapshot<Map<String, dynamic>> viecSnap = await giaoDich.get(
          viecRef,
        );
        if (!donSnap.exists || donSnap.data() == null) {
          throw StateError('Đơn ứng tuyển không tồn tại.');
        }
        DonUngTuyen donThucTe = DonUngTuyen.fromMap(donSnap.data()!);
        if (donThucTe.maUngVien != uid) {
          throw StateError('Bạn không phải chủ sở hữu đơn này.');
        }
        if (!donThucTe.coTheRutDon) {
          throw StateError('Đơn đã được rút hoặc đã có kết quả cuối.');
        }
        List<MocLichSuTrangThai> lichSuMoi = themMocLichSuAnToan(
          donThucTe.lichSuHienThi,
          MocLichSuTrangThai(
            maTrangThai: TrangThaiDon.daRut.ma,
            tieuDe: 'Ứng viên đã rút đơn',
            moTa: 'Ứng viên chủ động rút hồ sơ trước khi có kết quả cuối.',
            nguoiThucHien: donThucTe.tenUngVien,
            thoiGian: DateTime.now(),
          ),
        );
        giaoDich.update(donRef, {
          'trangThai': TrangThaiDon.daRut.ma,
          'lichSuTrangThai': lichSuMoi.map((e) => e.toMap()).toList(),
        });
        if (viecSnap.exists && viecSnap.data() != null) {
          int hienTai = (viecSnap.data()!['soLuongUngVien'] is num)
              ? (viecSnap.data()!['soLuongUngVien'] as num).toInt()
              : 0;
          if (hienTai > 0) {
            giaoDich.update(viecRef, {'soLuongUngVien': hienTai - 1});
          }
        }
      });
      await _baoNhaTuyenDung(
        don,
        '[Nhà tuyển dụng] Ứng viên đã rút đơn',
        '${don.tenUngVien} đã rút đơn ở vị trí ${don.tieuDeViecLam}.',
        loai: LoaiThongBao.heThong,
      );
      return null;
    } on StateError catch (loi) {
      return loi.message;
    } catch (loi) {
      return _thongBaoLoiFirestore('Không thể rút đơn', loi);
    }
  }

  Future<String?> capNhatTrangThaiDon({
    required DonUngTuyen don,
    required TrangThaiDon trangThaiMoi,
    DateTime? ngayPhongVan,
    String hinhThucPhongVan = '',
    String diaDiemPhongVan = '',
    String ghiChuNhaTuyenDung = '',
  }) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang ||
        uid == null ||
        uid != don.maNhaTuyenDung ||
        don.maDon.trim().isEmpty) {
      return 'Bạn không có quyền cập nhật đơn ứng tuyển này.';
    }
    if (don.trangThai == TrangThaiDon.daRut ||
        trangThaiMoi == TrangThaiDon.daRut) {
      return 'Không thể thay đổi trạng thái đơn đã rút.';
    }
    if (trangThaiMoi == TrangThaiDon.daNhanViec ||
        trangThaiMoi == TrangThaiDon.tuChoiNhanViec) {
      return 'Chỉ ứng viên mới trả lời được lời mời nhận việc.';
    }
    if (!don.trangThai.coTheChuyenSang(trangThaiMoi)) {
      return 'Không thể chuyển trạng thái từ "${don.trangThai.tenHienThi}" sang "${trangThaiMoi.tenHienThi}".';
    }
    if (trangThaiMoi == TrangThaiDon.phongVan) {
      if (ngayPhongVan == null ||
          ngayPhongVan.isBefore(
            DateTime.now().subtract(const Duration(minutes: 5)),
          )) {
        return 'Thời gian phỏng vấn phải từ hiện tại trở đi.';
      }
      if (diaDiemPhongVan.trim().isEmpty) {
        return 'Vui lòng nhập địa điểm hoặc liên kết phỏng vấn.';
      }
    }
    if (hinhThucPhongVan.trim().length > 150 ||
        diaDiemPhongVan.trim().length > 300 ||
        ghiChuNhaTuyenDung.trim().length > 2000) {
      return 'Thông tin lịch phỏng vấn hoặc ghi chú vượt quá độ dài cho phép.';
    }
    try {
      String moTaMoc = ghiChuNhaTuyenDung.trim();
      if (trangThaiMoi == TrangThaiDon.phongVan && ngayPhongVan != null) {
        moTaMoc =
            'Lịch hẹn ${DinhDang.dinhDangNgayGio(ngayPhongVan)} (${hinhThucPhongVan.trim()}) tại ${diaDiemPhongVan.trim()}';
      }
      DocumentReference<Map<String, dynamic>> ref = _db
          .collection('don_ung_tuyen')
          .doc(don.maDon);
      await _db.runTransaction((giaoDich) async {
        DocumentSnapshot<Map<String, dynamic>> snap = await giaoDich.get(ref);
        if (!snap.exists || snap.data() == null) {
          throw StateError('Đơn ứng tuyển không còn tồn tại.');
        }
        DonUngTuyen donMoiNhat = DonUngTuyen.fromMap(snap.data()!);
        if (donMoiNhat.trangThai == TrangThaiDon.daRut) {
          throw StateError('Ứng viên đã rút đơn này.');
        }
        if (!donMoiNhat.trangThai.coTheChuyenSang(trangThaiMoi)) {
          throw StateError(
            'Đơn đã ở trạng thái "${donMoiNhat.trangThai.tenHienThi}", không thể chuyển sang "${trangThaiMoi.tenHienThi}".',
          );
        }
        if (trangThaiMoi == TrangThaiDon.trungTuyen) {
          String? loi = QuyTacTuyenDung.kiemTraMoiNhanViec(
            donMoiNhat,
            await _docTin(giaoDich, donMoiNhat.maViecLam),
          );
          if (loi != null) {
            throw StateError(loi);
          }
        }
        List<MocLichSuTrangThai> lichSuMoi = themMocLichSuAnToan(
          donMoiNhat.lichSuHienThi,
          MocLichSuTrangThai(
            maTrangThai: trangThaiMoi.ma,
            tieuDe: 'Cập nhật: ${trangThaiMoi.tenHienThi}',
            moTa: moTaMoc,
            nguoiThucHien: don.tenCongTy,
            thoiGian: DateTime.now(),
          ),
        );
        giaoDich.update(ref, {
          'trangThai': trangThaiMoi.ma,
          if (ngayPhongVan != null)
            'ngayPhongVan': ngayPhongVan.toIso8601String(),
          if (hinhThucPhongVan.trim().isNotEmpty)
            'hinhThucPhongVan': hinhThucPhongVan.trim(),
          if (diaDiemPhongVan.trim().isNotEmpty)
            'diaDiemPhongVan': diaDiemPhongVan.trim(),
          'ghiChuNhaTuyenDung': ghiChuNhaTuyenDung.trim(),
          if (trangThaiMoi == TrangThaiDon.phongVan) ...{
            'phanHoiPhongVan': PhanHoiPhongVan.chuaPhanHoi.ma,
            'ghiChuPhanHoiPhongVan': '',
            'deXuatNgayPhongVan': null,
            'ketQuaPhongVan': KetQuaPhongVan.chuaGhi.ma,
          },
          'lichSuTrangThai': lichSuMoi.map((e) => e.toMap()).toList(),
        });
      });

      String tieuDeTb = '[Ứng viên] Cập nhật đơn ứng tuyển';
      String noiDungTb = 'Hồ sơ vị trí ${don.tieuDeViecLam} đã được cập nhật.';
      LoaiThongBao loaiTb = LoaiThongBao.heThong;

      if (trangThaiMoi == TrangThaiDon.phongVan) {
        tieuDeTb = '[Ứng viên] Lời mời phỏng vấn';
        String thoiGian = ngayPhongVan != null
            ? DinhDang.dinhDangNgayGio(ngayPhongVan)
            : 'sẽ thông báo sau';
        noiDungTb =
            '${don.tenCongTy} mời bạn phỏng vấn vị trí ${don.tieuDeViecLam} lúc $thoiGian.';
        loaiTb = LoaiThongBao.moiPhongVan;
      } else if (trangThaiMoi == TrangThaiDon.trungTuyen) {
        tieuDeTb = '[Ứng viên] Chúc mừng! Lời mời nhận việc';
        noiDungTb =
            '${don.tenCongTy} mời bạn nhận việc ở vị trí ${don.tieuDeViecLam}. Mở đơn để trả lời, suất được tính cho người nhận trước.';
        loaiTb = LoaiThongBao.trungTuyen;
      } else if (trangThaiMoi == TrangThaiDon.tuChoi) {
        tieuDeTb = '[Ứng viên] Kết quả hồ sơ ứng tuyển';
        noiDungTb =
            'Rất tiếc hồ sơ ${don.tieuDeViecLam} tại ${don.tenCongTy} chưa phù hợp dịp này.';
        loaiTb = LoaiThongBao.tuChoi;
      }

      try {
        await DieuKhienThongBao.instance.guiThongBao(
          maNguoiNhan: don.maUngVien,
          tieuDe: tieuDeTb,
          noiDung: noiDungTb,
          loai: loaiTb,
          maLienKet: don.maDon,
        );
      } catch (_) {}
      return null;
    } on StateError catch (loi) {
      return loi.message;
    } catch (loi) {
      return _thongBaoLoiFirestore('Không thể cập nhật trạng thái', loi);
    }
  }

  Future<ViecLam?> _docTin(Transaction giaoDich, String maViecLam) async {
    Map<String, dynamic>? duLieu = (await giaoDich.get(
      _db.collection('viec_lam').doc(maViecLam),
    )).data();
    return duLieu == null ? null : ViecLam.fromMap(duLieu);
  }

  Future<String?> nhanViec(DonUngTuyen don) async {
    bool vuaDuNguoi = false;
    String? loi = await _traLoiLoiMoi(
      don: don,
      trangThaiMoi: TrangThaiDon.daNhanViec,
      tieuDeMoc: 'Ứng viên đã nhận việc',
      ghiThem: (giaoDich, donMoiNhat) async {
        ViecLam? viec = await _docTin(giaoDich, donMoiNhat.maViecLam);
        String? loi = QuyTacTuyenDung.kiemTraNhanViec(donMoiNhat, viec);
        if (loi != null) {
          throw StateError(loi);
        }
        int daTuyen = viec!.soLuongDaTuyen + 1;
        vuaDuNguoi = viec.copyWith(soLuongDaTuyen: daTuyen).daTuyenDu;
        giaoDich.update(_db.collection('viec_lam').doc(donMoiNhat.maViecLam), {
          'soLuongDaTuyen': daTuyen,
          'maDonNhanGanNhat': donMoiNhat.maDon,
        });
      },
    );
    if (loi == null) {
      await _baoNhaTuyenDung(
        don,
        '[Nhà tuyển dụng] Ứng viên đã nhận việc',
        '${don.tenUngVien} đã nhận việc ở vị trí ${don.tieuDeViecLam}.${vuaDuNguoi ? ' Tin đã tuyển đủ người.' : ''}',
      );
    }
    return loi;
  }

  Future<String?> tuChoiNhanViec(DonUngTuyen don, {String lyDo = ''}) async {
    String lyDoSach = lyDo.trim();
    if (lyDoSach.length > 500) {
      return 'Lý do không vượt quá 500 ký tự.';
    }
    String? loi = await _traLoiLoiMoi(
      don: don,
      trangThaiMoi: TrangThaiDon.tuChoiNhanViec,
      tieuDeMoc: 'Ứng viên từ chối nhận việc',
      moTaMoc: lyDoSach,
    );
    if (loi == null) {
      await _baoNhaTuyenDung(
        don,
        '[Nhà tuyển dụng] Ứng viên từ chối nhận việc',
        '${don.tenUngVien} từ chối vị trí ${don.tieuDeViecLam}.${lyDoSach.isEmpty ? '' : ' Lý do: $lyDoSach'}',
      );
    }
    return loi;
  }

  Future<String?> _traLoiLoiMoi({
    required DonUngTuyen don,
    required TrangThaiDon trangThaiMoi,
    required String tieuDeMoc,
    String moTaMoc = '',
    Future<void> Function(Transaction giaoDich, DonUngTuyen donMoiNhat)?
    ghiThem,
  }) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang ||
        uid == null ||
        uid != don.maUngVien) {
      return 'Bạn không có quyền trả lời lời mời này.';
    }
    try {
      DocumentReference<Map<String, dynamic>> ref = _db
          .collection('don_ung_tuyen')
          .doc(don.maDon);
      await _chayGiaoDich((giaoDich) async {
        DocumentSnapshot<Map<String, dynamic>> snap = await giaoDich.get(ref);
        if (!snap.exists || snap.data() == null) {
          throw StateError('Đơn ứng tuyển không còn tồn tại.');
        }
        DonUngTuyen donMoiNhat = DonUngTuyen.fromMap(snap.data()!);
        String? loi = QuyTacTuyenDung.kiemTraTuChoiNhanViec(donMoiNhat);
        if (loi != null) {
          throw StateError(loi);
        }
        await ghiThem?.call(giaoDich, donMoiNhat);
        giaoDich.update(ref, {
          'trangThai': trangThaiMoi.ma,
          'lichSuTrangThai': themMocLichSuAnToan(
            donMoiNhat.lichSuHienThi,
            MocLichSuTrangThai(
              maTrangThai: trangThaiMoi.ma,
              tieuDe: tieuDeMoc,
              moTa: moTaMoc,
              nguoiThucHien: donMoiNhat.tenUngVien,
              thoiGian: DateTime.now(),
            ),
          ).map((e) => e.toMap()).toList(),
        });
      });
      return null;
    } on StateError catch (loi) {
      return loi.message;
    } catch (loi) {
      return _thongBaoLoiFirestore('Không thể gửi câu trả lời', loi);
    }
  }

  Future<void> _baoNhaTuyenDung(
    DonUngTuyen don,
    String tieuDe,
    String noiDung, {
    LoaiThongBao loai = LoaiThongBao.phanHoiNhanViec,
  }) {
    return DieuKhienThongBao.instance.guiThongBao(
      maNguoiNhan: don.maNhaTuyenDung,
      tieuDe: tieuDe,
      noiDung: noiDung,
      loai: loai,
      maLienKet: don.maDon,
    );
  }

  Future<String?> ghiKetQuaPhongVan(
    DonUngTuyen don,
    KetQuaPhongVan ketQua,
  ) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang ||
        uid == null ||
        uid != don.maNhaTuyenDung) {
      return 'Bạn không có quyền ghi kết quả phỏng vấn này.';
    }
    try {
      DocumentReference<Map<String, dynamic>> ref = _db
          .collection('don_ung_tuyen')
          .doc(don.maDon);
      await _db.runTransaction((giaoDich) async {
        DocumentSnapshot<Map<String, dynamic>> snap = await giaoDich.get(ref);
        if (!snap.exists || snap.data() == null) {
          throw StateError('Đơn ứng tuyển không còn tồn tại.');
        }
        DonUngTuyen donMoiNhat = DonUngTuyen.fromMap(snap.data()!);
        String? loi = QuyTacTuyenDung.kiemTraGhiKetQua(
          donMoiNhat,
          DateTime.now(),
        );
        if (loi != null) {
          throw StateError(loi);
        }
        giaoDich.update(ref, {
          'ketQuaPhongVan': ketQua.ma,
          'lichSuTrangThai': themMocLichSuAnToan(
            donMoiNhat.lichSuHienThi,
            MocLichSuTrangThai(
              maTrangThai: TrangThaiDon.phongVan.ma,
              tieuDe: 'Kết quả phỏng vấn: ${ketQua.tenHienThi}',
              nguoiThucHien: donMoiNhat.tenCongTy,
              thoiGian: DateTime.now(),
            ),
          ).map((e) => e.toMap()).toList(),
        });
      });
      try {
        await DieuKhienThongBao.instance.guiThongBao(
          maNguoiNhan: don.maUngVien,
          tieuDe: '[Ứng viên] Kết quả phỏng vấn: ${ketQua.tenHienThi}',
          noiDung:
              '${don.tenCongTy} đã cập nhật kết quả phỏng vấn cho vị trí ${don.tieuDeViecLam}.',
          loai: LoaiThongBao.heThong,
          maLienKet: don.maDon,
        );
      } catch (_) {}
      return null;
    } on StateError catch (loi) {
      return loi.message;
    } catch (loi) {
      return _thongBaoLoiFirestore('Không thể ghi kết quả phỏng vấn', loi);
    }
  }

  static Future<void> chayLaiKhiBiChan(Future<void> Function() viec) async {
    for (int lan = 1; ; lan++) {
      try {
        return await viec();
      } catch (loi) {
        if (lan == 3 || !_laLoiQuyen(loi)) rethrow;
      }
    }
  }

  Future<void> _chayGiaoDich(
    Future<void> Function(Transaction giaoDich) viec,
  ) => chayLaiKhiBiChan(() => _db.runTransaction(viec));

  static bool _laLoiQuyen(Object loi) {
    String chuoi = loi.toString();
    return chuoi.contains('permission-denied') ||
        chuoi.contains('PERMISSION_DENIED');
  }

  String _thongBaoLoiFirestore(String tienTo, Object loi) {
    if (_laLoiQuyen(loi)) {
      return '$tienTo: Tài khoản chưa được cấp quyền hoặc Firestore Rules trên Firebase Console chưa cập nhật bản mới (vui lòng copy & Publish lại tệp firestore.rules).';
    }
    return RegExp(r'Bad state: (.*)').firstMatch('$loi')?.group(1) ??
        '$tienTo: $loi';
  }

  Future<String?> phanHoiLichPhongVan({
    required DonUngTuyen don,
    required PhanHoiPhongVan phanHoi,
    String ghiChu = '',
    DateTime? deXuatNgayMoi,
  }) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang ||
        uid == null ||
        uid != don.maUngVien) {
      return 'Bạn không có quyền phản hồi lịch phỏng vấn này.';
    }
    if (don.trangThai != TrangThaiDon.phongVan) {
      return 'Đơn hiện không ở trạng thái Mời phỏng vấn.';
    }
    if (phanHoi == PhanHoiPhongVan.deXuatDoiLich &&
        ghiChu.trim().isEmpty &&
        deXuatNgayMoi == null) {
      return 'Vui lòng chọn thời gian hoặc nhập lý do đề xuất đổi lịch.';
    }
    if (ghiChu.trim().length > 500) {
      return 'Ghi chú phản hồi không vượt quá 500 ký tự.';
    }
    try {
      String moTa = ghiChu.trim();
      if (deXuatNgayMoi != null) {
        String gio = DinhDang.dinhDangNgayGio(deXuatNgayMoi);
        moTa = moTa.isEmpty ? 'Đề xuất lúc $gio' : 'Đề xuất lúc $gio - $moTa';
      }
      DocumentReference<Map<String, dynamic>> ref = _db
          .collection('don_ung_tuyen')
          .doc(don.maDon);
      await _db.runTransaction((giaoDich) async {
        DocumentSnapshot<Map<String, dynamic>> snap = await giaoDich.get(ref);
        if (!snap.exists || snap.data() == null) {
          throw StateError('Đơn ứng tuyển không còn tồn tại.');
        }
        DonUngTuyen donMoiNhat = DonUngTuyen.fromMap(snap.data()!);
        if (donMoiNhat.trangThai != TrangThaiDon.phongVan) {
          throw StateError(
            'Đơn đã chuyển sang "${donMoiNhat.trangThai.tenHienThi}", không còn chờ phản hồi lịch phỏng vấn.',
          );
        }
        List<MocLichSuTrangThai> lichSuMoi = themMocLichSuAnToan(
          donMoiNhat.lichSuHienThi,
          MocLichSuTrangThai(
            maTrangThai: TrangThaiDon.phongVan.ma,
            tieuDe: 'Ứng viên phản hồi: ${phanHoi.tenHienThi}',
            moTa: moTa,
            nguoiThucHien: don.tenUngVien,
            thoiGian: DateTime.now(),
          ),
        );
        giaoDich.update(ref, {
          'phanHoiPhongVan': phanHoi.ma,
          'ghiChuPhanHoiPhongVan': ghiChu.trim(),
          'deXuatNgayPhongVan': deXuatNgayMoi?.toIso8601String(),
          'lichSuTrangThai': lichSuMoi.map((e) => e.toMap()).toList(),
        });
      });

      try {
        if (phanHoi == PhanHoiPhongVan.xacNhanThamGia &&
            don.ngayPhongVan != null) {
          await DichVuThongBao.instance.henGioNhacPhongVan(
            id: don.maDon.hashCode.abs().remainder(100000),
            tieuDe: 'Sắp đến giờ phỏng vấn',
            noiDung:
                '${don.tieuDeViecLam} tại ${don.tenCongTy} lúc ${DinhDang.dinhDangNgayGio(don.ngayPhongVan!)}.',
            thoiDiemPhongVan: don.ngayPhongVan!,
          );
        }
        await DieuKhienThongBao.instance.guiThongBao(
          maNguoiNhan: don.maNhaTuyenDung,
          tieuDe: phanHoi == PhanHoiPhongVan.xacNhanThamGia
              ? '[Nhà tuyển dụng] Ứng viên xác nhận phỏng vấn'
              : '[Nhà tuyển dụng] Ứng viên đề xuất đổi lịch phỏng vấn',
          noiDung:
              '${don.tenUngVien} (${don.tieuDeViecLam}): ${phanHoi.tenHienThi}${moTa.isNotEmpty ? ' - $moTa' : ''}.',
          loai: LoaiThongBao.phanHoiPhongVan,
          maLienKet: don.maDon,
        );
      } catch (_) {}
      return null;
    } on StateError catch (loi) {
      return loi.message;
    } catch (loi) {
      return _thongBaoLoiFirestore('Không thể gửi phản hồi phỏng vấn', loi);
    }
  }

  Future<String?> guiTinNhanTraoDoi({
    required DonUngTuyen don,
    required String noiDung,
    required String tenNguoiGui,
    required String vaiTroNguoiGui,
  }) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    String sach = noiDung.trim();
    if (!DieuKhienXacThuc.firebaseSanSang || uid == null) {
      return 'Vui lòng đăng nhập lại để gửi tin nhắn.';
    }
    if (uid != don.maUngVien && uid != don.maNhaTuyenDung) {
      return 'Bạn không có quyền trao đổi trong hồ sơ này.';
    }
    if (don.trangThai == TrangThaiDon.daRut) {
      return 'Không thể trao đổi trên đơn đã rút.';
    }
    if (sach.isEmpty || sach.length > 1000) {
      return 'Nội dung tin nhắn cần từ 1 đến 1000 ký tự.';
    }
    try {
      DocumentReference<Map<String, dynamic>> ref = _db
          .collection('don_ung_tuyen')
          .doc(don.maDon);
      await _db.runTransaction((giaoDich) async {
        DocumentSnapshot<Map<String, dynamic>> snap = await giaoDich.get(ref);
        if (!snap.exists || snap.data() == null) {
          throw StateError('Đơn ứng tuyển không tồn tại.');
        }
        DonUngTuyen donHienTai = DonUngTuyen.fromMap(snap.data()!);
        List<TinNhanDon> danhSach = [
          ...donHienTai.tinNhanTraoDoi,
          TinNhanDon(
            maTinNhan: 'tn_${DateTime.now().microsecondsSinceEpoch}',
            maNguoiGui: uid,
            tenNguoiGui: tenNguoiGui.trim().isEmpty
                ? 'Người dùng'
                : tenNguoiGui.trim(),
            vaiTroNguoiGui: vaiTroNguoiGui,
            noiDung: sach,
            thoiGian: DateTime.now(),
          ),
        ];
        if (danhSach.length > 100) {
          danhSach = danhSach.sublist(danhSach.length - 100);
        }
        giaoDich.update(ref, {
          'tinNhanTraoDoi': danhSach.map((e) => e.toMap()).toList(),
        });
      });

      String maNguoiNhan = uid == don.maUngVien
          ? don.maNhaTuyenDung
          : don.maUngVien;
      String nhanNguoiNhan = uid == don.maUngVien
          ? 'Nhà tuyển dụng'
          : 'Ứng viên';
      try {
        await DieuKhienThongBao.instance.guiThongBao(
          maNguoiNhan: maNguoiNhan,
          tieuDe: '[$nhanNguoiNhan] Tin nhắn mới về hồ sơ',
          noiDung: '$tenNguoiGui (${don.tieuDeViecLam}): $sach',
          loai: LoaiThongBao.tinNhanDon,
          maLienKet: don.maDon,
        );
      } catch (_) {}
      return null;
    } on StateError catch (loi) {
      return loi.message;
    } catch (loi) {
      return _thongBaoLoiFirestore('Không thể gửi tin nhắn', loi);
    }
  }

  Future<String?> capNhatDanhGiaUngVien({
    required DonUngTuyen don,
    required double diemChuyenMon,
    required double diemKinhNghiem,
    required double diemThaiDo,
  }) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang ||
        uid == null ||
        uid != don.maNhaTuyenDung) {
      return 'Bạn không có quyền chấm điểm ứng viên này.';
    }
    if (don.trangThai == TrangThaiDon.daRut) {
      return 'Không thể đánh giá đơn đã rút.';
    }
    double cm = diemChuyenMon.clamp(0, 5).toDouble();
    double kn = diemKinhNghiem.clamp(0, 5).toDouble();
    double td = diemThaiDo.clamp(0, 5).toDouble();
    double tb = double.parse(((cm + kn + td) / 3).toStringAsFixed(1));
    try {
      await _db.collection('don_ung_tuyen').doc(don.maDon).update({
        'diemChuyenMon': cm,
        'diemKinhNghiem': kn,
        'diemThaiDo': td,
        'diemDanhGiaTrungBinh': tb,
      });
      return null;
    } catch (loi) {
      return _thongBaoLoiFirestore('Không thể lưu đánh giá ứng viên', loi);
    }
  }

  String taoNoiDungBaoCaoUngVien(
    List<DonUngTuyen> danhSach, {
    bool dangCsv = true,
  }) {
    if (!dangCsv) {
      StringBuffer buf = StringBuffer();
      buf.writeln('BÁO CÁO DANH SÁCH ỨNG VIÊN - JOBCONNECT');
      buf.writeln('Ngày xuất: ${DinhDang.dinhDangNgayGio(DateTime.now())}');
      buf.writeln('Tổng số hồ sơ: ${danhSach.length}');
      buf.writeln('----------------------------------------');
      for (int i = 0; i < danhSach.length; i++) {
        DonUngTuyen d = danhSach[i];
        buf.writeln(
          '${i + 1}. ${d.tenUngVien} | ${d.tieuDeViecLam} | '
          '${d.trangThai.tenHienThi} | Điểm HR: ${d.diemDanhGiaTrungBinh.toStringAsFixed(1)}/5 | '
          'SĐT: ${d.soDienThoaiUngVien} | Email: ${d.emailUngVien}',
        );
      }
      return buf.toString();
    }

    String escapeCsv(String input) {
      String sach = input.replaceAll('"', '""').replaceAll('\n', ' ');
      return '"$sach"';
    }

    StringBuffer csv = StringBuffer('\uFEFF');
    csv.writeln(
      'STT,Họ tên ứng viên,Vị trí ứng tuyển,Công ty,Email,Số điện thoại,Trạng thái,Điểm HR,Ngày nộp',
    );
    for (int i = 0; i < danhSach.length; i++) {
      DonUngTuyen d = danhSach[i];
      csv.writeln(
        [
          '${i + 1}',
          escapeCsv(d.tenUngVien),
          escapeCsv(d.tieuDeViecLam),
          escapeCsv(d.tenCongTy),
          escapeCsv(d.emailUngVien),
          escapeCsv(d.soDienThoaiUngVien),
          escapeCsv(d.trangThai.tenHienThi),
          d.diemDanhGiaTrungBinh.toStringAsFixed(1),
          escapeCsv(DinhDang.dinhDangNgay(d.ngayNop)),
        ].join(','),
      );
    }
    return csv.toString();
  }

  Future<String?> luuBaoCaoUngVienRaTep(
    List<DonUngTuyen> danhSach, {
    bool dangCsv = true,
  }) async {
    try {
      Directory thuMuc = await getApplicationDocumentsDirectory();
      String duoi = dangCsv ? 'csv' : 'txt';
      String tenTep =
          'bao_cao_ung_vien_${DateTime.now().millisecondsSinceEpoch}.$duoi';
      File tep = File(path_lib.join(thuMuc.path, tenTep));
      await tep.writeAsString(
        taoNoiDungBaoCaoUngVien(danhSach, dangCsv: dangCsv),
      );
      return tep.path;
    } catch (_) {
      return null;
    }
  }

  Future<String> layGhiChuNoiBo(String maDon) async {
    if (!DieuKhienXacThuc.firebaseSanSang || maDon.trim().isEmpty) {
      return '';
    }
    DocumentSnapshot<Map<String, dynamic>> snap = await _db
        .collection('ghi_chu_noi_bo')
        .doc(maDon)
        .get();
    if (!snap.exists && snap.metadata.isFromCache) {
      throw StateError('Chưa kết nối được máy chủ.');
    }
    return (snap.data()?['ghiChu'] ?? '').toString();
  }

  Future<String?> luuGhiChuNoiBo({
    required String maDon,
    required String ghiChu,
  }) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang ||
        uid == null ||
        maDon.trim().isEmpty) {
      return 'Không thể lưu ghi chú lúc này.';
    }
    String ghiChuSach = ghiChu.trim();
    if (ghiChuSach.length > 2000) {
      return 'Ghi chú không vượt quá 2000 ký tự.';
    }
    try {
      DocumentReference<Map<String, dynamic>> ref = _db
          .collection('don_ung_tuyen')
          .doc(maDon);
      DocumentSnapshot<Map<String, dynamic>> snap = await ref.get();
      if (!snap.exists || snap.data() == null) {
        return 'Đơn ứng tuyển không tồn tại.';
      }
      if ((snap.data()!['maNhaTuyenDung'] ?? '').toString() != uid) {
        return 'Bạn không có quyền sửa ghi chú đơn này.';
      }
      if ((snap.data()!['trangThai'] ?? '').toString() ==
          TrangThaiDon.daRut.ma) {
        return 'Không thể sửa ghi chú của đơn đã rút.';
      }
      await _db.collection('ghi_chu_noi_bo').doc(maDon).set({
        'ghiChu': ghiChuSach,
      });
      return null;
    } catch (loi) {
      return _thongBaoLoiFirestore('Không thể lưu ghi chú', loi);
    }
  }
}
