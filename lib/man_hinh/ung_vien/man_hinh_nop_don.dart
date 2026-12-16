import 'package:flutter/material.dart';
import '../../dich_vu/dich_vu_tep_va_anh.dart';
import '../../dieu_khien/dieu_khien_ung_tuyen.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/cv_ung_vien.dart';
import '../../mo_hinh/don_ung_tuyen.dart';
import '../../mo_hinh/ho_so_ung_vien.dart';
import '../../mo_hinh/nguoi_dung.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/hang_so.dart';
import '../../tien_ich/kiem_tra_du_lieu.dart';

class ManHinhNopDon extends StatefulWidget {
  final ViecLam viecLam;

  const ManHinhNopDon({super.key, required this.viecLam});

  @override
  State<ManHinhNopDon> createState() => _ManHinhNopDonState();
}

class _ManHinhNopDonState extends State<ManHinhNopDon> {
  final GlobalKey<FormState> _khoaBieuMau = GlobalKey<FormState>();
  late final TextEditingController _hoTen;
  late final TextEditingController _email;
  late final TextEditingController _soDienThoai;
  final TextEditingController _thuGioiThieu = TextEditingController();

  final ValueNotifier<bool> _dungCvDaCo = ValueNotifier(true);
  final ValueNotifier<List<CvUngVien>> _danhSachCv = ValueNotifier(const []);
  final ValueNotifier<String?> _maCvDaChon = ValueNotifier(null);
  final ValueNotifier<KetQuaTaiTep?> _cvMoiTai = ValueNotifier(null);
  final ValueNotifier<bool> _luuCvMoiVaoKho = ValueNotifier(true);
  final ValueNotifier<bool> _dangTaiCv = ValueNotifier(false);
  bool _dangNop = false;

  @override
  void initState() {
    super.initState();
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    HoSoUngVien? hoSo = DieuKhienXacThuc.instance.hoSoUngVienHienTai;
    _hoTen = TextEditingController(text: nguoiDung?.hoTen ?? '');
    _email = TextEditingController(text: nguoiDung?.email ?? '');
    _soDienThoai = TextEditingController(text: hoSo?.soDienThoai ?? '');
    _taiDanhSachCv();
  }

  @override
  void dispose() {
    _hoTen.dispose();
    _email.dispose();
    _soDienThoai.dispose();
    _thuGioiThieu.dispose();
    _dungCvDaCo.dispose();
    _danhSachCv.dispose();
    _maCvDaChon.dispose();
    _cvMoiTai.dispose();
    _luuCvMoiVaoKho.dispose();
    _dangTaiCv.dispose();
    super.dispose();
  }

  Future<void> _taiDanhSachCv() async {
    String maUngVien =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    List<CvUngVien> ds = await DieuKhienXacThuc.instance.layDanhSachCv(
      maUngVien,
    );
    if (!mounted) {
      return;
    }
    String? macDinh;
    if (ds.isNotEmpty) {
      macDinh = ds.firstWhere((e) => e.laMacDinh, orElse: () => ds.first).maCv;
    } else {
      macDinh = 'cv_tu_ho_so';
    }
    _danhSachCv.value = ds;
    _maCvDaChon.value = macDinh;
  }

  Future<void> _chonTepCvMoi() async {
    if (_dangTaiCv.value) {
      return;
    }
    String maUngVien =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    _dangTaiCv.value = true;
    KetQuaTaiTep ketQua = await DichVuTepVaAnh.instance.chonVaTaiTepCv(
      maNguoiDung: maUngVien,
    );
    if (!mounted) {
      return;
    }
    _dangTaiCv.value = false;
    if (ketQua.thongBaoLoi.isNotEmpty) {
      ThongBaoSnackbar.hienThi(context, ketQua.thongBaoLoi, laLoi: true);
      return;
    }
    if (!ketQua.thanhCong) {
      return;
    }
    _cvMoiTai.value = ketQua;
    if (ketQua.canhBaoCloud.isNotEmpty) {
      ThongBaoSnackbar.hienThi(context, ketQua.canhBaoCloud);
    }
  }

  Future<void> _chonMauThu() async {
    String? mau = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Chọn mẫu thư giới thiệu nhanh',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              ...DuLieuHangSo.mauThuGioiThieu.map(
                (noiDung) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(noiDung, style: const TextStyle(fontSize: 13.5)),
                    onTap: () => Navigator.pop(ctx, noiDung),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (mau != null && mounted) {
      setState(() => _thuGioiThieu.text = mau);
    }
  }

  Future<void> _nopHoSo() async {
    if (!_khoaBieuMau.currentState!.validate() || _dangNop) {
      return;
    }
    if (!widget.viecLam.dangNhanHoSo) {
      ThongBaoSnackbar.hienThi(
        context,
        'Tin này không còn nhận hồ sơ (${widget.viecLam.nhanTinhTrang}).',
        laLoi: true,
      );
      return;
    }
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    if (nguoiDung == null) {
      return;
    }
    HoSoUngVien hoSo =
        DieuKhienXacThuc.instance.hoSoUngVienHienTai ??
        HoSoUngVien(maNguoiDung: nguoiDung.maNguoiDung);

    String tenCv = 'CV từ Hồ sơ cá nhân';
    String tenTepCv = 'Ho_so_${nguoiDung.hoTen.replaceAll(' ', '_')}.txt';
    String duongDanNoiBo = '';
    String duongDanCloud = '';

    if (_dungCvDaCo.value) {
      if (_maCvDaChon.value == null) {
        ThongBaoSnackbar.hienThi(
          context,
          'Vui lòng chọn 1 CV để ứng tuyển.',
          laLoi: true,
        );
        return;
      }
      if (_maCvDaChon.value != 'cv_tu_ho_so') {
        CvUngVien? cvChon;
        for (final CvUngVien c in _danhSachCv.value) {
          if (c.maCv == _maCvDaChon.value) {
            cvChon = c;
            break;
          }
        }
        if (cvChon == null) {
          ThongBaoSnackbar.hienThi(
            context,
            'CV đã chọn không còn tồn tại, vui lòng chọn lại.',
            laLoi: true,
          );
          return;
        }
        tenCv = KiemTraDuLieu.rutGonTenTep(cvChon.tenCv, toiDa: 200);
        tenTepCv = KiemTraDuLieu.rutGonTenTep(cvChon.tenTep, toiDa: 255);
        duongDanNoiBo = cvChon.duongDanNoiBo;
        duongDanCloud = cvChon.duongDanTaiXuong;
      }
    } else {
      KetQuaTaiTep? cvMoiTai = _cvMoiTai.value;
      if (cvMoiTai == null || !cvMoiTai.thanhCong) {
        ThongBaoSnackbar.hienThi(
          context,
          'Vui lòng chọn tệp CV mới từ thiết bị.',
          laLoi: true,
        );
        return;
      }
      tenCv = KiemTraDuLieu.rutGonTenTep(cvMoiTai.tenTep, toiDa: 200);
      tenTepCv = KiemTraDuLieu.rutGonTenTep(cvMoiTai.tenTep, toiDa: 255);
      duongDanNoiBo = cvMoiTai.duongDanNoiBo;
      duongDanCloud = cvMoiTai.duongDanTaiXuong;
    }

    setState(() => _dangNop = true);
    if (_dungCvDaCo.value && _maCvDaChon.value == 'cv_tu_ho_so') {
      KetQuaTaiTep tepHoSo = await DichVuTepVaAnh.instance.taoVaTaiTepCvPdf(
        nguoiDung: nguoiDung,
        hoSo: hoSo,
        mauCv: 'hai_cot_hien_dai',
        mauChuDaoHex: 0xFF1D4ED8,
      );
      if (tepHoSo.thanhCong) {
        tenTepCv = tepHoSo.tenTep;
        duongDanNoiBo = tepHoSo.duongDanNoiBo;
        duongDanCloud = tepHoSo.duongDanTaiXuong;
      }
    }
    if (!mounted) {
      return;
    }
    if (duongDanCloud.trim().isEmpty) {
      setState(() => _dangNop = false);
      ThongBaoSnackbar.hienThi(
        context,
        'CV này chưa được tải lên hệ thống nên nhà tuyển dụng sẽ không mở được. '
        'Hãy dùng tệp CV nhỏ hơn 650 KB, kiểm tra kết nối mạng rồi thử lại.',
        laLoi: true,
      );
      return;
    }
    String? loiLuuKho;
    KetQuaTaiTep? cvMoiTai = _cvMoiTai.value;
    if (!_dungCvDaCo.value && _luuCvMoiVaoKho.value && cvMoiTai != null) {
      CvUngVien cvLuu = CvUngVien(
        maCv: 'cv_${DateTime.now().millisecondsSinceEpoch}',
        maUngVien: nguoiDung.maNguoiDung,
        tenCv: KiemTraDuLieu.rutGonTenTep(cvMoiTai.tenTep, toiDa: 200),
        tenTep: KiemTraDuLieu.rutGonTenTep(cvMoiTai.tenTep, toiDa: 255),
        duongDanNoiBo: duongDanNoiBo,
        duongDanTaiXuong: duongDanCloud,
        kichThuocByte: cvMoiTai.kichThuocByte,
        laMacDinh: _danhSachCv.value.isEmpty,
        ngayTaiLen: DateTime.now(),
      );
      loiLuuKho = await DieuKhienXacThuc.instance.luuCvMoi(cvLuu);
    }
    DonUngTuyen donMoi = DonUngTuyen(
      maDon:
          'don_${DateTime.now().millisecondsSinceEpoch}_${nguoiDung.maNguoiDung.hashCode.abs()}',
      maViecLam: widget.viecLam.maViecLam,
      maNhaTuyenDung: widget.viecLam.maNhaTuyenDung,
      maUngVien: nguoiDung.maNguoiDung,
      tieuDeViecLam: widget.viecLam.tieuDe,
      tenCongTy: widget.viecLam.tenCongTy,
      diaDiemViecLam: widget.viecLam.diaDiem,
      mucLuongHienThi: widget.viecLam.chuoiMucLuong,
      hinhThucLamViec: widget.viecLam.hinhThucLamViec,
      tenUngVien: _hoTen.text.trim(),
      emailUngVien: _email.text.trim(),
      soDienThoaiUngVien: KiemTraDuLieu.chuanHoaSoDienThoai(_soDienThoai.text),
      anhUngVienUrl:
          nguoiDung.anhDaiDienUrl ?? hoSo.anhDaiDienUrl,
      viTriMongMuon: hoSo.viTriMongMuon,
      kyNangUngVien: hoSo.kyNang,
      kinhNghiemUngVien: hoSo.kinhNghiem,
      hocVanUngVien: hoSo.hocVan,
      mucTieuNgheNghiep: hoSo.mucTieuNgheNghiep,
      tenCv: tenCv,
      tenTepCv: tenTepCv,
      duongDanCvNoiBo: duongDanNoiBo,
      duongDanCvTaiXuong: duongDanCloud,
      thuGioiThieu: _thuGioiThieu.text.trim(),
      ngayNop: DateTime.now(),
    );

    String? loi = await DieuKhienUngTuyen.instance.nopDonUngTuyen(donMoi);
    if (!mounted) {
      return;
    }
    setState(() => _dangNop = false);
    if (loi != null) {
      ThongBaoSnackbar.hienThi(context, loi, laLoi: true);
      return;
    }
    ThongBaoSnackbar.hienThi(
      context,
      loiLuuKho == null
          ? 'Nộp hồ sơ ứng tuyển thành công.'
          : 'Đã nộp hồ sơ, nhưng chưa lưu được CV vào kho. $loiLuuKho',
      laThanhCong: loiLuuKho == null,
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nộp đơn ứng tuyển')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _khoaBieuMau,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: GiaoDienChung.mauChinhNenTheoTheme(context),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.viecLam.tieuDe,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.viecLam.tenCongTy} • ${widget.viecLam.chuoiMucLuong}',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: GiaoDienChung.mauChuPhuTheoTheme(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '1. Chọn CV ứng tuyển',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ListenableBuilder(
                        listenable: Listenable.merge([
                          _dungCvDaCo,
                          _danhSachCv,
                          _maCvDaChon,
                          _cvMoiTai,
                          _luuCvMoiVaoKho,
                          _dangTaiCv,
                        ]),
                        builder: (context, _) {
                          bool dungCvDaCo = _dungCvDaCo.value;
                          List<CvUngVien> danhSachCv = _danhSachCv.value;
                          KetQuaTaiTep? cvMoiTai = _cvMoiTai.value;
                          bool dangTaiCv = _dangTaiCv.value;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SegmentedButton<bool>(
                                segments: const [
                                  ButtonSegment(
                                    value: true,
                                    label: Text('CV đã có'),
                                    icon: Icon(Icons.folder_shared_outlined),
                                  ),
                                  ButtonSegment(
                                    value: false,
                                    label: Text('Tải CV mới'),
                                    icon: Icon(Icons.upload_file_outlined),
                                  ),
                                ],
                                selected: {dungCvDaCo},
                                onSelectionChanged: (s) =>
                                    _dungCvDaCo.value = s.first,
                              ),
                              const SizedBox(height: 14),
                              if (dungCvDaCo) ...[
                                ...danhSachCv.map(
                                  (cv) => _theLuaChonCv(
                                    ma: cv.maCv,
                                    tieuDe: cv.tenCv,
                                    moTa:
                                        '${cv.tenTep} (${cv.chuoiKichThuoc})${cv.laMacDinh ? ' • Mặc định' : ''}',
                                  ),
                                ),
                                _theLuaChonCv(
                                  ma: 'cv_tu_ho_so',
                                  tieuDe: 'CV tổng hợp từ Hồ sơ cá nhân',
                                  moTa:
                                      'Gửi đầy đủ thông tin kỹ năng, kinh nghiệm, học vấn đã điền trong hồ sơ',
                                ),
                              ] else ...[
                                OutlinedButton.icon(
                                  onPressed: dangTaiCv ? null : _chonTepCvMoi,
                                  icon: const Icon(Icons.attach_file),
                                  label: Text(
                                    dangTaiCv
                                        ? 'Đang xử lý tệp...'
                                        : (cvMoiTai?.thanhCong == true
                                              ? 'Đổi tệp CV khác'
                                              : 'Chọn tệp CV (PDF, DOC, DOCX, TXT, Ảnh)'),
                                  ),
                                ),
                                if (cvMoiTai?.thanhCong == true) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: GiaoDienChung.khungTheTheoTheme(
                                      context,
                                      mauNenThe: GiaoDienChung
                                          .mauThanhCongNenTheoTheme(context),
                                      mauVienThe:
                                          GiaoDienChung.mauThanhCongTheoTheme(
                                            context,
                                          ).withValues(alpha: 0.35),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.check_circle_outline,
                                          color: GiaoDienChung
                                              .mauThanhCongTheoTheme(context),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            cvMoiTai!.tenTep,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: GiaoDienChung
                                                  .mauThanhCongTheoTheme(
                                                    context,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  CheckboxListTile(
                                    contentPadding: EdgeInsets.zero,
                                    value: _luuCvMoiVaoKho.value,
                                    onChanged: (v) =>
                                        _luuCvMoiVaoKho.value = v ?? true,
                                    title: const Text(
                                      'Lưu CV này vào Kho CV để dùng cho lần sau',
                                      style: TextStyle(fontSize: 13.5),
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          );
                        },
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
                      const Text(
                        '2. Thông tin liên hệ',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _hoTen,
                        decoration: const InputDecoration(
                          labelText: 'Họ và tên',
                        ),
                        validator: (v) => KiemTraDuLieu.kiemTraBatBuoc(
                          v,
                          'họ tên',
                          toiDa: 120,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: KiemTraDuLieu.kiemTraEmail,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _soDienThoai,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Số điện thoại',
                        ),
                        validator: (v) => KiemTraDuLieu.kiemTraSoDienThoai(
                          v,
                          batBuoc: true,
                        ),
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
                            '3. Thư giới thiệu',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextButton(
                            onPressed: _chonMauThu,
                            child: const Text('Chọn mẫu có sẵn'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _thuGioiThieu,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText:
                              'Chia sẻ lý do bạn phù hợp với vị trí này (không bắt buộc)...',
                        ),
                        validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiDa(
                          v,
                          'Thư giới thiệu',
                          3000,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              NutChinhXuLy(
                nhan: 'Gửi hồ sơ ứng tuyển',
                dangTai: _dangNop,
                khiBam: _nopHoSo,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _theLuaChonCv({
    required String ma,
    required String tieuDe,
    required String moTa,
  }) {
    bool dangChon = _maCvDaChon.value == ma;
    return GestureDetector(
      onTap: () => _maCvDaChon.value = ma,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: dangChon
              ? GiaoDienChung.mauChinhNenTheoTheme(context)
              : GiaoDienChung.mauBeMatTheoTheme(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: dangChon
                ? GiaoDienChung.mauChinhTheoTheme(context)
                : GiaoDienChung.mauVienTheoTheme(context),
            width: dangChon ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              dangChon
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: dangChon
                  ? GiaoDienChung.mauChinhTheoTheme(context)
                  : GiaoDienChung.mauChuPhuTheoTheme(context),
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tieuDe,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    moTa,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: GiaoDienChung.mauChuPhuTheoTheme(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
