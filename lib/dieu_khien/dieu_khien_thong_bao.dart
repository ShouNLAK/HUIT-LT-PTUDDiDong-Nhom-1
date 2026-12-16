import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../dich_vu/dich_vu_thong_bao.dart';
import '../mo_hinh/thong_bao.dart';
import '../tien_ich/luong_du_lieu.dart';
import 'dieu_khien_xac_thuc.dart';

class DieuKhienThongBao {
  DieuKhienThongBao._() {
    DieuKhienXacThuc.dangKyDonDepKhiDangXuat(datLaiBoDemLuong);
  }
  static final DieuKhienThongBao instance = DieuKhienThongBao._();

  int _demMaTam = 0;
  final KhoLuongTheoKhoa<String, List<ThongBaoUngDung>> _khoLuongThongBao =
      KhoLuongTheoKhoa();
  final KhoLuongTheoKhoa<String, int> _khoLuongSoChuaDoc = KhoLuongTheoKhoa();
  final Set<String> _daKhoiTaoThongBao = {};
  final Map<String, Set<String>> _maDaHienThi = {};

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  String _khoaNguoiNhan(String maNguoiNhan) =>
      '${maNguoiNhan}_${DieuKhienXacThuc.firebaseSanSang}';

  void datLaiBoDemLuong() {
    _khoLuongThongBao.datLaiTatCa();
    _khoLuongSoChuaDoc.datLaiTatCa();
    _daKhoiTaoThongBao.clear();
    _maDaHienThi.clear();
  }

  List<ThongBaoUngDung>? thongBaoDaTai(String maNguoiNhan) =>
      _khoLuongThongBao.layGiaTriHienTai(_khoaNguoiNhan(maNguoiNhan));

  int? soChuaDocDaTai(String maNguoiNhan) =>
      _khoLuongSoChuaDoc.layGiaTriHienTai(_khoaNguoiNhan(maNguoiNhan));

  void _xuLyBanThongBaoMoi(String khoa, List<ThongBaoUngDung> danhSach) {
    Set<String> daThay = _maDaHienThi.putIfAbsent(khoa, () => <String>{});
    if (!_daKhoiTaoThongBao.contains(khoa)) {
      for (ThongBaoUngDung tb in danhSach) {
        daThay.add(tb.maThongBao);
      }
      _daKhoiTaoThongBao.add(khoa);
      return;
    }
    for (ThongBaoUngDung tb in danhSach) {
      if (daThay.add(tb.maThongBao) && !tb.daDoc) {
        int id = tb.maThongBao.hashCode.abs().remainder(100000);
        DichVuThongBao.instance.hienThiThongBao(
          id: id,
          tieuDe: tb.tieuDeDayDuVaiTro,
          noiDung: tb.noiDung,
        );
      }
    }
  }

  Stream<List<ThongBaoUngDung>> luongThongBao(String maNguoiNhan) {
    String khoa = _khoaNguoiNhan(maNguoiNhan);
    return _khoLuongThongBao.layLuong(khoa, () {
      if (!DieuKhienXacThuc.firebaseSanSang || maNguoiNhan.isEmpty) {
        return Stream.value([]);
      }
      return _db
          .collection('thong_bao')
          .where('maNguoiNhan', isEqualTo: maNguoiNhan)
          .snapshots()
          .map((snap) {
            List<ThongBaoUngDung> danhSach = snap.docs
                .map((doc) => ThongBaoUngDung.fromMap(doc.data()))
                .toList();
            danhSach.sort((a, b) => b.ngayTao.compareTo(a.ngayTao));
            _xuLyBanThongBaoMoi(khoa, danhSach);
            return danhSach;
          });
    });
  }

  Stream<int> luongSoChuaDoc(String maNguoiNhan) {
    return _khoLuongSoChuaDoc.layLuong(_khoaNguoiNhan(maNguoiNhan), () {
      return luongThongBao(
        maNguoiNhan,
      ).map((danhSach) => danhSach.where((tb) => !tb.daDoc).length);
    });
  }

  Future<void> guiThongBao({
    required String maNguoiNhan,
    required String tieuDe,
    required String noiDung,
    required LoaiThongBao loai,
    String? maLienKet,
    bool batThongBaoThietBi = false,
  }) async {
    if (!DieuKhienXacThuc.firebaseSanSang ||
        maNguoiNhan.isEmpty ||
        FirebaseAuth.instance.currentUser == null) {
      return;
    }
    try {
      String tieuDeSach = tieuDe.trim().isEmpty
          ? 'Thông báo'
          : tieuDe.trim();
      if (tieuDeSach.length > 200) {
        tieuDeSach = tieuDeSach.substring(0, 200);
      }
      String noiDungSach = noiDung.trim().isEmpty
          ? 'Bạn có cập nhật mới.'
          : noiDung.trim();
      if (noiDungSach.length > 1000) {
        noiDungSach = '${noiDungSach.substring(0, 997)}...';
      }
      _demMaTam++;
      String ma =
          'tb_${DateTime.now().microsecondsSinceEpoch}_${_demMaTam}_${maNguoiNhan.hashCode.abs()}';
      ThongBaoUngDung thongBao = ThongBaoUngDung(
        maThongBao: ma,
        maNguoiNhan: maNguoiNhan,
        tieuDe: tieuDeSach,
        noiDung: noiDungSach,
        loai: loai,
        maLienKet: maLienKet,
        daDoc: false,
        ngayTao: DateTime.now(),
      );
      await _db.collection('thong_bao').doc(ma).set(thongBao.toMap());
      if (batThongBaoThietBi) {
        await DichVuThongBao.instance.hienThiThongBao(
          tieuDe: tieuDeSach,
          noiDung: noiDungSach,
        );
      }
    } catch (_) {}
  }

  Future<void> danhDauDaDoc(String maThongBao) async {
    if (!DieuKhienXacThuc.firebaseSanSang ||
        maThongBao.isEmpty ||
        FirebaseAuth.instance.currentUser == null) {
      return;
    }
    try {
      await _db.collection('thong_bao').doc(maThongBao).update({'daDoc': true});
    } catch (_) {}
  }

  Future<String?> danhDauTatCaDaDoc(String maNguoiNhan) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (!DieuKhienXacThuc.firebaseSanSang || uid == null || uid != maNguoiNhan) {
      return 'Không thể cập nhật thông báo lúc này.';
    }
    try {
      QuerySnapshot<Map<String, dynamic>> snap = await _db
          .collection('thong_bao')
          .where('maNguoiNhan', isEqualTo: maNguoiNhan)
          .get();
      List<QueryDocumentSnapshot<Map<String, dynamic>>> chuaDoc = snap.docs
          .where((doc) => doc.data()['daDoc'] != true)
          .toList();
      if (chuaDoc.isEmpty) {
        return null;
      }
      for (int i = 0; i < chuaDoc.length; i += 400) {
        WriteBatch lo = _db.batch();
        int ketThuc = (i + 400 < chuaDoc.length) ? i + 400 : chuaDoc.length;
        for (int j = i; j < ketThuc; j++) {
          lo.update(chuaDoc[j].reference, {'daDoc': true});
        }
        await lo.commit();
      }
      return null;
    } catch (loi) {
      return 'Không thể đánh dấu đã đọc: $loi';
    }
  }

  Future<void> xoaThongBao(String maThongBao) async {
    if (!DieuKhienXacThuc.firebaseSanSang ||
        maThongBao.isEmpty ||
        FirebaseAuth.instance.currentUser == null) {
      return;
    }
    try {
      await _db.collection('thong_bao').doc(maThongBao).delete();
    } catch (_) {}
  }
}
