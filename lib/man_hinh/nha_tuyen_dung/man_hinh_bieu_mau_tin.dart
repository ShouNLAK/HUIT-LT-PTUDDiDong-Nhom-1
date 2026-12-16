import 'package:flutter/material.dart';
import '../../dich_vu/dich_vu_ban_do.dart';
import '../../dieu_khien/dieu_khien_viec_lam.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/ho_so_cong_ty.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../nghiep_vu/quy_tac_tuyen_dung.dart';
import '../../thanh_phan/chon_tinh_thanh_sheet.dart';
import '../../thanh_phan/danh_sach_rut_gon.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../thanh_phan/the_viec_lam.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/hang_so.dart';
import '../../tien_ich/kiem_tra_du_lieu.dart';
import '../chung/man_hinh_ban_do.dart';

class ManHinhBieuMauViecLam extends StatefulWidget {
  final ViecLam? viecCanSua;
  final bool laNhanBan;

  const ManHinhBieuMauViecLam({
    super.key,
    this.viecCanSua,
    this.laNhanBan = false,
  });

  @override
  State<ManHinhBieuMauViecLam> createState() => _ManHinhBieuMauViecLamState();
}

class _ManHinhBieuMauViecLamState extends State<ManHinhBieuMauViecLam> {
  final GlobalKey<FormState> _khoaBieuMau = GlobalKey<FormState>();
  late final TextEditingController _tieuDe;
  late final TextEditingController _tenCongTy;
  late final TextEditingController _diaChiCuThe;
  late final TextEditingController _soLuongTuyen;
  late final TextEditingController _luongMin;
  late final TextEditingController _luongMax;
  late final TextEditingController _moTa;
  late final TextEditingController _yeuCau;
  late final TextEditingController _phucLoi;

  late String _diaDiem;
  late String _nganhNghe;
  late String _hinhThuc;
  late String _capBac;
  late DateTime _hanNop;
  late List<String> _kyNangYeuCau;
  late double _viDo;
  late double _kinhDo;
  bool _dangLuu = false;

  bool get _laCapNhat => widget.viecCanSua != null && !widget.laNhanBan;

  int get _soDaTuyen => _laCapNhat ? widget.viecCanSua!.soLuongDaTuyen : 0;

  @override
  void initState() {
    super.initState();
    ViecLam? cu = widget.viecCanSua;
    HoSoCongTy? congTy = DieuKhienXacThuc.instance.hoSoCongTyHienTai;
    String tenCtyMacDinh = cu?.tenCongTy ??
        ((congTy != null && congTy.tenCongTy.isNotEmpty)
            ? congTy.tenCongTy
            : (DieuKhienXacThuc.instance.nguoiDungHienTai?.hoTen ?? ''));

    _tieuDe = TextEditingController(
      text: cu == null
          ? ''
          : (widget.laNhanBan ? '${cu.tieuDe} (Bản sao)' : cu.tieuDe),
    );
    _tenCongTy = TextEditingController(text: tenCtyMacDinh);
    _diaChiCuThe = TextEditingController(
      text: cu?.diaChiCuThe ?? (congTy?.diaChi ?? ''),
    );
    _soLuongTuyen = TextEditingController(
      text: cu == null
          ? '1'
          : (cu.soLuongTuyen > 0 ? '${cu.soLuongTuyen}' : ''),
    );
    _luongMin = TextEditingController(
      text: cu != null ? DinhDang.dinhDangSoGon(cu.luongToiThieu) : '12',
    );
    _luongMax = TextEditingController(
      text: cu != null ? DinhDang.dinhDangSoGon(cu.luongToiDa) : '20',
    );
    _moTa = TextEditingController(text: cu?.moTa ?? '');
    _yeuCau = TextEditingController(text: cu?.yeuCau ?? '');
    _phucLoi = TextEditingController(text: cu?.phucLoi ?? '');

    _diaDiem = DuLieuHangSo.chuanHoaGiaTriDanhMuc(
      cu?.diaDiem ?? '',
      DuLieuHangSo.danhSachDiaDiemDangTin,
      macDinh: 'TP. Hồ Chí Minh',
    );
    _nganhNghe = DuLieuHangSo.chuanHoaGiaTriDanhMuc(
      cu?.nganhNghe ?? congTy?.linhVuc ?? '',
      _nganhNgheDangTin,
      macDinh: 'Công nghệ thông tin',
    );
    _hinhThuc = DuLieuHangSo.chuanHoaGiaTriDanhMuc(
      cu?.hinhThucLamViec ?? '',
      _hinhThucDangTin,
      macDinh: 'Toàn thời gian',
    );
    _capBac = DuLieuHangSo.chuanHoaGiaTriDanhMuc(
      cu?.capBac ?? '',
      _capBacDangTin,
      macDinh: 'Nhân viên',
    );

    DateTime macDinhHan = DateTime.now().add(const Duration(days: 30));
    _hanNop = (cu != null && !cu.daHetHan) ? cu.hanNop : macDinhHan;
    _kyNangYeuCau = List<String>.from(cu?.kyNangYeuCau ?? []);
    _viDo = cu?.viDo ?? (congTy?.viDo ?? DuLieuHangSo.viDoMacDinh);
    _kinhDo = cu?.kinhDo ?? (congTy?.kinhDo ?? DuLieuHangSo.kinhDoMacDinh);
  }

  List<String> get _nganhNgheDangTin => DuLieuHangSo.danhSachNganhNghe
      .where((e) => !DinhDang.laTatCa(e))
      .toList();

  List<String> get _hinhThucDangTin => DuLieuHangSo.danhSachHinhThucLamViec
      .where((e) => !DinhDang.laTatCa(e))
      .toList();

  List<String> get _capBacDangTin => DuLieuHangSo.danhSachCapBac
      .where((e) => !DinhDang.laTatCa(e))
      .toList();

  @override
  void dispose() {
    _tieuDe.dispose();
    _tenCongTy.dispose();
    _diaChiCuThe.dispose();
    _soLuongTuyen.dispose();
    _luongMin.dispose();
    _luongMax.dispose();
    _moTa.dispose();
    _yeuCau.dispose();
    _phucLoi.dispose();
    super.dispose();
  }

  Future<void> _chonHanNop() async {
    DateTime homNay = DateTime.now();
    DateTime dauHomNay = DateTime(homNay.year, homNay.month, homNay.day);
    DateTime cuoiHan = dauHomNay.add(const Duration(days: 365));
    DateTime ngayBanDau = _hanNop.isBefore(dauHomNay)
        ? dauHomNay
        : (_hanNop.isAfter(cuoiHan) ? cuoiHan : _hanNop);
    DateTime? ngayChon = await showDatePicker(
      context: context,
      initialDate: ngayBanDau,
      firstDate: dauHomNay,
      lastDate: cuoiHan,
    );
    if (ngayChon != null && mounted) {
      setState(() => _hanNop = ngayChon);
    }
  }

  Future<void> _chonViTriBanDo() async {
    KetQuaViTriBanDo? ketQua = await ChuyenTrang.moManHinh<KetQuaViTriBanDo>(
      context,
      ManHinhChonViTriBanDo(
        viDoBanDau: _viDo,
        kinhDoBanDau: _kinhDo,
        diaChiBanDau: _diaChiCuThe.text,
      ),
    );
    if (ketQua != null && mounted) {
      setState(() {
        _viDo = ketQua.toaDo.latitude;
        _kinhDo = ketQua.toaDo.longitude;
        if (ketQua.diaChi.trim().isNotEmpty) {
          _diaChiCuThe.text = ketQua.diaChi.trim();
        }
        if (ketQua.tinhThanhGoiY != null &&
            _diaDiem != 'Làm từ xa' &&
            DuLieuHangSo.danhSachDiaDiemDangTin.contains(
              ketQua.tinhThanhGoiY,
            )) {
          _diaDiem = ketQua.tinhThanhGoiY!;
        }
      });
      ThongBaoSnackbar.hienThi(
        context,
        'Đã lấy địa chỉ và tọa độ từ OpenStreetMap',
      );
    }
  }

  Future<void> _luuTin() async {
    if (!_khoaBieuMau.currentState!.validate() || _dangLuu) {
      return;
    }
    String? loiLuong = KiemTraDuLieu.kiemTraKhoangLuong(
      _luongMin.text,
      _luongMax.text,
    );
    if (loiLuong != null) {
      ThongBaoSnackbar.hienThi(context, loiLuong, laLoi: true);
      return;
    }
    String? loiHanNop = KiemTraDuLieu.kiemTraHanNop(_hanNop);
    if (!_laCapNhat && loiHanNop != null) {
      ThongBaoSnackbar.hienThi(context, loiHanNop, laLoi: true);
      return;
    }
    if (_kyNangYeuCau.length > 30) {
      ThongBaoSnackbar.hienThi(
        context,
        'Chọn tối đa 30 kỹ năng yêu cầu cho mỗi tin.',
        laLoi: true,
      );
      return;
    }
    double? luongToiThieu = KiemTraDuLieu.phanTichSoHopLe(_luongMin.text);
    double? luongToiDa = KiemTraDuLieu.phanTichSoHopLe(_luongMax.text);
    if (luongToiThieu == null || luongToiDa == null) {
      ThongBaoSnackbar.hienThi(
        context,
        'Mức lương không hợp lệ.',
        laLoi: true,
      );
      return;
    }

    String maNtd =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    if (maNtd.isEmpty) {
      ThongBaoSnackbar.hienThi(
        context,
        'Phiên đăng nhập không hợp lệ.',
        laLoi: true,
      );
      return;
    }
    HoSoCongTy? congTy = DieuKhienXacThuc.instance.hoSoCongTyHienTai;
    setState(() => _dangLuu = true);

    String maViec = _laCapNhat
        ? widget.viecCanSua!.maViecLam
        : 'viec_${DateTime.now().millisecondsSinceEpoch}_${maNtd.hashCode.abs()}';

    ViecLam tin = ViecLam(
      maViecLam: maViec,
      maNhaTuyenDung: maNtd,
      tieuDe: _tieuDe.text.trim(),
      tenCongTy: _tenCongTy.text.trim(),
      diaDiem: _diaDiem,
      diaChiCuThe: _diaChiCuThe.text.trim(),
      nganhNghe: _nganhNghe,
      capBac: _capBac,
      hinhThucLamViec: _hinhThuc,
      luongToiThieu: luongToiThieu,
      luongToiDa: luongToiDa,
      moTa: _moTa.text.trim(),
      yeuCau: _yeuCau.text.trim(),
      phucLoi: _phucLoi.text.trim(),
      kyNangYeuCau: _kyNangYeuCau,
      hanNop: _hanNop,
      ngayTao: _laCapNhat ? widget.viecCanSua!.ngayTao : DateTime.now(),
      trangThai: _laCapNhat
          ? widget.viecCanSua!.trangThai
          : TrangThaiViecLam.dangMo,
      soLuongUngVien: _laCapNhat ? widget.viecCanSua!.soLuongUngVien : 0,
      soLuongTuyen: int.parse(_soLuongTuyen.text.trim()),
      soLuongDaTuyen: _soDaTuyen,
      viDo: _viDo,
      kinhDo: _kinhDo,
      logoCongTyUrl: congTy?.logoUrl ?? '',
    );

    String? loi = await DieuKhienViecLam.instance.luuViecLam(tin);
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
      _laCapNhat
          ? 'Đã cập nhật tin tuyển dụng.'
          : 'Đã đăng tin tuyển dụng mới.',
      laThanhCong: true,
    );
    Navigator.pop(context, tin);
  }

  void _xemTruocTin() {
    double luongMin =
        KiemTraDuLieu.phanTichSoHopLe(_luongMin.text) ?? 0;
    double luongMax =
        KiemTraDuLieu.phanTichSoHopLe(_luongMax.text) ?? luongMin;
    HoSoCongTy? congTy = DieuKhienXacThuc.instance.hoSoCongTyHienTai;
    String maNtd =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? 'preview';

    ViecLam tinXemTruoc = ViecLam(
      maViecLam: widget.viecCanSua?.maViecLam ?? 'preview_tin',
      maNhaTuyenDung: maNtd,
      tieuDe: _tieuDe.text.trim().isEmpty
          ? 'Tiêu đề vị trí tuyển dụng (Xem trước)'
          : _tieuDe.text.trim(),
      tenCongTy: _tenCongTy.text.trim().isEmpty
          ? 'Tên công ty của bạn'
          : _tenCongTy.text.trim(),
      diaDiem: _diaDiem,
      diaChiCuThe: _diaChiCuThe.text.trim(),
      nganhNghe: _nganhNghe,
      capBac: _capBac,
      hinhThucLamViec: _hinhThuc,
      luongToiThieu: luongMin,
      luongToiDa: luongMax < luongMin ? luongMin : luongMax,
      moTa: _moTa.text.trim(),
      yeuCau: _yeuCau.text.trim(),
      phucLoi: _phucLoi.text.trim(),
      kyNangYeuCau: _kyNangYeuCau,
      hanNop: _hanNop,
      ngayTao: DateTime.now(),
      trangThai: TrangThaiViecLam.dangMo,
      soLuongUngVien: widget.viecCanSua?.soLuongUngVien ?? 0,
      soLuongTuyen: int.tryParse(_soLuongTuyen.text.trim()) ?? 0,
      soLuongDaTuyen: _soDaTuyen,
      viDo: _viDo,
      kinhDo: _kinhDo,
      logoCongTyUrl: congTy?.logoUrl ?? '',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Xem trước hiển thị trên Khám phá',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TheViecLam(
                viecLam: tinXemTruoc,
                khiBamVao: () {},
              ),
              const SizedBox(height: 8),
              Text(
                'Ngành nghề: ${tinXemTruoc.nganhNghe} • Cấp bậc: ${tinXemTruoc.capBac}',
                style: TextStyle(
                  fontSize: 13,
                  color: GiaoDienChung.mauChuPhuTheoTheme(context),
                ),
              ),
              if (tinXemTruoc.diaChiCuThe.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Địa chỉ: ${tinXemTruoc.diaChiCuThe}',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
              if (tinXemTruoc.moTa.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Mô tả tóm tắt:',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  tinXemTruoc.moTa,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _laCapNhat ? 'Sửa tin tuyển dụng' : 'Đăng tin tuyển dụng mới',
        ),
        actions: [
          IconButton(
            tooltip: 'Xem trước tin tuyển dụng',
            onPressed: _xemTruocTin,
            icon: const Icon(Icons.visibility_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _khoaBieuMau,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _tieuDe,
                    decoration: const InputDecoration(
                      labelText: 'Tiêu đề vị trí tuyển dụng',
                      hintText: 'Vd: Lập trình viên Flutter (Mid/Junior)',
                    ),
                    validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiThieu(
                      v,
                      'tiêu đề',
                      4,
                      toiDa: 200,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _tenCongTy,
                    decoration: const InputDecoration(labelText: 'Tên công ty'),
                    validator: (v) => KiemTraDuLieu.kiemTraBatBuoc(
                      v,
                      'tên công ty',
                      toiDa: 200,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ChonTinhThanhTruong(
                    nhan: 'Khu vực làm việc (34 tỉnh/thành)',
                    giaTri: _diaDiem,
                    khiChon: (v) {
                      List<double> toaDoMoi =
                          DuLieuHangSo.layToaDoMacDinhTheoDiaDiem(v);
                      setState(() {
                        _diaDiem = v;
                        _viDo = toaDoMoi[0];
                        _kinhDo = toaDoMoi[1];
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _nganhNghe,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Ngành nghề'),
                    items: _nganhNgheDangTin
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(e, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(
                      () => _nganhNghe = v ?? 'Công nghệ thông tin',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _hinhThuc,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Hình thức',
                          ),
                          items: _hinhThucDangTin
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(
                                    e,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(
                            () => _hinhThuc = v ?? 'Toàn thời gian',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _capBac,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Cấp bậc',
                          ),
                          items: _capBacDangTin
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(
                                    e,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _capBac = v ?? 'Nhân viên'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _luongMin,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Lương tối thiểu (tr)',
                          ),
                          validator: (v) =>
                              KiemTraDuLieu.kiemTraMucLuong(v, batBuoc: true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _luongMax,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Lương tối đa (tr)',
                          ),
                          validator: (v) =>
                              KiemTraDuLieu.kiemTraMucLuong(v, batBuoc: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _soLuongTuyen,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Số lượng cần tuyển',
                      helperText: _soDaTuyen > 0
                          ? 'Đã có $_soDaTuyen người nhận việc'
                          : 'Đủ người nhận việc thì tin tự ngừng nhận hồ sơ',
                    ),
                    validator: (v) => QuyTacTuyenDung.kiemTraSoLuongTuyen(
                      v,
                      daTuyen: _soDaTuyen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _diaChiCuThe,
                    decoration: InputDecoration(
                      labelText: 'Địa chỉ làm việc cụ thể',
                      hintText: 'Chạm "Ghim bản đồ" để tự điền từ OpenStreetMap',
                      helperText:
                          'Tọa độ đã ghim: ${_viDo.toStringAsFixed(4)}, ${_kinhDo.toStringAsFixed(4)}',
                    ),
                    validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiDa(
                      v,
                      'Địa chỉ làm việc',
                      300,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: _chonHanNop,
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Hạn: ${DinhDang.dinhDangNgay(_hanNop)}',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          onPressed: _chonViTriBanDo,
                          icon: const Icon(
                            Icons.location_on_outlined,
                            size: 17,
                          ),
                          label: const Text(
                            'Ghim bản đồ',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DanhSachChonRutGon(
                    tieuDe: 'Kỹ năng yêu cầu',
                    danhSachGoiY: DuLieuHangSo.kyNangGoiY,
                    danhSachDaChon: _kyNangYeuCau,
                    khiThayDoi: (ds) => setState(() {
                      _kyNangYeuCau
                        ..clear()
                        ..addAll(ds);
                    }),
                    soHienThiKhiThuGon: 6,
                    goiYNhanThem: 'Thêm kỹ năng yêu cầu...',
                    goiYTimKiem: 'Tìm kỹ năng chuyên môn...',
                    nhanDonVi: 'kỹ năng',
                    toiDaMuc: 30,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _moTa,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Mô tả công việc',
                    ),
                    validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiThieu(
                      v,
                      'mô tả',
                      10,
                      toiDa: 5000,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _yeuCau,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Yêu cầu ứng viên',
                    ),
                    validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiThieu(
                      v,
                      'yêu cầu',
                      10,
                      toiDa: 5000,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phucLoi,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Quyền lợi & Phúc lợi',
                    ),
                    validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiDa(
                      v,
                      'Quyền lợi & Phúc lợi',
                      3000,
                    ),
                  ),
                  const SizedBox(height: 20),
                  NutPhu(
                    nhan: 'Xem trước hiển thị tin',
                    bieuTuong: Icons.visibility_outlined,
                    khiBam: _xemTruocTin,
                  ),
                  const SizedBox(height: 10),
                  NutChinhXuLy(
                    nhan: _laCapNhat ? 'Lưu thay đổi' : 'Đăng tin tuyển dụng',
                    dangTai: _dangLuu,
                    khiBam: _luuTin,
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
