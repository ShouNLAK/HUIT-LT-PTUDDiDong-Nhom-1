import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ThongTinThoiTiet {
  final double nhietDoC;
  final int doAmPhanTram;
  final double tocDoGioKmh;
  final String moTa;
  final IconData bieuTuong;
  final String nguonApi;
  final DateTime thoiDiemCapNhat;

  const ThongTinThoiTiet({
    required this.nhietDoC,
    required this.doAmPhanTram,
    required this.tocDoGioKmh,
    required this.moTa,
    required this.bieuTuong,
    required this.nguonApi,
    required this.thoiDiemCapNhat,
  });

  String get chuoiNhietDo => '${nhietDoC.round()}°C';

  String get chuoiGio => '${tocDoGioKmh.round()} km/h';
}

class _MucBoNhoThoiTiet {
  final ThongTinThoiTiet duLieu;
  final DateTime thoiDiemLuu;

  const _MucBoNhoThoiTiet({required this.duLieu, required this.thoiDiemLuu});
}

class DichVuThoiTiet {
  DichVuThoiTiet._();
  static final DichVuThoiTiet instance = DichVuThoiTiet._();

  static const String _khoaOpenWeather = String.fromEnvironment(
    'OPENWEATHER_API_KEY',
    defaultValue: '',
  );
  static const Duration _thoiHanBoNho = Duration(minutes: 10);
  static const Duration _gioiHanCho = Duration(seconds: 6);

  final Map<String, _MucBoNhoThoiTiet> _boNhoTam = {};
  http.Client _client = http.Client();

  @visibleForTesting
  void datClientKiemThu(http.Client client) {
    _client = client;
  }

  @visibleForTesting
  void xoaBoNhoTam() {
    _boNhoTam.clear();
  }

  bool _toaDoHopLe(double viDo, double kinhDo) {
    return viDo.isFinite &&
        kinhDo.isFinite &&
        viDo >= -90 &&
        viDo <= 90 &&
        kinhDo >= -180 &&
        kinhDo <= 180;
  }

  String _taoKhoa(double viDo, double kinhDo) {
    return '${viDo.toStringAsFixed(2)},${kinhDo.toStringAsFixed(2)}';
  }

  Future<ThongTinThoiTiet?> layThoiTietHienTai({
    required double viDo,
    required double kinhDo,
  }) async {
    if (!_toaDoHopLe(viDo, kinhDo)) {
      return null;
    }
    String khoa = _taoKhoa(viDo, kinhDo);
    _MucBoNhoThoiTiet? daLuu = _boNhoTam[khoa];
    if (daLuu != null &&
        DateTime.now().difference(daLuu.thoiDiemLuu) < _thoiHanBoNho) {
      return daLuu.duLieu;
    }

    ThongTinThoiTiet? ketQua;
    if (_khoaOpenWeather.trim().isNotEmpty) {
      ketQua = await _layTuOpenWeatherMap(viDo, kinhDo);
    }
    ketQua ??= await _layTuOpenMeteo(viDo, kinhDo);

    if (ketQua != null) {
      if (_boNhoTam.length > 50) {
        _boNhoTam.clear();
      }
      _boNhoTam[khoa] = _MucBoNhoThoiTiet(
        duLieu: ketQua,
        thoiDiemLuu: DateTime.now(),
      );
    }
    return ketQua;
  }

  Future<ThongTinThoiTiet?> _layTuOpenWeatherMap(
    double viDo,
    double kinhDo,
  ) async {
    try {
      Uri url = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
        'lat': viDo.toStringAsFixed(4),
        'lon': kinhDo.toStringAsFixed(4),
        'units': 'metric',
        'lang': 'vi',
        'appid': _khoaOpenWeather.trim(),
      });
      http.Response res = await _client.get(url).timeout(_gioiHanCho);
      if (res.statusCode != 200) {
        return null;
      }
      dynamic decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      dynamic main = decoded['main'];
      dynamic wind = decoded['wind'];
      dynamic weatherList = decoded['weather'];
      if (main is! Map<String, dynamic>) {
        return null;
      }
      dynamic temp = main['temp'];
      if (temp is! num || !temp.isFinite) {
        return null;
      }
      int doAm = main['humidity'] is num
          ? (main['humidity'] as num).round().clamp(0, 100)
          : 0;
      double gioKmh = (wind is Map<String, dynamic> && wind['speed'] is num)
          ? ((wind['speed'] as num).toDouble() * 3.6).clamp(0, 300)
          : 0;
      int maThoiTiet = 800;
      String moTa = 'Trời quang';
      if (weatherList is List &&
          weatherList.isNotEmpty &&
          weatherList.first is Map<String, dynamic>) {
        Map<String, dynamic> w = weatherList.first as Map<String, dynamic>;
        if (w['id'] is num) {
          maThoiTiet = (w['id'] as num).toInt();
        }
        String rawDesc = (w['description'] ?? '').toString().trim();
        if (rawDesc.isNotEmpty) {
          moTa = rawDesc[0].toUpperCase() + rawDesc.substring(1);
        }
      }
      return ThongTinThoiTiet(
        nhietDoC: temp.toDouble(),
        doAmPhanTram: doAm,
        tocDoGioKmh: gioKmh,
        moTa: moTa,
        bieuTuong: _bieuTuongTuOpenWeather(maThoiTiet),
        nguonApi: 'OpenWeatherMap',
        thoiDiemCapNhat: DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<ThongTinThoiTiet?> _layTuOpenMeteo(double viDo, double kinhDo) async {
    try {
      Uri url = Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': viDo.toStringAsFixed(4),
        'longitude': kinhDo.toStringAsFixed(4),
        'current':
            'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
        'timezone': 'Asia/Ho_Chi_Minh',
      });
      http.Response res = await _client.get(url).timeout(_gioiHanCho);
      if (res.statusCode != 200) {
        return null;
      }
      dynamic decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      dynamic current = decoded['current'];
      if (current is! Map<String, dynamic>) {
        return null;
      }
      dynamic temp = current['temperature_2m'];
      if (temp is! num || !temp.isFinite) {
        return null;
      }
      int doAm = current['relative_humidity_2m'] is num
          ? (current['relative_humidity_2m'] as num).round().clamp(0, 100)
          : 0;
      double gioKmh = current['wind_speed_10m'] is num
          ? (current['wind_speed_10m'] as num).toDouble().clamp(0, 300)
          : 0;
      int wmoCode = current['weather_code'] is num
          ? (current['weather_code'] as num).toInt()
          : 0;
      return ThongTinThoiTiet(
        nhietDoC: temp.toDouble(),
        doAmPhanTram: doAm,
        tocDoGioKmh: gioKmh,
        moTa: _moTaTuWmo(wmoCode),
        bieuTuong: _bieuTuongTuWmo(wmoCode),
        nguonApi: 'Open-Meteo',
        thoiDiemCapNhat: DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  String _moTaTuWmo(int ma) {
    if (ma == 0) return 'Trời quang';
    if (ma == 1) return 'Nắng nhẹ';
    if (ma == 2) return 'Có mây';
    if (ma == 3) return 'Nhiều mây';
    if (ma == 45 || ma == 48) return 'Có sương mù';
    if (ma >= 51 && ma <= 57) return 'Mưa phùn';
    if (ma >= 61 && ma <= 65) return 'Có mưa';
    if (ma >= 66 && ma <= 67) return 'Mưa lạnh';
    if (ma >= 71 && ma <= 77) return 'Có tuyết';
    if (ma >= 80 && ma <= 82) return 'Mưa rào';
    if (ma >= 95) return 'Có dông';
    return 'Thời tiết ổn định';
  }

  IconData _bieuTuongTuWmo(int ma) {
    if (ma == 0 || ma == 1) return Icons.wb_sunny_rounded;
    if (ma == 2 || ma == 3) return Icons.wb_cloudy_rounded;
    if (ma == 45 || ma == 48) return Icons.foggy;
    if ((ma >= 51 && ma <= 67) || (ma >= 80 && ma <= 82)) {
      return Icons.grain_rounded;
    }
    if (ma >= 95) return Icons.thunderstorm_rounded;
    return Icons.cloud_outlined;
  }

  IconData _bieuTuongTuOpenWeather(int ma) {
    if (ma >= 200 && ma < 300) return Icons.thunderstorm_rounded;
    if (ma >= 300 && ma < 600) return Icons.grain_rounded;
    if (ma >= 700 && ma < 800) return Icons.foggy;
    if (ma == 800) return Icons.wb_sunny_rounded;
    if (ma > 800) return Icons.wb_cloudy_rounded;
    return Icons.cloud_outlined;
  }
}
