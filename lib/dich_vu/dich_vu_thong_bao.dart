import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class DichVuThongBao {
  DichVuThongBao._();
  static final DichVuThongBao instance = DichVuThongBao._();

  final FlutterLocalNotificationsPlugin _congCuThongBao =
      FlutterLocalNotificationsPlugin();
  bool _daKhoiTao = false;

  Future<void> khoiTao() async {
    if (_daKhoiTao || kIsWeb) {
      return;
    }
    try {
      tz.initializeTimeZones();
      const AndroidInitializationSettings caiDatAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings caiDatIos =
          DarwinInitializationSettings();
      const InitializationSettings caiDatChung = InitializationSettings(
        android: caiDatAndroid,
        iOS: caiDatIos,
      );
      await _congCuThongBao.initialize(settings: caiDatChung);
      _daKhoiTao = true;
    } catch (_) {
      // Bo qua neu moi truong thu nghiem khong ho tro plugin
    }
  }

  Future<void> xinQuyenThongBao() async {
    if (kIsWeb) {
      return;
    }
    try {
      await Permission.notification.request();
      await _congCuThongBao
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } catch (_) {}
  }

  Future<void> hienThiThongBao({
    required String tieuDe,
    required String noiDung,
    int? id,
  }) async {
    if (kIsWeb) {
      return;
    }
    try {
      if (!_daKhoiTao) {
        await khoiTao();
      }
      const AndroidNotificationDetails chiTietAndroid =
          AndroidNotificationDetails(
            'kenh_tuyen_dung_chinh',
            'Thông báo JobConnect',
            channelDescription: 'Thông báo đơn ứng tuyển và lịch phỏng vấn',
            importance: Importance.max,
            priority: Priority.high,
          );
      const NotificationDetails chiTietChung = NotificationDetails(
        android: chiTietAndroid,
      );
      int maThongBao =
          id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000);
      await _congCuThongBao.show(
        id: maThongBao,
        title: tieuDe,
        body: noiDung,
        notificationDetails: chiTietChung,
      );
    } catch (_) {}
  }

  Future<void> henGioNhacPhongVan({
    required int id,
    required String tieuDe,
    required String noiDung,
    required DateTime thoiDiemPhongVan,
  }) async {
    if (kIsWeb) {
      return;
    }
    try {
      if (!_daKhoiTao) {
        await khoiTao();
      }
      DateTime thoiDiemNhac = thoiDiemPhongVan.subtract(
        const Duration(hours: 1),
      );
      if (thoiDiemNhac.isBefore(DateTime.now())) {
        return;
      }
      tz.TZDateTime lichTz = tz.TZDateTime.from(thoiDiemNhac, tz.local);
      const AndroidNotificationDetails chiTietAndroid =
          AndroidNotificationDetails(
            'kenh_nhac_phong_van',
            'Nhắc lịch phỏng vấn',
            channelDescription: 'Nhắc ứng viên trước giờ phỏng vấn',
            importance: Importance.max,
            priority: Priority.high,
          );
      await _congCuThongBao.zonedSchedule(
        id: id,
        title: tieuDe,
        body: noiDung,
        scheduledDate: lichTz,
        notificationDetails: const NotificationDetails(android: chiTietAndroid),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {}
  }
}

