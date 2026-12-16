import 'dart:convert';
import 'dart:math' as math;
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../tien_ich/dinh_dang.dart';
import '../tien_ich/hang_so.dart';

class KetQuaTimDiaChi {
  final String tenHienThi;
  final LatLng toaDo;
  final String? tinhThanhGoiY;

  const KetQuaTimDiaChi({
    required this.tenHienThi,
    required this.toaDo,
    this.tinhThanhGoiY,
  });
}

class KetQuaViTriBanDo {
  final LatLng toaDo;
  final String diaChi;
  final String? tinhThanhGoiY;

  const KetQuaViTriBanDo({
    required this.toaDo,
    required this.diaChi,
    this.tinhThanhGoiY,
  });
}

class DichVuBanDo {
  DichVuBanDo._();
  static final DichVuBanDo instance = DichVuBanDo._();

  final Map<String, KetQuaTimDiaChi> _boNhoDemDiaChi = {};
  final Map<String, List<KetQuaTimDiaChi>> _boNhoDemTimKiem = {};

  static double tinhKhoangCachToaDoKm(
    double viDo1,
    double kinhDo1,
    double viDo2,
    double kinhDo2,
  ) {
    const double banKinhTraiDatKm = 6371.0;
    double dLat = _doSangRadian(viDo2 - viDo1);
    double dLon = _doSangRadian(kinhDo2 - kinhDo1);
    double rLat1 = _doSangRadian(viDo1);
    double rLat2 = _doSangRadian(viDo2);
    double a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(rLat1) *
            math.cos(rLat2) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return banKinhTraiDatKm * c;
  }

  static double _doSangRadian(double doGoc) => doGoc * (math.pi / 180.0);

  Future<LatLng?> layViTriHienTai() async {
    try {
      bool dichVuBat = await Geolocator.isLocationServiceEnabled();
      if (!dichVuBat) {
        return null;
      }
      LocationPermission quyen = await Geolocator.checkPermission();
      if (quyen == LocationPermission.denied) {
        quyen = await Geolocator.requestPermission();
      }
      if (quyen == LocationPermission.denied ||
          quyen == LocationPermission.deniedForever) {
        return null;
      }
      Position viTri = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
      if (!viTri.latitude.isFinite ||
          !viTri.longitude.isFinite ||
          viTri.latitude < -90 ||
          viTri.latitude > 90 ||
          viTri.longitude < -180 ||
          viTri.longitude > 180) {
        return null;
      }
      return LatLng(viTri.latitude, viTri.longitude);
    } catch (_) {
      return null;
    }
  }

  double tinhKhoangCachKm(LatLng diem1, LatLng diem2) {
    double met = Geolocator.distanceBetween(
      diem1.latitude,
      diem1.longitude,
      diem2.latitude,
      diem2.longitude,
    );
    return met / 1000;
  }

  static const Map<String, String> _bangTenTinhGop = {
    'ha noi': 'TP. Hà Nội',
    'hanoi': 'TP. Hà Nội',
    'ho chi minh': 'TP. Hồ Chí Minh',
    'ho chi minh city': 'TP. Hồ Chí Minh',
    'tphcm': 'TP. Hồ Chí Minh',
    'tp hcm': 'TP. Hồ Chí Minh',
    'binh duong': 'TP. Hồ Chí Minh',
    'ba ria vung tau': 'TP. Hồ Chí Minh',
    'ba ria - vung tau': 'TP. Hồ Chí Minh',
    'hai phong': 'TP. Hải Phòng',
    'hai duong': 'TP. Hải Phòng',
    'da nang': 'TP. Đà Nẵng',
    'quang nam': 'TP. Đà Nẵng',
    'can tho': 'TP. Cần Thơ',
    'hau giang': 'TP. Cần Thơ',
    'soc trang': 'TP. Cần Thơ',
    'thua thien hue': 'TP. Huế',
    'thua thien - hue': 'TP. Huế',
    'hue': 'TP. Huế',
    'an giang': 'An Giang',
    'kien giang': 'An Giang',
    'bac ninh': 'Bắc Ninh',
    'bac giang': 'Bắc Ninh',
    'ca mau': 'Cà Mau',
    'bac lieu': 'Cà Mau',
    'cao bang': 'Cao Bằng',
    'dak lak': 'Đắk Lắk',
    'phu yen': 'Đắk Lắk',
    'dien bien': 'Điện Biên',
    'dong nai': 'Đồng Nai',
    'binh phuoc': 'Đồng Nai',
    'dong thap': 'Đồng Tháp',
    'tien giang': 'Đồng Tháp',
    'gia lai': 'Gia Lai',
    'binh dinh': 'Gia Lai',
    'ha tinh': 'Hà Tĩnh',
    'hung yen': 'Hưng Yên',
    'thai binh': 'Hưng Yên',
    'khanh hoa': 'Khánh Hòa',
    'ninh thuan': 'Khánh Hòa',
    'lai chau': 'Lai Châu',
    'lam dong': 'Lâm Đồng',
    'dak nong': 'Lâm Đồng',
    'binh thuan': 'Lâm Đồng',
    'lang son': 'Lạng Sơn',
    'lao cai': 'Lào Cai',
    'yen bai': 'Lào Cai',
    'nghe an': 'Nghệ An',
    'ninh binh': 'Ninh Bình',
    'ha nam': 'Ninh Bình',
    'nam dinh': 'Ninh Bình',
    'phu tho': 'Phú Thọ',
    'vinh phuc': 'Phú Thọ',
    'hoa binh': 'Phú Thọ',
    'quang ngai': 'Quảng Ngãi',
    'kon tum': 'Quảng Ngãi',
    'quang ninh': 'Quảng Ninh',
    'quang tri': 'Quảng Trị',
    'quang binh': 'Quảng Trị',
    'son la': 'Sơn La',
    'tay ninh': 'Tây Ninh',
    'long an': 'Tây Ninh',
    'thai nguyen': 'Thái Nguyên',
    'bac kan': 'Thái Nguyên',
    'thanh hoa': 'Thanh Hóa',
    'tuyen quang': 'Tuyên Quang',
    'ha giang': 'Tuyên Quang',
    'vinh long': 'Vĩnh Long',
    'ben tre': 'Vĩnh Long',
    'tra vinh': 'Vĩnh Long',
  };

  String? _khopTenTinhTuChuoi(String chuoiTho) {
    String sach = DinhDang.chuanHoaChuoiTimKiem(chuoiTho)
        .replaceAll('thanh pho ', '')
        .replaceAll('tp. ', '')
        .replaceAll('tp ', '')
        .replaceAll('tinh ', '')
        .trim();
    if (sach.isEmpty) {
      return null;
    }
    if (_bangTenTinhGop.containsKey(sach)) {
      return _bangTenTinhGop[sach];
    }
    for (String tinh in DuLieuHangSo.danhSach34TinhThanh) {
      String tinhChuan = DinhDang.chuanHoaChuoiTimKiem(tinh)
          .replaceAll('tp. ', '')
          .replaceAll('tp ', '')
          .trim();
      if (sach == tinhChuan || sach.contains(tinhChuan)) {
        return tinh;
      }
    }
    return null;
  }

  String? nhanDangTinhThanhTuDiaChi(
    String chuoiDiaChi, {
    Map<String, dynamic>? chiTietDiaChi,
  }) {
    if (chiTietDiaChi != null) {
      const List<String> truongUuTien = [
        'state',
        'province',
        'city',
        'county',
        'region',
        'state_district',
      ];
      for (String khoa in truongUuTien) {
        dynamic giaTri = chiTietDiaChi[khoa];
        if (giaTri is String && giaTri.trim().isNotEmpty) {
          String? khop = _khopTenTinhTuChuoi(giaTri);
          if (khop != null) {
            return khop;
          }
        }
      }
    }

    // Quet tu phai sang trai trong display_name de tranh nham ten duong (vd: Dien Bien Phu)
    List<String> phan = chuoiDiaChi.split(',');
    for (int i = phan.length - 1; i >= 0; i--) {
      String doan = phan[i].trim();
      String doanKhongDau = DinhDang.chuanHoaChuoiTimKiem(doan);
      if (doan.isEmpty ||
          RegExp(r'^\d+$').hasMatch(doan) ||
          doanKhongDau == 'viet nam' ||
          doanKhongDau == 'vietnam') {
        continue;
      }
      String? khop = _khopTenTinhTuChuoi(doan);
      if (khop != null) {
        return khop;
      }
    }
    return null;
  }

  String dinhDangDiaChiNominatim(Map<String, dynamic> duLieu) {
    dynamic addressRaw = duLieu['address'];
    String displayName = (duLieu['display_name'] ?? '').toString().trim();
    if (addressRaw is Map) {
      Map<String, dynamic> diaChi = Map<String, dynamic>.from(addressRaw);
      String soNha = (diaChi['house_number'] ?? '').toString().trim();
      String tenDuong =
          (diaChi['road'] ??
                  diaChi['pedestrian'] ??
                  diaChi['footway'] ??
                  diaChi['street'] ??
                  '')
              .toString()
              .trim();
      String diaDiemNoiBat =
          (diaChi['amenity'] ??
                  diaChi['building'] ??
                  diaChi['office'] ??
                  diaChi['industrial'] ??
                  '')
              .toString()
              .trim();
      String phuongXa =
          (diaChi['suburb'] ??
                  diaChi['quarter'] ??
                  diaChi['neighbourhood'] ??
                  diaChi['village'] ??
                  diaChi['town'] ??
                  '')
              .toString()
              .trim();
      String quanHuyen =
          (diaChi['city_district'] ??
                  diaChi['district'] ??
                  diaChi['county'] ??
                  '')
              .toString()
              .trim();
      String tinhTp =
          nhanDangTinhThanhTuDiaChi(displayName, chiTietDiaChi: diaChi) ??
          (diaChi['city'] ?? diaChi['state'] ?? '').toString().trim();

      List<String> ketQua = [];
      String doanDuong = [
        soNha,
        tenDuong,
      ].where((e) => e.isNotEmpty).join(' ').trim();
      if (doanDuong.isNotEmpty) {
        ketQua.add(doanDuong);
      } else if (diaDiemNoiBat.isNotEmpty) {
        ketQua.add(diaDiemNoiBat);
      }
      for (String thanhPhan in [phuongXa, quanHuyen, tinhTp]) {
        if (thanhPhan.isEmpty) {
          continue;
        }
        bool daCo = ketQua.any(
          (coSan) =>
              DinhDang.chuanHoaChuoiTimKiem(coSan) ==
              DinhDang.chuanHoaChuoiTimKiem(thanhPhan),
        );
        if (!daCo) {
          ketQua.add(thanhPhan);
        }
      }
      if (ketQua.isNotEmpty) {
        return ketQua.join(', ');
      }
    }

    if (displayName.isEmpty) {
      return '';
    }
    List<String> phan = displayName
        .split(',')
        .map((e) => e.trim())
        .where(
          (e) =>
              e.isNotEmpty &&
              !RegExp(r'^\d+$').hasMatch(e) &&
              DinhDang.chuanHoaChuoiTimKiem(e) != 'viet nam' &&
              DinhDang.chuanHoaChuoiTimKiem(e) != 'vietnam',
        )
        .toList();
    return phan.isNotEmpty ? phan.join(', ') : displayName;
  }

  Future<KetQuaTimDiaChi?> layDiaChiTuToaDo(LatLng toaDo) async {
    String khoa =
        '${toaDo.latitude.toStringAsFixed(5)},${toaDo.longitude.toStringAsFixed(5)}';
    KetQuaTimDiaChi? daLuu = _boNhoDemDiaChi[khoa];
    if (daLuu != null) {
      return daLuu;
    }
    try {
      Uri url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?lat=${toaDo.latitude}&lon=${toaDo.longitude}'
        '&format=jsonv2&accept-language=vi&addressdetails=1',
      );
      http.Response phanHoi = await http
          .get(url, headers: {'User-Agent': 'JobConnectHUITApp/1.0'})
          .timeout(const Duration(seconds: 8));
      if (phanHoi.statusCode == 200) {
        dynamic duLieu = jsonDecode(phanHoi.body);
        if (duLieu is Map) {
          Map<String, dynamic> banDo = Map<String, dynamic>.from(duLieu);
          String diaChiDep = dinhDangDiaChiNominatim(banDo);
          if (diaChiDep.isEmpty) {
            return null;
          }
          Map<String, dynamic>? chiTiet = banDo['address'] is Map
              ? Map<String, dynamic>.from(banDo['address'] as Map)
              : null;
          String displayName = (banDo['display_name'] ?? diaChiDep).toString();
          KetQuaTimDiaChi ketQua = KetQuaTimDiaChi(
            tenHienThi: diaChiDep,
            toaDo: toaDo,
            tinhThanhGoiY: nhanDangTinhThanhTuDiaChi(
              displayName,
              chiTietDiaChi: chiTiet,
            ),
          );
          if (_boNhoDemDiaChi.length >= 100) {
            _boNhoDemDiaChi.remove(_boNhoDemDiaChi.keys.first);
          }
          _boNhoDemDiaChi[khoa] = ketQua;
          return ketQua;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<KetQuaTimDiaChi>> timDiaChiTheoTuKhoa(String tuKhoa) async {
    String sach = tuKhoa.trim();
    if (sach.isEmpty) {
      return [];
    }
    String khoa = sach.toLowerCase();
    List<KetQuaTimDiaChi>? daLuu = _boNhoDemTimKiem[khoa];
    if (daLuu != null) {
      return daLuu;
    }
    try {
      Uri url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent('$sach, Việt Nam')}&format=json&accept-language=vi&addressdetails=1&limit=5',
      );
      http.Response phanHoi = await http
          .get(url, headers: {'User-Agent': 'JobConnectHUITApp/1.0'})
          .timeout(const Duration(seconds: 8));
      if (phanHoi.statusCode != 200) {
        return [];
      }
      dynamic decoded = jsonDecode(phanHoi.body);
      if (decoded is! List) {
        return [];
      }
      List<KetQuaTimDiaChi> ketQua = [];
      for (dynamic item in decoded) {
        if (item is Map<String, dynamic>) {
          double? viDo = double.tryParse(item['lat']?.toString() ?? '');
          double? kinhDo = double.tryParse(item['lon']?.toString() ?? '');
          String ten = (item['display_name'] ?? '').toString();
          bool toaDoHopLe = viDo != null &&
              kinhDo != null &&
              viDo.isFinite &&
              kinhDo.isFinite &&
              viDo >= -90 &&
              viDo <= 90 &&
              kinhDo >= -180 &&
              kinhDo <= 180;
          if (toaDoHopLe && ten.isNotEmpty) {
            ketQua.add(
              KetQuaTimDiaChi(tenHienThi: ten, toaDo: LatLng(viDo, kinhDo)),
            );
          }
        }
      }
      if (ketQua.isNotEmpty) {
        if (_boNhoDemTimKiem.length >= 60) {
          _boNhoDemTimKiem.remove(_boNhoDemTimKiem.keys.first);
        }
        _boNhoDemTimKiem[khoa] = ketQua;
      }
      return ketQua;
    } catch (_) {
      return [];
    }
  }
}

