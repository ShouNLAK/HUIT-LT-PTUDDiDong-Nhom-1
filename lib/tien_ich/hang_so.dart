import 'dinh_dang.dart';

class DuLieuHangSo {
  static const String tenUngDung = 'JobConnect';
  static const String khauHieu = 'Kết nối đúng việc, chạm tới tương lai';

  static List<String> danhSachViTriTuyenDung = [
    'Lập trình viên Flutter',
    'Lập trình viên Mobile (Android/iOS)',
    'Lập trình viên Backend',
    'Lập trình viên Frontend',
    'Lập trình viên Full-stack',
    'Thiết kế UI/UX',
    'Kiểm thử phần mềm (QA/QC)',
    'Phân tích nghiệp vụ (BA)',
    'Quản trị dự án (PM)',
    'Chuyên viên Digital Marketing',
    'Nhân viên Kinh doanh (Sales)',
    'Chuyên viên Nhân sự (HR)',
    'Kế toán - Tài chính',
    'Phân tích dữ liệu (Data Analyst)',
    'Kỹ sư hệ thống / DevOps',
    'Kỹ sư AI / Dữ liệu',
    'Quản lý Vận hành & Logistics',
    'Chuyên viên Chăm sóc khách hàng',
  ];

  static List<String> danhSachNganhNghe = [
    'Tất cả',
    'Công nghệ thông tin',
    'Thiết kế - Sáng tạo',
    'Kinh doanh - Bán hàng',
    'Marketing - Truyền thông',
    'Nhân sự - Hành chính',
    'Kế toán - Tài chính',
    'Thương mại điện tử',
    'Sản xuất - Kỹ thuật',
    'Logistics - Chuỗi cung ứng',
  ];

  static List<String> danhSach34TinhThanh = [
    'TP. Hà Nội',
    'TP. Hồ Chí Minh',
    'TP. Hải Phòng',
    'TP. Đà Nẵng',
    'TP. Cần Thơ',
    'TP. Huế',
    'An Giang',
    'Bắc Ninh',
    'Cà Mau',
    'Cao Bằng',
    'Đắk Lắk',
    'Điện Biên',
    'Đồng Nai',
    'Đồng Tháp',
    'Gia Lai',
    'Hà Tĩnh',
    'Hưng Yên',
    'Khánh Hòa',
    'Lai Châu',
    'Lâm Đồng',
    'Lạng Sơn',
    'Lào Cai',
    'Nghệ An',
    'Ninh Bình',
    'Phú Thọ',
    'Quảng Ngãi',
    'Quảng Ninh',
    'Quảng Trị',
    'Sơn La',
    'Tây Ninh',
    'Thái Nguyên',
    'Thanh Hóa',
    'Tuyên Quang',
    'Vĩnh Long',
  ];

  static List<String> get danhSachDiaDiem => [
    'Tất cả',
    ...danhSach34TinhThanh,
    'Làm từ xa',
  ];

  static List<String> get danhSachDiaDiemDangTin => [
    ...danhSach34TinhThanh,
    'Làm từ xa',
  ];

  static List<String> danhSachHinhThucLamViec = [
    'Tất cả',
    'Toàn thời gian',
    'Bán thời gian',
    'Thực tập',
    'Làm từ xa',
    'Theo dự án',
  ];

  static List<String> danhSachCapBac = [
    'Tất cả',
    'Thực tập sinh',
    'Mới ra trường',
    'Nhân viên',
    'Trưởng nhóm',
    'Quản lý',
    'Giám đốc / Điều hành',
  ];

  static List<String> danhSachQuyMoCongTy = [
    'Dưới 50 nhân sự',
    '50 - 150 nhân sự',
    '150 - 500 nhân sự',
    'Trên 500 nhân sự',
  ];

  static List<String> kyNangGoiY = [
    'Flutter',
    'Dart',
    'Firebase',
    'SQLite',
    'REST API',
    'Git',
    'Figma',
    'Java',
    'Kotlin',
    'React',
    'Node.js',
    'SQL Server',
    'Python',
    'Docker',
    'UI/UX',
    'Giao tiếp',
    'Làm việc nhóm',
    'Tiếng Anh',
  ];

  static List<String> mauThuGioiThieu = [
    'Tôi đã tìm hiểu kỹ về vị trí này và tin rằng kinh nghiệm thực tế cùng tinh thần cầu tiến của mình sẽ đóng góp tích cực cho đội ngũ công ty.',
    'Với nền tảng kiến thức vững chắc và khả năng học hỏi nhanh, tôi mong muốn được tham gia phỏng vấn để trao đổi chi tiết hơn về giá trị tôi có thể mang lại.',
    'Tôi rất ấn tượng với văn hóa và định hướng phát triển của quý công ty, hy vọng có cơ hội đồng hành lâu dài ở vị trí ứng tuyển.',
  ];

  static const double viDoMacDinh = 10.7769;
  static const double kinhDoMacDinh = 106.7009;

  static Map<String, List<double>> toaDoTheoThanhPho = {
    'TP. Hà Nội': [21.0285, 105.8542],
    'TP. Hồ Chí Minh': [10.7769, 106.7009],
    'TP. Hải Phòng': [20.8449, 106.6881],
    'TP. Đà Nẵng': [16.0544, 108.2022],
    'TP. Cần Thơ': [10.0452, 105.7469],
    'TP. Huế': [16.4637, 107.5909],
    'An Giang': [10.3864, 105.4352],
    'Bắc Ninh': [21.1861, 106.0763],
    'Cà Mau': [9.1768, 105.1524],
    'Cao Bằng': [22.6657, 106.2579],
    'Đắk Lắk': [12.6662, 108.0378],
    'Điện Biên': [21.3860, 103.0230],
    'Đồng Nai': [10.9574, 106.8427],
    'Đồng Tháp': [10.4530, 105.6365],
    'Gia Lai': [13.9833, 108.0000],
    'Hà Tĩnh': [18.3428, 105.9057],
    'Hưng Yên': [20.6464, 106.0511],
    'Khánh Hòa': [12.2388, 109.1967],
    'Lai Châu': [22.3964, 103.4582],
    'Lâm Đồng': [11.9404, 108.4583],
    'Lạng Sơn': [21.8537, 106.7615],
    'Lào Cai': [22.4856, 103.9707],
    'Nghệ An': [18.6796, 105.6813],
    'Ninh Bình': [20.2506, 105.9745],
    'Phú Thọ': [21.3227, 105.4020],
    'Quảng Ngãi': [15.1205, 108.7923],
    'Quảng Ninh': [20.9599, 107.0425],
    'Quảng Trị': [16.8163, 107.1003],
    'Sơn La': [21.3270, 103.9144],
    'Tây Ninh': [11.3100, 106.0983],
    'Thái Nguyên': [21.5672, 105.8252],
    'Thanh Hóa': [19.8067, 105.7852],
    'Tuyên Quang': [21.8233, 105.2142],
    'Vĩnh Long': [10.2537, 105.9722],
    'Làm từ xa': [10.8062, 106.6286],
  };

  static bool daDongBoTuFirebase = false;

  static void capNhatTuFirebase(Map<String, dynamic> duLieu) {
    List<String> docDanhSach(String khoa, List<String> macDinh) {
      dynamic giaTri = duLieu[khoa];
      if (giaTri is List && giaTri.isNotEmpty) {
        return giaTri
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return macDinh;
    }

    danhSachViTriTuyenDung = docDanhSach(
      'viTriTuyenDung',
      danhSachViTriTuyenDung,
    );
    danhSachNganhNghe = docDanhSach('nganhNghe', danhSachNganhNghe);
    danhSach34TinhThanh = docDanhSach('tinhThanh', danhSach34TinhThanh);
    danhSachHinhThucLamViec = docDanhSach(
      'hinhThucLamViec',
      danhSachHinhThucLamViec,
    );
    danhSachCapBac = docDanhSach('capBac', danhSachCapBac);
    danhSachQuyMoCongTy = docDanhSach('quyMoCongTy', danhSachQuyMoCongTy);
    kyNangGoiY = docDanhSach('kyNangGoiY', kyNangGoiY);
    mauThuGioiThieu = docDanhSach('mauThuGioiThieu', mauThuGioiThieu);

    dynamic toaDoMap = duLieu['toaDoTinhThanh'];
    if (toaDoMap is Map) {
      Map<String, List<double>> ketQua = {};
      toaDoMap.forEach((k, v) {
        if (v is List && v.length >= 2 && v[0] is num && v[1] is num) {
          ketQua[k.toString()] = [
            (v[0] as num).toDouble(),
            (v[1] as num).toDouble(),
          ];
        }
      });
      if (ketQua.isNotEmpty) {
        toaDoTheoThanhPho = ketQua;
      }
    }
    daDongBoTuFirebase = true;
  }

  static List<double> layToaDoMacDinhTheoDiaDiem(String diaDiem) {
    String chuan = chuanHoaGiaTriDanhMuc(
      diaDiem,
      danhSachDiaDiem,
      macDinh: 'TP. Hồ Chí Minh',
    );
    return toaDoTheoThanhPho[chuan] ?? [viDoMacDinh, kinhDoMacDinh];
  }

  // Anh xa cac chuoi khong dau cu ve gia tri co dau trong danh muc hien tai
  static String chuanHoaGiaTriDanhMuc(
    String dauVao,
    List<String> danhMuc, {
    required String macDinh,
  }) {
    if (danhMuc.contains(dauVao)) {
      return dauVao;
    }
    String sach = DinhDang.chuanHoaChuoiTimKiem(dauVao);
    for (String muc in danhMuc) {
      if (DinhDang.chuanHoaChuoiTimKiem(muc) == sach) {
        return muc;
      }
    }
    if (sach.contains('ho chi minh')) {
      return danhMuc.contains('TP. Hồ Chí Minh') ? 'TP. Hồ Chí Minh' : macDinh;
    }
    if (sach.contains('ha noi')) {
      return danhMuc.contains('TP. Hà Nội') ? 'TP. Hà Nội' : macDinh;
    }
    if (sach.contains('da nang')) {
      return danhMuc.contains('TP. Đà Nẵng') ? 'TP. Đà Nẵng' : macDinh;
    }
    if (sach.contains('can tho')) {
      return danhMuc.contains('TP. Cần Thơ') ? 'TP. Cần Thơ' : macDinh;
    }
    if (sach.contains('hai phong')) {
      return danhMuc.contains('TP. Hải Phòng') ? 'TP. Hải Phòng' : macDinh;
    }
    if (sach.contains('hue')) {
      return danhMuc.contains('TP. Huế') ? 'TP. Huế' : macDinh;
    }
    return danhMuc.contains(macDinh) ? macDinh : danhMuc.first;
  }
}
