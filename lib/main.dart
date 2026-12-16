import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'dich_vu/dich_vu_khoi_phuc_firebase.dart';
import 'dich_vu/dich_vu_thong_bao.dart';
import 'dieu_khien/dieu_khien_xac_thuc.dart';
import 'man_hinh/chung/man_hinh_chao.dart';
import 'tien_ich/giao_dien_chung.dart';
import 'tien_ich/hang_so.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    DieuKhienXacThuc.firebaseSanSang = true;
  } catch (_) {
    DieuKhienXacThuc.firebaseSanSang = false;
  }
  await DichVuKhoiPhucFirebase.instance.dongBoCauHinhTuFirebase(
    firebaseSanSang: DieuKhienXacThuc.firebaseSanSang,
  );
  await DieuKhienXacThuc.instance.taiCheDoGiaoDien();
  await DichVuThongBao.instance.khoiTao();
  await DichVuThongBao.instance.xinQuyenThongBao();
  runApp(const UngDungJobConnect());
}

class UngDungJobConnect extends StatelessWidget {
  const UngDungJobConnect({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: DieuKhienXacThuc.cheDoGiaoDien,
      builder: (context, cheDo, child) {
        return MaterialApp(
          title: DuLieuHangSo.tenUngDung,
          debugShowCheckedModeBanner: false,
          theme: GiaoDienChung.taoGiaoDienSang(),
          darkTheme: GiaoDienChung.taoGiaoDienToi(),
          themeMode: cheDo,
          locale: const Locale('vi'),
          supportedLocales: const [Locale('vi')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const ManHinhChao(),
        );
      },
    );
  }
}
