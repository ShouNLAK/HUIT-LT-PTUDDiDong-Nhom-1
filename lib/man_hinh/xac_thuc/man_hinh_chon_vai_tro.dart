import 'package:flutter/material.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/nguoi_dung.dart';
import '../../thanh_phan/chon_nhieu_vi_tri.dart';
import '../../thanh_phan/chon_tinh_thanh_sheet.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/kiem_tra_du_lieu.dart';
import '../nha_tuyen_dung/khung_nha_tuyen_dung.dart';
import '../ung_vien/khung_ung_vien.dart';

class ManHinhChonVaiTro extends StatefulWidget {
  final NguoiDung nguoiDungTam;
  final VaiTroNguoiDung vaiTroMacDinh;

  const ManHinhChonVaiTro({
    super.key,
    required this.nguoiDungTam,
    this.vaiTroMacDinh = VaiTroNguoiDung.ungVien,
  });

  @override
  State<ManHinhChonVaiTro> createState() => _ManHinhChonVaiTroState();
}

class _ManHinhChonVaiTroState extends State<ManHinhChonVaiTro> {
  final GlobalKey<FormState> _khoaBieuMau = GlobalKey<FormState>();
  late final TextEditingController _hoTen;
  final TextEditingController _soDienThoai = TextEditingController();
  final TextEditingController _tenCongTy = TextEditingController();
  final TextEditingController _diaChiCongTy = TextEditingController();

  late VaiTroNguoiDung _vaiTro;
  String _tinhThanhCongTy = 'TP. Hồ Chí Minh';
  List<String> _viTriMongMuon = [];
  bool _dangLuu = false;

  @override
  void initState() {
    super.initState();
    _hoTen = TextEditingController(text: widget.nguoiDungTam.hoTen);
    _vaiTro = widget.vaiTroMacDinh;
  }

  @override
  void dispose() {
    _hoTen.dispose();
    _soDienThoai.dispose();
    _tenCongTy.dispose();
    _diaChiCongTy.dispose();
    super.dispose();
  }

  Future<void> _hoanTat() async {
    if (!_khoaBieuMau.currentState!.validate() || _dangLuu) {
      return;
    }
    if (_vaiTro == VaiTroNguoiDung.ungVien && _viTriMongMuon.isEmpty) {
      ThongBaoSnackbar.hienThi(
        context,
        'Vui lòng chọn ít nhất 1 vị trí mong muốn.',
        laLoi: true,
      );
      return;
    }
    if (_vaiTro == VaiTroNguoiDung.ungVien && _viTriMongMuon.length > 30) {
      ThongBaoSnackbar.hienThi(
        context,
        'Vui lòng chọn tối đa 30 vị trí mong muốn.',
        laLoi: true,
      );
      return;
    }
    String diaChiDayDu = _diaChiCongTy.text.trim().isNotEmpty
        ? '${_diaChiCongTy.text.trim()}, $_tinhThanhCongTy'
        : _tinhThanhCongTy;
    if (diaChiDayDu.length > 300) {
      diaChiDayDu = diaChiDayDu.substring(0, 300);
    }

    setState(() => _dangLuu = true);
    String? loi = await DieuKhienXacThuc.instance.hoanTatHoSoMangXaHoi(
      nguoiDungTam: widget.nguoiDungTam,
      vaiTro: _vaiTro,
      hoTen: _hoTen.text,
      soDienThoai: _soDienThoai.text,
      viTriMongMuon: _viTriMongMuon,
      tenCongTy: _tenCongTy.text,
      diaChiCongTy: diaChiDayDu,
    );
    if (!mounted) {
      return;
    }
    setState(() => _dangLuu = false);
    if (loi != null) {
      ThongBaoSnackbar.hienThi(context, loi, laLoi: true);
      return;
    }
    if (_vaiTro == VaiTroNguoiDung.nhaTuyenDung) {
      ChuyenTrang.datLamManHinhGoc(context, const KhungChinhNhaTuyenDung());
    } else {
      ChuyenTrang.datLamManHinhGoc(context, const KhungChinhUngVien());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hoàn tất thông tin')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _khoaBieuMau,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Chào mừng ${widget.nguoiDungTam.hoTen} (${widget.nguoiDungTam.kenhDangNhap.tenHienThi})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Chọn vai trò sử dụng để ứng dụng thiết lập hồ sơ phù hợp.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: GiaoDienChung.mauChuPhuTheoTheme(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<VaiTroNguoiDung>(
                    segments: const [
                      ButtonSegment(
                        value: VaiTroNguoiDung.ungVien,
                        label: Text('Ứng viên'),
                        icon: Icon(Icons.person_outline),
                      ),
                      ButtonSegment(
                        value: VaiTroNguoiDung.nhaTuyenDung,
                        label: Text('Nhà tuyển dụng'),
                        icon: Icon(Icons.business_outlined),
                      ),
                    ],
                    selected: {_vaiTro},
                    onSelectionChanged: (s) => setState(() => _vaiTro = s.first),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _hoTen,
                    decoration: const InputDecoration(labelText: 'Họ và tên'),
                    validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiThieu(
                      v,
                      'họ tên',
                      2,
                      toiDa: 120,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: _vaiTro == VaiTroNguoiDung.ungVien
                        ? Column(
                            key: const ValueKey('bo_sung_uv'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _soDienThoai,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'Số điện thoại',
                                ),
                                validator: (v) =>
                                    KiemTraDuLieu.kiemTraSoDienThoai(
                                      v,
                                      batBuoc: true,
                                    ),
                              ),
                              const SizedBox(height: 14),
                              ChonNhieuViTri(
                                danhSachDaChon: _viTriMongMuon,
                                khiThayDoi: (ds) =>
                                    setState(() => _viTriMongMuon = ds),
                              ),
                            ],
                          )
                        : Column(
                            key: const ValueKey('bo_sung_ntd'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _tenCongTy,
                                decoration: const InputDecoration(
                                  labelText: 'Tên công ty / Doanh nghiệp',
                                ),
                                validator: (v) =>
                                    KiemTraDuLieu.kiemTraDoDaiToiThieu(
                                      v,
                                      'tên công ty',
                                      2,
                                      toiDa: 200,
                                    ),
                              ),
                              const SizedBox(height: 12),
                              ChonTinhThanhTruong(
                                nhan: 'Tỉnh / Thành phố công ty',
                                giaTri: _tinhThanhCongTy,
                                khiChon: (gt) =>
                                    setState(() => _tinhThanhCongTy = gt),
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _diaChiCongTy,
                                decoration: const InputDecoration(
                                  labelText: 'Địa chỉ cụ thể',
                                  hintText: 'Số nhà, tên đường, phường...',
                                ),
                                validator: (v) => KiemTraDuLieu.kiemTraBatBuoc(
                                  v,
                                  'địa chỉ công ty',
                                  toiDa: 250,
                                ),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 22),
                  NutChinhXuLy(
                    nhan: 'Bắt đầu sử dụng',
                    dangTai: _dangLuu,
                    khiBam: _hoanTat,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
