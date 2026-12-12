import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../dich_vu/dich_vu_ban_do.dart';
import '../../dich_vu/dich_vu_tep_va_anh.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/ho_so_cong_ty.dart';
import '../../mo_hinh/nguoi_dung.dart';
import '../../thanh_phan/chon_tinh_thanh_sheet.dart';
import '../../thanh_phan/hieu_ung_xuat_hien.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/hang_so.dart';
import '../../tien_ich/kiem_tra_du_lieu.dart';
import '../chung/man_hinh_ban_do.dart';

class ManHinhHoSoCongTy extends StatefulWidget {
  const ManHinhHoSoCongTy({super.key});

  @override
  State<ManHinhHoSoCongTy> createState() => _ManHinhHoSoCongTyState();
}

class _ManHinhHoSoCongTyState extends State<ManHinhHoSoCongTy> {
  final GlobalKey<FormState> _khoaBieuMau = GlobalKey<FormState>();
  late final TextEditingController _tenCongTy;
  late final TextEditingController _diaChi;
  late final TextEditingController _website;
  late final TextEditingController _moTa;

  late String _linhVuc;
  late String _quyMo;
  late double _viDo;
  late double _kinhDo;
  bool _dangLuu = false;
  bool _dangTaiAnh = false;

  List<String> get _danhSachLinhVuc => DuLieuHangSo.danhSachNganhNghe
      .where((e) => !DinhDang.laTatCa(e))
      .toList();

  @override
  void initState() {
    super.initState();
    HoSoCongTy? congTy = DieuKhienXacThuc.instance.hoSoCongTyHienTai;
    _tenCongTy = TextEditingController(text: congTy?.tenCongTy ?? '');
    _diaChi = TextEditingController(text: congTy?.diaChi ?? '');
    _website = TextEditingController(text: congTy?.website ?? '');
    _moTa = TextEditingController(text: congTy?.moTa ?? '');

    _linhVuc = DuLieuHangSo.chuanHoaGiaTriDanhMuc(
      congTy?.linhVuc ?? '',
      _danhSachLinhVuc,
      macDinh: 'Công nghệ thông tin',
    );
    _quyMo = DuLieuHangSo.chuanHoaGiaTriDanhMuc(
      congTy?.quyMo ?? '',
      DuLieuHangSo.danhSachQuyMoCongTy,
      macDinh: DuLieuHangSo.danhSachQuyMoCongTy[1],
    );
    _viDo = congTy?.viDo ?? DuLieuHangSo.viDoMacDinh;
    _kinhDo = congTy?.kinhDo ?? DuLieuHangSo.kinhDoMacDinh;
  }

  @override
  void dispose() {
    _tenCongTy.dispose();
    _diaChi.dispose();
    _website.dispose();
    _moTa.dispose();
    super.dispose();
  }

  Future<void> _doiLogo(ImageSource nguon) async {
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    if (nguoiDung == null || _dangTaiAnh) {
      return;
    }
    setState(() => _dangTaiAnh = true);
    try {
      KetQuaTaiTep ketQua = await DichVuTepVaAnh.instance.chonVaTaiAnh(
        maNguoiDung: nguoiDung.maNguoiDung,
        nguonAnh: nguon,
      );
      if (!mounted) {
        return;
      }
      if (ketQua.thongBaoLoi.isNotEmpty) {
        ThongBaoSnackbar.hienThi(context, ketQua.thongBaoLoi, laLoi: true);
        return;
      }
      if (ketQua.thanhCong) {
        String? loi = await DieuKhienXacThuc.instance.capNhatAnhNguoiDung(
          urlCloud: ketQua.duongDanTaiXuong,
          duongDanNoiBo: ketQua.duongDanNoiBo,
        );
        if (!mounted) {
          return;
        }
        if (loi != null) {
          ThongBaoSnackbar.hienThi(context, loi, laLoi: true);
        } else {
          ThongBaoSnackbar.hienThi(
            context,
            ketQua.canhBaoCloud.isNotEmpty
                ? ketQua.canhBaoCloud
                : 'Cập nhật logo công ty thành công.',
            laThanhCong: ketQua.canhBaoCloud.isEmpty,
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _dangTaiAnh = false);
      }
    }
  }

  void _moChonNguonLogo() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Chọn logo từ Thư viện'),
              onTap: () {
                Navigator.pop(ctx);
                _doiLogo(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Chụp logo bằng Camera'),
              onTap: () {
                Navigator.pop(ctx);
                _doiLogo(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chonToaDoBanDo() async {
    KetQuaViTriBanDo? ketQua = await ChuyenTrang.moManHinh<KetQuaViTriBanDo>(
      context,
      ManHinhChonViTriBanDo(
        viDoBanDau: _viDo,
        kinhDoBanDau: _kinhDo,
        diaChiBanDau: _diaChi.text,
      ),
    );
    if (ketQua != null && mounted) {
      setState(() {
        _viDo = ketQua.toaDo.latitude;
        _kinhDo = ketQua.toaDo.longitude;
        if (ketQua.diaChi.trim().isNotEmpty) {
          _diaChi.text = ketQua.diaChi.trim();
        }
      });
      ThongBaoSnackbar.hienThi(
        context,
        'Đã lấy địa chỉ và tọa độ từ OpenStreetMap',
      );
    }
  }

  Future<void> _chonNhanhTinhThanh() async {
    String? tinh = await ChonTinhThanhSheet.hienThi(
      context,
      giaTriHienTai: 'TP. Hồ Chí Minh',
      tieuDe: 'Chọn tỉnh/thành đặt trụ sở (34 tỉnh/thành)',
    );
    if (tinh != null && mounted) {
      List<double> toaDo = DuLieuHangSo.layToaDoMacDinhTheoDiaDiem(tinh);
      setState(() {
        String hienTai = _diaChi.text.trim();
        if (hienTai.isEmpty) {
          _diaChi.text = tinh;
        } else if (!DinhDang.chuanHoaChuoiTimKiem(
          hienTai,
        ).contains(DinhDang.chuanHoaChuoiTimKiem(tinh))) {
          _diaChi.text = '$hienTai, $tinh';
        }
        _viDo = toaDo[0];
        _kinhDo = toaDo[1];
      });
    }
  }

  Future<void> _luuThongTin() async {
    if (!_khoaBieuMau.currentState!.validate() || _dangLuu) {
      return;
    }
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    if (nguoiDung == null) {
      return;
    }
    setState(() => _dangLuu = true);
    HoSoCongTy cu =
        DieuKhienXacThuc.instance.hoSoCongTyHienTai ??
        HoSoCongTy(maNguoiDung: nguoiDung.maNguoiDung);
    HoSoCongTy moi = cu.copyWith(
      tenCongTy: _tenCongTy.text.trim(),
      linhVuc: _linhVuc,
      quyMo: _quyMo,
      diaChi: _diaChi.text.trim(),
      website: _website.text.trim(),
      moTa: _moTa.text.trim(),
      viDo: _viDo,
      kinhDo: _kinhDo,
    );
    String? loi = await DieuKhienXacThuc.instance.capNhatHoSoCongTy(moi);
    if (!mounted) {
      return;
    }
    setState(() => _dangLuu = false);
    ThongBaoSnackbar.hienThi(
      context,
      loi ?? 'Đã lưu thông tin công ty.',
      laLoi: loi != null,
      laThanhCong: loi == null,
    );
  }

  @override
  Widget build(BuildContext context) {
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    HoSoCongTy? congTy = DieuKhienXacThuc.instance.hoSoCongTyHienTai;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _khoaBieuMau,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HieuUngXuatHien(
              chiSo: 0,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _moChonNguonLogo,
                        child: Stack(
                          children: [
                            AnhDaiDienWidget(
                              ten: _tenCongTy.text.isNotEmpty
                                  ? _tenCongTy.text
                                  : (nguoiDung?.hoTen ?? 'C'),
                              duongDanUrl: congTy?.logoUrl.isNotEmpty == true
                                  ? congTy!.logoUrl
                                  : nguoiDung?.anhDaiDienUrl,
                              duongDanNoiBo:
                                  congTy?.logoNoiBo.isNotEmpty == true
                                  ? congTy!.logoNoiBo
                                  : nguoiDung?.anhDaiDienNoiBo,
                              banKinh: 34,
                              dangVuong: true,
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: GiaoDienChung.mauChinh,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _dangTaiAnh
                                      ? Icons.hourglass_top
                                      : Icons.camera_alt,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _tenCongTy.text.isNotEmpty
                                  ? _tenCongTy.text
                                  : 'Doanh nghiệp',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              nguoiDung?.email ?? '',
                              style: TextStyle(
                                fontSize: 13,
                                color: GiaoDienChung.mauChuPhuTheoTheme(
                                  context,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Chạm vào logo để thay đổi',
                              style: TextStyle(
                                fontSize: 12,
                                color: GiaoDienChung.mauChinhTheoTheme(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            HieuUngXuatHien(
              chiSo: 1,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _tenCongTy,
                        decoration: const InputDecoration(
                          labelText: 'Tên công ty / Doanh nghiệp',
                        ),
                        validator: (v) => KiemTraDuLieu.kiemTraBatBuoc(
                          v,
                          'tên công ty',
                          toiDa: 200,
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _linhVuc,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Lĩnh vực hoạt động',
                        ),
                        items: _danhSachLinhVuc
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(
                          () => _linhVuc = v ?? 'Công nghệ thông tin',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _quyMo,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Quy mô nhân sự',
                        ),
                        items: DuLieuHangSo.danhSachQuyMoCongTy
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(
                          () =>
                              _quyMo = v ?? DuLieuHangSo.danhSachQuyMoCongTy[1],
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _diaChi,
                        decoration: const InputDecoration(
                          labelText: 'Địa chỉ trụ sở',
                        ),
                        validator: (v) => KiemTraDuLieu.kiemTraBatBuoc(
                          v,
                          'địa chỉ',
                          toiDa: 300,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _chonNhanhTinhThanh,
                          icon: const Icon(Icons.location_city, size: 17),
                          label: const Text('Chọn nhanh tỉnh/thành'),
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: _website,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'Website (tùy chọn)',
                          hintText: 'https://congty.com.vn',
                        ),
                        validator: KiemTraDuLieu.kiemTraDuongDanWeb,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _chonToaDoBanDo,
                        icon: const Icon(Icons.location_on_outlined, size: 18),
                        label: Text(
                          'Chọn trên bản đồ để tự điền địa chỉ (${_viDo.toStringAsFixed(4)}, ${_kinhDo.toStringAsFixed(4)})',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _moTa,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Giới thiệu về công ty',
                        ),
                        validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiDa(
                          v,
                          'Giới thiệu về công ty',
                          3000,
                        ),
                      ),
                      const SizedBox(height: 18),
                      NutChinhXuLy(
                        nhan: 'Lưu thông tin công ty',
                        dangTai: _dangLuu,
                        khiBam: _luuThongTin,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

