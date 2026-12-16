import '../mo_hinh/don_ung_tuyen.dart';
import '../mo_hinh/viec_lam.dart';

class PheuTuyenDung {
  final int tong;
  final int phongVan;
  final int moiNhanViec;
  final int daNhanViec;

  const PheuTuyenDung({
    required this.tong,
    required this.phongVan,
    required this.moiNhanViec,
    required this.daNhanViec,
  });
}

class QuyTacTuyenDung {
  QuyTacTuyenDung._();

  static const int soLuongTuyenToiDa = 999;

  static String? kiemTraSoLuongTuyen(String? giaTri, {int daTuyen = 0}) {
    int? so = int.tryParse((giaTri ?? '').trim());
    if (so == null || so < 1 || so > soLuongTuyenToiDa) {
      return 'Nhập số nguyên từ 1 đến $soLuongTuyenToiDa.';
    }
    if (so < daTuyen) {
      return 'Đã có $daTuyen người nhận việc, số lượng không được nhỏ hơn.';
    }
    return null;
  }

  static String? kiemTraNhanViec(DonUngTuyen don, ViecLam? viec) {
    String? loi = kiemTraTuChoiNhanViec(don);
    if (loi != null) {
      return loi;
    }
    if (viec == null) {
      return 'Tin tuyển dụng đã bị gỡ, hãy liên hệ nhà tuyển dụng.';
    }
    if (viec.daTuyenDu) {
      return 'Vị trí này đã tuyển đủ người.';
    }
    return null;
  }

  static String? kiemTraTuChoiNhanViec(DonUngTuyen don) {
    if (don.trangThai == TrangThaiDon.daNhanViec ||
        don.trangThai == TrangThaiDon.tuChoiNhanViec) {
      return 'Bạn đã trả lời lời mời này.';
    }
    if (don.trangThai != TrangThaiDon.trungTuyen) {
      return 'Đơn này chưa có lời mời nhận việc.';
    }
    return null;
  }

  static String? kiemTraDonDuocMoi(DonUngTuyen don) {
    if (!don.trangThai.dangXuLy) {
      return 'Đơn đã ở trạng thái "${don.trangThai.tenHienThi}".';
    }
    if (don.trangThai == TrangThaiDon.phongVan) {
      if (don.ketQuaPhongVan == KetQuaPhongVan.vangMat) {
        return 'Ứng viên vắng mặt. Hãy hẹn lại lịch hoặc từ chối hồ sơ.';
      }
      if (don.ketQuaPhongVan != KetQuaPhongVan.daPhongVan) {
        return 'Hãy ghi kết quả "Đã phỏng vấn" trước khi mời nhận việc.';
      }
    }
    return null;
  }

  static String? kiemTraMoiNhanViec(DonUngTuyen don, ViecLam? viec) {
    String? loi = kiemTraDonDuocMoi(don);
    if (loi != null) {
      return loi;
    }
    if (viec == null) {
      return 'Tin tuyển dụng không còn tồn tại.';
    }
    if (viec.daTuyenDu) {
      return 'Tin đã tuyển đủ ${viec.soLuongTuyen} người. '
          'Hãy tăng số lượng cần tuyển nếu muốn mời thêm.';
    }
    return null;
  }

  static String? canhBaoMoiDu(ViecLam viec, int soDangCho) {
    if (viec.soLuongTuyen == 0 || soDangCho + 1 <= viec.soChoConLai) {
      return null;
    }
    return 'Còn ${viec.soChoConLai} chỗ, đang có $soDangCho người chờ trả lời. '
        'Ai nhận trước sẽ được.';
  }

  static String? kiemTraGhiKetQua(DonUngTuyen don, DateTime bayGio) {
    if (don.trangThai != TrangThaiDon.phongVan || don.ngayPhongVan == null) {
      return 'Chỉ ghi được kết quả cho đơn đang ở bước phỏng vấn.';
    }
    if (don.ngayPhongVan!.isAfter(bayGio)) {
      return 'Chưa tới giờ phỏng vấn nên chưa ghi được kết quả.';
    }
    return null;
  }

  static PheuTuyenDung tinhPheu(List<DonUngTuyen> danhSach) {
    int daNhan = danhSach
        .where((d) => d.trangThai == TrangThaiDon.daNhanViec)
        .length;
    return PheuTuyenDung(
      tong: danhSach.length,
      phongVan: danhSach.where((d) => d.ngayPhongVan != null).length,
      moiNhanViec:
          daNhan +
          danhSach
              .where(
                (d) =>
                    d.trangThai == TrangThaiDon.trungTuyen ||
                    d.trangThai == TrangThaiDon.tuChoiNhanViec,
              )
              .length,
      daNhanViec: daNhan,
    );
  }

  static List<DonUngTuyen> lichSapToi(
    List<DonUngTuyen> danhSach,
    DateTime bayGio,
  ) {
    return _donCoLichHen(
      danhSach,
    ).where((d) => !d.ngayPhongVan!.isBefore(bayGio)).toList();
  }

  static List<DonUngTuyen> choGhiKetQua(
    List<DonUngTuyen> danhSach,
    DateTime bayGio,
  ) {
    return _donCoLichHen(danhSach)
        .where(
          (d) =>
              d.ngayPhongVan!.isBefore(bayGio) &&
              d.ketQuaPhongVan == KetQuaPhongVan.chuaGhi,
        )
        .toList();
  }

  static List<DonUngTuyen> _donCoLichHen(List<DonUngTuyen> danhSach) {
    return danhSach
        .where(
          (d) =>
              d.trangThai == TrangThaiDon.phongVan && d.ngayPhongVan != null,
        )
        .toList()
      ..sort((a, b) => a.ngayPhongVan!.compareTo(b.ngayPhongVan!));
  }
}
