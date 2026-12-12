import 'package:flutter/material.dart';

class GiaoDienChung {
  static const Color mauChinh = Color(0xFF1D4ED8);
  static const Color mauChinhDam = Color(0xFF1E3A8A);
  static const Color mauChinhNhat = Color(0xFFDBEAFE);
  static const Color mauNhan = Color(0xFF0F766E);
  static const Color mauNhanSang = Color(0xFF0EA5E9);
  static const Color mauNhanNhat = Color(0xFFCCFBF1);
  static const Color mauNen = Color(0xFFF3F6FB);
  static const Color mauBeMat = Colors.white;
  static const Color mauVien = Color(0xFFE2E8F0);
  static const Color mauChuChinh = Color(0xFF0F172A);
  static const Color mauChuPhu = Color(0xFF475569);

  // Bảng màu Dark Mode đồng bộ
  static const Color mauNenToi = Color(0xFF0B1120);
  static const Color mauBeMatToi = Color(0xFF1E293B);
  static const Color mauBeMatToiNhat = Color(0xFF283548);
  static const Color mauVienToi = Color(0xFF334155);
  static const Color mauChuChinhToi = Color(0xFFF8FAFC);
  static const Color mauChuPhuToi = Color(0xFF94A3B8);
  static const Color mauChinhToi = Color(0xFF60A5FA);
  static const Color mauNhanToi = Color(0xFF2DD4BF);
  static const Color mauThanhCongToi = Color(0xFF4ADE80);
  static const Color mauCanhBaoToi = Color(0xFFFBBF24);
  static const Color mauLoiToi = Color(0xFFF87171);
  static const Color mauThongTinToi = Color(0xFF60A5FA);

  static bool laCheDoToi(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color mauBeMatTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauBeMatToi : mauBeMat;

  static Color mauBeMatPhuTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauBeMatToiNhat : const Color(0xFFF8FAFC);

  static Color mauNenChipTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauBeMatToiNhat : const Color(0xFFF1F5F9);

  static Color mauNenTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauNenToi : mauNen;

  static Color mauVienTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauVienToi : mauVien;

  static Color mauChuChinhTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauChuChinhToi : mauChuChinh;

  static Color mauChuPhuTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauChuPhuToi : mauChuPhu;

  static const Color mauThanhCong = Color(0xFF15803D);
  static const Color mauThanhCongNen = Color(0xFFDCFCE7);
  static const Color mauCanhBao = Color(0xFFB45309);
  static const Color mauCanhBaoNen = Color(0xFFFEF3C7);
  static const Color mauLoi = Color(0xFFB91C1C);
  static const Color mauLoiNen = Color(0xFFFEE2E2);
  static const Color mauThongTin = Color(0xFF1D4ED8);
  static const Color mauThongTinNen = Color(0xFFDBEAFE);

  static Color mauChinhTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauChinhToi : mauChinh;

  static Color mauChinhNenTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauChinhToi.withValues(alpha: 0.16) : mauChinhNhat;

  static Color mauNhanTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauNhanToi : mauNhan;

  static Color mauNhanNenTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauNhanToi.withValues(alpha: 0.16) : mauNhanNhat;

  static Color mauThanhCongTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauThanhCongToi : mauThanhCong;

  static Color mauThanhCongNenTheoTheme(BuildContext context) =>
      laCheDoToi(context)
          ? mauThanhCongToi.withValues(alpha: 0.16)
          : mauThanhCongNen;

  static Color mauCanhBaoTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauCanhBaoToi : mauCanhBao;

  static Color mauCanhBaoNenTheoTheme(BuildContext context) =>
      laCheDoToi(context)
          ? mauCanhBaoToi.withValues(alpha: 0.16)
          : mauCanhBaoNen;

  static Color mauLoiTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauLoiToi : mauLoi;

  static Color mauLoiNenTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauLoiToi.withValues(alpha: 0.16) : mauLoiNen;

  static Color mauThongTinTheoTheme(BuildContext context) =>
      laCheDoToi(context) ? mauThongTinToi : mauThongTin;

  static Color mauThongTinNenTheoTheme(BuildContext context) =>
      laCheDoToi(context)
          ? mauThongTinToi.withValues(alpha: 0.16)
          : mauThongTinNen;

  static const double boGocNho = 12;
  static const double boGocVua = 16;
  static const double boGocLon = 22;

  static const LinearGradient gradientChinh = LinearGradient(
    colors: [mauChinhDam, mauChinh, mauNhanSang],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradientNhan = LinearGradient(
    colors: [Color(0xFF0F766E), Color(0xFF0284C7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData taoGiaoDienSang() {
    ColorScheme bangMau = ColorScheme.fromSeed(
      seedColor: mauChinh,
      primary: mauChinh,
      secondary: mauNhan,
      surface: mauBeMat,
      error: mauLoi,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: bangMau,
      scaffoldBackgroundColor: mauNen,
      appBarTheme: const AppBarTheme(
        backgroundColor: mauBeMat,
        surfaceTintColor: Colors.transparent,
        foregroundColor: mauChuChinh,
        elevation: 0,
        scrolledUnderElevation: 1.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: mauChuChinh,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: mauBeMat,
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
        shadowColor: const Color(0x140F172A),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(boGocVua),
          side: const BorderSide(color: mauVien, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: mauChinh,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(boGocNho),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: mauChinh,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(boGocNho),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: mauChinh,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: const BorderSide(color: mauChinh, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(boGocNho),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: const TextStyle(color: mauChuPhu, fontSize: 14),
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(boGocNho),
          borderSide: const BorderSide(color: mauVien),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(boGocNho),
          borderSide: const BorderSide(color: mauVien),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(boGocNho),
          borderSide: const BorderSide(color: mauChinh, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(boGocNho),
          borderSide: const BorderSide(color: mauLoi),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(boGocNho),
          borderSide: const BorderSide(color: mauLoi, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFF1F5F9),
        selectedColor: mauChinhNhat,
        secondarySelectedColor: mauChinhNhat,
        labelStyle: const TextStyle(fontSize: 13, color: mauChuChinh),
        secondaryLabelStyle: const TextStyle(fontSize: 13, color: mauChinh),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: mauVien),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: mauBeMat,
        selectedItemColor: mauChinh,
        unselectedItemColor: mauChuPhu,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
        selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
      ),
      dividerTheme: const DividerThemeData(color: mauVien, thickness: 1),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: mauBeMat,
        modalBackgroundColor: mauBeMat,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: mauBeMat,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: mauBeMat,
        surfaceTintColor: Colors.transparent,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: mauChinh,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      canvasColor: mauBeMat,
    );
  }

  static ThemeData taoGiaoDienToi() {
    ColorScheme bangMau = ColorScheme.fromSeed(
      seedColor: mauChinh,
      brightness: Brightness.dark,
      primary: mauChinhToi,
      onPrimary: const Color(0xFF0B1120),
      secondary: mauNhanToi,
      onSecondary: const Color(0xFF0B1120),
      surface: mauBeMatToi,
      onSurface: mauChuChinhToi,
      error: mauLoiToi,
      outline: mauVienToi,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: bangMau,
      scaffoldBackgroundColor: mauNenToi,
      canvasColor: mauBeMatToi,
      iconTheme: const IconThemeData(color: mauChuChinhToi),
      appBarTheme: const AppBarTheme(
        backgroundColor: mauBeMatToi,
        surfaceTintColor: Colors.transparent,
        foregroundColor: mauChuChinhToi,
        elevation: 0,
        scrolledUnderElevation: 1.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: mauChuChinhToi,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: mauBeMatToi,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(boGocVua),
          side: const BorderSide(color: mauVienToi, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: mauChinh,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(boGocNho),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: mauChinh,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(boGocNho),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF93C5FD),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: const BorderSide(color: Color(0xFF60A5FA), width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(boGocNho),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: mauChinhToi,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: mauBeMatToiNhat,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: const TextStyle(color: mauChuPhuToi, fontSize: 14),
        hintStyle: const TextStyle(color: mauChuPhuToi, fontSize: 14),
        prefixIconColor: mauChuPhuToi,
        suffixIconColor: mauChuPhuToi,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(boGocNho),
          borderSide: const BorderSide(color: mauVienToi),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(boGocNho),
          borderSide: const BorderSide(color: mauVienToi),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(boGocNho),
          borderSide: const BorderSide(color: mauChinhToi, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(boGocNho),
          borderSide: const BorderSide(color: mauLoiToi),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(boGocNho),
          borderSide: const BorderSide(color: mauLoiToi, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: mauBeMatToiNhat,
        selectedColor: const Color(0xFF1E3A8A),
        secondarySelectedColor: const Color(0xFF1E3A8A),
        checkmarkColor: mauChuChinhToi,
        labelStyle: const TextStyle(fontSize: 13, color: mauChuChinhToi),
        secondaryLabelStyle: const TextStyle(fontSize: 13, color: Color(0xFFBFDBFE)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: mauVienToi),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return mauChuPhuToi;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return mauChinh;
          return mauBeMatToiNhat;
        }),
        trackOutlineColor: WidgetStateProperty.all(mauVienToi),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return mauChinhToi;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(mauNenToi),
        side: const BorderSide(color: mauChuPhuToi, width: 1.5),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: mauChinhToi,
        inactiveTrackColor: mauVienToi,
        thumbColor: mauChinhToi,
        overlayColor: mauChinhToi.withValues(alpha: 0.18),
        valueIndicatorColor: mauChinh,
        valueIndicatorTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: mauChuPhuToi,
        textColor: mauChuChinhToi,
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: mauChinhToi,
        unselectedLabelColor: mauChuPhuToi,
        indicatorColor: mauChinhToi,
        dividerColor: mauVienToi,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: mauBeMatToi,
        selectedItemColor: mauChinhToi,
        unselectedItemColor: mauChuPhuToi,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
        selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
      ),
      dividerTheme: const DividerThemeData(color: mauVienToi, thickness: 1),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: mauBeMatToi,
        modalBackgroundColor: mauBeMatToi,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: mauVienToi,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: mauBeMatToi,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: mauChuChinhToi,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: const TextStyle(
          color: mauChuPhuToi,
          fontSize: 14,
          height: 1.45,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(boGocVua),
          side: const BorderSide(color: mauVienToi),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: mauBeMatToi,
        surfaceTintColor: Colors.transparent,
        textStyle: const TextStyle(color: mauChuChinhToi, fontSize: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(boGocNho),
          side: const BorderSide(color: mauVienToi),
        ),
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: mauBeMatToi,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: Color(0xFF1E3A8A),
        headerForegroundColor: mauChuChinhToi,
      ),
      drawerTheme: const DrawerThemeData(backgroundColor: mauBeMatToi),
    );
  }

  static BoxDecoration khungTheTheoTheme(
    BuildContext context, {
    Color? mauNenThe,
    Color? mauVienThe,
    bool doBongNhe = false,
  }) {
    bool toi = laCheDoToi(context);
    return BoxDecoration(
      color: mauNenThe ?? (toi ? mauBeMatToi : mauBeMat),
      borderRadius: BorderRadius.circular(boGocVua),
      border: Border.all(color: mauVienThe ?? (toi ? mauVienToi : mauVien)),
      boxShadow: (doBongNhe && !toi)
          ? [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ]
          : null,
    );
  }

  static BoxDecoration khungThe({
    Color? mauNenThe,
    Color? mauVienThe,
    bool doBongNhe = false,
  }) {
    return BoxDecoration(
      color: mauNenThe ?? mauBeMat,
      borderRadius: BorderRadius.circular(boGocVua),
      border: Border.all(color: mauVienThe ?? mauVien),
      boxShadow: doBongNhe
          ? [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ]
          : null,
    );
  }
}
