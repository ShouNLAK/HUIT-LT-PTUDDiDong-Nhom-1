import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:huit_lt_ptuddidong_nhom_1/dich_vu/dich_vu_ai_cv.dart';
import 'package:huit_lt_ptuddidong_nhom_1/dich_vu/dich_vu_ban_do.dart';
import 'package:huit_lt_ptuddidong_nhom_1/dich_vu/dich_vu_tep_va_anh.dart';
import 'package:huit_lt_ptuddidong_nhom_1/dich_vu/dich_vu_thoi_tiet.dart';
import 'package:huit_lt_ptuddidong_nhom_1/dieu_khien/dieu_khien_thong_bao.dart';
import 'package:huit_lt_ptuddidong_nhom_1/dieu_khien/dieu_khien_ung_tuyen.dart';
import 'package:huit_lt_ptuddidong_nhom_1/dieu_khien/dieu_khien_viec_lam.dart';
import 'package:huit_lt_ptuddidong_nhom_1/dieu_khien/dieu_khien_xac_thuc.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/chung/man_hinh_ban_do.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/chung/man_hinh_chao.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/chung/man_hinh_doi_mat_khau.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/nha_tuyen_dung/khung_nha_tuyen_dung.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/nha_tuyen_dung/man_hinh_bieu_mau_tin.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/nha_tuyen_dung/man_hinh_quan_ly_tin.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/nha_tuyen_dung/man_hinh_quan_ly_ung_vien.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/nha_tuyen_dung/man_hinh_xem_cv_ung_vien.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/ung_vien/khung_ung_vien.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/ung_vien/man_hinh_don_ung_tuyen.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/ung_vien/man_hinh_ho_so_ung_vien.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/ung_vien/man_hinh_kham_pha.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/ung_vien/man_hinh_nop_don.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/ung_vien/man_hinh_tao_xem_cv.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/ung_vien/man_hinh_tim_kiem.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/xac_thuc/man_hinh_dang_ky.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/xac_thuc/man_hinh_dang_nhap.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/bo_loc_viec_lam.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/cv_ung_vien.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/don_ung_tuyen.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/ho_so_cong_ty.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/ho_so_ung_vien.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/lich_su_tim_kiem.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/nguoi_dung.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/thong_bao.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/viec_lam.dart';
import 'package:huit_lt_ptuddidong_nhom_1/thanh_phan/chon_nhieu_vi_tri.dart';
import 'package:huit_lt_ptuddidong_nhom_1/thanh_phan/chon_tinh_thanh_sheet.dart';
import 'package:huit_lt_ptuddidong_nhom_1/thanh_phan/danh_sach_rut_gon.dart';
import 'package:huit_lt_ptuddidong_nhom_1/thanh_phan/huy_hieu_phu_hop.dart';
import 'package:huit_lt_ptuddidong_nhom_1/thanh_phan/khung_hien_thi_cv.dart';
import 'package:huit_lt_ptuddidong_nhom_1/thanh_phan/khung_trao_doi_don.dart';
import 'package:huit_lt_ptuddidong_nhom_1/thanh_phan/khung_trong.dart';
import 'package:huit_lt_ptuddidong_nhom_1/thanh_phan/khung_xuong_tai_du_lieu.dart';
import 'package:huit_lt_ptuddidong_nhom_1/thanh_phan/nut_bam_xu_ly.dart';
import 'package:huit_lt_ptuddidong_nhom_1/thanh_phan/the_viec_lam.dart';
import 'package:huit_lt_ptuddidong_nhom_1/tien_ich/dinh_dang.dart';
import 'package:huit_lt_ptuddidong_nhom_1/tien_ich/giao_dien_chung.dart';
import 'package:huit_lt_ptuddidong_nhom_1/tien_ich/hang_so.dart';
import 'package:huit_lt_ptuddidong_nhom_1/tien_ich/kiem_tra_du_lieu.dart';
import 'package:huit_lt_ptuddidong_nhom_1/tien_ich/luong_du_lieu.dart';

void main() {
  group('Kiem tra du lieu nhap', () {
    test('Email va mat khau hop le / khong hop le', () {
      expect(KiemTraDuLieu.kiemTraEmail(''), isNotNull);
      expect(KiemTraDuLieu.kiemTraEmail('sai-dinh-dang'), isNotNull);
      expect(KiemTraDuLieu.kiemTraEmail('ungvien@huit.edu.vn'), isNull);

      expect(KiemTraDuLieu.kiemTraMatKhau('12345'), isNotNull);
      expect(KiemTraDuLieu.kiemTraMatKhau('123456'), isNull);
      expect(
        KiemTraDuLieu.kiemTraXacNhanMatKhau('123456', '654321'),
        isNotNull,
      );
      expect(KiemTraDuLieu.kiemTraXacNhanMatKhau('123456', '123456'), isNull);
    });

    test('So dien thoai, website, khoang luong va tep CV', () {
      expect(KiemTraDuLieu.kiemTraSoDienThoai('0912345678'), isNull);
      expect(KiemTraDuLieu.kiemTraSoDienThoai('12345'), isNotNull);

      expect(KiemTraDuLieu.kiemTraDuongDanWeb('https://huit.edu.vn'), isNull);
      expect(KiemTraDuLieu.kiemTraDuongDanWeb('ftp://khonghople'), isNotNull);

      expect(KiemTraDuLieu.kiemTraKhoangLuong('25', '15'), isNotNull);
      expect(KiemTraDuLieu.kiemTraKhoangLuong('15', '25'), isNull);

      expect(KiemTraDuLieu.kiemTraTepCvHopLe('cv.pdf', 1024), isNull);
      expect(KiemTraDuLieu.kiemTraTepCvHopLe('virus.exe', 1024), isNotNull);
      expect(
        KiemTraDuLieu.kiemTraTepCvHopLe('cv.pdf', 11 * 1024 * 1024),
        isNotNull,
      );
    });
  });

  group('Mo hinh va Logic nghiep vu', () {
    test('Chuyen doi toMap / fromMap cho ViecLam va HoSoUngVien', () {
      HoSoUngVien hoSoGoc = const HoSoUngVien(
        maNguoiDung: 'uv1',
        soDienThoai: '0901234567',
        viTriMongMuon: ['Lập trình viên Flutter', 'Thiết kế UI/UX'],
        kyNang: ['Flutter', 'Firebase', 'SQLite'],
        kinhNghiem: '1 năm Flutter',
        hocVan: 'Đại học Công Thương',
        mucTieuNgheNghiep: 'Phát triển app di động',
      );
      HoSoUngVien hoSoDocLai = HoSoUngVien.fromMap(hoSoGoc.toMap());
      expect(hoSoDocLai.viTriMongMuon.length, 2);
      expect(hoSoDocLai.phanTramHoanThien, 100);

      DateTime han = DateTime.now().add(const Duration(days: 10));
      ViecLam viecGoc = ViecLam(
        maViecLam: 'v1',
        maNhaTuyenDung: 'ntd1',
        tieuDe: 'Lập trình viên Flutter',
        tenCongTy: 'VNG Tech',
        diaDiem: 'TP. Hồ Chí Minh',
        nganhNghe: 'Công nghệ thông tin',
        capBac: 'Nhân viên',
        hinhThucLamViec: 'Toàn thời gian',
        luongToiThieu: 15,
        luongToiDa: 25,
        moTa: 'Mô tả công việc Flutter',
        yeuCau: 'Biết Dart, Firebase',
        kyNangYeuCau: const ['Flutter', 'Firebase'],
        hanNop: han,
        ngayTao: DateTime.now(),
      );
      ViecLam viecDocLai = ViecLam.fromMap(viecGoc.toMap());
      expect(viecDocLai.chuoiMucLuong, '15 - 25 triệu');
      expect(viecDocLai.dangNhanHoSo, isTrue);

      int diem = DieuKhienViecLam.instance.tinhDiemPhuHop(
        viecDocLai,
        hoSoDocLai,
      );
      expect(diem, greaterThan(0));

      List<ViecLam> ketQuaLoc = DieuKhienViecLam.instance.locVaSapXepViecLam(
        danhSachGoc: [viecDocLai],
        tuKhoa: 'flutter',
        boLoc: const BoLocViecLam(
          diaDiem: 'TP. Hồ Chí Minh',
          luongToiThieu: 10,
        ),
      );
      expect(ketQuaLoc.length, 1);

      DonUngTuyen don = DonUngTuyen(
        maDon: 'd1',
        maViecLam: 'v1',
        maNhaTuyenDung: 'ntd1',
        maUngVien: 'uv1',
        tieuDeViecLam: 'Lập trình viên Flutter',
        tenCongTy: 'VNG Tech',
        diaDiemViecLam: 'TP. Hồ Chí Minh',
        mucLuongHienThi: '15 - 25 triệu',
        hinhThucLamViec: 'Toàn thời gian',
        tenUngVien: 'Nguyễn Văn A',
        emailUngVien: 'a@test.com',
        soDienThoaiUngVien: '0901234567',
        tenCv: 'CV Flutter',
        tenTepCv: 'cv_flutter.pdf',
        ngayNop: DateTime.now(),
      );
      expect(DonUngTuyen.fromMap(don.toMap()).laDonDangHoatDong, isTrue);
    });

    test('Chuan hoa chuoi va gia tri danh muc tieng Viet', () {
      expect(
        DinhDang.chuanHoaChuoiTimKiem('Lập Trình Viên ĐÀ NẴNG'),
        'lap trinh vien da nang',
      );
      expect(DinhDang.laTatCa('Tat ca'), isTrue);
      expect(DinhDang.laTatCa('Tất cả'), isTrue);
      expect(DinhDang.laTatCa('TP. Hồ Chí Minh'), isFalse);

      expect(
        DuLieuHangSo.chuanHoaGiaTriDanhMuc(
          'TP. Ho Chi Minh',
          DuLieuHangSo.danhSach34TinhThanh,
          macDinh: 'TP. Hà Nội',
        ),
        'TP. Hồ Chí Minh',
      );
      expect(
        DuLieuHangSo.chuanHoaGiaTriDanhMuc(
          'Toan thoi gian',
          DuLieuHangSo.danhSachHinhThucLamViec,
          macDinh: 'Toàn thời gian',
        ),
        'Toàn thời gian',
      );
      expect(VaiTroNguoiDung.ungVien.tenHienThi, 'Ứng viên');
      expect(VaiTroNguoiDung.nhaTuyenDung.tenHienThi, 'Nhà tuyển dụng');
      expect(TrangThaiDon.daNop.tenHienThi, 'Đã nộp');
      expect(TrangThaiDon.phongVan.tenHienThi, 'Mời phỏng vấn');
      expect(TrangThaiDon.trungTuyen.tenHienThi, 'Mời nhận việc');
    });

    test('Du 34 tinh thanh Viet Nam va tep JSON restore Firebase hop le', () {
      expect(DuLieuHangSo.danhSach34TinhThanh.length, 34);
      expect(DuLieuHangSo.danhSach34TinhThanh, containsAll([
        'TP. Hà Nội',
        'TP. Hồ Chí Minh',
        'TP. Huế',
        'Cà Mau',
        'An Giang',
        'Lâm Đồng',
      ]));
      for (String tinh in DuLieuHangSo.danhSachDiaDiemDangTin) {
        List<double> toaDo = DuLieuHangSo.layToaDoMacDinhTheoDiaDiem(tinh);
        expect(toaDo.length, 2);
      }

      File tepJson = File('assets/du_lieu_khoi_phuc_firebase.json');
      expect(tepJson.existsSync(), isTrue);
      Map<String, dynamic> banSao =
          jsonDecode(tepJson.readAsStringSync()) as Map<String, dynamic>;
      Map<String, dynamic> cauHinh =
          banSao['cauHinhDanhMuc'] as Map<String, dynamic>;
      expect((cauHinh['tinhThanh'] as List).length, 34);
      expect((banSao['hoSoCongTy'] as List).isNotEmpty, isTrue);
      expect((banSao['viecLam'] as List).isNotEmpty, isTrue);

      DuLieuHangSo.capNhatTuFirebase(cauHinh);
      expect(DuLieuHangSo.daDongBoTuFirebase, isTrue);
      expect(DuLieuHangSo.danhSach34TinhThanh.length, 34);
    });
  });

  group('Kiem thu giao dien Widget', () {
    testWidgets('Man hinh Chao va Dang nhap hien thi vai tro + MXH', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: const ManHinhChao(boQuaTuDongChuyen: true),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('JobConnect'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: const ManHinhDangNhap(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ứng viên'), findsOneWidget);
      expect(find.text('Nhà tuyển dụng'), findsOneWidget);
      expect(find.text('Đăng nhập bằng Email'), findsOneWidget);
      expect(find.text('Google'), findsOneWidget);
      expect(find.text('Facebook'), findsOneWidget);
      expect(find.text('Đăng ký Ứng viên'), findsOneWidget);

      await tester.tap(find.text('Nhà tuyển dụng'));
      await tester.pumpAndSettle();
      expect(find.text('Đăng ký Nhà tuyển dụng'), findsOneWidget);
    });

    testWidgets('Chon 34 tinh thanh va tim kiem loc theo ten co/khong dau', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: const Scaffold(
            body: ChonTinhThanhSheet(
              giaTriHienTai: 'TP. Hồ Chí Minh',
              baoGomTatCa: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('TP. Hồ Chí Minh'), findsWidgets);
      expect(find.text('TP. Hà Nội'), findsWidgets);

      await tester.enterText(find.byType(TextField), 'lam dong');
      await tester.pumpAndSettle();
      expect(find.text('Lâm Đồng'), findsOneWidget);
      expect(find.text('Cà Mau'), findsNothing);

      await tester.enterText(find.byType(TextField), 'an giang');
      await tester.pumpAndSettle();
      expect(find.text('An Giang'), findsOneWidget);
      expect(find.text('Lâm Đồng'), findsNothing);
    });

    testWidgets('Chon nhieu vi tri mong muon va Man hinh Dang ky', (
      tester,
    ) async {
      List<String> daChon = [];
      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (ctx, capNhat) => ChonNhieuViTri(
                  danhSachDaChon: daChon,
                  khiThayDoi: (moi) => capNhat(() => daChon = moi),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Lập trình viên Flutter'));
      await tester.pump();
      await tester.tap(find.text('Thiết kế UI/UX'));
      await tester.pump();
      expect(daChon.length, 2);
      expect(find.text('Đã chọn: 2'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: const ManHinhDangKy(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ứng viên'), findsOneWidget);
      expect(find.text('Nhà tuyển dụng'), findsOneWidget);
    });

    testWidgets('Man hinh Nop don, Xem CV ung vien va Bieu mau tin', (
      tester,
    ) async {
      DieuKhienXacThuc.instance.nguoiDungHienTai = NguoiDung(
        maNguoiDung: 'uv_test',
        email: 'ungvien@test.com',
        hoTen: 'Nguyễn Văn An',
        vaiTro: VaiTroNguoiDung.ungVien,
        ngayTao: DateTime.now(),
      );
      DieuKhienXacThuc.instance.hoSoUngVienHienTai = const HoSoUngVien(
        maNguoiDung: 'uv_test',
        soDienThoai: '0901234567',
        viTriMongMuon: ['Lập trình viên Flutter'],
        kyNang: ['Flutter', 'Firebase'],
        kinhNghiem: '1 năm',
        hocVan: 'HUIT',
        mucTieuNgheNghiep: 'Phát triển app di động',
      );

      ViecLam viecMau = ViecLam(
        maViecLam: 'v_test',
        maNhaTuyenDung: 'ntd_test',
        tieuDe: 'Lập trình viên Flutter',
        tenCongTy: 'VNG Tech',
        diaDiem: 'TP. Hồ Chí Minh',
        nganhNghe: 'Công nghệ thông tin',
        capBac: 'Nhân viên',
        hinhThucLamViec: 'Toàn thời gian',
        luongToiThieu: 15,
        luongToiDa: 25,
        moTa: 'Mô tả công việc',
        yeuCau: 'Yêu cầu Dart/Flutter',
        hanNop: DateTime.now().add(const Duration(days: 20)),
        ngayTao: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: ManHinhNopDon(viecLam: viecMau),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('CV đã có'), findsOneWidget);
      expect(find.text('Tải CV mới'), findsOneWidget);
      expect(find.text('Gửi hồ sơ ứng tuyển'), findsOneWidget);

      DonUngTuyen donMau = DonUngTuyen(
        maDon: 'd_test',
        maViecLam: 'v_test',
        maNhaTuyenDung: 'ntd_test',
        maUngVien: 'uv_test',
        tieuDeViecLam: 'Lập trình viên Flutter',
        tenCongTy: 'VNG Tech',
        diaDiemViecLam: 'TP. Hồ Chí Minh',
        mucLuongHienThi: '15 - 25 triệu',
        hinhThucLamViec: 'Toàn thời gian',
        tenUngVien: 'Nguyễn Văn An',
        emailUngVien: 'ungvien@test.com',
        soDienThoaiUngVien: '0901234567',
        viTriMongMuon: const ['Lập trình viên Flutter', 'Thiết kế UI/UX'],
        kyNangUngVien: const ['Flutter', 'Firebase'],
        kinhNghiemUngVien: '1 năm Flutter',
        hocVanUngVien: 'HUIT',
        tenCv: 'CV Flutter',
        tenTepCv: 'cv_nguyen_van_an.pdf',
        ghiChuNhaTuyenDung: 'Lời nhắn gửi ứng viên',
        ngayNop: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: ManHinhXemCvUngVien(donUngTuyen: donMau),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Thông tin CV ứng viên'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('cv_nguyen_van_an.pdf'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('cv_nguyen_van_an.pdf'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Lời nhắn gửi ứng viên'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Ghi chú nội bộ'), findsOneWidget);
      expect(
        find.widgetWithText(TextField, 'Lời nhắn gửi ứng viên'),
        findsNothing,
      );
      await tester.scrollUntilVisible(
        find.text('Mời phỏng vấn'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Mời phỏng vấn'), findsOneWidget);
      expect(find.text('Mời nhận việc'), findsOneWidget);
      expect(find.text('Từ chối'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: const ManHinhBieuMauViecLam(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Đăng tin tuyển dụng'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Đăng tin tuyển dụng'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: const ManHinhTaoXemCv(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Mẫu CV cá nhân'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: const KhungChinhUngVien(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Khám phá việc làm'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: const KhungChinhNhaTuyenDung(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tổng quan tuyển dụng'), findsOneWidget);
    });

    test('Rang buoc an toan du lieu nang cao, chong NaN/Infinity va Rules', () {
      expect(KiemTraDuLieu.chuanHoaSoDienThoai(' 0901 234-567 '), '0901234567');
      expect(KiemTraDuLieu.kiemTraSoDienThoai('0901 234 567'), isNull);
      expect(KiemTraDuLieu.kiemTraMucLuong('12,5', batBuoc: true), isNull);
      expect(KiemTraDuLieu.kiemTraMucLuong('NaN', batBuoc: true), isNotNull);
      expect(
        KiemTraDuLieu.kiemTraMucLuong('Infinity', batBuoc: true),
        isNotNull,
      );
      expect(KiemTraDuLieu.kiemTraTepCvHopLe('cv.pdf', 0), isNotNull);
      expect(KiemTraDuLieu.kiemTraTepCvHopLe('khongduoi', 1024), isNotNull);
      expect(
        KiemTraDuLieu.kiemTraHanNop(
          DateTime.now().subtract(const Duration(days: 2)),
        ),
        isNotNull,
      );

      HoSoUngVien hsLoi = HoSoUngVien.fromMap({
        'maNguoiDung': 'u1',
        'luongKyVong': double.nan,
      });
      expect(hsLoi.luongKyVong, 0);

      HoSoCongTy ctyLoi = HoSoCongTy.fromMap({
        'maNguoiDung': 'c1',
        'viDo': double.infinity,
        'kinhDo': double.nan,
      });
      expect(ctyLoi.viDo, DuLieuHangSo.viDoMacDinh);
      expect(ctyLoi.kinhDo, DuLieuHangSo.kinhDoMacDinh);

      String firestoreRules = File('firestore.rules').readAsStringSync();
      for (String col in [
        'cau_hinh_he_thong',
        'nguoi_dung',
        'ho_so_ung_vien',
        'ho_so_cong_ty',
        'viec_lam',
        'viec_da_luu',
        'cv_ung_vien',
        'don_ung_tuyen',
        'thong_bao',
        'tep_cv',
      ]) {
        expect(firestoreRules.contains('match /$col/'), isTrue);
      }
      expect(firestoreRules.contains('anhUrlHopLe'), isTrue);
      expect(firestoreRules.contains('allow read, write: if false;'), isTrue);
      expect(File('storage.rules').existsSync(), isFalse);

      expect(KiemTraDuLieu.dungLuongAnhCloudToiDa, 200 * 1024);
      expect(KiemTraDuLieu.dungLuongCvCloudToiDa, 650 * 1024);
      expect(
        DichVuTepVaAnh.giaiMaAnhDataUri('data:image/jpeg;base64,AQID'),
        orderedEquals([1, 2, 3]),
      );
      expect(DichVuTepVaAnh.giaiMaAnhDataUri('javascript:alert(1)'), isNull);
      expect(
        DichVuTepVaAnh.giaiMaAnhDataUri('data:image/png;base64,!!!'),
        isNull,
      );
    });

    test('OpenStreetMap dinh dang dia chi va nhan dang 34 tinh thanh', () {
      DichVuBanDo banDo = DichVuBanDo.instance;

      String diaChiDep = banDo.dinhDangDiaChiNominatim({
        'display_name':
            '140, Lê Trọng Tấn, Phường Tây Thạnh, Quận Tân Phú, Thành phố Hồ Chí Minh, 700000, Việt Nam',
        'address': {
          'house_number': '140',
          'road': 'Lê Trọng Tấn',
          'suburb': 'Phường Tây Thạnh',
          'city_district': 'Quận Tân Phú',
          'city': 'Thành phố Hồ Chí Minh',
          'country': 'Việt Nam',
        },
      });
      expect(
        diaChiDep,
        '140 Lê Trọng Tấn, Phường Tây Thạnh, Quận Tân Phú, TP. Hồ Chí Minh',
      );

      expect(
        banDo.nhanDangTinhThanhTuDiaChi(
          'Đường 30/4, Thủ Dầu Một, Bình Dương, Việt Nam',
        ),
        'TP. Hồ Chí Minh',
      );
      expect(
        banDo.nhanDangTinhThanhTuDiaChi(
          'Hội An, Tỉnh Quảng Nam, Việt Nam',
        ),
        'TP. Đà Nẵng',
      );
      expect(
        banDo.nhanDangTinhThanhTuDiaChi(
          '12 Điện Biên Phủ, Phường 15, Quận Bình Thạnh, Thành phố Hồ Chí Minh, Việt Nam',
          chiTietDiaChi: {
            'road': 'Điện Biên Phủ',
            'city': 'Thành phố Hồ Chí Minh',
          },
        ),
        'TP. Hồ Chí Minh',
      );
      expect(
        banDo.nhanDangTinhThanhTuDiaChi(
          '12 Điện Biên Phủ, Phường 15, Quận Bình Thạnh, Thành phố Hồ Chí Minh, 700000, Việt Nam',
        ),
        'TP. Hồ Chí Minh',
      );
    });

    test('Du lieu mau JSON phong phu va tuan thu Firestore Rules', () {
      String noiDung = File(
        'assets/du_lieu_khoi_phuc_firebase.json',
      ).readAsStringSync();
      Map<String, dynamic> banSao =
          jsonDecode(noiDung) as Map<String, dynamic>;
      List<dynamic> congTy = banSao['hoSoCongTy'] as List<dynamic>;
      List<dynamic> viecLam = banSao['viecLam'] as List<dynamic>;

      expect(congTy.length, greaterThanOrEqualTo(8));
      expect(viecLam.length, greaterThanOrEqualTo(12));

      for (dynamic item in congTy) {
        Map<String, dynamic> cty = Map<String, dynamic>.from(item as Map);
        expect(cty['maNguoiDung'].toString(), startsWith('cong_ty_mau_'));
        expect(cty['tenCongTy'].toString().trim(), isNotEmpty);
        expect(cty['diaChi'].toString().trim(), isNotEmpty);
        expect(cty['website'].toString(), startsWith('https://'));
        expect(cty['moTa'].toString().length, greaterThan(40));
        double viDo = (cty['viDo'] as num).toDouble();
        double kinhDo = (cty['kinhDo'] as num).toDouble();
        expect(viDo, inInclusiveRange(8.0, 24.0));
        expect(kinhDo, inInclusiveRange(102.0, 110.0));
      }

      for (dynamic item in viecLam) {
        Map<String, dynamic> viec = Map<String, dynamic>.from(item as Map);
        expect(viec['maViecLam'].toString(), startsWith('viec_mau_'));
        expect(viec['trangThai'], 'dang_mo');
        expect(viec['soLuongUngVien'], 0);
        expect(viec['tieuDe'].toString().length, lessThanOrEqualTo(200));
        expect(viec['moTa'].toString().length, lessThanOrEqualTo(5000));
        expect(viec['yeuCau'].toString().length, lessThanOrEqualTo(5000));
        expect(viec['phucLoi'].toString().length, lessThanOrEqualTo(3000));
        expect(viec['moTa'].toString(), contains('\n- '));
        expect(
          DuLieuHangSo.danhSachDiaDiemDangTin,
          contains(viec['diaDiem']),
        );
        expect(
          DuLieuHangSo.danhSachNganhNghe,
          contains(viec['nganhNghe']),
        );
        expect(
          (viec['kyNangYeuCau'] as List).length,
          lessThanOrEqualTo(30),
        );
      }
    });

    testWidgets('TheViecLam va ManHinhChonViTriBanDo tra ve KetQuaViTriBanDo', (
      tester,
    ) async {
      ViecLam viecThuNghiem = ViecLam(
        maViecLam: 'viec_test_01',
        maNhaTuyenDung: 'ntd_test',
        tieuDe: 'Kỹ sư Flutter Senior',
        tenCongTy: 'Công ty Công nghệ ABC',
        diaDiem: 'TP. Hồ Chí Minh',
        nganhNghe: 'Công nghệ thông tin',
        capBac: 'Nhân viên',
        hinhThucLamViec: 'Toàn thời gian',
        luongToiThieu: 22,
        luongToiDa: 35,
        moTa: '- Phát triển ứng dụng di động',
        yeuCau: '- Kinh nghiệm Dart',
        kyNangYeuCau: const ['Flutter', 'Dart', 'Firebase', 'SQLite'],
        hanNop: DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
        ).add(const Duration(days: 3, hours: 12)),
        ngayTao: DateTime.now().subtract(const Duration(hours: 6)),
        soLuongUngVien: 5,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: TheViecLam(
                viecLam: viecThuNghiem,
                hienThiPhuHop: true,
                khiBamVao: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Phù hợp hồ sơ'), findsOneWidget);
      expect(find.text('Mới đăng'), findsOneWidget);
      expect(find.text('Còn 3 ngày'), findsOneWidget);
      expect(find.text('+1'), findsOneWidget);
      expect(find.text('5 ứng viên'), findsOneWidget);

      KetQuaViTriBanDo? ketQuaPop;
      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () async {
                    ketQuaPop = await Navigator.push<KetQuaViTriBanDo>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ManHinhChonViTriBanDo(
                          viDoBanDau: 10.8062,
                          kinhDoBanDau: 106.6286,
                          diaChiBanDau:
                              '140 Lê Trọng Tấn, Tân Phú, TP. Hồ Chí Minh',
                        ),
                      ),
                    );
                  },
                  child: const Text('Mở chọn bản đồ'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mở chọn bản đồ'));
      await tester.pumpAndSettle();
      expect(find.text('Địa chỉ từ OpenStreetMap'), findsOneWidget);
      expect(
        find.text('140 Lê Trọng Tấn, Tân Phú, TP. Hồ Chí Minh'),
        findsOneWidget,
      );
      expect(find.text('TP. Hồ Chí Minh'), findsOneWidget);

      await tester.tap(find.text('Xác nhận vị trí và điền địa chỉ'));
      await tester.pumpAndSettle();
      expect(ketQuaPop, isNotNull);
      expect(
        ketQuaPop!.diaChi,
        '140 Lê Trọng Tấn, Tân Phú, TP. Hồ Chí Minh',
      );
      expect(ketQuaPop!.tinhThanhGoiY, 'TP. Hồ Chí Minh');
      expect(ketQuaPop!.toaDo.latitude, closeTo(10.8062, 0.0001));
    });

    testWidgets('Ban do khoa nut xac nhan den khi co dia chi cua diem vua cham', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: const ManHinhChonViTriBanDo(
            viDoBanDau: 10.8062,
            kinhDoBanDau: 106.6286,
            diaChiBanDau: 'Địa chỉ cũ, TP. Hồ Chí Minh',
          ),
        ),
      );
      await tester.pumpAndSettle();
      Finder nutThanhTren = find.widgetWithText(TextButton, 'Xác nhận');
      expect(tester.widget<TextButton>(nutThanhTren).onPressed, isNotNull);

      await tester.tapAt(
        tester.getTopLeft(find.byType(FlutterMap)) + const Offset(60, 60),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.widget<TextButton>(nutThanhTren).onPressed, isNull);
      expect(find.text('Đang lấy địa chỉ từ OpenStreetMap...'), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(tester.widget<TextButton>(nutThanhTren).onPressed, isNotNull);
      expect(find.text('Địa chỉ cũ, TP. Hồ Chí Minh'), findsNothing);
    });

    testWidgets('Luong le giu nguyen khi mo bieu mau sua tin', (tester) async {
      expect(DinhDang.dinhDangSoGon(12.5), '12.5');
      expect(DinhDang.dinhDangSoGon(12), '12');
      expect(KiemTraDuLieu.phanTichSoHopLe(DinhDang.dinhDangSoGon(12.25)), 12.25);
      await tester.pumpWidget(
        MaterialApp(
          theme: GiaoDienChung.taoGiaoDienSang(),
          home: ManHinhBieuMauViecLam(
            viecCanSua: ViecLam(
              maViecLam: 'viec_luong_le',
              maNhaTuyenDung: 'ntd_test',
              tieuDe: 'Lập trình viên',
              tenCongTy: 'Công ty ABC',
              diaDiem: 'TP. Hồ Chí Minh',
              nganhNghe: 'Công nghệ thông tin',
              capBac: 'Nhân viên',
              hinhThucLamViec: 'Toàn thời gian',
              luongToiThieu: 12.5,
              luongToiDa: 18,
              moTa: 'Mô tả',
              yeuCau: 'Yêu cầu',
              hanNop: DateTime.now().add(const Duration(days: 10)),
              ngayTao: DateTime.now(),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('12.5', skipOffstage: false), findsOneWidget);
      expect(find.text('18', skipOffstage: false), findsOneWidget);
    });

    test(
      'Seed DB 12 cong ty + 20 viec lam logo PNG, Spiderfy, Skill Gap, Loc luong thoa thuan, Chuyen trang thai va Xuat bao cao',
      () {
        File tepJson = File('assets/du_lieu_khoi_phuc_firebase.json');
        Map<String, dynamic> banSao =
            jsonDecode(tepJson.readAsStringSync()) as Map<String, dynamic>;
        List<dynamic> danhSachCongTy = banSao['hoSoCongTy'] as List<dynamic>;
        List<dynamic> danhSachViec = banSao['viecLam'] as List<dynamic>;
        expect(danhSachCongTy.length, greaterThanOrEqualTo(12));
        expect(danhSachViec.length, greaterThanOrEqualTo(20));

        Map<String, String> banDoLogoTheoCongTy = {};
        for (dynamic item in danhSachCongTy) {
          Map<String, dynamic> ct = item as Map<String, dynamic>;
          String ma = (ct['maNguoiDung'] ?? '').toString();
          String logo = (ct['logoUrl'] ?? '').toString();
          expect(logo.startsWith('data:image/png;base64,'), isTrue);
          expect(logo.length, lessThanOrEqualTo(300000));
          List<int> bytes = base64Decode(logo.split(',').last);
          expect(bytes.length, greaterThanOrEqualTo(24));
          expect(bytes.length, lessThanOrEqualTo(200 * 1024));
          expect(bytes.take(4), orderedEquals([0x89, 0x50, 0x4E, 0x47]));
          int rong =
              (bytes[16] << 24) |
              (bytes[17] << 16) |
              (bytes[18] << 8) |
              bytes[19];
          int cao =
              (bytes[20] << 24) |
              (bytes[21] << 16) |
              (bytes[22] << 8) |
              bytes[23];
          expect(rong, 192);
          expect(cao, 192);
          banDoLogoTheoCongTy[ma] = logo;
        }
        expect(banDoLogoTheoCongTy.values.toSet().length, danhSachCongTy.length);
        for (dynamic item in danhSachViec) {
          Map<String, dynamic> vl = item as Map<String, dynamic>;
          String maNtd = (vl['maNhaTuyenDung'] ?? '').toString();
          String logo = (vl['logoCongTyUrl'] ?? '').toString();
          expect(logo.startsWith('data:image/png;base64,'), isTrue);
          expect(logo, banDoLogoTheoCongTy[maNtd]);
        }

        DateTime homNay = DateTime.now();
        DateTime mocHomNay = DateTime(homNay.year, homNay.month, homNay.day);

        ViecLam viecTrung1 = ViecLam(
          maViecLam: 'v_map_1',
          maNhaTuyenDung: 'ntd_1',
          tieuDe: 'Flutter Engineer',
          tenCongTy: 'Công ty A',
          diaDiem: 'TP. Hồ Chí Minh',
          nganhNghe: 'Công nghệ thông tin',
          capBac: 'Nhân viên',
          hinhThucLamViec: 'Toàn thời gian',
          luongToiThieu: 25,
          luongToiDa: 0,
          moTa: 'Phát triển Flutter',
          yeuCau: 'Kinh nghiệm Dart',
          kyNangYeuCau: const ['Flutter', 'Dart', 'Firebase'],
          hanNop: mocHomNay.add(const Duration(days: 20)),
          ngayTao: homNay.subtract(const Duration(hours: 4)),
          viDo: 10.7769,
          kinhDo: 106.7009,
        );

        ViecLam viecTrung2 = ViecLam(
          maViecLam: 'v_map_2',
          maNhaTuyenDung: 'ntd_2',
          tieuDe: 'QA Engineer',
          tenCongTy: 'Công ty B',
          diaDiem: 'TP. Hồ Chí Minh',
          nganhNghe: 'Công nghệ thông tin',
          capBac: 'Nhân viên',
          hinhThucLamViec: 'Toàn thời gian',
          luongToiThieu: 0,
          luongToiDa: 0,
          moTa: 'Kiểm thử phần mềm',
          yeuCau: 'Viết test case',
          kyNangYeuCau: const ['QA', 'Appium'],
          hanNop: mocHomNay.add(const Duration(days: 2)),
          ngayTao: homNay.subtract(const Duration(days: 3)),
          viDo: 10.7769,
          kinhDo: 106.7009,
        );

        ViecLam viecHaNoi = ViecLam(
          maViecLam: 'v_map_3',
          maNhaTuyenDung: 'ntd_3',
          tieuDe: 'Tech Lead',
          tenCongTy: 'Công ty C',
          diaDiem: 'TP. Hà Nội',
          nganhNghe: 'Công nghệ thông tin',
          capBac: 'Trưởng nhóm',
          hinhThucLamViec: 'Toàn thời gian',
          luongToiThieu: 35,
          luongToiDa: 50,
          moTa: 'Dẫn dắt kỹ thuật',
          yeuCau: '5 năm kinh nghiệm',
          kyNangYeuCau: const ['Flutter', 'Architecture'],
          hanNop: mocHomNay.add(const Duration(days: 15)),
          ngayTao: homNay.subtract(const Duration(days: 10)),
          viDo: 21.0285,
          kinhDo: 105.8542,
        );

        List<MucViecTrenBanDo> dsBanDo = BoPhanTachToaDoBanDo.phanTach(
          danhSach: [viecTrung1, viecTrung2, viecHaNoi],
        );
        expect(dsBanDo.length, 3);
        MucViecTrenBanDo m1 =
            dsBanDo.firstWhere((m) => m.viecLam.maViecLam == 'v_map_1');
        MucViecTrenBanDo m2 =
            dsBanDo.firstWhere((m) => m.viecLam.maViecLam == 'v_map_2');
        MucViecTrenBanDo m3 =
            dsBanDo.firstWhere((m) => m.viecLam.maViecLam == 'v_map_3');
        expect(m1.nhomCungViTri.length, 2);
        expect(m2.nhomCungViTri.length, 2);
        expect(
          m1.toaDoHienThi.latitude != m2.toaDoHienThi.latitude ||
              m1.toaDoHienThi.longitude != m2.toaDoHienThi.longitude,
          isTrue,
        );
        expect(m3.nhomCungViTri.length, 1);
        expect(m3.toaDoHienThi.latitude, closeTo(21.0285, 0.00001));

        HoSoUngVien hsMau = const HoSoUngVien(
          maNguoiDung: 'uv_1',
          viTriMongMuon: ['Flutter Engineer'],
          kyNang: ['Flutter', 'Dart'],
          diaDiemMongMuon: 'TP. Hồ Chí Minh',
          luongKyVong: 20,
        );
        KetQuaPhanTichPhuHop pt =
            DieuKhienViecLam.instance.phanTichMucDoPhuHop(viecTrung1, hsMau);
        expect(pt.phanTram, greaterThan(50));
        expect(pt.kyNangKhop, containsAll(['Flutter', 'Dart']));
        expect(pt.kyNangThieu, equals(['Firebase']));

        List<ViecLam> duLieuLoc = [viecTrung1, viecTrung2, viecHaNoi];
        List<ViecLam> gomThoaThuan =
            DieuKhienViecLam.instance.locVaSapXepViecLam(
          danhSachGoc: duLieuLoc,
          boLoc: const BoLocViecLam(
            luongToiThieu: 20,
            baoGomLuongThoaThuan: true,
          ),
        );
        expect(gomThoaThuan.map((e) => e.maViecLam), contains('v_map_2'));

        List<ViecLam> boThoaThuan =
            DieuKhienViecLam.instance.locVaSapXepViecLam(
          danhSachGoc: duLieuLoc,
          boLoc: const BoLocViecLam(
            luongToiThieu: 20,
            baoGomLuongThoaThuan: false,
          ),
        );
        expect(boThoaThuan.map((e) => e.maViecLam), isNot(contains('v_map_2')));

        List<ViecLam> boThoaThuanLuong0 =
            DieuKhienViecLam.instance.locVaSapXepViecLam(
          danhSachGoc: duLieuLoc,
          boLoc: const BoLocViecLam(
            luongToiThieu: 0,
            baoGomLuongThoaThuan: false,
          ),
        );
        expect(
          boThoaThuanLuong0.map((e) => e.maViecLam),
          isNot(contains('v_map_2')),
        );

        ViecLam viecTran18 = viecTrung1.copyWith(
          luongToiThieu: 15,
          luongToiDa: 18,
        );
        ViecLam viecChiToiThieu25 = viecTrung1.copyWith(
          tieuDe: 'Fallback 25',
          luongToiThieu: 25,
          luongToiDa: 0,
        );
        List<ViecLam> sapXepLuong =
            DieuKhienViecLam.instance.locVaSapXepViecLam(
          danhSachGoc: [viecTrung2, viecTran18, viecChiToiThieu25, viecHaNoi],
          boLoc: const BoLocViecLam(kieuSapXep: KieuSapXepViec.luongCaoNhat),
        );
        expect(
          sapXepLuong.map((e) => e.luongThamChieuSapXep).toList(),
          orderedEquals([50, 25, 18, 0]),
        );

        List<ViecLam> locGps = DieuKhienViecLam.instance.locVaSapXepViecLam(
          danhSachGoc: duLieuLoc,
          boLoc: const BoLocViecLam(banKinhKm: 10),
          viDoNguoiDung: 10.7769,
          kinhDoNguoiDung: 106.7009,
        );
        expect(locGps.map((e) => e.maViecLam), isNot(contains('v_map_3')));
        expect(locGps.length, 2);

        List<ViecLam> locSapHetHan =
            DieuKhienViecLam.instance.locVaSapXepViecLam(
          danhSachGoc: duLieuLoc,
          boLoc: const BoLocViecLam(khoangThoiGianDang: 'sap_het_han'),
        );
        expect(locSapHetHan.map((e) => e.maViecLam), equals(['v_map_2']));

        const BoLocViecLam locGoc = BoLocViecLam(
          diaDiem: 'TP. Hồ Chí Minh',
          luongToiThieu: 18,
          kieuSapXep: KieuSapXepViec.luongCaoNhat,
          baoGomLuongThoaThuan: false,
          banKinhKm: 15,
          khoangThoiGianDang: '7_ngay',
        );
        BoLocViecLam locKhoiPhuc = BoLocViecLam.fromMap(locGoc.toMap());
        expect(locKhoiPhuc.diaDiem, 'TP. Hồ Chí Minh');
        expect(locKhoiPhuc.luongToiThieu, 18);
        expect(locKhoiPhuc.kieuSapXep, KieuSapXepViec.luongCaoNhat);
        expect(locKhoiPhuc.baoGomLuongThoaThuan, isFalse);
        expect(locKhoiPhuc.banKinhKm, 15);
        expect(locKhoiPhuc.khoangThoiGianDang, '7_ngay');

        expect(TrangThaiDon.daNop.coTheChuyenSang(TrangThaiDon.phongVan), isTrue);
        expect(
          TrangThaiDon.phongVan.coTheChuyenSang(TrangThaiDon.trungTuyen),
          isTrue,
        );
        expect(
          TrangThaiDon.trungTuyen.coTheChuyenSang(TrangThaiDon.daNop),
          isFalse,
        );
        expect(
          TrangThaiDon.tuChoi.coTheChuyenSang(TrangThaiDon.phongVan),
          isFalse,
        );

        DonUngTuyen donCu = DonUngTuyen.fromMap({});
        expect(donCu.trangThai, TrangThaiDon.daNop);
        expect(donCu.phanHoiPhongVan, PhanHoiPhongVan.chuaPhanHoi);
        expect(donCu.diemDanhGiaTrungBinh, 0);

        DonUngTuyen donBaoCao = DonUngTuyen.fromMap({
          'maDon': 'don_1',
          'tenUngVien': 'Nguyễn Văn A',
          'emailUngVien': 'a@test.vn',
          'tieuDeViecLam': 'Flutter Dev',
          'trangThai': 'phong_van',
          'diemDanhGiaTrungBinh': 4.5,
        });
        String csv = DieuKhienUngTuyen.instance.taoNoiDungBaoCaoUngVien(
          [donBaoCao],
          dangCsv: true,
        );
        expect(csv.startsWith('\uFEFF'), isTrue);
        expect(csv, contains('Nguyễn Văn A'));
        expect(csv, contains('Flutter Dev'));

        String txt = DieuKhienUngTuyen.instance.taoNoiDungBaoCaoUngVien(
          [donBaoCao],
          dangCsv: false,
        );
        expect(txt, contains('Nguyễn Văn A'));
        expect(txt, contains('4.5'));
      },
    );

    testWidgets(
      'HuyHieuPhuHop, KhungXuongTaiDuLieu va Dark Mode GiaoDienChung',
      (tester) async {
        Brightness? doSang;
        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            darkTheme: GiaoDienChung.taoGiaoDienToi(),
            themeMode: ThemeMode.dark,
            home: Builder(
              builder: (context) {
                doSang = Theme.of(context).brightness;
                return const Scaffold(
                  body: Column(
                    children: [
                      HuyHieuPhuHop(phanTram: 88),
                      SizedBox(height: 12),
                      KhungXuongTaiDuLieu(child: KhoiXuong(height: 24)),
                    ],
                  ),
                );
              },
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 600));
        expect(doSang, Brightness.dark);
        expect(find.text('Phù hợp 88%'), findsOneWidget);
        expect(find.byType(KhungXuongTaiDuLieu), findsOneWidget);
        expect(find.byType(KhoiXuong), findsOneWidget);
      },
    );

    testWidgets(
      'Kiem tra chuyen doi Sang / Toi tren ManHinhDangNhap, TheViecLam, NhanTrangThai va Sheet',
      (tester) async {
        ViecLam viecMau = ViecLam(
          maViecLam: 'v_theme_1',
          maNhaTuyenDung: 'ntd_theme',
          tieuDe: 'Kỹ sư Flutter Senior',
          tenCongTy: 'VNG Corporation',
          diaDiem: 'TP. Hồ Chí Minh',
          nganhNghe: 'Công nghệ thông tin',
          capBac: 'Senior',
          hinhThucLamViec: 'Toàn thời gian',
          luongToiThieu: 30,
          luongToiDa: 45,
          moTa: 'Phát triển ứng dụng mobile đa nền tảng',
          yeuCau: 'Dart/Flutter 3+ năm',
          phucLoi: 'Bảo hiểm đầy đủ',
          kyNangYeuCau: const ['Flutter', 'Dart', 'Firebase', 'REST API'],
          hanNop: DateTime.now().add(const Duration(days: 10)),
          ngayTao: DateTime.now(),
        );

        Future<void> kiemTraTheoCheDo(ThemeMode cheDo) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: GiaoDienChung.taoGiaoDienSang(),
              darkTheme: GiaoDienChung.taoGiaoDienToi(),
              themeMode: cheDo,
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TheViecLam(
                        viecLam: viecMau,
                        hienThiPhuHop: true,
                        phanTramPhuHop: 86,
                        khiBamVao: () {},
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: TrangThaiDon.values
                            .map((t) => taoNhanTrangThaiDon(t))
                            .toList(),
                      ),
                      const SizedBox(height: 8),
                      const NutPhu(
                        nhan: 'Từ chối',
                        bieuTuong: Icons.close,
                        mauVien: GiaoDienChung.mauLoi,
                        khiBam: null,
                      ),
                      const SizedBox(height: 8),
                      ChonNhieuViTri(
                        danhSachDaChon: const ['Flutter Developer'],
                        khiThayDoi: (_) {},
                      ),
                      const SizedBox(height: 8),
                      const SizedBox(
                        height: 260,
                        child: ChonTinhThanhSheet(
                          giaTriHienTai: 'TP. Hồ Chí Minh',
                          baoGomTatCa: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 700));
          expect(tester.takeException(), isNull);
          expect(find.text('Kỹ sư Flutter Senior'), findsOneWidget);
          expect(find.text('Phù hợp 86%'), findsOneWidget);
          expect(find.text('Từ chối'), findsWidgets);

          Text chuHuyHieu = tester.widget<Text>(find.text('Phù hợp 86%'));
          OutlinedButton nutTuChoi = tester.widget<OutlinedButton>(
            find.descendant(
              of: find.byType(NutPhu),
              matching: find.byWidgetPredicate((w) => w is OutlinedButton),
            ),
          );
          Material sheetMaterial = tester.widget<Material>(
            find
                .descendant(
                  of: find.byType(ChonTinhThanhSheet),
                  matching: find.byType(Material),
                )
                .first,
          );
          if (cheDo == ThemeMode.dark) {
            expect(chuHuyHieu.style?.color, GiaoDienChung.mauThanhCongToi);
            expect(
              nutTuChoi.style?.foregroundColor?.resolve(<WidgetState>{}),
              GiaoDienChung.mauLoiToi,
            );
            expect(sheetMaterial.color, GiaoDienChung.mauBeMatToi);
          } else {
            expect(chuHuyHieu.style?.color, GiaoDienChung.mauThanhCong);
            expect(
              nutTuChoi.style?.foregroundColor?.resolve(<WidgetState>{}),
              GiaoDienChung.mauLoi,
            );
            expect(sheetMaterial.color, GiaoDienChung.mauBeMat);
          }
        }

        await kiemTraTheoCheDo(ThemeMode.light);
        await kiemTraTheoCheDo(ThemeMode.dark);

        for (ThemeMode cheDo in [ThemeMode.light, ThemeMode.dark]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: GiaoDienChung.taoGiaoDienSang(),
              darkTheme: GiaoDienChung.taoGiaoDienToi(),
              themeMode: cheDo,
              home: const ManHinhDangNhap(),
            ),
          );
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull);
          expect(find.text('Ứng viên'), findsOneWidget);
          expect(find.text('Nhà tuyển dụng'), findsOneWidget);
          Scaffold khung = tester.widget<Scaffold>(find.byType(Scaffold));
          expect(
            Theme.of(tester.element(find.byType(ManHinhDangNhap))).brightness,
            cheDo == ThemeMode.dark ? Brightness.dark : Brightness.light,
          );
          expect(khung.backgroundColor, isNull);
        }
      },
    );

    test(
      'KenhLuongNhoTrangThai va cac DieuKhien giu nguyen stream cache khi goi lai',
      () async {
        int soLanKetNoi = 0;
        final StreamController<List<int>> nguon =
            StreamController<List<int>>.broadcast();
        final KenhLuongNhoTrangThai<List<int>> kenh =
            KenhLuongNhoTrangThai<List<int>>(() {
              soLanKetNoi++;
              return nguon.stream;
            });

        expect(kenh.daCoDuLieu, isFalse);
        expect(kenh.giaTriHienTai, isNull);

        final List<List<int>> nhan1 = [];
        final StreamSubscription<List<int>> sub1 = kenh.luong.listen(nhan1.add);
        nguon.add(const [1, 2]);
        await Future<void>.delayed(Duration.zero);

        expect(soLanKetNoi, 1);
        expect(kenh.daCoDuLieu, isTrue);
        expect(kenh.giaTriHienTai, equals([1, 2]));
        expect(nhan1, equals([[1, 2]]));

        final List<List<int>> nhan2 = [];
        final StreamSubscription<List<int>> sub2 = kenh.luong.listen(nhan2.add);
        await Future<void>.delayed(Duration.zero);

        expect(soLanKetNoi, 1);
        expect(nhan2, equals([[1, 2]]));

        nguon.add(const [3, 4]);
        await Future<void>.delayed(Duration.zero);
        expect(nhan1.last, equals([3, 4]));
        expect(nhan2.last, equals([3, 4]));

        await sub1.cancel();
        await sub2.cancel();
        kenh.datLai();
        expect(kenh.daCoDuLieu, isFalse);
        expect(kenh.giaTriHienTai, isNull);
        await nguon.close();

        final KhoLuongTheoKhoa<String, String> kho = KhoLuongTheoKhoa();
        final Stream<String> s1 = kho.layLuong('k1', () => Stream.value('ok'));
        final Stream<String> s2 = kho.layLuong('k1', () => Stream.value('khac'));
        expect(identical(s1, s2), isTrue);
        expect(await s1.first, 'ok');
        expect(kho.layGiaTriHienTai('k1'), 'ok');
        kho.datLaiTheoKhoa('k1');
        expect(kho.layGiaTriHienTai('k1'), isNull);

        expect(
          identical(
            DieuKhienViecLam.instance.luongTatCaViecLam(),
            DieuKhienViecLam.instance.luongTatCaViecLam(),
          ),
          isTrue,
        );
        expect(
          identical(
            DieuKhienViecLam.instance.luongViecTheoNhaTuyenDung('ntd_test'),
            DieuKhienViecLam.instance.luongViecTheoNhaTuyenDung('ntd_test'),
          ),
          isTrue,
        );
        expect(
          identical(
            DieuKhienViecLam.instance.luongMaViecDaLuu('uv_test'),
            DieuKhienViecLam.instance.luongMaViecDaLuu('uv_test'),
          ),
          isTrue,
        );
        expect(
          identical(
            DieuKhienUngTuyen.instance.luongDonCuaUngVien('uv_test'),
            DieuKhienUngTuyen.instance.luongDonCuaUngVien('uv_test'),
          ),
          isTrue,
        );
        expect(
          identical(
            DieuKhienUngTuyen.instance.luongDonCuaNhaTuyenDung('ntd_test'),
            DieuKhienUngTuyen.instance.luongDonCuaNhaTuyenDung('ntd_test'),
          ),
          isTrue,
        );
        expect(
          identical(
            DieuKhienUngTuyen.instance.luongDonTheoViecLam(
              'v_1',
              maNhaTuyenDung: 'ntd_test',
            ),
            DieuKhienUngTuyen.instance.luongDonTheoViecLam(
              'v_1',
              maNhaTuyenDung: 'ntd_test',
            ),
          ),
          isTrue,
        );
        expect(
          identical(
            DieuKhienThongBao.instance.luongThongBao('u_test'),
            DieuKhienThongBao.instance.luongThongBao('u_test'),
          ),
          isTrue,
        );
        expect(
          identical(
            DieuKhienThongBao.instance.luongSoChuaDoc('u_test'),
            DieuKhienThongBao.instance.luongSoChuaDoc('u_test'),
          ),
          isTrue,
        );
        expect(
          identical(
            DieuKhienXacThuc.instance.luongCvCuaUngVien('uv_test'),
            DieuKhienXacThuc.instance.luongCvCuaUngVien('uv_test'),
          ),
          isTrue,
        );

        await DieuKhienViecLam.instance.luongTatCaViecLam().first;
        await DieuKhienViecLam.instance
            .luongViecTheoNhaTuyenDung('ntd_test')
            .first;
        await DieuKhienViecLam.instance.luongMaViecDaLuu('uv_test').first;
        await DieuKhienUngTuyen.instance.luongDonCuaUngVien('uv_test').first;
        await DieuKhienUngTuyen.instance
            .luongDonCuaNhaTuyenDung('ntd_test')
            .first;
        await DieuKhienUngTuyen.instance
            .luongDonTheoViecLam('v_1', maNhaTuyenDung: 'ntd_test')
            .first;
        await DieuKhienThongBao.instance.luongThongBao('u_test').first;
        await DieuKhienThongBao.instance.luongSoChuaDoc('u_test').first;
        await DieuKhienXacThuc.instance.luongCvCuaUngVien('uv_test').first;

        expect(DieuKhienViecLam.instance.danhSachViecDaTai, isNotNull);
        expect(
          DieuKhienViecLam.instance.viecTheoNhaTuyenDungDaTai('ntd_test'),
          isNotNull,
        );
        expect(
          DieuKhienViecLam.instance.maViecDaLuuDaTai('uv_test'),
          isNotNull,
        );
        expect(
          DieuKhienUngTuyen.instance.donCuaUngVienDaTai('uv_test'),
          isNotNull,
        );
        expect(
          DieuKhienUngTuyen.instance.donCuaNhaTuyenDungDaTai('ntd_test'),
          isNotNull,
        );
        expect(
          DieuKhienUngTuyen.instance.donTheoViecLamDaTai(
            'v_1',
            maNhaTuyenDung: 'ntd_test',
          ),
          isNotNull,
        );
        expect(DieuKhienThongBao.instance.thongBaoDaTai('u_test'), isNotNull);
        expect(DieuKhienThongBao.instance.soChuaDocDaTai('u_test'), isNotNull);
        expect(DieuKhienXacThuc.instance.cvDaTai('uv_test'), isNotNull);
      },
    );

    testWidgets(
      'Loc cuc bo khong refresh toan trang hay mat focus tren cac man hinh',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: const Scaffold(body: ManHinhTimKiem()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        expect(find.byType(DanhSachXuongViecLam), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);

        final Finder oTimKiemViec = find.byType(TextField).first;
        await tester.tap(oTimKiemViec);
        await tester.enterText(oTimKiemViec, 'Flutter');
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.byType(DanhSachXuongViecLam), findsNothing);

        final EditableTextState editableTimKiem = tester.state<EditableTextState>(
          find.byType(EditableText).first,
        );
        expect(editableTimKiem.textEditingValue.text, 'Flutter');

        await tester.tap(find.byIcon(Icons.tune));
        await tester.pumpAndSettle();
        expect(find.text('Áp dụng bộ lọc'), findsOneWidget);

        final Finder chipBanKinh = find.widgetWithText(ChoiceChip, '<= 10 km');
        await tester.ensureVisible(chipBanKinh);
        await tester.tap(chipBanKinh);
        await tester.pump(const Duration(milliseconds: 150));
        expect(tester.widget<ChoiceChip>(chipBanKinh).selected, isTrue);
        expect(find.byType(CircularProgressIndicator), findsNothing);

        final Finder nutBaoGomThoaThuan = find.text(
          'Bao gồm việc làm lương Thỏa thuận',
        );
        await tester.ensureVisible(nutBaoGomThoaThuan);
        await tester.tap(nutBaoGomThoaThuan);
        await tester.pump(const Duration(milliseconds: 150));

        await tester.tap(find.text('Đặt lại'));
        await tester.pump(const Duration(milliseconds: 150));
        expect(
          find.text('Mức lương tối thiểu: Không giới hạn'),
          findsOneWidget,
        );

        await tester.tap(find.text('Áp dụng bộ lọc'));
        await tester.pumpAndSettle();
        expect(find.byType(DanhSachXuongViecLam), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(
          identical(
            tester.state<EditableTextState>(find.byType(EditableText).first),
            editableTimKiem,
          ),
          isTrue,
        );
        expect(editableTimKiem.textEditingValue.text, 'Flutter');

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: Scaffold(
              body: ManHinhKhamPha(khiMoTimKiem: () {}, khiMoHoSo: () {}),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(DanhSachXuongViecLam), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);

        final Finder chipCntt = find.widgetWithText(
          ChoiceChip,
          'Công nghệ thông tin',
        );
        await tester.ensureVisible(chipCntt);
        await tester.tap(chipCntt);
        await tester.pump(const Duration(milliseconds: 150));
        expect(tester.widget<ChoiceChip>(chipCntt).selected, isTrue);
        expect(find.byType(DanhSachXuongViecLam), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: const Scaffold(body: ManHinhDonUngTuyen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(DanhSachXuongViecLam), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);

        final Finder chipPhongVan = find.widgetWithText(
          ChoiceChip,
          TrangThaiDon.phongVan.tenHienThi,
        );
        await tester.ensureVisible(chipPhongVan);
        await tester.tap(chipPhongVan);
        await tester.pump(const Duration(milliseconds: 150));
        expect(tester.widget<ChoiceChip>(chipPhongVan).selected, isTrue);
        expect(find.byType(DanhSachXuongViecLam), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: Scaffold(body: ManHinhQuanLyTin(khiMoDangTin: () {})),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        final Finder oTimTin = find.byType(TextField).first;
        await tester.tap(oTimTin);
        await tester.enterText(oTimTin, 'Backend');
        await tester.pump(const Duration(milliseconds: 100));
        final EditableTextState editableTin = tester.state<EditableTextState>(
          find.byType(EditableText).first,
        );
        expect(editableTin.widget.focusNode.hasFocus, isTrue);

        final Finder chipDangMo = find.widgetWithText(ChoiceChip, 'Đang mở');
        await tester.tap(chipDangMo);
        await tester.pump(const Duration(milliseconds: 150));
        expect(tester.widget<ChoiceChip>(chipDangMo).selected, isTrue);
        expect(find.byType(DanhSachXuongViecLam), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(
          identical(
            tester.state<EditableTextState>(find.byType(EditableText).first),
            editableTin,
          ),
          isTrue,
        );
        expect(editableTin.textEditingValue.text, 'Backend');
        expect(editableTin.widget.focusNode.hasFocus, isTrue);

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: const Scaffold(body: ManHinhQuanLyUngVien()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        final Finder oTimUv = find.byType(TextField).first;
        await tester.tap(oTimUv);
        await tester.enterText(oTimUv, 'An');
        await tester.pump(const Duration(milliseconds: 100));
        final EditableTextState editableUv = tester.state<EditableTextState>(
          find.byType(EditableText).first,
        );
        expect(editableUv.widget.focusNode.hasFocus, isTrue);

        final Finder chipTrungTuyen = find.widgetWithText(
          ChoiceChip,
          TrangThaiDon.trungTuyen.tenHienThi,
        );
        final Finder thanhChipUv = find.descendant(
          of: find.byKey(const PageStorageKey('quan_ly_ung_vien_chips')),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          chipTrungTuyen,
          120,
          scrollable: thanhChipUv,
        );
        await Scrollable.ensureVisible(
          tester.element(chipTrungTuyen),
          alignment: 0.5,
        );
        await tester.pump();
        await tester.tap(chipTrungTuyen);
        await tester.pump(const Duration(milliseconds: 150));
        expect(tester.widget<ChoiceChip>(chipTrungTuyen).selected, isTrue);
        expect(find.byType(DanhSachXuongViecLam), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(
          identical(
            tester.state<EditableTextState>(find.byType(EditableText).first),
            editableUv,
          ),
          isTrue,
        );
        expect(editableUv.textEditingValue.text, 'An');
        expect(editableUv.widget.focusNode.hasFocus, isTrue);
      },
    );

    test(
      'DichVuAiCv (Gemma 4 31B), Xuat PDF du phong, DOCX va Firestore Rules an toan',
      () async {
        String rules = File('firestore.rules').readAsStringSync();
        expect(
          rules.contains(
            "chuoiCoTheRongHoacNull(request.resource.data, 'ghiChuNhaTuyenDung', 2000)",
          ),
          isTrue,
        );
        expect(
          rules.contains(
            "chuoiCoTheRongHoacNull(request.resource.data, 'ghiChuPhanHoiPhongVan', 500)",
          ),
          isTrue,
        );
        expect(rules.contains('resource == null'), isTrue);
        expect(rules.contains('match /ghi_chu_noi_bo/{maDon}'), isTrue);

        Uint8List pdfBytes = DichVuTepVaAnh.instance.taoPdfCoBanDuPhong(
          nguoiDung: NguoiDung(
            maNguoiDung: 'uv_pdf',
            email: 'khoa@test.com',
            hoTen: 'Nguyễn Lê Anh Khoa',
            vaiTro: VaiTroNguoiDung.ungVien,
            ngayTao: DateTime(2026),
          ),
          hoSo: const HoSoUngVien(
            maNguoiDung: 'uv_pdf',
            soDienThoai: '0901234567',
            viTriMongMuon: ['Lập trình viên Flutter'],
            kyNang: ['Flutter', 'Dart', 'Firebase'],
            kinhNghiem: '2 năm Mobile',
            hocVan: 'HUIT',
            mucTieuNgheNghiep: 'Phát triển app di động',
          ),
          chucDanh: 'Kỹ sư Flutter',
        );
        String pdfStr = latin1.decode(pdfBytes);
        expect(pdfStr.startsWith('%PDF-1.4'), isTrue);
        expect(pdfStr.trim().endsWith('%%EOF'), isTrue);

        Uint8List taoDocxGia(String xmlNoiDung) {
          List<int> nameBytes = utf8.encode('word/document.xml');
          List<int> dataBytes = utf8.encode(xmlNoiDung);
          BytesBuilder bb = BytesBuilder();
          bb.add([0x50, 0x4B, 0x03, 0x04]);
          bb.add([0x14, 0x00, 0x00, 0x00, 0x00, 0x00]);
          bb.add([0x00, 0x00, 0x00, 0x00]);
          bb.add([0x00, 0x00, 0x00, 0x00]);
          int cl = dataBytes.length;
          bb.add([
            cl & 0xFF,
            (cl >> 8) & 0xFF,
            (cl >> 16) & 0xFF,
            (cl >> 24) & 0xFF,
          ]);
          bb.add([
            cl & 0xFF,
            (cl >> 8) & 0xFF,
            (cl >> 16) & 0xFF,
            (cl >> 24) & 0xFF,
          ]);
          int nl = nameBytes.length;
          bb.add([nl & 0xFF, (nl >> 8) & 0xFF, 0x00, 0x00]);
          bb.add(nameBytes);
          bb.add(dataBytes);
          return bb.toBytes();
        }

        Uint8List docxBytes = taoDocxGia(
          '<w:document><w:body><w:p><w:r><w:t>DONNA STROUPE - Sales Representative</w:t></w:r></w:p></w:body></w:document>',
        );
        expect(
          DichVuTepVaAnh.instance.trichXuatVanBanDocx(docxBytes),
          'DONNA STROUPE - Sales Representative',
        );

        // 4. Kiem tra Gemma 4 31B AI Doc & Dich da ngon ngu -> Tieng Viet
        DichVuAiCv.datKhoaApi('test-mock-key');
        addTearDown(() => DichVuAiCv.datKhoaApi(null));
        DichVuAiCv.xoaBoNhoTam();
        int soLanGoiApi = 0;
        String urlDaGoi = '';
        Map<String, dynamic>? bodyDaGui;

        MockClient mockAiClient = MockClient((request) async {
          soLanGoiApi++;
          urlDaGoi = request.url.toString();
          bodyDaGui =
              jsonDecode(utf8.decode(request.bodyBytes)) as Map<String, dynamic>;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'candidates': [
                  {
                    'content': {
                      'parts': [
                        {'text': 'Thinking trace in English...', 'thought': true},
                        {
                          'text': '''```json
{
  "ngonNguGoc": "Tiếng Anh",
  "hoTen": "DONNA STROUPE",
  "viTriUngTuyen": "Đại diện Kinh doanh",
  "email": "hello@reallygreatsite.com",
  "soDienThoai": "0123456789",
  "diaChi": "TP. Hồ Chí Minh",
  "tomTatTiengViet": "Đại diện kinh doanh có hơn 4 năm kinh nghiệm bán lẻ hàng tiêu dùng nhanh (FMCG) và chăm sóc khách hàng doanh nghiệp.",
  "kyNang": ["Hàng tiêu dùng nhanh (FMCG)", "Quản lý tài khoản B2B", "Kinh nghiệm bán lẻ"],
  "viTriPhuHop": ["Nhân viên Kinh doanh (Sales)"],
  "ngoaiNgu": ["Tiếng Anh", "Tiếng Pháp"],
  "hocVan": ["Cử nhân Kinh doanh & Thương mại - Đại học Wardiere (2011 - 2015)"],
  "kinhNghiemLamViec": [
    {
      "thoiGian": "08/2018 - Hiện tại",
      "congTy": "Timmerman Industries",
      "chucDanh": "Chuyên viên Bán hàng Hàng tiêu dùng",
      "moTaTiengViet": "Cung cấp gói sản phẩm doanh nghiệp, gia hạn hợp đồng hàng quý và đào tạo nhân viên mới."
    }
  ],
  "nguoiThamChieu": ["Estelle Darcy - Wardiere Inc. / CEO"],
  "banDichDayDuTiengViet": "BẢN DỊCH TIẾNG VIỆT ĐẦY ĐỦ CHO DONNA STROUPE"
}
```''',
                        },
                      ],
                    },
                  },
                ],
              }),
            ),
            200,
          );
        });

        KetQuaDocCvAi kqAi = await DichVuAiCv.instance.phanTichVaDichCv(
          tenTep: 'donna_stroupe_cv.docx',
          duLieuBytes: docxBytes,
          httpClient: mockAiClient,
        );
        expect(soLanGoiApi, 1);
        expect(urlDaGoi, contains('gemma-4-31b-it:generateContent'));
        expect(bodyDaGui, isNotNull);
        expect(kqAi.thanhCong, isTrue);
        expect(kqAi.ngonNguGoc, 'Tiếng Anh');
        expect(kqAi.hoTen, 'DONNA STROUPE');
        expect(kqAi.viTriUngTuyen, 'Đại diện Kinh doanh');
        expect(kqAi.kyNang, contains('Hàng tiêu dùng nhanh (FMCG)'));
        expect(kqAi.kinhNghiemLamViec.length, 1);
        expect(
          kqAi.taoVanBanDichTongHop(),
          'BẢN DỊCH TIẾNG VIỆT ĐẦY ĐỦ CHO DONNA STROUPE',
        );

        HoSoUngVien hoSoDien = kqAi.apDungVaoHoSo(
          const HoSoUngVien(maNguoiDung: 'uv_pdf'),
        );
        expect(hoSoDien.viTriMongMuon, contains('Nhân viên Kinh doanh (Sales)'));
        expect(hoSoDien.kyNang, contains('Tiếng Pháp'));
        expect(hoSoDien.hocVan, contains('Đại học Wardiere'));

        const KetQuaDocCvAi cvNuocNgoai = KetQuaDocCvAi(
          thanhCong: true,
          hoTen: 'DONNA STROUPE',
          soDienThoai: '+123-456-7890',
          diaChi: '123 Anywhere St., Any City, ST 12345',
          viTriPhuHop: ['Nhân viên Kinh doanh (Sales)'],
          kyNang: ['Bán lẻ'],
        );
        HoSoUngVien hsNuocNgoai = cvNuocNgoai.apDungVaoHoSo(
          const HoSoUngVien(
            maNguoiDung: 'uv_ext',
            diaDiemMongMuon: 'TP. Hồ Chí Minh',
            viTriMongMuon: ['Lập trình viên Flutter'],
          ),
          thayTheDanhSach: true,
        );
        expect(hsNuocNgoai.diaDiemMongMuon, 'Làm từ xa');
        expect(hsNuocNgoai.soDienThoai, '01234567890');
        expect(KiemTraDuLieu.kiemTraSoDienThoai(hsNuocNgoai.soDienThoai), isNull);
        expect(hsNuocNgoai.viTriMongMuon, ['Nhân viên Kinh doanh (Sales)']);

        const KetQuaDocCvAi cvBinhDuong = KetQuaDocCvAi(
          thanhCong: true,
          diaChi: 'Thủ Dầu Một, Bình Dương',
        );
        expect(
          cvBinhDuong
              .apDungVaoHoSo(const HoSoUngVien(maNguoiDung: 'uv_bd'))
              .diaDiemMongMuon,
          'TP. Hồ Chí Minh',
        );

        KetQuaDocCvAi kqCache = await DichVuAiCv.instance.phanTichVaDichCv(
          tenTep: 'donna_stroupe_cv.docx',
          duLieuBytes: docxBytes,
          httpClient: mockAiClient,
        );
        expect(soLanGoiApi, 1);
        expect(kqCache.hoTen, 'DONNA STROUPE');

        DichVuAiCv.xoaBoNhoTam();
        List<String> cacModelDaGoi = [];
        MockClient mockFailoverClient = MockClient((request) async {
          cacModelDaGoi.add(request.url.path);
          if (request.url.path.contains('gemma-4-31b-it') ||
              request.url.path.contains('gemma-4-26b-a4b-it')) {
            return http.Response(
              jsonEncode({
                'error': {
                  'code': 503,
                  'message': 'This model is currently experiencing high demand.',
                },
              }),
              503,
            );
          }
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'candidates': [
                  {
                    'content': {
                      'parts': [
                        {
                          'text':
                              '{"ngonNguGoc":"Tiếng Anh","hoTen":"DONNA STROUPE","viTriUngTuyen":"Đại diện Kinh doanh"}',
                        },
                      ],
                    },
                  },
                ],
              }),
            ),
            200,
          );
        });
        KetQuaDocCvAi kqFailover = await DichVuAiCv.instance.phanTichVaDichCv(
          tenTep: 'cv_failover.txt',
          duLieuBytes: Uint8List.fromList(utf8.encode('Donna Stroupe Sales Rep')),
          httpClient: mockFailoverClient,
        );
        expect(kqFailover.thanhCong, isTrue);
        expect(kqFailover.moHinhDaDung, 'gemini-flash-lite-latest');
        expect(cacModelDaGoi.length, 3);

        DichVuAiCv.xoaBoNhoTam();
        List<String> pathPdf = [];
        MockClient mockPdfRouteClient = MockClient((request) async {
          pathPdf.add(request.url.path);
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'candidates': [
                  {
                    'content': {
                      'parts': [
                        {'text': '{"ngonNguGoc":"Tiếng Nhật","hoTen":"Tanaka"}'},
                      ],
                    },
                  },
                ],
              }),
            ),
            200,
          );
        });
        KetQuaDocCvAi kqPdf = await DichVuAiCv.instance.phanTichVaDichCv(
          tenTep: 'scanned_only.pdf',
          duLieuBytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x0A]),
          httpClient: mockPdfRouteClient,
        );
        expect(kqPdf.thanhCong, isTrue);
        expect(pathPdf.single, contains('gemini-flash-lite-latest'));
        expect(kqPdf.ngonNguGoc, 'Tiếng Nhật');
      },
    );

    testWidgets(
      'DanhSachChonRutGon, DanhSachNhanRutGon, 6 Mau CV PDF, KhungHienThiCv va Dialog an toan',
      (tester) async {
        List<String> daChon = ['Lập trình viên Flutter'];
        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: StatefulBuilder(
                  builder: (ctx, capNhat) => DanhSachChonRutGon(
                    tieuDe: 'Kỹ năng chuyên môn',
                    danhSachGoiY: DuLieuHangSo.kyNangGoiY,
                    danhSachDaChon: daChon,
                    khiThayDoi: (ds) => capNhat(() => daChon = ds),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Tiếng Anh'), findsNothing);
        expect(find.textContaining('Xem đầy đủ danh sách'), findsOneWidget);

        await tester.tap(find.textContaining('Xem đầy đủ danh sách'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(TextField).last,
          'tieng anh',
        );
        await tester.pumpAndSettle();
        expect(find.text('Tiếng Anh'), findsOneWidget);
        await tester.tap(find.text('Tiếng Anh'));
        await tester.pump();
        expect(daChon, contains('Tiếng Anh'));

        await tester.tap(find.text('Thu gọn danh sách'));
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: const Scaffold(
              body: DanhSachNhanRutGon(
                danhSach: ['A', 'B', 'C', 'D', 'E', 'F', 'G'],
                soHienThiMacDinh: 4,
              ),
            ),
          ),
        );
        expect(find.text('A'), findsOneWidget);
        expect(find.text('G'), findsNothing);
        expect(find.text('Xem thêm 3 mục khác'), findsOneWidget);
        await tester.tap(find.text('Xem thêm 3 mục khác'));
        await tester.pump();
        expect(find.text('G'), findsOneWidget);
        expect(find.text('Thu gọn'), findsOneWidget);

        DieuKhienXacThuc.instance.nguoiDungHienTai = NguoiDung(
          maNguoiDung: 'uv_cv',
          email: 'khoa@test.com',
          hoTen: 'Nguyễn Lê Anh Khoa',
          vaiTro: VaiTroNguoiDung.ungVien,
          ngayTao: DateTime(2026),
        );
        DieuKhienXacThuc.instance.hoSoUngVienHienTai = const HoSoUngVien(
          maNguoiDung: 'uv_cv',
          soDienThoai: '0901234567',
          viTriMongMuon: ['Lập trình viên Flutter'],
          kyNang: ['Flutter', 'Dart', 'Firebase'],
          kinhNghiem: '2 năm Flutter',
          hocVan: 'Đại học Công Thương TP.HCM',
          mucTieuNgheNghiep: 'Phát triển ứng dụng chất lượng cao',
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: const ManHinhTaoXemCv(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('2 cột Hiện đại'), findsOneWidget);
        expect(find.text('Sáng tạo Hai sắc'), findsOneWidget);
        await tester.tap(find.text('Sáng tạo Hai sắc'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Xuất PDF & Lưu vào Kho CV'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Xuất PDF & Lưu vào Kho CV'), findsOneWidget);
        expect(find.text('Tải PDF về máy'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: KhungHienThiCv(
                  tenCv: 'CV từ Hồ sơ cá nhân',
                  tenTep: 'Ho_so_Nguyễn_Lê_Anh_Khoa.txt',
                  tenUngVien: 'Nguyễn Lê Anh Khoa',
                  email: 'khoa@huit.edu.vn',
                  soDienThoai: '0909123456',
                  viTriMongMuon: const ['Lập trình viên Flutter'],
                  kyNang: const ['Flutter', 'Firebase'],
                  mucTieuNgheNghiep: 'Phát triển app di động mượt mà',
                  kinhNghiem: '1 năm phát triển Flutter',
                  hocVan: 'HUIT',
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('NGUYỄN LÊ ANH KHOA'), findsOneWidget);
        expect(
          find.text('Đọc & Dịch CV sang Tiếng Việt bằng AI'),
          DichVuAiCv.batTinhNangAiCv ? findsOneWidget : findsNothing,
        );

        Directory thuMucTam = Directory.systemTemp.createTempSync('cv_test_');
        addTearDown(() {
          if (thuMucTam.existsSync()) {
            thuMucTam.deleteSync(recursive: true);
          }
        });
        File tepTxt = File('${thuMucTam.path}/cv_mau.txt')
          ..writeAsStringSync('NOI DUNG CV TXT CHUAN UTF8');

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: Scaffold(
              body: KhungHienThiCv(
                tenCv: 'CV TXT',
                tenTep: 'cv_mau.txt',
                duongDanNoiBo: tepTxt.path,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('NOI DUNG CV TXT CHUAN UTF8'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: const Scaffold(body: ManHinhHoSoUngVien()),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Viết theo hồ sơ CV có sẵn'),
          DichVuAiCv.batTinhNangAiCv ? findsOneWidget : findsNothing,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: const KhungChinhUngVien(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(Hero), findsNothing);
      },
    );

    test(
      'Kiem tra rang buoc du lieu moi, gioi han lich su 30 moc, toa do va tenCv',
      () async {
        expect(
          KiemTraDuLieu.kiemTraDoDaiToiDa(null, 'Ghi chú', 100),
          isNull,
        );
        expect(
          KiemTraDuLieu.kiemTraDoDaiToiDa('abc', 'Ghi chú', 3),
          isNull,
        );
        expect(
          KiemTraDuLieu.kiemTraDoDaiToiDa('abcd', 'Ghi chú', 3),
          isNotNull,
        );

        expect(
          KiemTraDuLieu.kiemTraDuongDanWeb('https://.com'),
          isNotNull,
        );
        expect(
          KiemTraDuLieu.kiemTraDuongDanWeb('https://abc.'),
          isNotNull,
        );
        expect(
          KiemTraDuLieu.kiemTraDuongDanWeb('https://a..b.vn'),
          isNotNull,
        );
        expect(
          KiemTraDuLieu.kiemTraDuongDanWeb('https://huit.edu.vn'),
          isNull,
        );

        String tenQua255 = '${'a' * 252}.pdf';
        expect(
          KiemTraDuLieu.kiemTraTepCvHopLe(tenQua255, 1024),
          isNotNull,
        );
        String tenRutGon = KiemTraDuLieu.rutGonTenTep(
          '${'cv_' * 80}ban_chinh.pdf',
          toiDa: 200,
        );
        expect(tenRutGon.length, 200);
        expect(tenRutGon.endsWith('.pdf'), isTrue);

        HoSoCongTy cty = HoSoCongTy.fromMap({
          'maNguoiDung': 'cty_1',
          'tenCongTy': 'Cong ty Test',
          'viDo': 999.0,
          'kinhDo': -999.0,
        });
        expect(cty.viDo, inInclusiveRange(-90, 90));
        expect(cty.kinhDo, inInclusiveRange(-180, 180));

        ViecLam viecLoiToaDo = ViecLam.fromMap({
          'maViecLam': 'v_err',
          'maNhaTuyenDung': 'ntd_1',
          'tieuDe': 'Flutter Dev',
          'tenCongTy': 'CTY',
          'diaDiem': 'TP. Hồ Chí Minh',
          'luongToiThieu': -5,
          'luongToiDa': double.nan,
          'soLuongUngVien': -3,
          'viDo': double.nan,
          'kinhDo': 400.0,
        });
        expect(viecLoiToaDo.luongToiThieu, 0);
        expect(viecLoiToaDo.luongToiDa, 0);
        expect(viecLoiToaDo.soLuongUngVien, 0);
        expect(viecLoiToaDo.viDo, inInclusiveRange(-90, 90));
        expect(viecLoiToaDo.kinhDo, inInclusiveRange(-180, 180));

        LichSuTimKiem lichSuDouble = LichSuTimKiem.fromMap({
          'id': 12.0,
          'maNguoiDung': 'uv_1',
          'tuKhoa': 'Flutter',
          'ngayTim': DateTime.now().toIso8601String(),
        });
        expect(lichSuDouble.id, 12);

        const BoLocViecLam locThoaThuan = BoLocViecLam(
          luongToiThieu: 0,
          baoGomLuongThoaThuan: false,
        );
        expect(locThoaThuan.coBoLoc, isTrue);
        expect(locThoaThuan.soBoLocDangBat, 1);

        BoLocViecLam locAm = BoLocViecLam.fromMap({
          'luongToiThieu': -10,
          'banKinhKm': double.infinity,
        });
        expect(locAm.luongToiThieu, 0);
        expect(locAm.banKinhKm, 0);

        List<MocLichSuTrangThai> goc30 = List.generate(
          30,
          (i) => MocLichSuTrangThai(
            maTrangThai: 'phong_van',
            tieuDe: 'Moc $i',
            moTa: '',
            nguoiThucHien: 'HR',
            thoiGian: DateTime(2026, 1, 1).add(Duration(minutes: i)),
          ),
        );
        List<MocLichSuTrangThai> sauCapNhat =
            DieuKhienUngTuyen.themMocLichSuAnToan(
          goc30,
          MocLichSuTrangThai(
            maTrangThai: 'trung_tuyen',
            tieuDe: 'Moc cuoi',
            moTa: '',
            nguoiThucHien: 'HR',
            thoiGian: DateTime(2026, 2, 1),
          ),
        );
        expect(sauCapNhat.length, 30);
        expect(sauCapNhat.first.tieuDe, 'Moc 1');
        expect(sauCapNhat.last.tieuDe, 'Moc cuoi');

        KenhLuongNhoTrangThai<int> kenhLoi = KenhLuongNhoTrangThai<int>(() {
          throw StateError('Loi khoi tao stream');
        });
        Object? loiBatDuoc;
        StreamSubscription<int> sub = kenhLoi.luong.listen(
          (_) {},
          onError: (Object err) => loiBatDuoc = err,
        );
        await Future<void>.delayed(Duration.zero);
        expect(loiBatDuoc, isA<StateError>());
        await sub.cancel();
      },
    );

    testWidgets(
      'DanhSachChonRutGon chan chon qua toiDaMuc va ManHinhBanDoViecLam cap nhat danh sach rong an toan',
      (WidgetTester tester) async {
        List<String> daChon = ['Flutter', 'Dart'];
        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => SingleChildScrollView(
                  child: DanhSachChonRutGon(
                    tieuDe: 'Kỹ năng',
                    danhSachGoiY: const ['Flutter', 'Dart', 'Firebase'],
                    danhSachDaChon: daChon,
                    toiDaMuc: 2,
                    khiThayDoi: (ds) => setState(() => daChon = ds),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Firebase'));
        await tester.pump();
        expect(daChon.length, 2);
        expect(find.textContaining('Chọn tối đa 2'), findsOneWidget);

        ViecLam viecMau = ViecLam(
          maViecLam: 'v_map_update',
          maNhaTuyenDung: 'ntd_1',
          tieuDe: 'Flutter Developer',
          tenCongTy: 'HUIT Tech',
          diaDiem: 'TP. Hồ Chí Minh',
          nganhNghe: 'Công nghệ thông tin',
          capBac: 'Nhân viên',
          hinhThucLamViec: 'Toàn thời gian',
          luongToiThieu: 20,
          luongToiDa: 30,
          moTa: 'Mo ta cong viec dai hon muoi ky tu.',
          yeuCau: 'Yeu cau Flutter va Dart.',
          hanNop: DateTime.now().add(const Duration(days: 15)),
          ngayTao: DateTime.now(),
          viDo: 10.7769,
          kinhDo: 106.7009,
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: Scaffold(
              body: ManHinhBanDoViecLam(danhSachViecLam: [viecMau]),
            ),
          ),
        );
        await tester.pump();
        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: const Scaffold(
              body: ManHinhBanDoViecLam(danhSachViecLam: []),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Kiem tra bo sung an toan: CvUngVien, emoji layChuCaiDau, doi mat khau trung va empty AI key',
      (WidgetTester tester) async {
        DichVuAiCv.datKhoaApi(null);
        KetQuaDocCvAi thieuKhoa = await DichVuAiCv.instance.phanTichVaDichCv(
          tenTep: 'cv.txt',
          duLieuBytes: Uint8List.fromList(utf8.encode('Flutter Dev')),
        );
        expect(thieuKhoa.thanhCong, isFalse);
        expect(thieuKhoa.thongBaoLoi, contains('API Key'));

        expect(DinhDang.layChuCaiDau('🚀 Team'), '🚀T');
        expect(DinhDang.layChuCaiDau('   '), 'J');

        final CvUngVien cvAm = CvUngVien.fromMap({
          'maCv': 'cv_1',
          'maUngVien': 'uv_1',
          'tenCv': 'CV Test',
          'tenTep': 'cv.pdf',
          'kichThuocByte': -500,
        });
        expect(cvAm.kichThuocByte, 0);

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: const ManHinhDoiMatKhau(),
          ),
        );
        await tester.pumpAndSettle();
        final Finder fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'MatKhau123');
        await tester.enterText(fields.at(1), 'MatKhau123');
        await tester.enterText(fields.at(2), 'MatKhau123');
        await tester.tap(find.text('Cập nhật mật khẩu'));
        await tester.pumpAndSettle();
        expect(
          find.text('Mật khẩu mới phải khác mật khẩu hiện tại'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'KhungTraoDoiDon chan tin nhan vuot qua 1000 ky tu',
      (WidgetTester tester) async {
        final DonUngTuyen donMau = DonUngTuyen(
          maDon: 'don_chat_1',
          maViecLam: 'v_1',
          maNhaTuyenDung: 'ntd_1',
          maUngVien: 'uv_1',
          tieuDeViecLam: 'Flutter Dev',
          tenCongTy: 'HUIT Tech',
          diaDiemViecLam: 'TP. Hồ Chí Minh',
          mucLuongHienThi: '20 triệu/tháng',
          hinhThucLamViec: 'Toàn thời gian',
          tenUngVien: 'Nguyen Van A',
          emailUngVien: 'a@huit.edu.vn',
          soDienThoaiUngVien: '0901234567',
          tenCv: 'cv.pdf',
          tenTepCv: 'cv.pdf',
          ngayNop: DateTime.now(),
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: KhungTraoDoiDon(
                  don: donMau,
                  maNguoiHienTai: 'uv_1',
                  tenNguoiHienTai: 'Nguyen Van A',
                  vaiTroNguoiHienTai: 'ung_vien',
                ),
              ),
            ),
          ),
        );
        await tester.enterText(find.byType(TextField), 'a' * 1001);
        await tester.tap(find.byIcon(Icons.send_rounded));
        await tester.pump();
        expect(
          find.text('Nội dung tin nhắn không vượt quá 1000 ký tự.'),
          findsOneWidget,
        );
      },
    );

    test(
      'DieuKhienUngTuyen.timDonKhacCuaCungUngVien nhan dien chinh xac va khong trung lap',
      () {
        final DateTime goc = DateTime(2026, 5, 1, 9, 0);
        DonUngTuyen taoDon({
          required String maDon,
          required String maViec,
          required String maUv,
          required String email,
          required String sdt,
        }) {
          return DonUngTuyen(
            maDon: maDon,
            maViecLam: maViec,
            maNhaTuyenDung: 'ntd_1',
            maUngVien: maUv,
            tieuDeViecLam: 'Vị trí $maViec',
            tenCongTy: 'HUIT Tech',
            diaDiemViecLam: 'TP. Hồ Chí Minh',
            mucLuongHienThi: '20 triệu',
            hinhThucLamViec: 'Toàn thời gian',
            tenUngVien: 'UV $maDon',
            emailUngVien: email,
            soDienThoaiUngVien: sdt,
            tenCv: 'cv.pdf',
            tenTepCv: 'cv.pdf',
            ngayNop: goc,
          );
        }

        final List<DonUngTuyen> danhSach = [
          taoDon(
            maDon: 'd1',
            maViec: 'v1',
            maUv: 'uv_a',
            email: 'a@huit.edu.vn',
            sdt: '0901234567',
          ),
          taoDon(
            maDon: 'd2',
            maViec: 'v2',
            maUv: 'uv_a',
            email: '  A@HUIT.EDU.VN ',
            sdt: '0901 234-567',
          ),
          taoDon(
            maDon: 'd3',
            maViec: 'v3',
            maUv: 'uv_khac',
            email: 'a@huit.edu.vn',
            sdt: '0999888777',
          ),
          taoDon(
            maDon: 'd4',
            maViec: 'v4',
            maUv: 'uv_sdt',
            email: 'khac@huit.edu.vn',
            sdt: '0901-234.567',
          ),
          taoDon(
            maDon: 'd2',
            maViec: 'v2',
            maUv: 'uv_a',
            email: 'a@huit.edu.vn',
            sdt: '0901234567',
          ),
          taoDon(
            maDon: 'd_rong_1',
            maViec: 'v5',
            maUv: '',
            email: '',
            sdt: '',
          ),
          taoDon(
            maDon: 'd_rong_2',
            maViec: 'v6',
            maUv: '',
            email: '',
            sdt: '',
          ),
        ];

        final Map<String, List<DonUngTuyen>> ketQua =
            DieuKhienUngTuyen.timDonKhacCuaCungUngVien(danhSach);
        expect(
          ketQua['d1']!.map((e) => e.maDon).toList(),
          equals(['d2', 'd3', 'd4']),
        );
        expect(
          ketQua['d2']!.map((e) => e.maDon).toList(),
          equals(['d1', 'd3', 'd4']),
        );
        expect(ketQua['d_rong_1'], isNull);
        expect(ketQua['d_rong_2'], isNull);
      },
    );

    testWidgets(
      'ManHinhXemCvUngVien hien thi Nhat ky hoat dong moi nhat truoc va BangSoSanhUngVienSheet hoat dong on dinh tren man hinh hep',
      (WidgetTester tester) async {
        final DateTime mocCu = DateTime(2026, 5, 1, 8, 30);
        final DateTime mocMoi = DateTime(2026, 5, 3, 14, 15);
        final DonUngTuyen donDayDu = DonUngTuyen(
          maDon: 'don_tv5_1',
          maViecLam: 'v_tv5',
          maNhaTuyenDung: 'ntd_1',
          maUngVien: 'uv_tv5_1',
          tieuDeViecLam: 'Flutter Developer',
          tenCongTy: 'HUIT Tech',
          diaDiemViecLam: 'TP. Hồ Chí Minh',
          mucLuongHienThi: '20 - 30 triệu',
          hinhThucLamViec: 'Toàn thời gian',
          tenUngVien: 'Tran Minh An',
          emailUngVien: 'an@huit.edu.vn',
          soDienThoaiUngVien: '0901234567',
          tenCv: 'cv_an.pdf',
          tenTepCv: 'cv_an.pdf',
          kyNangUngVien: const ['Flutter', 'Dart'],
          kinhNghiemUngVien: '2 năm Flutter',
          hocVanUngVien: 'ĐH Công Thương TP.HCM',
          diemDanhGiaTrungBinh: 4.5,
          ngayNop: mocCu,
          lichSuTrangThai: [
            MocLichSuTrangThai(
              maTrangThai: 'da_nop',
              tieuDe: 'Mốc nộp hồ sơ cũ',
              moTa: 'Đã gửi CV',
              nguoiThucHien: 'Tran Minh An',
              thoiGian: mocCu,
            ),
            MocLichSuTrangThai(
              maTrangThai: 'phong_van',
              tieuDe: 'Mốc mời phỏng vấn mới nhất',
              moTa: 'Phòng họp trực tuyến',
              nguoiThucHien: 'HUIT Tech',
              thoiGian: mocMoi,
            ),
          ],
          tinNhanTraoDoi: [
            TinNhanDon(
              maTinNhan: 't1',
              maNguoiGui: 'ntd_1',
              tenNguoiGui: 'HUIT Tech',
              vaiTroNguoiGui: 'nha_tuyen_dung',
              noiDung: 'Chào bạn',
              thoiGian: mocMoi,
            ),
            TinNhanDon(
              maTinNhan: 't2',
              maNguoiGui: 'uv_tv5_1',
              tenNguoiGui: 'Tran Minh An',
              vaiTroNguoiGui: 'ung_vien',
              noiDung: 'Em cảm ơn ạ',
              thoiGian: mocMoi,
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: ManHinhXemCvUngVien(donUngTuyen: donDayDu),
          ),
        );
        await tester.pumpAndSettle();
        final ScrollPosition viTriCuon = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position;
        for (int i = 0; i < 6; i++) {
          viTriCuon.jumpTo(viTriCuon.maxScrollExtent);
          await tester.pumpAndSettle();
        }
        expect(find.text('Nhật ký hoạt động hồ sơ'), findsOneWidget);
        expect(
          find.text('Đã có 2 tin nhắn trao đổi trực tiếp ở mục trên.'),
          findsOneWidget,
        );
        final double yMoi = tester
            .getTopLeft(find.text('Mốc mời phỏng vấn mới nhất'))
            .dy;
        final double yCu = tester.getTopLeft(find.text('Mốc nộp hồ sơ cũ')).dy;
        expect(yMoi, lessThan(yCu));

        final DonUngTuyen donThieu = DonUngTuyen(
          maDon: 'don_tv5_2',
          maViecLam: 'v_tv5',
          maNhaTuyenDung: 'ntd_1',
          maUngVien: 'uv_tv5_2',
          tieuDeViecLam: 'Flutter Developer',
          tenCongTy: 'HUIT Tech',
          diaDiemViecLam: 'TP. Hồ Chí Minh',
          mucLuongHienThi: '20 - 30 triệu',
          hinhThucLamViec: 'Toàn thời gian',
          tenUngVien: 'Le Binh',
          emailUngVien: 'binh@huit.edu.vn',
          soDienThoaiUngVien: '0909888777',
          tenCv: 'cv_binh.pdf',
          tenTepCv: 'cv_binh.pdf',
          ngayNop: mocCu,
        );
        final ViecLam viecMau = ViecLam(
          maViecLam: 'v_tv5',
          maNhaTuyenDung: 'ntd_1',
          tieuDe: 'Flutter Developer',
          tenCongTy: 'HUIT Tech',
          diaDiem: 'TP. Hồ Chí Minh',
          nganhNghe: 'Công nghệ thông tin',
          capBac: 'Nhân viên',
          hinhThucLamViec: 'Toàn thời gian',
          luongToiThieu: 20,
          luongToiDa: 30,
          moTa: 'Mo ta cong viec dai hon muoi ky tu.',
          yeuCau: 'Yeu cau Flutter va Dart.',
          kyNangYeuCau: const ['Flutter', 'Dart', 'Firebase'],
          hanNop: mocMoi.add(const Duration(days: 20)),
          ngayTao: mocCu,
        );
        DonUngTuyen? donDuocMo;

        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          MaterialApp(
            theme: GiaoDienChung.taoGiaoDienSang(),
            home: Scaffold(
              body: BangSoSanhUngVienSheet(
                danhSach: [donDayDu, donThieu],
                banDoViec: {'v_tv5': viecMau},
                banDoDonKhac: {
                  'don_tv5_1': [donThieu],
                },
                tinhPhanTramKyNang: (d, v) =>
                    d.maDon == 'don_tv5_1' ? 67 : 0,
                khiXemCv: (d) => donDuocMo = d,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('So sánh 2 ứng viên'), findsOneWidget);
        expect(find.text('4.5/5'), findsOneWidget);
        expect(find.text('Chưa chấm'), findsOneWidget);
        expect(find.text('Chưa cập nhật'), findsWidgets);
        expect(find.text('Chưa đặt lịch'), findsWidgets);
        expect(find.text('1 đơn khác'), findsOneWidget);
        await tester.ensureVisible(find.text('Xem CV').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Xem CV').first);
        await tester.pump();
        expect(donDuocMo?.maDon, 'don_tv5_1');
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('DichVuThoiTiet', () {
    setUp(() {
      DichVuThoiTiet.instance.xoaBoNhoTam();
    });

    tearDown(() {
      DichVuThoiTiet.instance.xoaBoNhoTam();
      DichVuThoiTiet.instance.datClientKiemThu(http.Client());
    });

    test('Phân tích Open-Meteo, dùng cache và chặn tọa độ không hợp lệ', () async {
      int soLanGoi = 0;
      DichVuThoiTiet.instance.datClientKiemThu(
        MockClient((req) async {
          soLanGoi++;
          return http.Response(
            jsonEncode({
              'current': {
                'temperature_2m': 31.4,
                'relative_humidity_2m': 68,
                'weather_code': 1,
                'wind_speed_10m': 11.8,
              },
            }),
            200,
          );
        }),
      );

      ThongTinThoiTiet? khongHopLe = await DichVuThoiTiet.instance
          .layThoiTietHienTai(viDo: 999, kinhDo: 106.7);
      expect(khongHopLe, isNull);
      expect(soLanGoi, 0);

      ThongTinThoiTiet? lan1 = await DichVuThoiTiet.instance
          .layThoiTietHienTai(viDo: 10.7769, kinhDo: 106.7009);
      expect(lan1, isNotNull);
      expect(lan1!.chuoiNhietDo, '31°C');
      expect(lan1.moTa, 'Nắng nhẹ');
      expect(lan1.doAmPhanTram, 68);
      expect(lan1.chuoiGio, '12 km/h');
      expect(lan1.nguonApi, 'Open-Meteo');
      expect(soLanGoi, 1);

      ThongTinThoiTiet? lan2 = await DichVuThoiTiet.instance
          .layThoiTietHienTai(viDo: 10.777, kinhDo: 106.701);
      expect(lan2?.chuoiNhietDo, '31°C');
      expect(soLanGoi, 1);
    });

    test('Trả null an toàn khi API lỗi HTTP', () async {
      DichVuThoiTiet.instance.datClientKiemThu(
        MockClient((_) async => http.Response('error', 503)),
      );
      ThongTinThoiTiet? kq = await DichVuThoiTiet.instance.layThoiTietHienTai(
        viDo: 21.0285,
        kinhDo: 105.8542,
      );
      expect(kq, isNull);
    });

    test('KetQuaDocCvAi.apDungVaoHoSo tuân thủ giới hạn Firestore Rules và chuẩn hóa +84', () {
      KetQuaDocCvAi kqAi = KetQuaDocCvAi(
        thanhCong: true,
        ngonNguGoc: 'Tiếng Việt',
        hoTen: 'Mai Linh Lan',
        soDienThoai: '+84 123 456 789',
        diaChi: 'Quận Hoàng Mai, Hà Nội',
        tomTatTiengViet: 'A' * 2500,
        viTriPhuHop: List.generate(35, (i) => 'Vị trí $i ${'x' * 90}'),
        kyNang: List.generate(60, (i) => 'Kỹ năng $i ${'y' * 90}'),
        hocVan: ['B' * 2500],
        kinhNghiemLamViec: [
          MucKinhNghiemAi(
            thoiGian: '03/2022 - 08/2025',
            congTy: 'Công ty ABC',
            chucDanh: 'Web Developer',
            moTaTiengViet: 'C' * 3500,
          ),
        ],
      );
      HoSoUngVien ketQua = kqAi.apDungVaoHoSo(
        const HoSoUngVien(maNguoiDung: 'u_test'),
        thayTheDanhSach: true,
      );
      expect(ketQua.soDienThoai, '0123456789');
      expect(ketQua.diaDiemMongMuon, 'TP. Hà Nội');
      expect(ketQua.viTriMongMuon.length, 30);
      expect(ketQua.viTriMongMuon.every((e) => e.length <= 80), isTrue);
      expect(ketQua.kyNang.length, 50);
      expect(ketQua.kyNang.every((e) => e.length <= 80), isTrue);
      expect(ketQua.mucTieuNgheNghiep.length, 2000);
      expect(ketQua.hocVan.length, 2000);
      expect(ketQua.kinhNghiem.length, 3000);
    });

    test('ThongBaoUngDung phân loại đúng vai trò người nhận cho cả thông báo mới và cũ', () {
      DateTime now = DateTime(2026, 12, 16, 21, 0);
      ThongBaoUngDung tbNtd = ThongBaoUngDung(
        maThongBao: 'tb1',
        maNguoiNhan: 'u1',
        tieuDe: '[Nhà tuyển dụng] Có ứng viên mới ứng tuyển',
        noiDung: 'Ứng viên vừa nộp CV',
        loai: LoaiThongBao.ungTuyenMoi,
        ngayTao: now,
      );
      expect(tbNtd.vaiTroNguoiNhan, 'Nhà tuyển dụng');
      expect(tbNtd.tieuDeKhongNhan, 'Có ứng viên mới ứng tuyển');
      expect(tbNtd.tieuDeDayDuVaiTro, '[Nhà tuyển dụng] Có ứng viên mới ứng tuyển');

      ThongBaoUngDung tbUvCu = ThongBaoUngDung(
        maThongBao: 'tb2',
        maNguoiNhan: 'u1',
        tieuDe: 'Lời mời phỏng vấn',
        noiDung: 'Mời bạn phỏng vấn',
        loai: LoaiThongBao.moiPhongVan,
        ngayTao: now,
      );
      expect(tbUvCu.vaiTroNguoiNhan, 'Ứng viên');
      expect(tbUvCu.tieuDeDayDuVaiTro, '[Ứng viên] Lời mời phỏng vấn');

      ThongBaoUngDung tbChatUv = ThongBaoUngDung(
        maThongBao: 'tb3',
        maNguoiNhan: 'u1',
        tieuDe: '[Ứng viên] Tin nhắn mới về hồ sơ',
        noiDung: 'Chào bạn',
        loai: LoaiThongBao.tinNhanDon,
        ngayTao: now,
      );
      expect(tbChatUv.vaiTroNguoiNhan, 'Ứng viên');
      expect(tbChatUv.tieuDeKhongNhan, 'Tin nhắn mới về hồ sơ');

      ThongBaoUngDung tbRutDonCu = ThongBaoUngDung(
        maThongBao: 'tb4',
        maNguoiNhan: 'u1',
        tieuDe: 'Ứng viên đã rút đơn',
        noiDung: 'Đã rút đơn',
        loai: LoaiThongBao.heThong,
        ngayTao: now,
      );
      expect(tbRutDonCu.vaiTroNguoiNhan, 'Nhà tuyển dụng');
    });
  });
}
