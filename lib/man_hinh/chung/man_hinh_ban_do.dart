import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../dich_vu/dich_vu_ban_do.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../thanh_phan/chon_tinh_thanh_sheet.dart';
import '../../thanh_phan/huy_hieu_thoi_tiet.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/hang_so.dart';

class MucViecTrenBanDo {
  final ViecLam viecLam;
  final LatLng toaDoHienThi;
  final List<ViecLam> nhomCungViTri;

  const MucViecTrenBanDo({
    required this.viecLam,
    required this.toaDoHienThi,
    required this.nhomCungViTri,
  });
}

class BoPhanTachToaDoBanDo {
  static List<MucViecTrenBanDo> phanTach({
    required List<ViecLam> danhSach,
    double nguongMet = 50.0,
    double banKinhVongDo = 0.00075,
  }) {
    List<List<ViecLam>> cacNhom = [];
    for (ViecLam viec in danhSach) {
      bool daXep = false;
      for (List<ViecLam> nhom in cacNhom) {
        ViecLam goc = nhom.first;
        double khoangCachM =
            DichVuBanDo.tinhKhoangCachToaDoKm(
              goc.viDo,
              goc.kinhDo,
              viec.viDo,
              viec.kinhDo,
            ) *
            1000.0;
        if (khoangCachM < nguongMet) {
          nhom.add(viec);
          daXep = true;
          break;
        }
      }
      if (!daXep) {
        cacNhom.add([viec]);
      }
    }

    List<MucViecTrenBanDo> ketQua = [];
    for (List<ViecLam> nhom in cacNhom) {
      if (nhom.length == 1) {
        ViecLam v = nhom.first;
        ketQua.add(
          MucViecTrenBanDo(
            viecLam: v,
            toaDoHienThi: LatLng(v.viDo, v.kinhDo),
            nhomCungViTri: nhom,
          ),
        );
      } else {
        double tamLat =
            nhom.map((e) => e.viDo).reduce((a, b) => a + b) / nhom.length;
        double tamLng =
            nhom.map((e) => e.kinhDo).reduce((a, b) => a + b) / nhom.length;
        double r = banKinhVongDo + (nhom.length > 5 ? 0.00025 : 0);
        for (int i = 0; i < nhom.length; i++) {
          double gocRad = (2 * math.pi * i) / nhom.length;
          double latMoi = tamLat + r * math.sin(gocRad);
          double lngMoi = tamLng + r * math.cos(gocRad);
          ketQua.add(
            MucViecTrenBanDo(
              viecLam: nhom[i],
              toaDoHienThi: LatLng(latMoi, lngMoi),
              nhomCungViTri: nhom,
            ),
          );
        }
      }
    }
    return ketQua;
  }
}

class ManHinhBanDoViecLam extends StatefulWidget {
  final List<ViecLam> danhSachViecLam;
  final ValueChanged<ViecLam>? khiChonViecLam;

  const ManHinhBanDoViecLam({
    super.key,
    required this.danhSachViecLam,
    this.khiChonViecLam,
  });

  @override
  State<ManHinhBanDoViecLam> createState() => _ManHinhBanDoViecLamState();
}

class _ManHinhBanDoViecLamState extends State<ManHinhBanDoViecLam> {
  final MapController _boDieuKhienBanDo = MapController();
  final PageController _boChuyenTrang = PageController();
  late List<MucViecTrenBanDo> _cacMucBanDo;
  LatLng? _viTriCuaToi;
  ViecLam? _viecDangChon;
  List<ViecLam> _nhomDangChon = [];
  bool _dangLayViTri = false;
  double _thuPhong = 12;

  @override
  void initState() {
    super.initState();
    _cacMucBanDo = BoPhanTachToaDoBanDo.phanTach(
      danhSach: widget.danhSachViecLam,
    );
    if (_cacMucBanDo.isNotEmpty) {
      _chonMucBanDo(_cacMucBanDo.first, diChuyenBanDo: false);
    }
  }

  @override
  void didUpdateWidget(covariant ManHinhBanDoViecLam oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.danhSachViecLam != widget.danhSachViecLam) {
      _cacMucBanDo = BoPhanTachToaDoBanDo.phanTach(
        danhSach: widget.danhSachViecLam,
      );
      if (_cacMucBanDo.isEmpty) {
        _viecDangChon = null;
        _nhomDangChon = [];
      } else {
        MucViecTrenBanDo? mucGiuLai;
        if (_viecDangChon != null) {
          for (final MucViecTrenBanDo m in _cacMucBanDo) {
            if (m.viecLam.maViecLam == _viecDangChon!.maViecLam) {
              mucGiuLai = m;
              break;
            }
          }
        }
        MucViecTrenBanDo mucMoi = mucGiuLai ?? _cacMucBanDo.first;
        _viecDangChon = mucMoi.viecLam;
        _nhomDangChon = mucMoi.nhomCungViTri;
      }
    }
  }

  @override
  void dispose() {
    _boDieuKhienBanDo.dispose();
    _boChuyenTrang.dispose();
    super.dispose();
  }

  void _chonMucBanDo(
    MucViecTrenBanDo muc, {
    bool diChuyenBanDo = true,
  }) {
    setState(() {
      _viecDangChon = muc.viecLam;
      _nhomDangChon = muc.nhomCungViTri;
    });
    int chiSo = muc.nhomCungViTri.indexWhere(
      (v) => v.maViecLam == muc.viecLam.maViecLam,
    );
    if (chiSo >= 0 && _boChuyenTrang.hasClients) {
      _boChuyenTrang.jumpToPage(chiSo);
    }
    if (diChuyenBanDo) {
      _boDieuKhienBanDo.move(
        muc.toaDoHienThi,
        _thuPhong < 13.5 ? 13.5 : _thuPhong,
      );
    }
  }

  void _dieuChinhThuPhong(LatLng tam, double buoc) {
    double mucMoi = (_thuPhong + buoc).clamp(5.0, 18.0);
    setState(() => _thuPhong = mucMoi);
    _boDieuKhienBanDo.move(tam, mucMoi);
  }

  Future<void> _dinhViHienTai() async {
    setState(() => _dangLayViTri = true);
    LatLng? viTri = await DichVuBanDo.instance.layViTriHienTai();
    if (!mounted) {
      return;
    }
    setState(() => _dangLayViTri = false);
    if (viTri == null) {
      ThongBaoSnackbar.hienThi(
        context,
        'Chưa lấy được vị trí GPS. Hãy kiểm tra quyền và dịch vụ vị trí.',
        laLoi: true,
      );
      return;
    }
    setState(() {
      _viTriCuaToi = viTri;
      _thuPhong = 13.5;
    });
    _boDieuKhienBanDo.move(viTri, 13.5);
  }

  @override
  Widget build(BuildContext context) {
    LatLng tamBanDo = _viecDangChon != null
        ? LatLng(_viecDangChon!.viDo, _viecDangChon!.kinhDo)
        : const LatLng(DuLieuHangSo.viDoMacDinh, DuLieuHangSo.kinhDoMacDinh);

    List<Marker> danhSachDiem = _cacMucBanDo.map((muc) {
      ViecLam viec = muc.viecLam;
      bool dangChon = _viecDangChon?.maViecLam == viec.maViecLam;
      int soCungNhom = muc.nhomCungViTri.length;
      return Marker(
        point: muc.toaDoHienThi,
        width: dangChon ? 54 : 46,
        height: dangChon ? 54 : 46,
        child: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            _chonMucBanDo(muc);
          },
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: dangChon ? 46 : 38,
                height: dangChon ? 46 : 38,
                decoration: BoxDecoration(
                  color: dangChon
                      ? GiaoDienChung.mauLoi
                      : GiaoDienChung.mauBeMatTheoTheme(context),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: dangChon
                        ? Colors.white
                        : GiaoDienChung.mauChinhTheoTheme(context),
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.work_rounded,
                  size: dangChon ? 22 : 18,
                  color: dangChon
                      ? Colors.white
                      : GiaoDienChung.mauChinhTheoTheme(context),
                ),
              ),
              if (soCungNhom > 1)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: GiaoDienChung.mauNhan,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.2),
                    ),
                    child: Text(
                      '$soCungNhom',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }).toList();

    if (_viTriCuaToi != null) {
      danhSachDiem.add(
        Marker(
          point: _viTriCuaToi!,
          width: 36,
          height: 36,
          child: const Icon(
            Icons.my_location,
            color: GiaoDienChung.mauNhan,
            size: 28,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bản đồ việc làm'),
        actions: [
          IconButton(
            tooltip: 'Chọn tỉnh/thành phố',
            onPressed: () async {
              String? tinh = await ChonTinhThanhSheet.hienThi(
                context,
                giaTriHienTai: 'TP. Hồ Chí Minh',
                tieuDe: 'Di chuyển bản đồ đến tỉnh/thành',
              );
              if (tinh != null) {
                List<double> toaDo =
                    DuLieuHangSo.layToaDoMacDinhTheoDiaDiem(tinh);
                _thuPhong = 11.5;
                _boDieuKhienBanDo.move(LatLng(toaDo[0], toaDo[1]), 11.5);
              }
            },
            icon: const Icon(Icons.map_outlined),
          ),
          IconButton(
            tooltip: 'Vị trí của tôi',
            onPressed: _dangLayViTri ? null : _dinhViHienTai,
            icon: _dangLayViTri
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _boDieuKhienBanDo,
            options: MapOptions(
              initialCenter: tamBanDo,
              initialZoom: 12,
              onPositionChanged: (camera, _) {
                _thuPhong = camera.zoom;
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.huit_lt_ptuddidong_nhom_1',
              ),
              MarkerLayer(markers: danhSachDiem),
            ],
          ),
          Positioned(
            top: 12,
            left: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: GiaoDienChung.khungTheTheoTheme(
                    context,
                    mauNenThe: GiaoDienChung.mauBeMatTheoTheme(
                      context,
                    ).withValues(alpha: 0.95),
                    doBongNhe: true,
                  ).copyWith(borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.explore_outlined,
                        size: 16,
                        color: GiaoDienChung.mauChinhTheoTheme(context),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Đang hiển thị ${widget.danhSachViecLam.length} việc làm',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: GiaoDienChung.mauChuChinhTheoTheme(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                HuyHieuThoiTiet(
                  viDo: _viecDangChon?.viDo ?? tamBanDo.latitude,
                  kinhDo: _viecDangChon?.kinhDo ?? tamBanDo.longitude,
                ),
              ],
            ),
          ),
          Positioned(
            right: 12,
            top: 12,
            child: _CumNutDieuKhienBanDo(
              khiPhongTo: () => _dieuChinhThuPhong(tamBanDo, 1),
              khiThuNho: () => _dieuChinhThuPhong(tamBanDo, -1),
              khiDinhVi: _dangLayViTri ? null : _dinhViHienTai,
            ),
          ),
          if (_viecDangChon != null)
            Positioned(
              left: 14,
              right: 14,
              bottom: 16,
              child: SafeArea(
                top: false,
                child: _nhomDangChon.length > 1
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: GiaoDienChung.khungTheTheoTheme(
                              context,
                              mauNenThe: GiaoDienChung.mauChinh,
                            ).copyWith(borderRadius: BorderRadius.circular(20)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.layers_outlined,
                                  size: 15,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Cùng khu vực (${_nhomDangChon.length} việc làm) • Vuốt để xem',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 174,
                            child: PageView.builder(
                              controller: _boChuyenTrang,
                              itemCount: _nhomDangChon.length,
                              onPageChanged: (index) {
                                setState(() {
                                  _viecDangChon = _nhomDangChon[index];
                                });
                              },
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  child: _taoTheViecBanDo(
                                    context,
                                    _nhomDangChon[index],
                                    chiSoNhom:
                                        '${index + 1}/${_nhomDangChon.length}',
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      )
                    : _taoTheViecBanDo(context, _viecDangChon!),
              ),
            ),
        ],
      ),
    );
  }

  Widget _taoTheViecBanDo(
    BuildContext context,
    ViecLam viec, {
    String? chiSoNhom,
  }) {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnhDaiDienWidget(
                  ten: viec.tenCongTy,
                  duongDanUrl: viec.logoCongTyUrl,
                  banKinh: 22,
                  dangVuong: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        viec.tieuDe,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        viec.tenCongTy,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: GiaoDienChung.mauChuPhuTheoTheme(context),
                        ),
                      ),
                    ],
                  ),
                ),
                if (chiSoNhom != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: GiaoDienChung.mauChinhNenTheoTheme(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      chiSoNhom,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: GiaoDienChung.mauChinhTheoTheme(context),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 15,
                  color: GiaoDienChung.mauChuPhuTheoTheme(context),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    viec.diaChiCuThe.isNotEmpty
                        ? viec.diaChiCuThe
                        : viec.diaDiem,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: GiaoDienChung.mauChuPhuTheoTheme(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: GiaoDienChung.mauNhanNenTheoTheme(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        viec.chuoiMucLuong,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: GiaoDienChung.mauNhanTheoTheme(context),
                        ),
                      ),
                    ),
                    if (_viTriCuaToi != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Cách bạn ~${DichVuBanDo.instance.tinhKhoangCachKm(_viTriCuaToi!, LatLng(viec.viDo, viec.kinhDo)).toStringAsFixed(1)} km',
                        style: TextStyle(
                          fontSize: 12,
                          color: GiaoDienChung.mauChuPhuTheoTheme(context),
                        ),
                      ),
                    ],
                  ],
                ),
                if (widget.khiChonViecLam != null)
                  FilledButton(
                    onPressed: () {
                      widget.khiChonViecLam!(viec);
                    },
                    child: const Text('Xem chi tiết'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CumNutDieuKhienBanDo extends StatelessWidget {
  final VoidCallback khiPhongTo;
  final VoidCallback khiThuNho;
  final VoidCallback? khiDinhVi;

  const _CumNutDieuKhienBanDo({
    required this.khiPhongTo,
    required this.khiThuNho,
    this.khiDinhVi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: GiaoDienChung.mauBeMatTheoTheme(
          context,
        ).withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GiaoDienChung.mauVienTheoTheme(context)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Phóng to',
            visualDensity: VisualDensity.compact,
            onPressed: khiPhongTo,
            icon: const Icon(Icons.add, size: 20),
          ),
          const Divider(height: 1),
          IconButton(
            tooltip: 'Thu nhỏ',
            visualDensity: VisualDensity.compact,
            onPressed: khiThuNho,
            icon: const Icon(Icons.remove, size: 20),
          ),
          if (khiDinhVi != null) ...[
            const Divider(height: 1),
            IconButton(
              tooltip: 'Vị trí hiện tại',
              visualDensity: VisualDensity.compact,
              onPressed: khiDinhVi,
              icon: Icon(
                Icons.my_location,
                size: 19,
                color: GiaoDienChung.mauChinhTheoTheme(context),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ManHinhChonViTriBanDo extends StatefulWidget {
  final double viDoBanDau;
  final double kinhDoBanDau;
  final String? diaChiBanDau;

  const ManHinhChonViTriBanDo({
    super.key,
    required this.viDoBanDau,
    required this.kinhDoBanDau,
    this.diaChiBanDau,
  });

  @override
  State<ManHinhChonViTriBanDo> createState() => _ManHinhChonViTriBanDoState();
}

class _ManHinhChonViTriBanDoState extends State<ManHinhChonViTriBanDo> {
  final MapController _boDieuKhienBanDo = MapController();
  final TextEditingController _boDieuKhienTim = TextEditingController();
  late LatLng _diemDaChon;
  List<KetQuaTimDiaChi> _ketQuaTim = [];
  String _diaChiHienTai = '';
  String? _tinhThanhGoiY;
  bool _dangTim = false;
  bool _dangLayDiaChi = false;
  bool _dangLayViTri = false;
  double _thuPhong = 14.5;
  int _maYeuCauDiaChi = 0;
  int _maLuotTim = 0;
  Timer? _boDemTim;
  Timer? _boDemPhanGiai;

  @override
  void initState() {
    super.initState();
    _diemDaChon = LatLng(widget.viDoBanDau, widget.kinhDoBanDau);
    _diaChiHienTai = (widget.diaChiBanDau ?? '').trim();
    if (_diaChiHienTai.isNotEmpty) {
      _tinhThanhGoiY = DichVuBanDo.instance.nhanDangTinhThanhTuDiaChi(
        _diaChiHienTai,
      );
    } else {
      _phanGiaiDiaChiTai(_diemDaChon);
    }
  }

  @override
  void dispose() {
    _boDemTim?.cancel();
    _boDemPhanGiai?.cancel();
    _boDieuKhienTim.dispose();
    super.dispose();
  }

  void _lenLichTimDiaChi(String giaTri) {
    _boDemTim?.cancel();
    String sach = giaTri.trim();
    if (sach.length < 3) {
      if (sach.isEmpty && _ketQuaTim.isNotEmpty) {
        setState(() => _ketQuaTim = []);
      }
      return;
    }
    _boDemTim = Timer(const Duration(milliseconds: 450), () {
      _timDiaChi(hienThongBaoNeuTrong: false);
    });
  }

  Future<void> _phanGiaiDiaChiTai(LatLng toaDo) async {
    _boDemPhanGiai?.cancel();
    int maYeuCau = ++_maYeuCauDiaChi;
    setState(() => _dangLayDiaChi = true);
    KetQuaTimDiaChi? ketQua = await DichVuBanDo.instance.layDiaChiTuToaDo(
      toaDo,
    );
    if (!mounted || maYeuCau != _maYeuCauDiaChi) {
      return;
    }
    if (ketQua != null && ketQua.tenHienThi.isNotEmpty) {
      setState(() {
        _dangLayDiaChi = false;
        _diaChiHienTai = ketQua.tenHienThi;
        _tinhThanhGoiY =
            ketQua.tinhThanhGoiY ??
            DichVuBanDo.instance.nhanDangTinhThanhTuDiaChi(ketQua.tenHienThi);
      });
    } else {
      setState(() {
        _dangLayDiaChi = false;
        _diaChiHienTai =
            'Tọa độ đã ghim (${toaDo.latitude.toStringAsFixed(5)}, ${toaDo.longitude.toStringAsFixed(5)})';
        _tinhThanhGoiY = null;
      });
    }
  }

  void _boQuaKetQuaTimDangCho() {
    _boDemTim?.cancel();
    _maLuotTim++;
    _dangTim = false;
  }

  void _chonToaDoVaLayDiaChi(LatLng toaDo, {double? mucZoom}) {
    HapticFeedback.selectionClick();
    _maYeuCauDiaChi++;
    setState(() {
      _boQuaKetQuaTimDangCho();
      _diemDaChon = toaDo;
      _ketQuaTim = [];
      _dangLayDiaChi = true;
    });
    if (mucZoom != null) {
      _thuPhong = mucZoom;
      _boDieuKhienBanDo.move(toaDo, mucZoom);
    }
    _boDemPhanGiai?.cancel();
    _boDemPhanGiai = Timer(const Duration(milliseconds: 350), () {
      _phanGiaiDiaChiTai(toaDo);
    });
  }

  Future<void> _dinhViCuaToi() async {
    setState(() => _dangLayViTri = true);
    LatLng? viTri = await DichVuBanDo.instance.layViTriHienTai();
    if (!mounted) {
      return;
    }
    setState(() => _dangLayViTri = false);
    if (viTri == null) {
      ThongBaoSnackbar.hienThi(
        context,
        'Chưa lấy được vị trí GPS. Hãy chạm trực tiếp lên bản đồ.',
        laLoi: true,
      );
      return;
    }
    _chonToaDoVaLayDiaChi(viTri, mucZoom: 16);
  }

  void _dieuChinhThuPhong(double buoc) {
    double mucMoi = (_thuPhong + buoc).clamp(5.0, 18.0);
    setState(() => _thuPhong = mucMoi);
    _boDieuKhienBanDo.move(_diemDaChon, mucMoi);
  }

  Future<void> _timDiaChi({bool hienThongBaoNeuTrong = true}) async {
    _boDemTim?.cancel();
    String tuKhoa = _boDieuKhienTim.text.trim();
    if (tuKhoa.isEmpty) {
      return;
    }
    int maLuot = ++_maLuotTim;
    setState(() => _dangTim = true);
    List<KetQuaTimDiaChi> ketQua = await DichVuBanDo.instance
        .timDiaChiTheoTuKhoa(tuKhoa);
    if (!mounted || maLuot != _maLuotTim) {
      return;
    }
    setState(() {
      _dangTim = false;
      _ketQuaTim = ketQua;
    });
    if (ketQua.isNotEmpty) {
      KetQuaTimDiaChi dauTien = ketQua.first;
      setState(() {
        _diemDaChon = dauTien.toaDo;
        _diaChiHienTai = dauTien.tenHienThi;
        _tinhThanhGoiY =
            dauTien.tinhThanhGoiY ??
            DichVuBanDo.instance.nhanDangTinhThanhTuDiaChi(dauTien.tenHienThi);
        _thuPhong = 15.5;
      });
      _boDieuKhienBanDo.move(_diemDaChon, 15.5);
      _phanGiaiDiaChiTai(dauTien.toaDo);
    } else if (hienThongBaoNeuTrong) {
      ThongBaoSnackbar.hienThi(
        context,
        'Không tìm thấy địa chỉ phù hợp. Bạn có thể chạm trực tiếp lên bản đồ.',
      );
    }
  }

  void _xacNhanViTri() {
    String diaChiTraVe = _diaChiHienTai.trim().isNotEmpty
        ? _diaChiHienTai.trim()
        : 'Tọa độ đã ghim (${_diemDaChon.latitude.toStringAsFixed(5)}, ${_diemDaChon.longitude.toStringAsFixed(5)})';
    Navigator.pop(
      context,
      KetQuaViTriBanDo(
        toaDo: _diemDaChon,
        diaChi: diaChiTraVe,
        tinhThanhGoiY: _tinhThanhGoiY,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chọn vị trí trên bản đồ'),
        actions: [
          TextButton(
            onPressed: _dangLayDiaChi ? null : _xacNhanViTri,
            child: const Text('Xác nhận'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _boDieuKhienTim,
                    decoration: const InputDecoration(
                      hintText: 'Nhập tên đường, quận, tỉnh/thành phố...',
                      prefixIcon: Icon(Icons.search, size: 20),
                      isDense: true,
                    ),
                    onChanged: _lenLichTimDiaChi,
                    onSubmitted: (_) => _timDiaChi(),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 46,
                  child: FilledButton(
                    onPressed: _dangTim ? null : _timDiaChi,
                    child: _dangTim
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Tìm'),
                  ),
                ),
              ],
            ),
          ),
          if (_ketQuaTim.isNotEmpty)
            Container(
              constraints: const BoxConstraints(maxHeight: 150),
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              decoration: GiaoDienChung.khungTheTheoTheme(context),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _ketQuaTim.length,
                separatorBuilder: (context, index) =>
                    const Divider(height: 1),
                itemBuilder: (context, index) {
                  KetQuaTimDiaChi item = _ketQuaTim[index];
                  return ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.place_outlined,
                      size: 18,
                      color: GiaoDienChung.mauChinh,
                    ),
                    title: Text(
                      item.tenHienThi,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    onTap: () {
                      setState(() {
                        _boQuaKetQuaTimDangCho();
                        _diemDaChon = item.toaDo;
                        _diaChiHienTai = item.tenHienThi;
                        _tinhThanhGoiY =
                            item.tinhThanhGoiY ??
                            DichVuBanDo.instance.nhanDangTinhThanhTuDiaChi(
                              item.tenHienThi,
                            );
                        _ketQuaTim = [];
                        _thuPhong = 16;
                      });
                      _boDieuKhienBanDo.move(_diemDaChon, 16);
                      _phanGiaiDiaChiTai(item.toaDo);
                    },
                  );
                },
              ),
            ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _boDieuKhienBanDo,
                  options: MapOptions(
                    initialCenter: _diemDaChon,
                    initialZoom: _thuPhong,
                    onPositionChanged: (camera, _) {
                      _thuPhong = camera.zoom;
                    },
                    onTap: (_, latLng) => _chonToaDoVaLayDiaChi(latLng),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'com.example.huit_lt_ptuddidong_nhom_1',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _diemDaChon,
                          width: 48,
                          height: 48,
                          child: const Icon(
                            Icons.location_on,
                            color: GiaoDienChung.mauLoi,
                            size: 44,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: _CumNutDieuKhienBanDo(
                    khiPhongTo: () => _dieuChinhThuPhong(1),
                    khiThuNho: () => _dieuChinhThuPhong(-1),
                    khiDinhVi: _dangLayViTri ? null : _dinhViCuaToi,
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Card(
                    elevation: 6,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.my_location_outlined,
                                size: 17,
                                color: GiaoDienChung.mauChinhTheoTheme(context),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _dangLayDiaChi
                                      ? 'Đang lấy địa chỉ từ OpenStreetMap...'
                                      : 'Địa chỉ từ OpenStreetMap',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: GiaoDienChung.mauChinhTheoTheme(
                                      context,
                                    ),
                                  ),
                                ),
                              ),
                              if (_tinhThanhGoiY != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: GiaoDienChung.mauNhanNenTheoTheme(
                                      context,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _tinhThanhGoiY!,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: GiaoDienChung.mauNhanTheoTheme(
                                        context,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (_dangLayDiaChi)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: LinearProgressIndicator(minHeight: 3),
                            ),
                          Text(
                            _diaChiHienTai.isNotEmpty
                                ? _diaChiHienTai
                                : 'Chạm trực tiếp lên bản đồ để ghim và lấy địa chỉ tự động',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: GiaoDienChung.mauChuChinhTheoTheme(
                                context,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tọa độ: ${_diemDaChon.latitude.toStringAsFixed(5)}, ${_diemDaChon.longitude.toStringAsFixed(5)} • Chạm vị trí khác để đổi',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: GiaoDienChung.mauChuPhuTheoTheme(context),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _dangLayDiaChi ? null : _xacNhanViTri,
                              icon: const Icon(Icons.check_circle_outline, size: 18),
                              label: const Text('Xác nhận vị trí và điền địa chỉ'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
