import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huit_lt_ptuddidong_nhom_1/dieu_khien/dieu_khien_ung_tuyen.dart';

void main() {
  FirebaseException biChan() =>
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');

  test('bị luật chặn do người khác ghi trước thì chạy lại', () async {
    int soLan = 0;
    await DieuKhienUngTuyen.chayLaiKhiBiChan(() async {
      soLan++;
      if (soLan < 3) throw biChan();
    });
    expect(soLan, 3);
  });

  test('bị chặn cả ba lần thì trả lỗi quyền', () async {
    int soLan = 0;
    await expectLater(
      DieuKhienUngTuyen.chayLaiKhiBiChan(() async {
        soLan++;
        throw biChan();
      }),
      throwsA(isA<FirebaseException>()),
    );
    expect(soLan, 3);
  });

  test('lỗi nghiệp vụ không chạy lại', () async {
    int soLan = 0;
    await expectLater(
      DieuKhienUngTuyen.chayLaiKhiBiChan(() async {
        soLan++;
        throw StateError('Vị trí này đã tuyển đủ người.');
      }),
      throwsStateError,
    );
    expect(soLan, 1);
  });
}
