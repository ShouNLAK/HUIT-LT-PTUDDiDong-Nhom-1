import 'package:intl/intl.dart';

class DinhDang {
  static final NumberFormat _dinhDangTien = NumberFormat('#,##0', 'vi_VN');
  static final DateFormat _dinhDangNgay = DateFormat('dd/MM/yyyy');
  static final DateFormat _dinhDangNgayGio = DateFormat('dd/MM/yyyy HH:mm');

  static bool laTatCa(String? giaTri) {
    if (giaTri == null || giaTri.trim().isEmpty) {
      return true;
    }
    return chuanHoaChuoiTimKiem(giaTri) == 'tat ca';
  }

  static String dinhDangMucLuong(double toiThieu, double toiDa) {
    if (toiThieu <= 0 && toiDa <= 0) {
      return 'Thỏa thuận';
    }
    String chuoiMin = _dinhDangTrieu(toiThieu);
    String chuoiMax = _dinhDangTrieu(toiDa);
    if (toiDa <= 0 || toiThieu == toiDa) {
      return '$chuoiMin triệu/tháng';
    }
    if (toiThieu <= 0) {
      return 'Lên đến $chuoiMax triệu/tháng';
    }
    return '$chuoiMin - $chuoiMax triệu';
  }

  static String _dinhDangTrieu(double giaTri) {
    double trieu = giaTri >= 100000 ? giaTri / 1000000 : giaTri;
    if (trieu == trieu.roundToDouble()) {
      return trieu.toInt().toString();
    }
    return trieu.toStringAsFixed(1);
  }

  static String dinhDangSoGon(double giaTri) {
    return giaTri == giaTri.roundToDouble()
        ? giaTri.toStringAsFixed(0)
        : giaTri.toString();
  }

  static String dinhDangSoTienVnd(double giaTri) {
    return '${_dinhDangTien.format(giaTri)} đ';
  }

  static String dinhDangNgay(DateTime? ngay) {
    if (ngay == null) {
      return 'Chưa cập nhật';
    }
    return _dinhDangNgay.format(ngay);
  }

  static String dinhDangNgayGio(DateTime? ngayGio) {
    if (ngayGio == null) {
      return 'Chưa cập nhật';
    }
    return _dinhDangNgayGio.format(ngayGio);
  }

  static String thoiGianTuongDoi(DateTime thoiDiem) {
    Duration khoang = DateTime.now().difference(thoiDiem);
    if (khoang.inMinutes < 1) {
      return 'Vừa xong';
    }
    if (khoang.inMinutes < 60) {
      return '${khoang.inMinutes} phút trước';
    }
    if (khoang.inHours < 24) {
      return '${khoang.inHours} giờ trước';
    }
    if (khoang.inDays < 30) {
      return '${khoang.inDays} ngày trước';
    }
    return _dinhDangNgay.format(thoiDiem);
  }

  static DateTime docNgayAnToan(dynamic giaTri, {DateTime? macDinh}) {
    if (giaTri is DateTime) {
      return giaTri;
    }
    if (giaTri is String) {
      DateTime? ketQua = DateTime.tryParse(giaTri);
      if (ketQua != null) {
        return ketQua;
      }
    }
    if (giaTri is int) {
      return DateTime.fromMillisecondsSinceEpoch(giaTri);
    }
    return macDinh ?? DateTime.now();
  }

  static DateTime? docNgayTuyChon(dynamic giaTri) {
    if (giaTri == null) {
      return null;
    }
    if (giaTri is DateTime) {
      return giaTri;
    }
    if (giaTri is String && giaTri.trim().isNotEmpty) {
      return DateTime.tryParse(giaTri);
    }
    if (giaTri is int) {
      return DateTime.fromMillisecondsSinceEpoch(giaTri);
    }
    return null;
  }

  static String chuanHoaChuoiTimKiem(String dauVao) {
    const String coDau =
        'aAeEoOuUiIdDyYáàạảãâấầậẩẫăắằặẳẵéèẹẻẽêếềệểễóòọỏõôốồộổỗơớờợởỡúùụủũưứừựửữíìịỉĩđýỳỵỷỹÁÀẠẢÃÂẤẦẬẨẪĂẮẰẶẲẴÉÈẸẺẼÊẾỀỆỂỄÓÒỌỎÕÔỐỒỘỔỖƠỚỜỢỞỠÚÙỤỦŨƯỨỪỰỬỮÍÌỊỈĨĐÝỲỴỶỸ';
    const String khongDau =
        'aAeEoOuUiIdDyYaaaaaaaaaaaaaaaaaeeeeeeeeeeeooooooooooooooooouuuuuuuuuuuiiiiidyyyyyAAAAAAAAAAAAAAAAAEEEEEEEEEEEOOOOOOOOOOOOOOOOOUUUUUUUUUUUIIIIIDYYYYY';
    StringBuffer ketQua = StringBuffer();
    for (int i = 0; i < dauVao.length; i++) {
      String kyTu = dauVao[i];
      int viTri = coDau.indexOf(kyTu);
      if (viTri >= 0 && viTri < khongDau.length) {
        ketQua.write(khongDau[viTri]);
      } else {
        ketQua.write(kyTu);
      }
    }
    return ketQua.toString().toLowerCase().trim();
  }

  static String layChuCaiDau(String ten) {
    List<String> phan = ten
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (phan.isEmpty) {
      return 'J';
    }
    String dau = String.fromCharCode(phan.first.runes.first);
    if (phan.length == 1) {
      return dau.toUpperCase();
    }
    String cuoi = String.fromCharCode(phan.last.runes.first);
    return (dau + cuoi).toUpperCase();
  }
}
