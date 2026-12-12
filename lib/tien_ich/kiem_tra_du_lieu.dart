class KiemTraDuLieu {
  static final RegExp _bieuThucEmail = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp _bieuThucSoDienThoai = RegExp(r'^0[0-9]{9,10}$');

  static const List<String> duoiTepCvHopLe = [
    'pdf',
    'doc',
    'docx',
    'txt',
    'png',
    'jpg',
    'jpeg',
  ];

  static const int dungLuongTepToiDa = 10 * 1024 * 1024;
  static const int dungLuongAnhCloudToiDa = 200 * 1024;
  static const int dungLuongCvCloudToiDa = 650 * 1024;

  static String? kiemTraBatBuoc(
    String? giaTri,
    String tenTruong, {
    int? toiDa,
  }) {
    if (giaTri == null || giaTri.trim().isEmpty) {
      return 'Vui lòng nhập $tenTruong';
    }
    if (toiDa != null && giaTri.trim().length > toiDa) {
      return '$tenTruong không vượt quá $toiDa ký tự';
    }
    return null;
  }

  static String? kiemTraDoDaiToiThieu(
    String? giaTri,
    String tenTruong,
    int toiThieu, {
    int? toiDa,
  }) {
    String? loi = kiemTraBatBuoc(giaTri, tenTruong, toiDa: toiDa);
    if (loi != null) {
      return loi;
    }
    if (giaTri!.trim().length < toiThieu) {
      return '$tenTruong phải có ít nhất $toiThieu ký tự';
    }
    return null;
  }

  static String? kiemTraDoDaiToiDa(
    String? giaTri,
    String tenTruong,
    int toiDa,
  ) {
    String chuoi = (giaTri ?? '').trim();
    if (chuoi.length > toiDa) {
      return '$tenTruong không vượt quá $toiDa ký tự';
    }
    return null;
  }

  static String? kiemTraEmail(String? giaTri) {
    String? loi = kiemTraBatBuoc(giaTri, 'email', toiDa: 200);
    if (loi != null) {
      return loi;
    }
    if (!_bieuThucEmail.hasMatch(giaTri!.trim())) {
      return 'Email không đúng định dạng';
    }
    return null;
  }

  static String? kiemTraMatKhau(String? giaTri) {
    if (giaTri == null || giaTri.trim().isEmpty) {
      return 'Vui lòng nhập mật khẩu';
    }
    if (giaTri.length < 6) {
      return 'Mật khẩu phải có ít nhất 6 ký tự';
    }
    if (giaTri.length > 128) {
      return 'Mật khẩu không vượt quá 128 ký tự';
    }
    return null;
  }

  static String? kiemTraXacNhanMatKhau(String? giaTri, String matKhauGoc) {
    if (giaTri == null || giaTri.isEmpty) {
      return 'Vui lòng nhập xác nhận mật khẩu';
    }
    if (giaTri != matKhauGoc) {
      return 'Mật khẩu xác nhận không khớp';
    }
    return null;
  }

  static String chuanHoaSoDienThoai(String? giaTri) {
    return (giaTri ?? '').trim().replaceAll(RegExp(r'[\s.-]'), '');
  }

  static String? kiemTraSoDienThoai(String? giaTri, {bool batBuoc = true}) {
    String chuoi = chuanHoaSoDienThoai(giaTri);
    if (chuoi.isEmpty) {
      return batBuoc ? 'Vui lòng nhập số điện thoại' : null;
    }
    if (!_bieuThucSoDienThoai.hasMatch(chuoi)) {
      return 'Số điện thoại gồm 10–11 chữ số và bắt đầu bằng số 0';
    }
    return null;
  }

  static String? kiemTraDuongDanWeb(String? giaTri) {
    String chuoi = (giaTri ?? '').trim();
    if (chuoi.isEmpty) {
      return null;
    }
    if (chuoi.length > 300 || chuoi.contains(' ')) {
      return 'Website không hợp lệ hoặc quá dài';
    }
    Uri? uri = Uri.tryParse(chuoi);
    String host = uri?.host ?? '';
    bool hopLe =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        host.isNotEmpty &&
        host.contains('.') &&
        !host.startsWith('.') &&
        !host.endsWith('.') &&
        !host.contains('..');
    if (!hopLe) {
      return 'Website phải bắt đầu bằng http:// hoặc https://';
    }
    return null;
  }

  static double? phanTichSoHopLe(String? giaTri) {
    String chuoi = (giaTri ?? '').trim().replaceAll(',', '.');
    if (chuoi.isEmpty) {
      return null;
    }
    double? so = double.tryParse(chuoi);
    if (so == null || !so.isFinite) {
      return null;
    }
    return so;
  }

  static String? kiemTraMucLuong(String? giaTri, {bool batBuoc = false}) {
    String chuoi = (giaTri ?? '').trim();
    if (chuoi.isEmpty) {
      return batBuoc ? 'Vui lòng nhập mức lương' : null;
    }
    double? so = phanTichSoHopLe(chuoi);
    if (so == null || so < 0 || so > 1000) {
      return 'Nhập số triệu VNĐ hợp lệ (0 - 1000)';
    }
    return null;
  }

  static String? kiemTraKhoangLuong(String? minStr, String? maxStr) {
    String? loiMin = kiemTraMucLuong(minStr, batBuoc: true);
    if (loiMin != null) {
      return loiMin;
    }
    String? loiMax = kiemTraMucLuong(maxStr, batBuoc: true);
    if (loiMax != null) {
      return loiMax;
    }
    double? minVal = phanTichSoHopLe(minStr);
    double? maxVal = phanTichSoHopLe(maxStr);
    if (minVal == null || maxVal == null || maxVal < minVal) {
      return 'Lương tối đa phải lớn hơn hoặc bằng lương tối thiểu';
    }
    return null;
  }

  static String? kiemTraHanNop(DateTime hanNop) {
    DateTime homNay = DateTime.now();
    DateTime dauNgayHomNay = DateTime(homNay.year, homNay.month, homNay.day);
    if (hanNop.isBefore(dauNgayHomNay)) {
      return 'Hạn nộp hồ sơ không được nhỏ hơn ngày hôm nay';
    }
    return null;
  }

  static String? kiemTraTepCvHopLe(String tenTep, int kichThuocByte) {
    String tenSach = tenTep.trim();
    if (tenSach.isEmpty || !tenSach.contains('.')) {
      return 'Tên tệp không hợp lệ';
    }
    if (tenSach.length > 255) {
      return 'Tên tệp không vượt quá 255 ký tự';
    }
    String duoi = tenSach.split('.').last.toLowerCase();
    if (!duoiTepCvHopLe.contains(duoi)) {
      return 'Chỉ hỗ trợ tệp PDF, DOC, DOCX, TXT, PNG hoặc JPG';
    }
    if (kichThuocByte <= 0) {
      return 'Tệp không có dữ liệu hoặc bị hỏng';
    }
    if (kichThuocByte > dungLuongTepToiDa) {
      return 'Dung lượng tệp tối đa 10 MB';
    }
    return null;
  }

  static String rutGonTenTep(String tenTep, {int toiDa = 200}) {
    String sach = tenTep.trim();
    if (sach.length <= toiDa) {
      return sach;
    }
    int viTriCham = sach.lastIndexOf('.');
    if (viTriCham > 0 && viTriCham < sach.length - 1) {
      String duoi = sach.substring(viTriCham);
      int phanTenToiDa = toiDa - duoi.length;
      if (phanTenToiDa > 0) {
        return '${sach.substring(0, phanTenToiDa)}$duoi';
      }
    }
    return sach.substring(0, toiDa);
  }
}
