import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../dich_vu/dich_vu_ai_cv.dart';
import '../../dich_vu/dich_vu_tep_va_anh.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/cv_ung_vien.dart';
import '../../mo_hinh/ho_so_ung_vien.dart';
import '../../mo_hinh/nguoi_dung.dart';
import '../../thanh_phan/chon_nhieu_vi_tri.dart';
import '../../thanh_phan/chon_tinh_thanh_sheet.dart';
import '../../thanh_phan/danh_sach_rut_gon.dart';
import '../../thanh_phan/khung_hien_thi_cv.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/hang_so.dart';
import '../../tien_ich/kiem_tra_du_lieu.dart';
import 'man_hinh_tao_xem_cv.dart';

class ManHinhHoSoUngVien extends StatefulWidget {
  const ManHinhHoSoUngVien({super.key});

  @override
  State<ManHinhHoSoUngVien> createState() => _ManHinhHoSoUngVienState();
}

class _ManHinhHoSoUngVienState extends State<ManHinhHoSoUngVien> {
  final GlobalKey<FormState> _khoaBieuMau = GlobalKey<FormState>();
  late final TextEditingController _hoTen;
  late final TextEditingController _soDienThoai;
  late final TextEditingController _kinhNghiem;
  late final TextEditingController _hocVan;
  late final TextEditingController _mucTieu;
  late final TextEditingController _luongKyVong;

  late final ValueNotifier<List<String>> _viTriMongMuon;
  late final ValueNotifier<List<String>> _kyNang;
  late final ValueNotifier<String> _diaDiemMongMuon;
  bool _dangLuu = false;
  bool _dangTaiAnh = false;
  bool _dangTaiCv = false;
  bool _dangDocAi = false;

  @override
  void initState() {
    super.initState();
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    HoSoUngVien? hoSo = DieuKhienXacThuc.instance.hoSoUngVienHienTai;
    _hoTen = TextEditingController(text: nguoiDung?.hoTen ?? '');
    _soDienThoai = TextEditingController(text: hoSo?.soDienThoai ?? '');
    _kinhNghiem = TextEditingController(text: hoSo?.kinhNghiem ?? '');
    _hocVan = TextEditingController(text: hoSo?.hocVan ?? '');
    _mucTieu = TextEditingController(text: hoSo?.mucTieuNgheNghiep ?? '');
    _luongKyVong = TextEditingController(
      text: (hoSo != null && hoSo.luongKyVong > 0)
          ? DinhDang.dinhDangSoGon(hoSo.luongKyVong)
          : '',
    );
    _viTriMongMuon = ValueNotifier(List<String>.from(hoSo?.viTriMongMuon ?? []));
    _kyNang = ValueNotifier(List<String>.from(hoSo?.kyNang ?? []));
    _diaDiemMongMuon = ValueNotifier(
      DuLieuHangSo.chuanHoaGiaTriDanhMuc(
        hoSo?.diaDiemMongMuon ?? 'TP. Hồ Chí Minh',
        DuLieuHangSo.danhSachDiaDiemDangTin,
        macDinh: 'TP. Hồ Chí Minh',
      ),
    );
    DieuKhienXacThuc.boDemCapNhatHoSo.addListener(
      _dongBoHoSoTuBoDem,
    );
  }

  void _dongBoHoSoTuBoDem() {
    if (!mounted || _dangLuu) {
      return;
    }
    HoSoUngVien? hoSo = DieuKhienXacThuc.instance.hoSoUngVienHienTai;
    if (hoSo == null) {
      return;
    }
    List<String> hienTai = List<String>.from(_kyNang.value);
    bool daThayDoi = false;
    for (final String kn in hoSo.kyNang) {
      bool daCo = hienTai.any(
        (k) => k.trim().toLowerCase() == kn.trim().toLowerCase(),
      );
      if (!daCo) {
        hienTai.add(kn);
        daThayDoi = true;
      }
    }
    if (daThayDoi) {
      _kyNang.value = hienTai.take(50).toList();
    }
    setState(() {});
  }

  @override
  void dispose() {
    DieuKhienXacThuc.boDemCapNhatHoSo.removeListener(
      _dongBoHoSoTuBoDem,
    );
    _hoTen.dispose();
    _soDienThoai.dispose();
    _kinhNghiem.dispose();
    _hocVan.dispose();
    _mucTieu.dispose();
    _luongKyVong.dispose();
    _viTriMongMuon.dispose();
    _kyNang.dispose();
    _diaDiemMongMuon.dispose();
    super.dispose();
  }

  Future<void> _doiAnhDaiDien(ImageSource nguon) async {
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
                : 'Cập nhật ảnh đại diện thành công.',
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

  void _moChonNguonAnh() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Chọn ảnh từ Thư viện'),
              onTap: () {
                Navigator.pop(ctx);
                _doiAnhDaiDien(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Chụp ảnh mới bằng Camera'),
              onTap: () {
                Navigator.pop(ctx);
                _doiAnhDaiDien(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _luuHoSo() async {
    if (!_khoaBieuMau.currentState!.validate() || _dangLuu) {
      return;
    }
    if (_viTriMongMuon.value.isEmpty) {
      ThongBaoSnackbar.hienThi(
        context,
        'Chọn ít nhất 1 vị trí việc làm mong muốn.',
        laLoi: true,
      );
      return;
    }
    if (_viTriMongMuon.value.length > 30) {
      ThongBaoSnackbar.hienThi(
        context,
        'Chọn tối đa 30 vị trí việc làm mong muốn.',
        laLoi: true,
      );
      return;
    }
    if (_kyNang.value.length > 50) {
      ThongBaoSnackbar.hienThi(
        context,
        'Hồ sơ chỉ lưu tối đa 50 kỹ năng.',
        laLoi: true,
      );
      return;
    }
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    if (nguoiDung == null) {
      return;
    }
    setState(() => _dangLuu = true);
    HoSoUngVien cu =
        DieuKhienXacThuc.instance.hoSoUngVienHienTai ??
        HoSoUngVien(maNguoiDung: nguoiDung.maNguoiDung);
    HoSoUngVien moi = cu.copyWith(
      soDienThoai: KiemTraDuLieu.chuanHoaSoDienThoai(_soDienThoai.text),
      viTriMongMuon: _viTriMongMuon.value,
      kyNang: _kyNang.value,
      kinhNghiem: _kinhNghiem.text.trim(),
      hocVan: _hocVan.text.trim(),
      mucTieuNgheNghiep: _mucTieu.text.trim(),
      diaDiemMongMuon: _diaDiemMongMuon.value,
      luongKyVong: KiemTraDuLieu.phanTichSoHopLe(_luongKyVong.text) ?? 0,
    );
    String? loi = await DieuKhienXacThuc.instance.capNhatHoSoUngVien(
      moi,
      hoTenMoi: _hoTen.text.trim(),
    );
    if (!mounted) {
      return;
    }
    setState(() => _dangLuu = false);
    if (loi != null) {
      ThongBaoSnackbar.hienThi(context, loi, laLoi: true);
      return;
    }
    ThongBaoSnackbar.hienThi(
      context,
      'Đã lưu hồ sơ ứng viên.',
      laThanhCong: true,
    );
  }

  Future<void> _taiCvLenKho() async {
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    if (nguoiDung == null || _dangTaiCv) {
      return;
    }
    setState(() => _dangTaiCv = true);
    try {
      KetQuaTaiTep ketQua = await DichVuTepVaAnh.instance.chonVaTaiTepCv(
        maNguoiDung: nguoiDung.maNguoiDung,
      );
      if (!mounted) {
        return;
      }
      if (ketQua.thongBaoLoi.isNotEmpty) {
        ThongBaoSnackbar.hienThi(context, ketQua.thongBaoLoi, laLoi: true);
        return;
      }
      if (ketQua.thanhCong) {
        List<CvUngVien> hienCo = await DieuKhienXacThuc.instance.layDanhSachCv(
          nguoiDung.maNguoiDung,
        );
        CvUngVien cvMoi = CvUngVien(
          maCv: 'cv_${DateTime.now().millisecondsSinceEpoch}',
          maUngVien: nguoiDung.maNguoiDung,
          tenCv: KiemTraDuLieu.rutGonTenTep(ketQua.tenTep, toiDa: 200),
          tenTep: KiemTraDuLieu.rutGonTenTep(ketQua.tenTep, toiDa: 255),
          duongDanNoiBo: ketQua.duongDanNoiBo,
          duongDanTaiXuong: ketQua.duongDanTaiXuong,
          kichThuocByte: ketQua.kichThuocByte,
          laMacDinh: hienCo.isEmpty,
          ngayTaiLen: DateTime.now(),
        );
        String? loi = await DieuKhienXacThuc.instance.luuCvMoi(cvMoi);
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
                : 'Đã lưu CV vào kho hồ sơ.',
            laThanhCong: ketQua.canhBaoCloud.isEmpty,
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _dangTaiCv = false);
      }
    }
  }

  Future<void> _moChonCvDeVietHoSo() async {
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    if (nguoiDung == null || _dangDocAi) {
      return;
    }
    List<CvUngVien> danhSachCv =
        DieuKhienXacThuc.instance.cvDaTai(nguoiDung.maNguoiDung) ?? const [];
    if (danhSachCv.isEmpty) {
      await _docCvBangAiVaDienHoSo();
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Chọn CV có sẵn để viết Hồ sơ',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Chọn 1 CV trong Kho CV của bạn hoặc tải tệp CV mới từ thiết bị.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: GiaoDienChung.mauChuPhuTheoTheme(ctx),
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    ...danhSachCv.map(
                      (cv) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.description_outlined,
                          color: GiaoDienChung.mauChinhTheoTheme(ctx),
                        ),
                        title: Text(
                          cv.tenCv,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          cv.tenTep,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.auto_awesome, size: 18),
                        onTap: () {
                          Navigator.pop(ctx);
                          _docCvBangAiVaDienHoSo(cvCoSan: cv);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 16),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _docCvBangAiVaDienHoSo();
                },
                icon: const Icon(Icons.upload_file_outlined, size: 18),
                label: const Text('Chọn tệp CV khác từ thiết bị'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _docCvBangAiVaDienHoSo({CvUngVien? cvCoSan}) async {
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    if (nguoiDung == null || _dangDocAi) {
      return;
    }
    setState(() => _dangDocAi = true);
    try {
      String tenTep = cvCoSan?.tenTep ?? '';
      String duongDanNoiBo = cvCoSan?.duongDanNoiBo ?? '';
      String duongDanCloud = cvCoSan?.duongDanTaiXuong ?? '';

      if (cvCoSan == null) {
        KetQuaTaiTep tepChon = await DichVuTepVaAnh.instance.chonVaTaiTepCv(
          maNguoiDung: nguoiDung.maNguoiDung,
        );
        if (!mounted) return;
        if (tepChon.thongBaoLoi.isNotEmpty) {
          ThongBaoSnackbar.hienThi(context, tepChon.thongBaoLoi, laLoi: true);
          return;
        }
        if (!tepChon.thanhCong) {
          return;
        }
        tenTep = tepChon.tenTep;
        duongDanNoiBo = tepChon.duongDanNoiBo;
        duongDanCloud = tepChon.duongDanTaiXuong;

        List<CvUngVien> hienCo = await DieuKhienXacThuc.instance.layDanhSachCv(
          nguoiDung.maNguoiDung,
        );
        String? loiLuuKho = await DieuKhienXacThuc.instance.luuCvMoi(
          CvUngVien(
            maCv: 'cv_${DateTime.now().millisecondsSinceEpoch}',
            maUngVien: nguoiDung.maNguoiDung,
            tenCv: tenTep,
            tenTep: tenTep,
            duongDanNoiBo: duongDanNoiBo,
            duongDanTaiXuong: duongDanCloud,
            kichThuocByte: tepChon.kichThuocByte,
            laMacDinh: hienCo.isEmpty,
            ngayTaiLen: DateTime.now(),
          ),
        );
        if (!mounted) return;
        if (loiLuuKho != null) {
          ThongBaoSnackbar.hienThi(context, loiLuuKho, laLoi: true);
        } else if (tepChon.canhBaoCloud.isNotEmpty) {
          ThongBaoSnackbar.hienThi(context, tepChon.canhBaoCloud);
        }
      }

      List<int>? bytesCloud;
      if ((duongDanNoiBo.isEmpty || !File(duongDanNoiBo).existsSync()) &&
          duongDanCloud.startsWith(DichVuTepVaAnh.tienToTepFirestore)) {
        TepCvCloud? tc = await DichVuTepVaAnh.instance.taiTepCvTuCloud(
          duongDanCloud,
        );
        bytesCloud = tc?.duLieuBytes;
      }

      if (DichVuAiCv.khoaHienTai.isEmpty) {
        if (!mounted) return;
        bool daCauHinh = await hienThiHopThoaiCaiDatKhoaAi(context);
        if (!mounted || !daCauHinh || DichVuAiCv.khoaHienTai.isEmpty) {
          return;
        }
      }

      KetQuaDocCvAi ketQua = await DichVuAiCv.instance.phanTichVaDichCv(
        tenTep: tenTep,
        duongDanNoiBo: duongDanNoiBo,
        duLieuBytes: bytesCloud == null ? null : Uint8List.fromList(bytesCloud),
      );
      if (!mounted) return;

      if (!ketQua.thanhCong) {
        ThongBaoSnackbar.hienThi(context, ketQua.thongBaoLoi, laLoi: true);
        return;
      }

      HoSoUngVien hoSoXemTruoc = ketQua.apDungVaoHoSo(
        HoSoUngVien(
          maNguoiDung: nguoiDung.maNguoiDung,
          diaDiemMongMuon: _diaDiemMongMuon.value,
          soDienThoai: _soDienThoai.text.trim(),
        ),
        thayTheDanhSach: true,
      );

      bool? dongY = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Viết theo hồ sơ CV có sẵn'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ngôn ngữ gốc: ${ketQua.ngonNguGoc} → Tiếng Việt',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: GiaoDienChung.mauChinhTheoTheme(ctx),
                  ),
                ),
                const SizedBox(height: 8),
                if (ketQua.hoTen.isNotEmpty) Text('Họ và tên: ${ketQua.hoTen}'),
                if (hoSoXemTruoc.soDienThoai.isNotEmpty)
                  Text('Số điện thoại: ${hoSoXemTruoc.soDienThoai}'),
                Text('Khu vực: ${hoSoXemTruoc.diaDiemMongMuon}'),
                if (hoSoXemTruoc.viTriMongMuon.isNotEmpty)
                  Text('Vị trí: ${hoSoXemTruoc.viTriMongMuon.join(', ')}'),
                if (hoSoXemTruoc.kyNang.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Kỹ năng (${hoSoXemTruoc.kyNang.length}): ${hoSoXemTruoc.kyNang.take(8).join(', ')}',
                  ),
                ],
                if (ketQua.tomTatTiengViet.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Tóm tắt: ${ketQua.tomTatTiengViet}'),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Đóng'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Áp dụng vào Hồ sơ'),
            ),
          ],
        ),
      );

      if (dongY == true && mounted) {
        _apDungKetQuaAiVaoBieuMau(ketQua);
      }
    } finally {
      if (mounted) {
        setState(() => _dangDocAi = false);
      }
    }
  }

  void _apDungKetQuaAiVaoBieuMau(KetQuaDocCvAi kq) {
    HoSoUngVien cu =
        DieuKhienXacThuc.instance.hoSoUngVienHienTai ??
        HoSoUngVien(
          maNguoiDung:
              DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '',
        );
    HoSoUngVien daDien = kq.apDungVaoHoSo(
      cu.copyWith(
        soDienThoai: _soDienThoai.text.trim(),
        viTriMongMuon: _viTriMongMuon.value,
        kyNang: _kyNang.value,
        kinhNghiem: _kinhNghiem.text.trim(),
        hocVan: _hocVan.text.trim(),
        mucTieuNgheNghiep: _mucTieu.text.trim(),
        diaDiemMongMuon: _diaDiemMongMuon.value,
      ),
      thayTheDanhSach: true,
    );
    if (kq.hoTen.isNotEmpty) {
      _hoTen.text = kq.hoTen;
    }
    if (daDien.soDienThoai.isNotEmpty) {
      _soDienThoai.text = daDien.soDienThoai;
    }
    _viTriMongMuon.value = daDien.viTriMongMuon;
    _kyNang.value = daDien.kyNang;
    _mucTieu.text = daDien.mucTieuNgheNghiep;
    _kinhNghiem.text = daDien.kinhNghiem;
    _hocVan.text = daDien.hocVan;
    _diaDiemMongMuon.value = daDien.diaDiemMongMuon;
    setState(() {});
    ThongBaoSnackbar.hienThi(
      context,
      'Đã viết thông tin hồ sơ từ CV (${kq.ngonNguGoc}). Hãy nhấn "Lưu cập nhật hồ sơ" để đồng bộ.',
      laThanhCong: true,
    );
  }

  Future<void> _xemTepCv(CvUngVien cv) async {
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    HoSoUngVien? hoSo = DieuKhienXacThuc.instance.hoSoUngVienHienTai;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ManHinhXemCvToanManHinh(
          tenCv: cv.tenCv,
          tenTep: cv.tenTep,
          duongDanNoiBo: cv.duongDanNoiBo,
          duongDanCloud: cv.duongDanTaiXuong,
          tenUngVien: nguoiDung?.hoTen ?? '',
          email: nguoiDung?.email ?? '',
          soDienThoai: hoSo?.soDienThoai ?? '',
          viTriMongMuon: hoSo?.viTriMongMuon ?? const [],
          kyNang: hoSo?.kyNang ?? const [],
          mucTieuNgheNghiep: hoSo?.mucTieuNgheNghiep ?? '',
          kinhNghiem: hoSo?.kinhNghiem ?? '',
          hocVan: hoSo?.hocVan ?? '',
          hoSoDuPhong: hoSo,
        ),
      ),
    );
  }

  Future<void> _xuLyMenuCv(String lenh, CvUngVien cv) async {
    if (lenh == 'ai_dich') {
      await _docCvBangAiVaDienHoSo(cvCoSan: cv);
      return;
    } else if (lenh == 'mac_dinh') {
      String? loi = await DieuKhienXacThuc.instance.datCvMacDinh(
        cv.maUngVien,
        cv.maCv,
      );
      if (!mounted) {
        return;
      }
      ThongBaoSnackbar.hienThi(
        context,
        loi ?? 'Đã đặt làm CV mặc định.',
        laLoi: loi != null,
        laThanhCong: loi == null,
      );
    } else if (lenh == 'xoa') {
      bool? xacNhan = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Xóa CV'),
          content: Text(
            'Bạn có chắc muốn xóa "${cv.tenCv}" khỏi kho CV?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Xóa'),
            ),
          ],
        ),
      );
      if (xacNhan != true || !mounted) {
        return;
      }
      String? loi = await DieuKhienXacThuc.instance.xoaCv(cv.maCv);
      if (!mounted) {
        return;
      }
      ThongBaoSnackbar.hienThi(
        context,
        loi ?? 'Đã xóa CV khỏi kho hồ sơ.',
        laLoi: loi != null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    HoSoUngVien? hoSo = DieuKhienXacThuc.instance.hoSoUngVienHienTai;
    int phanTram = hoSo?.phanTramHoanThien ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _khoaBieuMau,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _moChonNguonAnh,
                      child: Stack(
                        children: [
                          AnhDaiDienWidget(
                            ten: nguoiDung?.hoTen ?? 'U',
                            duongDanUrl: nguoiDung?.anhDaiDienUrl,
                            duongDanNoiBo: nguoiDung?.anhDaiDienNoiBo,
                            banKinh: 34,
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
                            nguoiDung?.hoTen ?? '',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            nguoiDung?.email ?? '',
                            style: TextStyle(
                              fontSize: 13,
                              color: GiaoDienChung.mauChuPhuTheoTheme(context),
                            ),
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: phanTram / 100,
                            minHeight: 7,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Hoàn thiện hồ sơ: $phanTram%',
                            style: TextStyle(
                              fontSize: 12,
                              color: GiaoDienChung.mauChinhTheoTheme(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                ChuyenTrang.moManHinh(context, const ManHinhTaoXemCv());
              },
              icon: const Icon(Icons.description_outlined),
              label: const Text('Xem & Xuất mẫu CV PDF chuẩn từ Hồ sơ'),
            ),
            if (DichVuAiCv.batTinhNangAiCv) ...[
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: _dangDocAi ? null : _moChonCvDeVietHoSo,
                icon: _dangDocAi
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(
                  _dangDocAi
                      ? 'Đang phân tích & viết theo CV có sẵn...'
                      : 'Viết theo hồ sơ CV có sẵn',
                ),
              ),
            ],
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thông tin cá nhân & Nghề nghiệp',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _hoTen,
                      decoration: const InputDecoration(labelText: 'Họ và tên'),
                      validator: (v) => KiemTraDuLieu.kiemTraBatBuoc(
                        v,
                        'họ tên',
                        toiDa: 120,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _soDienThoai,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Số điện thoại',
                      ),
                      validator: (v) =>
                          KiemTraDuLieu.kiemTraSoDienThoai(v, batBuoc: true),
                    ),
                    const SizedBox(height: 12),
                    ValueListenableBuilder<String>(
                      valueListenable: _diaDiemMongMuon,
                      builder: (context, diaDiem, _) => ChonTinhThanhTruong(
                        nhan: 'Khu vực làm việc mong muốn (34 tỉnh/thành)',
                        giaTri: diaDiem,
                        khiChon: (v) => _diaDiemMongMuon.value = v,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _luongKyVong,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Mức lương kỳ vọng (triệu/tháng)',
                      ),
                      validator: (v) => KiemTraDuLieu.kiemTraMucLuong(v),
                    ),
                    const SizedBox(height: 16),
                    ValueListenableBuilder<List<String>>(
                      valueListenable: _viTriMongMuon,
                      builder: (context, viTri, _) => ChonNhieuViTri(
                        danhSachDaChon: viTri,
                        khiThayDoi: (ds) => _viTriMongMuon.value = ds,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ValueListenableBuilder<List<String>>(
                      valueListenable: _kyNang,
                      builder: (context, dsKyNang, _) => DanhSachChonRutGon(
                        tieuDe: 'Kỹ năng chuyên môn',
                        danhSachGoiY: DuLieuHangSo.kyNangGoiY,
                        danhSachDaChon: dsKyNang,
                        khiThayDoi: (moi) => _kyNang.value = moi,
                        soHienThiKhiThuGon: 6,
                        goiYNhanThem: 'Thêm kỹ năng...',
                        goiYTimKiem: 'Tìm kỹ năng chuyên môn...',
                        nhanDonVi: 'kỹ năng',
                        toiDaMuc: 50,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _mucTieu,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Mục tiêu nghề nghiệp',
                      ),
                      validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiDa(
                        v,
                        'Mục tiêu nghề nghiệp',
                        2000,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _kinhNghiem,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Kinh nghiệm làm việc / Dự án',
                      ),
                      validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiDa(
                        v,
                        'Kinh nghiệm làm việc',
                        3000,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _hocVan,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Học vấn & Chứng chỉ',
                      ),
                      validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiDa(
                        v,
                        'Học vấn & Chứng chỉ',
                        2000,
                      ),
                    ),
                    const SizedBox(height: 18),
                    NutChinhXuLy(
                      nhan: 'Lưu cập nhật hồ sơ',
                      dangTai: _dangLuu,
                      khiBam: _luuHoSo,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kho CV của tôi',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _dangTaiCv ? null : _taiCvLenKho,
                          icon: const Icon(Icons.upload_file, size: 18),
                          label: Text(_dangTaiCv ? 'Đang tải...' : 'Tải CV lên'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    StreamBuilder<List<CvUngVien>>(
                      initialData: DieuKhienXacThuc.instance.cvDaTai(
                        nguoiDung?.maNguoiDung ?? '',
                      ),
                      stream: DieuKhienXacThuc.instance.luongCvCuaUngVien(
                        nguoiDung?.maNguoiDung ?? '',
                      ),
                      builder: (context, snapshot) {
                        if (snapshot.hasError && !snapshot.hasData) {
                          return Text(
                            'Không tải được kho CV. Vui lòng kiểm tra kết nối mạng.',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: GiaoDienChung.mauLoiTheoTheme(context),
                            ),
                          );
                        }
                        List<CvUngVien> dsCv = snapshot.data ?? [];
                        if (dsCv.isEmpty) {
                          return Text(
                            'Chưa có tệp CV nào. Hãy tải CV (PDF, DOCX, TXT, Ảnh) để ứng tuyển nhanh.',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: GiaoDienChung.mauChuPhuTheoTheme(context),
                            ),
                          );
                        }
                        return Column(
                          children: dsCv.map((cv) {
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                Icons.picture_as_pdf_outlined,
                                color: GiaoDienChung.mauChinhTheoTheme(context),
                              ),
                              title: Text(
                                cv.tenCv,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${cv.chuoiKichThuoc} • ${DinhDang.dinhDangNgay(cv.ngayTaiLen)}${cv.laMacDinh ? ' • Mặc định' : ''}',
                                style: const TextStyle(fontSize: 12.5),
                              ),
                              onTap: () => _xemTepCv(cv),
                              trailing: PopupMenuButton<String>(
                                onSelected: (lenh) => _xuLyMenuCv(lenh, cv),
                                itemBuilder: (ctx) => [
                                  if (DichVuAiCv.batTinhNangAiCv)
                                    const PopupMenuItem(
                                      value: 'ai_dich',
                                      child: Text('Viết theo hồ sơ CV có sẵn'),
                                    ),
                                  if (!cv.laMacDinh)
                                    const PopupMenuItem(
                                      value: 'mac_dinh',
                                      child: Text('Đặt làm mặc định'),
                                    ),
                                  const PopupMenuItem(
                                    value: 'xoa',
                                    child: Text('Xóa CV'),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
