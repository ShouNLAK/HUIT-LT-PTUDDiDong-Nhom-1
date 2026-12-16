import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../dich_vu/dich_vu_tep_va_anh.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/cv_ung_vien.dart';
import '../../mo_hinh/ho_so_ung_vien.dart';
import '../../mo_hinh/nguoi_dung.dart';
import '../../thanh_phan/khung_hien_thi_cv.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/kiem_tra_du_lieu.dart';

class _ThongTinMauCv {
  final String ma;
  final String ten;
  final String moTa;
  final IconData bieuTuong;

  const _ThongTinMauCv({
    required this.ma,
    required this.ten,
    required this.moTa,
    required this.bieuTuong,
  });
}

class _LuaChonMauSac {
  final String ten;
  final Color mau;

  const _LuaChonMauSac(this.ten, this.mau);
}

class ManHinhTaoXemCv extends StatefulWidget {
  const ManHinhTaoXemCv({super.key});

  @override
  State<ManHinhTaoXemCv> createState() => _ManHinhTaoXemCvState();
}

class _ManHinhTaoXemCvState extends State<ManHinhTaoXemCv> {
  static const List<_ThongTinMauCv> _cacMauCv = [
    _ThongTinMauCv(
      ma: 'hai_cot_hien_dai',
      ten: '2 cột Hiện đại',
      moTa: 'Cân đối thanh lịch, nổi bật kỹ năng & học vấn ở cột phụ',
      bieuTuong: Icons.view_sidebar_outlined,
    ),
    _ThongTinMauCv(
      ma: 'sang_tao_hai_sac',
      ten: 'Sáng tạo Hai sắc',
      moTa: 'Cột màu chủ đạo ấn tượng cho Marketing, Sales & Thiết kế',
      bieuTuong: Icons.palette_outlined,
    ),
    _ThongTinMauCv(
      ma: 'cong_nghe_noi_bat',
      ten: 'Công nghệ (IT)',
      moTa: 'Header tối chuyên sâu, làm nổi bật Tech Stack & Dự án',
      bieuTuong: Icons.code_rounded,
    ),
    _ThongTinMauCv(
      ma: 'chuyen_nghiep_lanh_dao',
      ten: 'Quản lý Chuyên sâu',
      moTa: 'Phong cách Executive thanh gọn cho vị trí Senior/Lead',
      bieuTuong: Icons.workspace_premium_outlined,
    ),
    _ThongTinMauCv(
      ma: 'toi_gian_ats',
      ten: 'Chuẩn ATS 1 cột',
      moTa: 'Bố cục văn bản chuẩn quốc tế tối ưu hệ thống lọc CV',
      bieuTuong: Icons.article_outlined,
    ),
    _ThongTinMauCv(
      ma: 'sinh_vien_tre_trung',
      ten: 'Tài năng trẻ',
      moTa: 'Nhấn mạnh Học vấn, Chứng chỉ & Mục tiêu phát triển',
      bieuTuong: Icons.school_outlined,
    ),
  ];

  static const List<_LuaChonMauSac> _bangMauCv = [
    _LuaChonMauSac('Xanh Cobalt', Color(0xFF1D4ED8)),
    _LuaChonMauSac('Xanh Ngọc', Color(0xFF0F766E)),
    _LuaChonMauSac('Xám Slate', Color(0xFF334155)),
    _LuaChonMauSac('Tím Sáng tạo', Color(0xFF6D28D9)),
    _LuaChonMauSac('Đỏ San hô', Color(0xFFBE123C)),
  ];

  bool _dangXuatTep = false;
  String? _duongDanDaXuat;
  String? _tenTepDaXuat;
  final ValueNotifier<String> _mauDangChon = ValueNotifier('hai_cot_hien_dai');
  final ValueNotifier<Color> _mauChuDao = ValueNotifier(_bangMauCv.first.mau);
  late final TextEditingController _chucDanhCtrl;
  late final TextEditingController _ngonNguCtrl;
  late final TextEditingController _nguoiThamChieuCtrl;

  @override
  void initState() {
    super.initState();
    HoSoUngVien? hoSo = DieuKhienXacThuc.instance.hoSoUngVienHienTai;
    _chucDanhCtrl = TextEditingController(
      text: (hoSo != null && hoSo.viTriMongMuon.isNotEmpty)
          ? hoSo.viTriMongMuon.first
          : '',
    );
    _ngonNguCtrl = TextEditingController(
      text: 'Tiếng Việt (Bản ngữ) • Tiếng Anh (Giao tiếp tốt)',
    );
    _nguoiThamChieuCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _mauDangChon.dispose();
    _mauChuDao.dispose();
    _chucDanhCtrl.dispose();
    _ngonNguCtrl.dispose();
    _nguoiThamChieuCtrl.dispose();
    super.dispose();
  }

  String _taoVanBanCv(NguoiDung? nguoiDung, HoSoUngVien hoSo) {
    if (nguoiDung != null) {
      return DichVuTepVaAnh.instance.taoNoiDungCvVanBan(nguoiDung, hoSo);
    }
    return '''
HỒ SƠ ỨNG VIÊN (CV) - JOBCONNECT
Họ và tên: ${nguoiDung?.hoTen ?? ''}
Vị trí mong muốn: ${hoSo.chuoiViTriMongMuon}
Kỹ năng: ${hoSo.kyNang.join(', ')}
Kinh nghiệm: ${hoSo.kinhNghiem}
Học vấn: ${hoSo.hocVan}
''';
  }

  Future<void> _saoChepCv(NguoiDung? nguoiDung, HoSoUngVien hoSo) async {
    await Clipboard.setData(
      ClipboardData(text: _taoVanBanCv(nguoiDung, hoSo)),
    );
    if (!mounted) return;
    ThongBaoSnackbar.hienThi(
      context,
      'Đã sao chép toàn bộ nội dung CV vào bộ nhớ tạm.',
      laThanhCong: true,
    );
  }

  Future<void> _xuatVaLuuVaoKho({
    required bool luuVaoKho,
    bool dangPdf = true,
  }) async {
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    if (nguoiDung == null || _dangXuatTep) {
      return;
    }
    HoSoUngVien hoSo =
        DieuKhienXacThuc.instance.hoSoUngVienHienTai ??
        HoSoUngVien(maNguoiDung: nguoiDung.maNguoiDung);

    setState(() => _dangXuatTep = true);
    try {
      KetQuaTaiTep ketQua;
      if (dangPdf) {
        ketQua = await DichVuTepVaAnh.instance.taoVaTaiTepCvPdf(
          nguoiDung: nguoiDung,
          hoSo: hoSo,
          mauCv: _mauDangChon.value,
          mauChuDaoHex: _mauChuDao.value.toARGB32(),
          chucDanhTuyChon: _chucDanhCtrl.text.trim(),
          ngonNgu: _ngonNguCtrl.text.trim(),
          nguoiThamChieu: _nguoiThamChieuCtrl.text.trim(),
          dongBoCloud: luuVaoKho,
        );
      } else {
        String duongDanTxt = await DichVuTepVaAnh.instance.xuatHoSoCvRaTep(
          nguoiDung,
          hoSo,
        );
        int kichThuocTxt = File(duongDanTxt).lengthSync();
        ketQua = KetQuaTaiTep(
          thanhCong: true,
          tenTep: 'CV_HoSo_${nguoiDung.hoTen.trim()}.txt',
          duongDanNoiBo: duongDanTxt,
          kichThuocByte: kichThuocTxt,
        );
      }

      if (!ketQua.thanhCong) {
        if (mounted) {
          setState(() => _dangXuatTep = false);
          ThongBaoSnackbar.hienThi(
            context,
            ketQua.thongBaoLoi.isNotEmpty
                ? ketQua.thongBaoLoi
                : 'Không thể xuất CV.',
            laLoi: true,
          );
        }
        return;
      }

      String? loiLuuKho;
      if (luuVaoKho) {
        String tenMau = _cacMauCv
            .firstWhere(
              (m) => m.ma == _mauDangChon.value,
              orElse: () => _cacMauCv.first,
            )
            .ten;
        List<CvUngVien> hienCo = await DieuKhienXacThuc.instance.layDanhSachCv(
          nguoiDung.maNguoiDung,
        );
        loiLuuKho = await DieuKhienXacThuc.instance.luuCvMoi(
          CvUngVien(
            maCv: 'cv_${DateTime.now().millisecondsSinceEpoch}',
            maUngVien: nguoiDung.maNguoiDung,
            tenCv: KiemTraDuLieu.rutGonTenTep(
              'CV $tenMau - ${nguoiDung.hoTen.trim()}',
              toiDa: 200,
            ),
            tenTep: KiemTraDuLieu.rutGonTenTep(ketQua.tenTep, toiDa: 255),
            duongDanNoiBo: ketQua.duongDanNoiBo,
            duongDanTaiXuong: ketQua.duongDanTaiXuong,
            kichThuocByte: ketQua.kichThuocByte,
            laMacDinh: hienCo.isEmpty,
            ngayTaiLen: DateTime.now(),
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _dangXuatTep = false;
        _duongDanDaXuat = ketQua.duongDanNoiBo;
        _tenTepDaXuat = ketQua.tenTep;
      });
      if (loiLuuKho != null) {
        ThongBaoSnackbar.hienThi(
          context,
          'Đã tạo tệp PDF trên máy nhưng chưa lưu được vào Kho CV. $loiLuuKho',
          laLoi: true,
        );
        return;
      }
      if (luuVaoKho && ketQua.canhBaoCloud.isNotEmpty) {
        ThongBaoSnackbar.hienThi(context, ketQua.canhBaoCloud);
        return;
      }
      ThongBaoSnackbar.hienThi(
        context,
        luuVaoKho
            ? 'Đã xuất CV PDF và lưu vào Kho CV của bạn.'
            : (dangPdf
                  ? 'Đã xuất tệp CV PDF chuẩn A4 thành công.'
                  : 'Đã xuất tệp CV (.txt) thành công.'),
        laThanhCong: true,
      );
    } catch (loi) {
      if (mounted) {
        setState(() => _dangXuatTep = false);
        ThongBaoSnackbar.hienThi(context, 'Lỗi xuất CV: $loi', laLoi: true);
      }
    }
  }

  void _moXemTruocPdfDaXuat(NguoiDung? nguoiDung, HoSoUngVien hoSo) {
    String? duongDan = _duongDanDaXuat;
    if (duongDan == null || !File(duongDan).existsSync()) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ManHinhXemCvToanManHinh(
          tenCv: _tenTepDaXuat ?? 'CV PDF vừa xuất',
          tenTep: _tenTepDaXuat ?? 'cv.pdf',
          duongDanNoiBo: duongDan,
          tenUngVien: nguoiDung?.hoTen ?? '',
          email: nguoiDung?.email ?? '',
          soDienThoai: hoSo.soDienThoai,
          viTriMongMuon: hoSo.viTriMongMuon,
          kyNang: hoSo.kyNang,
          mucTieuNgheNghiep: hoSo.mucTieuNgheNghiep,
          kinhNghiem: hoSo.kinhNghiem,
          hocVan: hoSo.hocVan,
          hoSoDuPhong: hoSo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    HoSoUngVien hoSo =
        DieuKhienXacThuc.instance.hoSoUngVienHienTai ??
        HoSoUngVien(maNguoiDung: nguoiDung?.maNguoiDung ?? '');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mẫu CV cá nhân'),
        actions: [
          IconButton(
            tooltip: 'Sao chép CV dạng văn bản',
            onPressed: () => _saoChepCv(nguoiDung, hoSo),
            icon: const Icon(Icons.copy_all_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Chọn phong cách thiết kế CV (6 mẫu)',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<String>(
            valueListenable: _mauDangChon,
            builder: (context, mauDangChon, _) => SizedBox(
              height: 82,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _cacMauCv.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  _ThongTinMauCv mau = _cacMauCv[index];
                  bool chon = mauDangChon == mau.ma;
                  Color chinh = GiaoDienChung.mauChinhTheoTheme(context);
                  return SizedBox(
                    width: 158,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _mauDangChon.value = mau.ma;
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(10),
                        decoration: GiaoDienChung.khungTheTheoTheme(
                          context,
                          mauNenThe: chon
                              ? GiaoDienChung.mauChinhNenTheoTheme(context)
                              : GiaoDienChung.mauBeMatTheoTheme(context),
                          mauVienThe: chon
                              ? chinh
                              : GiaoDienChung.mauVienTheoTheme(context),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  mau.bieuTuong,
                                  size: 17,
                                  color: chon
                                      ? chinh
                                      : GiaoDienChung.mauChuPhuTheoTheme(
                                          context,
                                        ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    mau.ten,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: chon
                                          ? chinh
                                          : GiaoDienChung.mauChuChinhTheoTheme(
                                              context,
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              mau.moTa,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                color: GiaoDienChung.mauChuPhuTheoTheme(
                                  context,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder<Color>(
            valueListenable: _mauChuDao,
            builder: (context, mauHienTai, _) => Row(
              children: [
                const Text(
                  'Bảng màu CV:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 10),
                ..._bangMauCv.map((item) {
                  bool chon = mauHienTai.toARGB32() == item.mau.toARGB32();
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _mauChuDao.value = item.mau;
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: item.mau,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: chon ? Colors.white : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: chon
                            ? [
                                BoxShadow(
                                  color: item.mau.withValues(alpha: 0.55),
                                  blurRadius: 6,
                                ),
                              ]
                            : null,
                      ),
                      child: chon
                          ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ExpansionTile(
              title: const Text(
                'Tùy chỉnh thông tin bổ sung trên CV PDF',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'Chức danh hiển thị, ngoại ngữ, người tham chiếu',
                style: TextStyle(
                  fontSize: 11.5,
                  color: GiaoDienChung.mauChuPhuTheoTheme(context),
                ),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              children: [
                TextField(
                  controller: _chucDanhCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Chức danh tiêu đề trên CV',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _ngonNguCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Ngôn ngữ sử dụng',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _nguoiThamChieuCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Người tham chiếu (tùy chọn)',
                    hintText: 'Vd: Trần Minh Đức - Trưởng phòng Kinh doanh',
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: Listenable.merge([
              _mauDangChon,
              _mauChuDao,
              _chucDanhCtrl,
              _ngonNguCtrl,
              _nguoiThamChieuCtrl,
            ]),
            builder: (context, _) => _xayDungBanXemTruocCv(
              context,
              nguoiDung: nguoiDung,
              hoSo: hoSo,
              mauCv: _mauDangChon.value,
              mauChuDao: _mauChuDao.value,
            ),
          ),
          if (_duongDanDaXuat != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: GiaoDienChung.khungTheTheoTheme(
                context,
                mauNenThe: GiaoDienChung.mauThanhCongNenTheoTheme(context),
                mauVienThe: GiaoDienChung.mauThanhCongTheoTheme(
                  context,
                ).withValues(alpha: 0.35),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Đã xuất thành công:\n$_duongDanDaXuat',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: GiaoDienChung.mauThanhCongTheoTheme(context),
                    ),
                  ),
                  if (_duongDanDaXuat!.toLowerCase().endsWith('.pdf')) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () =>
                              _moXemTruocPdfDaXuat(nguoiDung, hoSo),
                          icon: const Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 16,
                          ),
                          label: const Text('Mở xem tệp PDF'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            bool ok = await DichVuTepVaAnh.instance
                                .moTepBangUngDungKhac(
                                  duongDanNoiBo: _duongDanDaXuat,
                                  tenTep: _tenTepDaXuat ?? 'cv.pdf',
                                );
                            if (!ok && context.mounted) {
                              ThongBaoSnackbar.hienThi(
                                context,
                                'Không tìm thấy ứng dụng đọc PDF trên thiết bị.',
                                laLoi: true,
                              );
                            }
                          },
                          icon: const Icon(Icons.open_in_new, size: 16),
                          label: const Text('Mở bằng app ngoài'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          NutChinhXuLy(
            nhan: 'Xuất PDF & Lưu vào Kho CV',
            dangTai: _dangXuatTep,
            khiBam: () => _xuatVaLuuVaoKho(luuVaoKho: true, dangPdf: true),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: NutPhu(
                  nhan: 'Tải PDF về máy',
                  bieuTuong: Icons.picture_as_pdf_outlined,
                  khiBam: _dangXuatTep
                      ? null
                      : () =>
                            _xuatVaLuuVaoKho(luuVaoKho: false, dangPdf: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NutPhu(
                  nhan: 'Xuất (.txt)',
                  bieuTuong: Icons.description_outlined,
                  khiBam: _dangXuatTep
                      ? null
                      : () =>
                            _xuatVaLuuVaoKho(luuVaoKho: false, dangPdf: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _xayDungBanXemTruocCv(
    BuildContext context, {
    required NguoiDung? nguoiDung,
    required HoSoUngVien hoSo,
    required String mauCv,
    required Color mauChuDao,
  }) {
    String hoTen = (nguoiDung?.hoTen ?? '').trim().isEmpty
        ? 'Ứng viên JobConnect'
        : nguoiDung!.hoTen.trim();
    String chucDanh = _chucDanhCtrl.text.trim().isNotEmpty
        ? _chucDanhCtrl.text.trim()
        : (hoSo.viTriMongMuon.isNotEmpty
              ? hoSo.viTriMongMuon.first
              : 'Ứng viên chuyên nghiệp');
    String email = nguoiDung?.email ?? '';
    String sdt = hoSo.soDienThoai.isEmpty ? 'Chưa cập nhật' : hoSo.soDienThoai;
    String khuVuc = hoSo.diaDiemMongMuon;

    if (mauCv == 'hai_cot_hien_dai' || mauCv == 'sang_tao_hai_sac') {
      bool cotMauDam = mauCv == 'sang_tao_hai_sac';
      Color nenNhat = Color.lerp(mauChuDao, Colors.white, 0.87)!;
      Color nenCotTrai = cotMauDam
          ? mauChuDao
          : Color.lerp(mauChuDao, Colors.white, 0.89)!;
      Color chuCotTrai = cotMauDam ? Colors.white : const Color(0xFF1E293B);
      Color tieuDeCotTrai = cotMauDam ? Colors.white : mauChuDao;

      return Card(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        child: DefaultTextStyle(
          style: const TextStyle(color: Color(0xFF1E293B), fontSize: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: nenNhat,
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                child: Row(
                  children: [
                    AnhDaiDienWidget(
                      ten: hoTen,
                      duongDanUrl: nguoiDung?.anhDaiDienUrl,
                      duongDanNoiBo: nguoiDung?.anhDaiDienNoiBo,
                      banKinh: 30,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hoTen.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            chucDanh,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: mauChuDao,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 4,
                      child: Container(
                        margin: cotMauDam
                            ? EdgeInsets.zero
                            : const EdgeInsets.fromLTRB(10, 10, 4, 10),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: nenCotTrai,
                          borderRadius: cotMauDam
                              ? BorderRadius.zero
                              : BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'LIÊN HỆ',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: tieuDeCotTrai,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'SĐT: $sdt',
                              style: TextStyle(fontSize: 11, color: chuCotTrai),
                            ),
                            if (email.isNotEmpty)
                              Text(
                                'Email: $email',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.8,
                                  color: chuCotTrai,
                                ),
                              ),
                            Text(
                              'Khu vực: $khuVuc',
                              style: TextStyle(fontSize: 11, color: chuCotTrai),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'HỌC VẤN',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: tieuDeCotTrai,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hoSo.hocVan.trim().isEmpty
                                  ? 'Chưa cập nhật'
                                  : hoSo.hocVan.trim(),
                              style: TextStyle(
                                fontSize: 11,
                                color: chuCotTrai,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'KỸ NĂNG',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: tieuDeCotTrai,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (hoSo.kyNang.isEmpty)
                              Text(
                                'Chưa cập nhật',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: chuCotTrai,
                                ),
                              )
                            else
                              ...hoSo.kyNang
                                  .take(8)
                                  .map(
                                    (k) => Padding(
                                      padding: const EdgeInsets.only(bottom: 2),
                                      child: Text(
                                        '• $k',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: chuCotTrai,
                                        ),
                                      ),
                                    ),
                                  ),
                            if (_ngonNguCtrl.text.trim().isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Text(
                                'NGÔN NGỮ',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: tieuDeCotTrai,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _ngonNguCtrl.text.trim(),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: chuCotTrai,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _mucCvNenTrang(
                              'GIỚI THIỆU & MỤC TIÊU',
                              hoSo.mucTieuNgheNghiep,
                              mauChuDao,
                            ),
                            _mucCvNenTrang(
                              'KINH NGHIỆM LÀM VIỆC',
                              hoSo.kinhNghiem,
                              mauChuDao,
                            ),
                            _mucCvNenTrang(
                              'VỊ TRÍ MỤC TIÊU',
                              hoSo.chuoiViTriMongMuon,
                              mauChuDao,
                            ),
                            if (_nguoiThamChieuCtrl.text.trim().isNotEmpty)
                              _mucCvNenTrang(
                                'NGƯỜI THAM CHIẾU',
                                _nguoiThamChieuCtrl.text.trim(),
                                mauChuDao,
                              ),
                          ],
                        ),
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

    bool headerToi = mauCv == 'cong_nghe_noi_bat';
    bool vienTrai = mauCv == 'chuyen_nghiep_lanh_dao';
    bool theBo = mauCv == 'sinh_vien_tre_trung';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: headerToi
                  ? const Color(0xFF0F172A)
                  : (theBo
                        ? Color.lerp(mauChuDao, Colors.white, 0.88)
                        : null),
              border: vienTrai
                  ? Border(left: BorderSide(color: mauChuDao, width: 5))
                  : (headerToi
                        ? Border(
                            bottom: BorderSide(color: mauChuDao, width: 3.5),
                          )
                        : null),
            ),
            child: Row(
              children: [
                if (mauCv != 'toi_gian_ats') ...[
                  AnhDaiDienWidget(
                    ten: hoTen,
                    duongDanUrl: nguoiDung?.anhDaiDienUrl,
                    duongDanNoiBo: nguoiDung?.anhDaiDienNoiBo,
                    banKinh: 28,
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hoTen.toUpperCase(),
                        style: TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w800,
                          color: headerToi
                              ? Colors.white
                              : (theBo ? const Color(0xFF0F172A) : mauChuDao),
                          letterSpacing: mauCv == 'toi_gian_ats' ? 0.8 : 0.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        chucDanh,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: headerToi
                              ? const Color(0xFF93C5FD)
                              : (theBo ? mauChuDao : GiaoDienChung.mauChuPhuTheoTheme(context)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Email: $email'),
                Text('Điện thoại: $sdt'),
                Text('Khu vực: $khuVuc'),
                if (hoSo.luongKyVong > 0)
                  Text(
                    'Mức lương kỳ vọng: ${DinhDang.dinhDangSoGon(hoSo.luongKyVong)} triệu/tháng',
                  ),
                const Divider(height: 20),
                if (mauCv == 'sinh_vien_tre_trung')
                  _mucCv('HỌC VẤN & CHỨNG CHỈ', hoSo.hocVan, mauChuDao),
                _mucCv(
                  'MỤC TIÊU NGHỀ NGHIỆP',
                  hoSo.mucTieuNgheNghiep,
                  mauChuDao,
                ),
                _mucCv(
                  'KỸ NĂNG CHUYÊN MÔN',
                  hoSo.kyNang.isEmpty ? '' : hoSo.kyNang.join(' • '),
                  mauChuDao,
                ),
                _mucCv('KINH NGHIỆM LÀM VIỆC', hoSo.kinhNghiem, mauChuDao),
                if (mauCv != 'sinh_vien_tre_trung')
                  _mucCv('HỌC VẤN & CHỨNG CHỈ', hoSo.hocVan, mauChuDao),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mucCvNenTrang(String tieuDe, String noiDung, Color mauTieuDe) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tieuDe,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
              letterSpacing: 0.4,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 3, bottom: 5),
            height: 1,
            color: mauTieuDe.withValues(alpha: 0.35),
          ),
          Text(
            noiDung.trim().isEmpty ? 'Chưa cập nhật' : noiDung.trim(),
            style: const TextStyle(
              fontSize: 12.2,
              color: Color(0xFF334155),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mucCv(String tieuDe, String noiDung, Color mauTieuDe) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tieuDe,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: mauTieuDe,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            noiDung.trim().isEmpty ? 'Chưa cập nhật' : noiDung,
            style: const TextStyle(fontSize: 13.5, height: 1.45),
          ),
        ],
      ),
    );
  }
}
