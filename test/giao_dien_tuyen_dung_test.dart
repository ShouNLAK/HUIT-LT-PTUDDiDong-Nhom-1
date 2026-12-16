import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huit_lt_ptuddidong_nhom_1/dieu_khien/dieu_khien_viec_lam.dart';
import 'package:huit_lt_ptuddidong_nhom_1/main.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/chung/man_hinh_chao.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/nha_tuyen_dung/man_hinh_bieu_mau_tin.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/nha_tuyen_dung/man_hinh_xem_cv_ung_vien.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/ung_vien/man_hinh_chi_tiet_viec.dart';
import 'package:huit_lt_ptuddidong_nhom_1/man_hinh/ung_vien/man_hinh_don_ung_tuyen.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/bo_loc_viec_lam.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/don_ung_tuyen.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/viec_lam.dart';
import 'package:huit_lt_ptuddidong_nhom_1/thanh_phan/khung_hien_thi_cv.dart';
import 'package:huit_lt_ptuddidong_nhom_1/thanh_phan/the_viec_lam.dart';
import 'package:huit_lt_ptuddidong_nhom_1/tien_ich/giao_dien_chung.dart';
import 'du_lieu_thu.dart';

Future<void> mo(WidgetTester tester, Widget manHinh) async {
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      theme: GiaoDienChung.taoGiaoDienSang(),
      home: manHinh,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> cuonToi(WidgetTester tester, Finder dich) async {
  await tester.scrollUntilVisible(
    dich,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('hộp chọn ngày giờ dùng tiếng Việt', (tester) async {
    await tester.pumpWidget(const UngDungJobConnect());
    BuildContext context = tester.element(find.byType(ManHinhChao));
    expect(
      MaterialLocalizations.of(context).datePickerHelpText,
      'Chọn ngày',
    );
    expect(
      const TimeOfDay(hour: 14, minute: 5).format(context),
      '14:05',
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  group('Tin tuyển dụng', () {
    Widget the(ViecLam viec) =>
        Scaffold(body: TheViecLam(viecLam: viec, khiBamVao: () {}));

    testWidgets('thẻ việc hiện số chỗ còn lại hoặc nhãn đã tuyển đủ', (
      tester,
    ) async {
      await mo(tester, the(taoViec(soLuongTuyen: 3, soLuongDaTuyen: 1)));
      expect(find.text('Còn 2/3 chỗ'), findsOneWidget);

      await mo(tester, the(taoViec(soLuongTuyen: 0)));
      expect(find.textContaining('chỗ'), findsNothing);

      await mo(tester, the(taoViec(soLuongTuyen: 2, soLuongDaTuyen: 2)));
      expect(find.text('Đã tuyển đủ'), findsOneWidget);
      expect(find.text('Còn 0/2 chỗ'), findsNothing);
    });

    testWidgets('chi tiết việc khoá nút ứng tuyển khi đã tuyển đủ', (
      tester,
    ) async {
      await mo(
        tester,
        ManHinhChiTietViecLam(
          viecLam: taoViec(soLuongTuyen: 3, soLuongDaTuyen: 1),
        ),
      );
      await cuonToi(tester, find.text('Còn 2/3 chỗ'));
      expect(find.text('Ứng tuyển ngay'), findsOneWidget);

      await mo(
        tester,
        ManHinhChiTietViecLam(
          viecLam: taoViec(soLuongTuyen: 1, soLuongDaTuyen: 1),
        ),
      );
      expect(find.text('Ứng tuyển ngay'), findsNothing);
      expect(find.textContaining('ngày nộp'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Đã tuyển đủ'),
            )
            .onPressed,
        isNull,
      );
    });

    testWidgets('nút hạn nộp hiện đủ ngày trên màn hình hẹp', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await mo(
        tester,
        ManHinhBieuMauViecLam(
          viecCanSua: taoViec(hanNop: DateTime(2027, 1, 15)),
        ),
      );
      Finder han = find.text('Hạn: 15/01/2027');
      await cuonToi(tester, han);
      RenderParagraph chu = tester.renderObject(
        find.descendant(of: han, matching: find.byType(RichText)),
      );
      expect(
        chu.size.width,
        greaterThanOrEqualTo(chu.getMaxIntrinsicWidth(double.infinity)),
      );
    });

    testWidgets('biểu mẫu bắt buộc nhập số lượng cần tuyển', (tester) async {
      Finder o = find.widgetWithText(TextFormField, 'Số lượng cần tuyển');
      String noiDung() => tester.widget<TextFormField>(o).controller!.text;

      await mo(tester, const ManHinhBieuMauViecLam());
      expect(noiDung(), '1');
      await tester.ensureVisible(o);
      await tester.enterText(o, '0');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Đăng tin tuyển dụng'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đăng tin tuyển dụng'));
      await tester.pumpAndSettle();
      expect(
        find.text('Nhập số nguyên từ 1 đến 999.', skipOffstage: false),
        findsOneWidget,
      );

      await mo(
        tester,
        ManHinhBieuMauViecLam(viecCanSua: taoViec(soLuongTuyen: 0)),
      );
      expect(noiDung(), isEmpty);

      await mo(
        tester,
        ManHinhBieuMauViecLam(viecCanSua: taoViec(soLuongTuyen: 4)),
      );
      expect(noiDung(), '4');
    });

    test('tìm kiếm và gợi ý bỏ tin đã tuyển đủ', () {
      List<ViecLam> ds = [taoViec(), taoViec(soLuongDaTuyen: 2)];
      expect(
        DieuKhienViecLam.instance.locVaSapXepViecLam(
          danhSachGoc: ds,
          boLoc: const BoLocViecLam(),
        ),
        [ds.first],
      );
      expect(DieuKhienViecLam.instance.goiYViecLamPhuHop(ds, null), [ds.first]);
    });

    test('tin mẫu có số lượng cần tuyển', () {
      Map<String, dynamic> mau =
          jsonDecode(
                File('assets/du_lieu_khoi_phuc_firebase.json').readAsStringSync(),
              )
              as Map<String, dynamic>;
      for (dynamic muc in mau['viecLam'] as List<dynamic>) {
        expect(muc['soLuongTuyen'], inInclusiveRange(1, 5));
        expect(muc['soLuongDaTuyen'], 0);
      }
    });
  });

  group('Ứng viên trả lời lời mời nhận việc', () {
    testWidgets('đơn được mời có hai nút, đều hỏi lại trước khi gửi', (
      tester,
    ) async {
      await mo(
        tester,
        ManHinhChiTietDon(donUngTuyen: taoDon(TrangThaiDon.trungTuyen)),
      );
      await cuonToi(tester, find.text('Lời mời nhận việc'));
      Finder nhan = find.widgetWithText(FilledButton, 'Nhận việc');
      await tester.ensureVisible(nhan);
      await tester.tap(nhan);
      await tester.pumpAndSettle();
      expect(find.text('Xác nhận nhận việc'), findsOneWidget);
      await tester.tap(find.text('Để sau'));
      await tester.pumpAndSettle();
      expect(find.text('Xác nhận nhận việc'), findsNothing);

      await tester.tap(find.widgetWithText(OutlinedButton, 'Từ chối'));
      await tester.pumpAndSettle();
      expect(find.text('Từ chối lời mời nhận việc'), findsOneWidget);
      expect(
        find.widgetWithText(TextField, 'Lý do (không bắt buộc)'),
        findsOneWidget,
      );
    });

    testWidgets('tiến trình chỉ tô bước phỏng vấn khi đã hẹn lịch', (
      tester,
    ) async {
      Finder daQua = find.descendant(
        of: find.ancestor(
          of: find.text('Tiến trình xử lý hồ sơ'),
          matching: find.byType(Card),
        ),
        matching: find.byIcon(Icons.check),
      );
      await mo(
        tester,
        ManHinhChiTietDon(donUngTuyen: taoDon(TrangThaiDon.tuChoi)),
      );
      expect(daQua, findsNWidgets(2));

      await mo(
        tester,
        ManHinhChiTietDon(
          donUngTuyen: taoDon(TrangThaiDon.tuChoi, ngayPhongVan: bayGio),
        ),
      );
      expect(daQua, findsNWidgets(3));
    });

    testWidgets('trạng thái khác không có lời mời', (tester) async {
      for (TrangThaiDon tt in TrangThaiDon.values) {
        if (tt == TrangThaiDon.trungTuyen) continue;
        await mo(tester, ManHinhChiTietDon(donUngTuyen: taoDon(tt)));
        expect(
          find.text('Lời mời nhận việc', skipOffstage: false),
          findsNothing,
          reason: tt.ma,
        );
      }
    });
  });

  group('Nhà tuyển dụng xử lý đơn', () {
    testWidgets('không mở được tệp CV gốc thì nói rõ', (tester) async {
      Widget khung(String duongDanCloud) => Scaffold(
        body: SingleChildScrollView(
          child: KhungHienThiCv(
            tenCv: 'CV',
            tenTep: 'cv.pdf',
            duongDanCloud: duongDanCloud,
          ),
        ),
      );
      Finder loiBao = find.textContaining('Chưa mở được tệp CV gốc');

      await mo(tester, khung('firestore://tep_cv/tep_1'));
      expect(loiBao, findsOneWidget);

      await mo(tester, khung(''));
      expect(loiBao, findsNothing);
    });

    Future<void> moDon(WidgetTester tester, DonUngTuyen don) =>
        mo(tester, ManHinhXemCvUngVien(donUngTuyen: don));
    DateTime homQua = DateTime.now().subtract(const Duration(days: 1));
    Finder nutMoi = find.widgetWithText(FilledButton, 'Mời nhận việc');

    testWidgets('hẹn lại lịch thì điền sẵn lịch cũ hoặc giờ đề xuất', (
      tester,
    ) async {
      DonUngTuyen daHen = taoDon(
        TrangThaiDon.phongVan,
        ngayPhongVan: DateTime(2027, 3, 8, 14, 15),
      ).copyWith(
        hinhThucPhongVan: 'Phỏng vấn trực tuyến (Meet/Zoom)',
        diaDiemPhongVan: 'https://meet.test/abc',
      );
      Future<void> moHop(DonUngTuyen don) async {
        await moDon(tester, don);
        Finder nut = find.text('Cập nhật lịch phỏng vấn');
        await cuonToi(tester, nut);
        await tester.ensureVisible(nut);
        await tester.pumpAndSettle();
        await tester.tap(nut);
        await tester.pumpAndSettle();
      }

      Finder trongHop(String chu) => find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(chu),
      );

      await moHop(daHen);
      expect(trongHop('Ngày: 08/03/2027'), findsOneWidget);
      expect(trongHop('Giờ: 2:15 PM'), findsOneWidget);
      expect(trongHop('Phỏng vấn trực tuyến (Meet/Zoom)'), findsOneWidget);
      expect(trongHop('https://meet.test/abc'), findsOneWidget);

      await moHop(
        daHen.copyWith(
          phanHoiPhongVan: PhanHoiPhongVan.deXuatDoiLich,
          deXuatNgayPhongVan: DateTime(2027, 3, 9, 8, 30),
        ),
      );
      expect(trongHop('Ngày: 09/03/2027'), findsOneWidget);
      expect(trongHop('Giờ: 8:30 AM'), findsOneWidget);
    });

    testWidgets('chưa ghi kết quả phỏng vấn thì chưa mời nhận việc được', (
      tester,
    ) async {
      await moDon(
        tester,
        taoDon(TrangThaiDon.phongVan, ngayPhongVan: homQua),
      );
      await cuonToi(tester, find.text('Đã phỏng vấn'));
      expect(find.text('Vắng mặt'), findsOneWidget);
      await cuonToi(tester, nutMoi);
      expect(tester.widget<FilledButton>(nutMoi).onPressed, isNull);
      expect(
        find.text('Hãy ghi kết quả "Đã phỏng vấn" trước khi mời nhận việc.'),
        findsOneWidget,
      );

      await moDon(
        tester,
        taoDon(
          TrangThaiDon.phongVan,
          ngayPhongVan: homQua,
          ketQua: KetQuaPhongVan.daPhongVan,
        ),
      );
      await cuonToi(tester, nutMoi);
      expect(tester.widget<FilledButton>(nutMoi).onPressed, isNotNull);
    });

    testWidgets('bấm ghi kết quả trước giờ hẹn thì báo lý do', (tester) async {
      await moDon(
        tester,
        taoDon(
          TrangThaiDon.phongVan,
          ngayPhongVan: DateTime.now().add(const Duration(days: 1)),
        ),
      );
      Finder nut = find.widgetWithText(OutlinedButton, 'Đã phỏng vấn');
      await cuonToi(tester, nut);
      await tester.ensureVisible(nut);
      await tester.tap(nut);
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text('Chưa tới giờ phỏng vấn nên chưa ghi được kết quả.'),
        findsOneWidget,
      );
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });

    testWidgets('đơn cũ đã mời mà chưa ghi kết quả thì không hiện dòng đó', (
      tester,
    ) async {
      Finder dongKetQua = find.textContaining('Kết quả: ');
      await moDon(tester, taoDon(TrangThaiDon.trungTuyen, ngayPhongVan: homQua));
      await cuonToi(tester, find.textContaining('Thời gian: '));
      expect(dongKetQua, findsNothing);

      await moDon(
        tester,
        taoDon(
          TrangThaiDon.trungTuyen,
          ngayPhongVan: homQua,
          ketQua: KetQuaPhongVan.daPhongVan,
        ),
      );
      await cuonToi(tester, find.textContaining('Thời gian: '));
      expect(dongKetQua, findsOneWidget);
    });

    testWidgets('đơn đã mời hoặc đã có kết quả không còn nút quyết định', (
      tester,
    ) async {
      await moDon(tester, taoDon(TrangThaiDon.trungTuyen));
      await cuonToi(
        tester,
        find.text('Đang chờ ứng viên trả lời lời mời nhận việc.'),
      );
      expect(nutMoi, findsNothing);

      await moDon(tester, taoDon(TrangThaiDon.daNhanViec));
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(find.text('Quyết định tuyển dụng'), findsNothing);
    });
  });
}
