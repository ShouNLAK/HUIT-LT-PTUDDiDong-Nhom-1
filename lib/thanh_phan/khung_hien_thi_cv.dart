import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../dich_vu/dich_vu_ai_cv.dart';
import '../dich_vu/dich_vu_tep_va_anh.dart';
import '../mo_hinh/ho_so_ung_vien.dart';
import '../tien_ich/giao_dien_chung.dart';
import 'danh_sach_rut_gon.dart';
import 'khung_trong.dart';
import 'nut_bam_xu_ly.dart';

class KhungHienThiCv extends StatefulWidget {
  final String tenCv;
  final String tenTep;
  final String duongDanNoiBo;
  final String duongDanCloud;
  final String tenUngVien;
  final String email;
  final String soDienThoai;
  final List<String> viTriMongMuon;
  final List<String> kyNang;
  final String mucTieuNgheNghiep;
  final String kinhNghiem;
  final String hocVan;
  final String thuGioiThieu;
  final HoSoUngVien? hoSoDuPhong;
  final bool choPhepPhanTichAi;
  final ValueChanged<KetQuaDocCvAi>? khiNhanKetQuaAi;
  final String? nhanNutApDungAi;

  const KhungHienThiCv({
    super.key,
    required this.tenCv,
    required this.tenTep,
    this.duongDanNoiBo = '',
    this.duongDanCloud = '',
    this.tenUngVien = '',
    this.email = '',
    this.soDienThoai = '',
    this.viTriMongMuon = const [],
    this.kyNang = const [],
    this.mucTieuNgheNghiep = '',
    this.kinhNghiem = '',
    this.hocVan = '',
    this.thuGioiThieu = '',
    this.hoSoDuPhong,
    this.choPhepPhanTichAi = true,
    this.khiNhanKetQuaAi,
    this.nhanNutApDungAi,
  });

  @override
  State<KhungHienThiCv> createState() => _KhungHienThiCvState();
}

class _KhungHienThiCvState extends State<KhungHienThiCv> {
  bool _dangTai = false;
  bool _dangPhanTichAi = false;
  bool _hienBanDichDayDu = false;
  Uint8List? _bytesTep;
  TepCvCloud? _tepCloud;
  String? _vanBan;
  List<Uint8List> _trangPdf = const [];
  int _tongSoTrangPdf = 0;
  KetQuaDocCvAi? _ketQuaAi;
  String? _loiAi;

  @override
  void initState() {
    super.initState();
    _taiDuLieuCv(tuInit: true);
  }

  @override
  void didUpdateWidget(covariant KhungHienThiCv oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tenTep != widget.tenTep ||
        oldWidget.duongDanNoiBo != widget.duongDanNoiBo ||
        oldWidget.duongDanCloud != widget.duongDanCloud ||
        oldWidget.hoSoDuPhong != widget.hoSoDuPhong ||
        oldWidget.kinhNghiem != widget.kinhNghiem) {
      _ketQuaAi = null;
      _loiAi = null;
      _taiDuLieuCv();
    }
  }

  String _tenTepHieuLuc() {
    if (widget.tenTep.trim().isNotEmpty) return widget.tenTep.trim();
    if (widget.duongDanNoiBo.trim().isNotEmpty) {
      return widget.duongDanNoiBo.split(RegExp(r'[\\/]')).last;
    }
    return widget.tenCv.trim();
  }

  Future<void> _taiDuLieuCv({bool tuInit = false}) async {
    String tenTep = _tenTepHieuLuc();
    bool laPdf = DichVuTepVaAnh.laTepPdf(tenTep);
    bool laAnh = DichVuTepVaAnh.laTepAnh(tenTep);

    Uint8List? bytes;
    TepCvCloud? tepCloud;
    String? vanBan;
    List<Uint8List> trangPdf = const [];
    int tongSoTrangPdf = 0;

    bool coTepNoiBo = false;
    String pathNoiBo = widget.duongDanNoiBo.trim();
    if (pathNoiBo.isNotEmpty) {
      try {
        File tep = File(pathNoiBo);
        if (tep.existsSync()) {
          int kichThuoc = tep.lengthSync();
          if (kichThuoc > 0 && kichThuoc <= 10 * 1024 * 1024) {
            bytes = tep.readAsBytesSync();
            coTepNoiBo = bytes.isNotEmpty;
          }
        }
      } catch (_) {}
    }

    if (coTepNoiBo && bytes != null) {
      if (!laPdf && !laAnh) {
        vanBan = DichVuTepVaAnh.instance.docVanBanTuBytes(bytes, tenTep);
      }
      if (!laPdf) {
        if (!mounted) return;
        _capNhatDuLieu(
          tuInit: tuInit,
          dangTai: false,
          bytesTep: bytes,
          tepCloud: null,
          vanBan: vanBan,
          trangPdf: const [],
          tongSoTrangPdf: 0,
        );
        return;
      }
    }

    bool canTaiCloud =
        !coTepNoiBo &&
        widget.duongDanCloud.startsWith(DichVuTepVaAnh.tienToTepFirestore);
    if (canTaiCloud || (laPdf && coTepNoiBo)) {
      if (mounted && !tuInit) {
        setState(() => _dangTai = true);
      }
    } else {
      _capNhatDuLieu(
        tuInit: tuInit,
        dangTai: false,
        bytesTep: null,
        tepCloud: null,
        vanBan: null,
        trangPdf: const [],
        tongSoTrangPdf: 0,
      );
      return;
    }

    if (canTaiCloud) {
      tepCloud = await DichVuTepVaAnh.instance.taiTepCvTuCloud(
        widget.duongDanCloud,
      );
      if (tepCloud != null) {
        bytes = tepCloud.duLieuBytes;
      }
    }

    if (bytes != null && bytes.isNotEmpty) {
      if (laPdf) {
        KetQuaKetXuatPdf? kq = await DichVuTepVaAnh.instance.ketXuatTrangPdf(
          duongDanNoiBo: coTepNoiBo ? pathNoiBo : null,
          duLieuBytes: bytes,
        );
        if (kq != null) {
          trangPdf = kq.danhSachTrangAnh;
          tongSoTrangPdf = kq.tongSoTrang;
        }
      } else if (!laAnh) {
        vanBan = DichVuTepVaAnh.instance.docVanBanTuBytes(bytes, tenTep);
      }
    }

    if (!mounted) return;
    _capNhatDuLieu(
      tuInit: false,
      dangTai: false,
      bytesTep: bytes,
      tepCloud: tepCloud,
      vanBan: vanBan,
      trangPdf: trangPdf,
      tongSoTrangPdf: tongSoTrangPdf,
    );
  }

  void _capNhatDuLieu({
    required bool tuInit,
    required bool dangTai,
    required Uint8List? bytesTep,
    required TepCvCloud? tepCloud,
    required String? vanBan,
    required List<Uint8List> trangPdf,
    required int tongSoTrangPdf,
  }) {
    void gan() {
      _dangTai = dangTai;
      _bytesTep = bytesTep;
      _tepCloud = tepCloud;
      _vanBan = vanBan;
      _trangPdf = trangPdf;
      _tongSoTrangPdf = tongSoTrangPdf;
    }

    if (tuInit) {
      gan();
    } else {
      setState(gan);
    }
  }

  bool _coTepNoiBoAnToan() {
    String path = widget.duongDanNoiBo.trim();
    if (path.isEmpty) {
      return false;
    }
    try {
      return File(path).existsSync();
    } catch (_) {
      return false;
    }
  }

  Future<void> _phanTichBangAi() async {
    if (_dangPhanTichAi) return;
    HapticFeedback.lightImpact();
    setState(() {
      _dangPhanTichAi = true;
      _loiAi = null;
    });

    String thongTinDuPhong = _taoNoiDungDuPhongChoAi();
    KetQuaDocCvAi ketQua = await DichVuAiCv.instance.phanTichVaDichCv(
      tenTep: _tenTepHieuLuc(),
      duongDanNoiBo: widget.duongDanNoiBo,
      duLieuBytes: _bytesTep,
      noiDungVanBanBoSung: thongTinDuPhong,
      maKhoaCache:
          '${widget.tenTep}_${widget.duongDanNoiBo}_${widget.duongDanCloud}_${widget.tenUngVien}_${_bytesTep?.length ?? 0}',
    );
    if (!mounted) return;
    setState(() {
      _dangPhanTichAi = false;
      if (ketQua.thanhCong) {
        _ketQuaAi = ketQua;
      } else {
        _loiAi = ketQua.thongBaoLoi;
      }
    });
  }

  String _taoNoiDungDuPhongChoAi() {
    HoSoUngVien? hs = widget.hoSoDuPhong;
    String ten = widget.tenUngVien.trim();
    String viTri = (widget.viTriMongMuon.isNotEmpty
            ? widget.viTriMongMuon
            : (hs?.viTriMongMuon ?? const []))
        .join(', ');
    String kn = (widget.kyNang.isNotEmpty
            ? widget.kyNang
            : (hs?.kyNang ?? const []))
        .join(', ');
    String mucTieu = widget.mucTieuNgheNghiep.trim().isNotEmpty
        ? widget.mucTieuNgheNghiep.trim()
        : (hs?.mucTieuNgheNghiep.trim() ?? '');
    String kinhNghiem = widget.kinhNghiem.trim().isNotEmpty
        ? widget.kinhNghiem.trim()
        : (hs?.kinhNghiem.trim() ?? '');
    String hocVan = widget.hocVan.trim().isNotEmpty
        ? widget.hocVan.trim()
        : (hs?.hocVan.trim() ?? '');
    return [
      if (ten.isNotEmpty) 'Họ tên: $ten',
      if (widget.email.isNotEmpty) 'Email: ${widget.email}',
      if (widget.soDienThoai.isNotEmpty) 'SĐT: ${widget.soDienThoai}',
      if (viTri.isNotEmpty) 'Vị trí mong muốn: $viTri',
      if (kn.isNotEmpty) 'Kỹ năng: $kn',
      if (mucTieu.isNotEmpty) 'Mục tiêu: $mucTieu',
      if (kinhNghiem.isNotEmpty) 'Kinh nghiệm: $kinhNghiem',
      if (hocVan.isNotEmpty) 'Học vấn: $hocVan',
      if (widget.thuGioiThieu.trim().isNotEmpty)
        'Thư giới thiệu: ${widget.thuGioiThieu.trim()}',
    ].join('\n');
  }

  Future<void> _luuBanSaoVeMay() async {
    String? duongDan;
    if (_tepCloud != null) {
      duongDan = await DichVuTepVaAnh.instance.luuBanSaoTepTuCloud(_tepCloud!);
    } else if (_bytesTep != null) {
      duongDan = await DichVuTepVaAnh.instance.luuBanSaoTepTuCloud(
        TepCvCloud(
          maTep: 'cv_${DateTime.now().millisecondsSinceEpoch}',
          maUngVien: '',
          tenTep: _tenTepHieuLuc(),
          loaiNoiDung: '',
          duLieuBytes: _bytesTep!,
          kichThuocByte: _bytesTep!.length,
        ),
      );
    }
    if (!mounted) return;
    ThongBaoSnackbar.hienThi(
      context,
      duongDan != null
          ? 'Đã lưu tệp CV về máy: $duongDan'
          : 'Không thể lưu tệp CV về thiết bị.',
      laLoi: duongDan == null,
      laThanhCong: duongDan != null,
    );
  }

  Future<void> _moBangUngDungKhac() async {
    bool thanhCong = await DichVuTepVaAnh.instance.moTepBangUngDungKhac(
      duongDanNoiBo: widget.duongDanNoiBo,
      duLieuBytes: _bytesTep,
      tenTep: _tenTepHieuLuc(),
    );
    if (!mounted || thanhCong) return;
    ThongBaoSnackbar.hienThi(
      context,
      'Không tìm thấy ứng dụng đọc tệp ${_tenTepHieuLuc()} trên thiết bị.',
      laLoi: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    String tenTep = _tenTepHieuLuc();
    bool laAnh = DichVuTepVaAnh.laTepAnh(tenTep);
    bool laPdf = DichVuTepVaAnh.laTepPdf(tenTep);
    bool coNutMoToanManHinh =
        (laAnh && _bytesTep != null) ||
        (laPdf && _trangPdf.isNotEmpty) ||
        (_vanBan != null && _vanBan!.trim().isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_dangTai)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          )
        else ...[
          if (laAnh && _bytesTep != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ManHinhXemCvToanManHinh(
                      tenCv: widget.tenCv,
                      tenTep: tenTep,
                      duongDanNoiBo: widget.duongDanNoiBo,
                      duongDanCloud: widget.duongDanCloud,
                      tenUngVien: widget.tenUngVien,
                      email: widget.email,
                      soDienThoai: widget.soDienThoai,
                      viTriMongMuon: widget.viTriMongMuon,
                      kyNang: widget.kyNang,
                      mucTieuNgheNghiep: widget.mucTieuNgheNghiep,
                      kinhNghiem: widget.kinhNghiem,
                      hocVan: widget.hocVan,
                      thuGioiThieu: widget.thuGioiThieu,
                      hoSoDuPhong: widget.hoSoDuPhong,
                    ),
                  ),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 420),
                  child: Image.memory(
                    _bytesTep!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        _khungCvHoSoTongHop(context),
                  ),
                ),
              ),
            ),
          ] else if (laPdf && _trangPdf.isNotEmpty) ...[
            _khungXemPdfTrang(context),
          ] else if (_vanBan != null && _vanBan!.trim().isNotEmpty) ...[
            _khungXemVanBan(context, _vanBan!),
          ] else ...[
            if (_bytesTep == null &&
                widget.duongDanCloud.startsWith(
                  DichVuTepVaAnh.tienToTepFirestore,
                )) ...[
              Text(
                'Chưa mở được tệp CV gốc. Với đơn nộp từ bản cũ, ứng viên cần mở app bản mới một lần. Bên dưới là thông tin trong đơn.',
                style: TextStyle(
                  fontSize: 13,
                  color: GiaoDienChung.mauCanhBaoTheoTheme(context),
                ),
              ),
              const SizedBox(height: 8),
            ],
            _khungCvHoSoTongHop(context),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (coNutMoToanManHinh)
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ManHinhXemCvToanManHinh(
                        tenCv: widget.tenCv,
                        tenTep: tenTep,
                        duongDanNoiBo: widget.duongDanNoiBo,
                        duongDanCloud: widget.duongDanCloud,
                        tenUngVien: widget.tenUngVien,
                        email: widget.email,
                        soDienThoai: widget.soDienThoai,
                        viTriMongMuon: widget.viTriMongMuon,
                        kyNang: widget.kyNang,
                        mucTieuNgheNghiep: widget.mucTieuNgheNghiep,
                        kinhNghiem: widget.kinhNghiem,
                        hocVan: widget.hocVan,
                        thuGioiThieu: widget.thuGioiThieu,
                        hoSoDuPhong: widget.hoSoDuPhong,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.fullscreen_outlined, size: 17),
                  label: const Text('Xem toàn màn hình'),
                ),
              if (_bytesTep != null || _tepCloud != null)
                OutlinedButton.icon(
                  onPressed: _luuBanSaoVeMay,
                  icon: const Icon(Icons.download_outlined, size: 17),
                  label: const Text('Lưu về máy'),
                ),
              if (_bytesTep != null || _coTepNoiBoAnToan())
                OutlinedButton.icon(
                  onPressed: _moBangUngDungKhac,
                  icon: const Icon(Icons.open_in_new, size: 17),
                  label: const Text('Mở bằng app ngoài'),
                ),
              if (_vanBan != null && _vanBan!.trim().isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: _vanBan!));
                    if (!context.mounted) return;
                    ThongBaoSnackbar.hienThi(
                      context,
                      'Đã sao chép nội dung CV.',
                      laThanhCong: true,
                    );
                  },
                  icon: const Icon(Icons.copy_outlined, size: 17),
                  label: const Text('Sao chép CV'),
                ),
            ],
          ),
          if (DichVuAiCv.batTinhNangAiCv && widget.choPhepPhanTichAi) ...[
            const SizedBox(height: 12),
            _khungPhanTichAiGemma(context),
          ],
        ],
      ],
    );
  }

  Widget _khungPhanTichAiGemma(BuildContext context) {
    bool toi = GiaoDienChung.laCheDoToi(context);
    Color mauChinh = GiaoDienChung.mauChinhTheoTheme(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: GiaoDienChung.khungTheTheoTheme(
        context,
        mauNenThe: toi ? const Color(0xFF172033) : const Color(0xFFF0F7FF),
        mauVienThe: mauChinh.withValues(alpha: 0.35),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, size: 19, color: mauChinh),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trợ lý AI Đọc & Dịch CV (Gemma 4 31B)',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: GiaoDienChung.mauChuChinhTheoTheme(context),
                      ),
                    ),
                    Text(
                      'Nhận diện mọi ngôn ngữ (Anh, Nhật, Hàn, Trung...) và chuẩn hóa sang Tiếng Việt',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: GiaoDienChung.mauChuPhuTheoTheme(context),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Cài đặt API Key Google AI Studio',
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.vpn_key_outlined, size: 18, color: mauChinh),
                onPressed: () async {
                  bool? daLuu = await showDialog<bool>(
                    context: context,
                    builder: (_) => const _HopThoaiCaiDatKhoaAi(),
                  );
                  if (daLuu == true && context.mounted) {
                    setState(() => _loiAi = null);
                    ThongBaoSnackbar.hienThi(
                      context,
                      DichVuAiCv.dangDungKhoaTuyChinh
                          ? 'Đã cập nhật API Key Google AI Studio mới.'
                          : 'Đã khôi phục API Key mặc định.',
                      laThanhCong: true,
                    );
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _dangPhanTichAi ? null : _phanTichBangAi,
            icon: _dangPhanTichAi
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.translate_rounded, size: 18),
            label: Text(
              _dangPhanTichAi
                  ? 'Gemma 4 31B đang đọc & dịch sang Tiếng Việt...'
                  : (_ketQuaAi != null
                        ? 'Phân tích & Dịch lại sang Tiếng Việt'
                        : 'Đọc & Dịch CV sang Tiếng Việt bằng AI'),
            ),
          ),
          if (_loiAi != null) ...[
            const SizedBox(height: 8),
            Text(
              _loiAi!,
              style: TextStyle(
                fontSize: 12.5,
                color: GiaoDienChung.mauLoiTheoTheme(context),
              ),
            ),
          ],
          if (_ketQuaAi != null) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            _hienThiKetQuaAi(context, _ketQuaAi!),
          ],
        ],
      ),
    );
  }

  Widget _hienThiKetQuaAi(BuildContext context, KetQuaDocCvAi kq) {
    Color mauChinh = GiaoDienChung.mauChinhTheoTheme(context);
    Color mauPhu = GiaoDienChung.mauChuPhuTheoTheme(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            NhanTrangThai(
              nhan: 'Ngôn ngữ gốc: ${kq.ngonNguGoc}',
              mauChu: mauChinh,
              mauNen: GiaoDienChung.mauChinhNenTheoTheme(context),
            ),
            if (kq.viTriUngTuyen.isNotEmpty)
              NhanTrangThai(
                nhan: kq.viTriUngTuyen,
                mauChu: GiaoDienChung.mauThanhCongTheoTheme(context),
                mauNen: GiaoDienChung.mauThanhCongNenTheoTheme(context),
              ),
            if (kq.moHinhDaDung.isNotEmpty)
              NhanTrangThai(
                nhan: kq.moHinhDaDung,
                mauChu: mauPhu,
                mauNen: GiaoDienChung.mauNenChipTheoTheme(context),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (kq.hoTen.isNotEmpty)
          Text(
            kq.hoTen,
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
          ),
        if (kq.email.isNotEmpty ||
            kq.soDienThoai.isNotEmpty ||
            kq.diaChi.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              [
                if (kq.soDienThoai.isNotEmpty) kq.soDienThoai,
                if (kq.email.isNotEmpty) kq.email,
                if (kq.diaChi.isNotEmpty) kq.diaChi,
              ].join(' • '),
              style: TextStyle(fontSize: 12.5, color: mauPhu),
            ),
          ),
        if (kq.tomTatTiengViet.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            'TÓM TẮT (TIẾNG VIỆT)',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: mauChinh,
            ),
          ),
          const SizedBox(height: 4),
          Text(kq.tomTatTiengViet, style: const TextStyle(fontSize: 13, height: 1.4)),
        ],
        if (kq.kyNang.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            'KỸ NĂNG TRÍCH XUẤT (${kq.kyNang.length})',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: mauChinh,
            ),
          ),
          const SizedBox(height: 6),
          DanhSachNhanRutGon(
            danhSach: kq.kyNang,
            soHienThiMacDinh: 5,
            bieuTuongMacDinh: Icons.verified_outlined,
          ),
        ],
        if (kq.kinhNghiemLamViec.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            'KINH NGHIỆM LÀM VIỆC (DỊCH TIẾNG VIỆT)',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: mauChinh,
            ),
          ),
          const SizedBox(height: 6),
          ...kq.kinhNghiemLamViec.map(
            (kn) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: GiaoDienChung.khungTheTheoTheme(
                context,
                mauNenThe: GiaoDienChung.mauBeMatTheoTheme(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      if (kn.chucDanh.isNotEmpty) kn.chucDanh,
                      if (kn.congTy.isNotEmpty) kn.congTy,
                    ].join(' • '),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (kn.thoiGian.isNotEmpty)
                    Text(
                      kn.thoiGian,
                      style: TextStyle(fontSize: 11.5, color: mauPhu),
                    ),
                  if (kn.moTaTiengViet.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      kn.moTaTiengViet,
                      style: const TextStyle(fontSize: 12.5, height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
        if (kq.hocVan.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'HỌC VẤN & NGÔN NGỮ',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: mauChinh,
            ),
          ),
          const SizedBox(height: 4),
          ...kq.hocVan.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text('• $e', style: const TextStyle(fontSize: 12.5)),
            ),
          ),
          if (kq.ngoaiNgu.isNotEmpty)
            Text(
              'Ngoại ngữ: ${kq.ngoaiNgu.join(', ')}',
              style: TextStyle(fontSize: 12.5, color: mauPhu),
            ),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            OutlinedButton.icon(
              onPressed: () {
                setState(() => _hienBanDichDayDu = !_hienBanDichDayDu);
              },
              icon: Icon(
                _hienBanDichDayDu ? Icons.visibility_off : Icons.article_outlined,
                size: 16,
              ),
              label: Text(
                _hienBanDichDayDu
                    ? 'Ẩn bản dịch đầy đủ'
                    : 'Xem bản dịch đầy đủ',
              ),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: kq.taoVanBanDichTongHop()),
                );
                if (!context.mounted) return;
                ThongBaoSnackbar.hienThi(
                  context,
                  'Đã sao chép bản dịch CV tiếng Việt.',
                  laThanhCong: true,
                );
              },
              icon: const Icon(Icons.copy_all_outlined, size: 16),
              label: const Text('Chép bản dịch'),
            ),
            if (widget.khiNhanKetQuaAi != null)
              FilledButton.icon(
                onPressed: () => widget.khiNhanKetQuaAi!(kq),
                icon: const Icon(Icons.check_circle_outline, size: 16),
                label: Text(widget.nhanNutApDungAi ?? 'Điền vào Hồ sơ'),
              ),
          ],
        ),
        if (_hienBanDichDayDu) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: GiaoDienChung.khungTheTheoTheme(
              context,
              mauNenThe: GiaoDienChung.mauBeMatTheoTheme(context),
            ),
            child: SelectableText(
              kq.taoVanBanDichTongHop(),
              style: const TextStyle(fontSize: 12.5, height: 1.45),
            ),
          ),
        ],
      ],
    );
  }

  Widget _khungXemPdfTrang(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: GiaoDienChung.khungTheTheoTheme(
        context,
        mauNenThe: GiaoDienChung.mauBeMatPhuTheoTheme(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.picture_as_pdf,
                size: 18,
                color: GiaoDienChung.mauLoiTheoTheme(context),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Xem trước PDF ($_tongSoTrangPdf trang)',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'Chạm để phóng to',
                style: TextStyle(
                  fontSize: 11.5,
                  color: GiaoDienChung.mauChuPhuTheoTheme(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 420),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _trangPdf.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: 10),
              itemBuilder: (context, index) => GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ManHinhXemCvToanManHinh(
                      tenCv: widget.tenCv,
                      tenTep: _tenTepHieuLuc(),
                      duongDanNoiBo: widget.duongDanNoiBo,
                      duongDanCloud: widget.duongDanCloud,
                      tenUngVien: widget.tenUngVien,
                      email: widget.email,
                      soDienThoai: widget.soDienThoai,
                      viTriMongMuon: widget.viTriMongMuon,
                      kyNang: widget.kyNang,
                      mucTieuNgheNghiep: widget.mucTieuNgheNghiep,
                      kinhNghiem: widget.kinhNghiem,
                      hocVan: widget.hocVan,
                      thuGioiThieu: widget.thuGioiThieu,
                      hoSoDuPhong: widget.hoSoDuPhong,
                    ),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(color: Colors.white),
                    child: Image.memory(
                      _trangPdf[index],
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _khungXemVanBan(BuildContext context, String vanBan) {
    bool toi = GiaoDienChung.laCheDoToi(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: GiaoDienChung.khungTheTheoTheme(
        context,
        mauNenThe: toi ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 360),
        child: SingleChildScrollView(
          child: SelectableText(
            vanBan,
            style: const TextStyle(fontSize: 13, height: 1.48),
          ),
        ),
      ),
    );
  }

  Widget _khungCvHoSoTongHop(BuildContext context) {
    HoSoUngVien? hs = widget.hoSoDuPhong;
    String hoTen = widget.tenUngVien.trim().isNotEmpty
        ? widget.tenUngVien.trim()
        : 'Ứng viên JobConnect';
    List<String> viTri = widget.viTriMongMuon.isNotEmpty
        ? widget.viTriMongMuon
        : (hs?.viTriMongMuon ?? const []);
    List<String> kyNang = widget.kyNang.isNotEmpty
        ? widget.kyNang
        : (hs?.kyNang ?? const []);
    String mucTieu = widget.mucTieuNgheNghiep.trim().isNotEmpty
        ? widget.mucTieuNgheNghiep.trim()
        : (hs?.mucTieuNgheNghiep.trim() ?? '');
    String kinhNghiem = widget.kinhNghiem.trim().isNotEmpty
        ? widget.kinhNghiem.trim()
        : (hs?.kinhNghiem.trim() ?? '');
    String hocVan = widget.hocVan.trim().isNotEmpty
        ? widget.hocVan.trim()
        : (hs?.hocVan.trim() ?? '');
    String khuVuc = hs?.diaDiemMongMuon ?? '';
    String sdt = widget.soDienThoai.trim().isNotEmpty
        ? widget.soDienThoai.trim()
        : (hs?.soDienThoai ?? '');

    Color mauChinh = GiaoDienChung.mauChinhTheoTheme(context);
    bool toi = GiaoDienChung.laCheDoToi(context);

    return Container(
      decoration: GiaoDienChung.khungTheTheoTheme(
        context,
        mauNenThe: toi ? const Color(0xFF111827) : Colors.white,
        mauVienThe: mauChinh.withValues(alpha: 0.25),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              gradient: GiaoDienChung.gradientChinh,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hoTen.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                if (viTri.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      viTri.join(' • '),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.email.isNotEmpty)
                  Text('Email: ${widget.email}', style: const TextStyle(fontSize: 12.5)),
                if (sdt.isNotEmpty)
                  Text('Điện thoại: $sdt', style: const TextStyle(fontSize: 12.5)),
                if (khuVuc.isNotEmpty)
                  Text('Khu vực: $khuVuc', style: const TextStyle(fontSize: 12.5)),
                const Divider(height: 18),
                _mucTomTat(
                  context,
                  'MỤC TIÊU NGHỀ NGHIỆP',
                  mucTieu.isEmpty ? 'Chưa cập nhật' : mucTieu,
                ),
                _mucTomTat(
                  context,
                  'KỸ NĂNG CHUYÊN MÔN',
                  kyNang.isEmpty ? 'Chưa cập nhật' : kyNang.join(', '),
                ),
                _mucTomTat(
                  context,
                  'KINH NGHIỆM LÀM VIỆC',
                  kinhNghiem.isEmpty ? 'Chưa cập nhật' : kinhNghiem,
                ),
                _mucTomTat(
                  context,
                  'HỌC VẤN & CHỨNG CHỈ',
                  hocVan.isEmpty ? 'Chưa cập nhật' : hocVan,
                ),
                if (widget.thuGioiThieu.trim().isNotEmpty)
                  _mucTomTat(
                    context,
                    'THƯ GIỚI THIỆU',
                    widget.thuGioiThieu.trim(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mucTomTat(BuildContext context, String tieuDe, String noiDung) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tieuDe,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: GiaoDienChung.mauChinhTheoTheme(context),
            ),
          ),
          const SizedBox(height: 3),
          Text(noiDung, style: const TextStyle(fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }
}

class ManHinhXemCvToanManHinh extends StatefulWidget {
  final String tenCv;
  final String tenTep;
  final String duongDanNoiBo;
  final String duongDanCloud;
  final String tenUngVien;
  final String email;
  final String soDienThoai;
  final List<String> viTriMongMuon;
  final List<String> kyNang;
  final String mucTieuNgheNghiep;
  final String kinhNghiem;
  final String hocVan;
  final String thuGioiThieu;
  final HoSoUngVien? hoSoDuPhong;

  const ManHinhXemCvToanManHinh({
    super.key,
    required this.tenCv,
    required this.tenTep,
    this.duongDanNoiBo = '',
    this.duongDanCloud = '',
    this.tenUngVien = '',
    this.email = '',
    this.soDienThoai = '',
    this.viTriMongMuon = const [],
    this.kyNang = const [],
    this.mucTieuNgheNghiep = '',
    this.kinhNghiem = '',
    this.hocVan = '',
    this.thuGioiThieu = '',
    this.hoSoDuPhong,
  });

  @override
  State<ManHinhXemCvToanManHinh> createState() =>
      _ManHinhXemCvToanManHinhState();
}

class _ManHinhXemCvToanManHinhState extends State<ManHinhXemCvToanManHinh> {
  bool _dangTai = true;
  Uint8List? _bytes;
  List<Uint8List> _trangPdf = const [];
  String? _vanBan;

  @override
  void initState() {
    super.initState();
    _tai();
  }

  Future<void> _tai() async {
    String ten = widget.tenTep.trim().isNotEmpty
        ? widget.tenTep.trim()
        : widget.tenCv;
    Uint8List? bytes;
    if (widget.duongDanNoiBo.trim().isNotEmpty) {
      try {
        File f = File(widget.duongDanNoiBo.trim());
        if (f.existsSync()) {
          bytes = f.readAsBytesSync();
        }
      } catch (_) {}
    }
    if ((bytes == null || bytes.isEmpty) &&
        widget.duongDanCloud.startsWith(DichVuTepVaAnh.tienToTepFirestore)) {
      TepCvCloud? tc = await DichVuTepVaAnh.instance.taiTepCvTuCloud(
        widget.duongDanCloud,
      );
      bytes = tc?.duLieuBytes;
    }

    List<Uint8List> pdf = const [];
    String? vanBan;
    if (bytes != null && bytes.isNotEmpty) {
      if (DichVuTepVaAnh.laTepPdf(ten)) {
        KetQuaKetXuatPdf? kq = await DichVuTepVaAnh.instance.ketXuatTrangPdf(
          duongDanNoiBo: widget.duongDanNoiBo,
          duLieuBytes: bytes,
          soTrangToiDa: 15,
          chieuRongToiDa: 1400,
        );
        pdf = kq?.danhSachTrangAnh ?? const [];
      } else if (!DichVuTepVaAnh.laTepAnh(ten)) {
        vanBan = DichVuTepVaAnh.instance.docVanBanTuBytes(bytes, ten);
      }
    }
    if (!mounted) return;
    setState(() {
      _bytes = bytes;
      _trangPdf = pdf;
      _vanBan = vanBan;
      _dangTai = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    String ten = widget.tenTep.trim().isNotEmpty
        ? widget.tenTep.trim()
        : widget.tenCv;
    bool laAnh = DichVuTepVaAnh.laTepAnh(ten);

    return Scaffold(
      appBar: AppBar(title: Text(widget.tenCv)),
      body: _dangTai
          ? const Center(child: CircularProgressIndicator())
          : _trangPdf.isNotEmpty
          ? InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: _trangPdf.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, i) => Container(
                  color: Colors.white,
                  child: Image.memory(_trangPdf[i], fit: BoxFit.fitWidth),
                ),
              ),
            )
          : laAnh && _bytes != null
          ? InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: Center(child: Image.memory(_bytes!)),
            )
          : _vanBan != null && _vanBan!.trim().isNotEmpty
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                _vanBan!,
                style: const TextStyle(fontSize: 13.5, height: 1.5),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: KhungHienThiCv(
                tenCv: widget.tenCv,
                tenTep: widget.tenTep,
                duongDanNoiBo: widget.duongDanNoiBo,
                duongDanCloud: widget.duongDanCloud,
                tenUngVien: widget.tenUngVien,
                email: widget.email,
                soDienThoai: widget.soDienThoai,
                viTriMongMuon: widget.viTriMongMuon,
                kyNang: widget.kyNang,
                mucTieuNgheNghiep: widget.mucTieuNgheNghiep,
                kinhNghiem: widget.kinhNghiem,
                hocVan: widget.hocVan,
                thuGioiThieu: widget.thuGioiThieu,
                hoSoDuPhong: widget.hoSoDuPhong,
              ),
            ),
    );
  }
}

Future<bool> hienThiHopThoaiCaiDatKhoaAi(BuildContext context) async {
  bool? daLuu = await showDialog<bool>(
    context: context,
    builder: (_) => const _HopThoaiCaiDatKhoaAi(),
  );
  return daLuu == true;
}

class _HopThoaiCaiDatKhoaAi extends StatefulWidget {
  const _HopThoaiCaiDatKhoaAi();

  @override
  State<_HopThoaiCaiDatKhoaAi> createState() => _HopThoaiCaiDatKhoaAiState();
}

class _HopThoaiCaiDatKhoaAiState extends State<_HopThoaiCaiDatKhoaAi> {
  late final TextEditingController _khoaCtrl;

  @override
  void initState() {
    super.initState();
    _khoaCtrl = TextEditingController(
      text: DichVuAiCv.dangDungKhoaTuyChinh ? DichVuAiCv.khoaHienTai : '',
    );
  }

  @override
  void dispose() {
    _khoaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('API Key Google AI Studio'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chưa có khóa mặc định trong bản build (hoặc gặp lỗi 429/403)? Hãy dán khóa Google AI Studio để đọc & điền CV ngay. Khóa chỉ lưu tạm trong bộ nhớ phiên chạy, không lưu lên máy chủ.',
            style: TextStyle(fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _khoaCtrl,
            decoration: const InputDecoration(
              labelText: 'API Key mới (AQ... hoặc AIza...)',
              hintText: 'Dán API Key Google AI Studio...',
              isDense: true,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () {
            DichVuAiCv.datKhoaApi(_khoaCtrl.text);
            Navigator.pop(context, true);
          },
          child: const Text('Lưu cấu hình'),
        ),
      ],
    );
  }
}
