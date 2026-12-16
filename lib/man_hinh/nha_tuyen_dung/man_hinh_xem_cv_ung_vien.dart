import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../dieu_khien/dieu_khien_ung_tuyen.dart';
import '../../dieu_khien/dieu_khien_viec_lam.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/don_ung_tuyen.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../nghiep_vu/quy_tac_tuyen_dung.dart';
import '../../thanh_phan/danh_sach_rut_gon.dart';
import '../../thanh_phan/hieu_ung_xuat_hien.dart';
import '../../thanh_phan/khung_hien_thi_cv.dart';
import '../../thanh_phan/khung_trao_doi_don.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/kiem_tra_du_lieu.dart';

class ManHinhXemCvUngVien extends StatefulWidget {
  final DonUngTuyen donUngTuyen;

  const ManHinhXemCvUngVien({super.key, required this.donUngTuyen});

  @override
  State<ManHinhXemCvUngVien> createState() => _ManHinhXemCvUngVienState();
}

class _ManHinhXemCvUngVienState extends State<ManHinhXemCvUngVien> {
  late DonUngTuyen _donHienTai;
  final TextEditingController _ghiChuController = TextEditingController();
  bool _dangTaiGhiChu = false;
  bool _loiTaiGhiChu = false;
  ViecLam? _viec;
  StreamSubscription<List<ViecLam>>? _ngheTin;
  bool _dangXuLy = false;
  bool _dangLuuDanhGia = false;
  late final ValueNotifier<double> _diemChuyenMon;
  late final ValueNotifier<double> _diemKinhNghiem;
  late final ValueNotifier<double> _diemThaiDo;

  @override
  void initState() {
    super.initState();
    _donHienTai = widget.donUngTuyen;
    _diemChuyenMon = ValueNotifier(widget.donUngTuyen.diemChuyenMon);
    _diemKinhNghiem = ValueNotifier(widget.donUngTuyen.diemKinhNghiem);
    _diemThaiDo = ValueNotifier(widget.donUngTuyen.diemThaiDo);
    _ngheTin = DieuKhienViecLam.instance
        .luongViecTheoNhaTuyenDung(widget.donUngTuyen.maNhaTuyenDung)
        .listen((danhSach) {
          for (ViecLam viec in danhSach) {
            if (viec.maViecLam == widget.donUngTuyen.maViecLam && mounted) {
              setState(() => _viec = viec);
            }
          }
        }, onError: (_) {});
    _taiGhiChuNoiBo();
  }

  Future<void> _taiGhiChuNoiBo() async {
    setState(() {
      _dangTaiGhiChu = true;
      _loiTaiGhiChu = false;
    });
    String? ghiChu;
    try {
      ghiChu = await DieuKhienUngTuyen.instance.layGhiChuNoiBo(
        widget.donUngTuyen.maDon,
      );
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _dangTaiGhiChu = false;
      _loiTaiGhiChu = ghiChu == null;
      if (ghiChu != null) {
        _ghiChuController.text = ghiChu;
      }
    });
  }

  Future<void> _saoChepLienHe(String nhan, String giaTri) async {
    if (giaTri.trim().isEmpty) return;
    await Clipboard.setData(ClipboardData(text: giaTri.trim()));
    if (!mounted) return;
    ThongBaoSnackbar.hienThi(context, 'Đã sao chép $nhan: $giaTri');
  }

  Future<void> _luuDanhGiaSao(DonUngTuyen don) async {
    if (_dangLuuDanhGia) return;
    HapticFeedback.lightImpact();
    setState(() => _dangLuuDanhGia = true);
    String? loi = await DieuKhienUngTuyen.instance.capNhatDanhGiaUngVien(
      don: don,
      diemChuyenMon: _diemChuyenMon.value,
      diemKinhNghiem: _diemKinhNghiem.value,
      diemThaiDo: _diemThaiDo.value,
    );
    if (!mounted) return;
    setState(() {
      _dangLuuDanhGia = false;
      if (loi == null) {
        _donHienTai = don.copyWith(
          diemChuyenMon: _diemChuyenMon.value,
          diemKinhNghiem: _diemKinhNghiem.value,
          diemThaiDo: _diemThaiDo.value,
        );
      }
    });
    ThongBaoSnackbar.hienThi(
      context,
      loi ?? 'Đã lưu phiếu đánh giá ứng viên.',
      laLoi: loi != null,
      laThanhCong: loi == null,
    );
  }

  @override
  void dispose() {
    _ngheTin?.cancel();
    _ghiChuController.dispose();
    _diemChuyenMon.dispose();
    _diemKinhNghiem.dispose();
    _diemThaiDo.dispose();
    super.dispose();
  }

  Future<void> _ghiKetQuaPhongVan(
    DonUngTuyen don,
    KetQuaPhongVan ketQua,
  ) async {
    if (_dangXuLy) {
      return;
    }
    String? loi = QuyTacTuyenDung.kiemTraGhiKetQua(don, DateTime.now());
    if (loi == null) {
      setState(() => _dangXuLy = true);
      loi = await DieuKhienUngTuyen.instance.ghiKetQuaPhongVan(don, ketQua);
      if (!mounted) {
        return;
      }
      setState(() {
        _dangXuLy = false;
        if (loi == null) {
          _donHienTai = don.copyWith(ketQuaPhongVan: ketQua);
        }
      });
    }
    ThongBaoSnackbar.hienThi(
      context,
      loi ?? 'Đã ghi kết quả: ${ketQua.tenHienThi}.',
      laLoi: loi != null,
      laThanhCong: loi == null,
    );
  }

  Future<void> _luuGhiChu() async {
    if (_ghiChuController.text.trim().length > 2000) {
      ThongBaoSnackbar.hienThi(
        context,
        'Ghi chú không vượt quá 2000 ký tự.',
        laLoi: true,
      );
      return;
    }
    setState(() => _dangXuLy = true);
    String? loi = await DieuKhienUngTuyen.instance.luuGhiChuNoiBo(
      maDon: _donHienTai.maDon,
      ghiChu: _ghiChuController.text,
    );
    if (!mounted) {
      return;
    }
    setState(() => _dangXuLy = false);
    ThongBaoSnackbar.hienThi(
      context,
      loi ?? 'Đã lưu ghi chú nội bộ.',
      laLoi: loi != null,
      laThanhCong: loi == null,
    );
  }

  Future<void> _moHopThoaiMoiPhongVan() async {
    _KetQuaMoiPhongVan? ketQua = await showDialog<_KetQuaMoiPhongVan>(
      context: context,
      builder: (_) => _HopThoaiMoiPhongVan(don: _donHienTai),
    );
    if (ketQua != null && mounted) {
      await _capNhatTrangThai(
        TrangThaiDon.phongVan,
        ngayPhongVan: ketQua.thoiGian,
        hinhThucPhongVan: ketQua.hinhThuc,
        diaDiemPhongVan: ketQua.diaDiem,
        ghiChu: ketQua.ghiChu,
      );
    }
  }

  Future<void> _xacNhanKetQua(
    TrangThaiDon trangThaiMoi, {
    String? canhBao,
  }) async {
    String? ghiChu = await showDialog<String>(
      context: context,
      builder: (_) => _HopThoaiXacNhanKetQua(
        tenUngVien: _donHienTai.tenUngVien,
        trungTuyen: trangThaiMoi == TrangThaiDon.trungTuyen,
        canhBao: canhBao,
      ),
    );
    if (ghiChu != null && mounted) {
      await _capNhatTrangThai(trangThaiMoi, ghiChu: ghiChu);
    }
  }

  Future<void> _capNhatTrangThai(
    TrangThaiDon trangThaiMoi, {
    DateTime? ngayPhongVan,
    String hinhThucPhongVan = '',
    String diaDiemPhongVan = '',
    String ghiChu = '',
  }) async {
    if (_dangXuLy) {
      return;
    }
    setState(() => _dangXuLy = true);
    String? loi = await DieuKhienUngTuyen.instance.capNhatTrangThaiDon(
      don: _donHienTai,
      trangThaiMoi: trangThaiMoi,
      ngayPhongVan: ngayPhongVan,
      hinhThucPhongVan: hinhThucPhongVan,
      diaDiemPhongVan: diaDiemPhongVan,
      ghiChuNhaTuyenDung: ghiChu,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _dangXuLy = false;
      if (loi == null) {
        _donHienTai = _donHienTai.copyWith(
          trangThai: trangThaiMoi,
          ngayPhongVan: ngayPhongVan,
          hinhThucPhongVan: hinhThucPhongVan,
          diaDiemPhongVan: diaDiemPhongVan,
          ghiChuNhaTuyenDung: ghiChu,
          ketQuaPhongVan: trangThaiMoi == TrangThaiDon.phongVan
              ? KetQuaPhongVan.chuaGhi
              : null,
        );
      }
    });
    ThongBaoSnackbar.hienThi(
      context,
      loi ?? 'Đã cập nhật trạng thái hồ sơ và thông báo cho ứng viên.',
      laLoi: loi != null,
      laThanhCong: loi == null,
    );
  }

  @override
  Widget build(BuildContext context) {
    String maNtd =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    String tenNtd =
        DieuKhienXacThuc.instance.hoSoCongTyHienTai?.tenCongTy ??
        DieuKhienXacThuc.instance.nguoiDungHienTai?.hoTen ??
        _donHienTai.tenCongTy;

    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ & CV ứng viên')),
      body: StreamBuilder<List<DonUngTuyen>>(
        initialData: DieuKhienUngTuyen.instance.donCuaNhaTuyenDungDaTai(maNtd),
        stream: DieuKhienUngTuyen.instance.luongDonCuaNhaTuyenDung(maNtd),
        builder: (context, donSnap) {
          List<DonUngTuyen> tatCaDon = donSnap.data ?? const [];
          DonUngTuyen don = _donHienTai;
          for (DonUngTuyen item in tatCaDon) {
            if (item.maDon == _donHienTai.maDon) {
              don = _donHienTai = item;
              break;
            }
          }
          List<DonUngTuyen> donKhacCungUv =
              DieuKhienUngTuyen.timDonKhacCuaCungUngVien(
                tatCaDon.any((e) => e.maDon == don.maDon)
                    ? tatCaDon
                    : [don, ...tatCaDon],
              )[don.maDon] ??
              const [];
          List<String> viTri = don.viTriMongMuon;
          List<String> kyNang = don.kyNangUngVien;
          String kinhNghiem = don.kinhNghiemUngVien;
          String hocVan = don.hocVanUngVien;
          String mucTieu = don.mucTieuNgheNghiep;
          String? loiMoiNhanViec = _viec == null
              ? QuyTacTuyenDung.kiemTraDonDuocMoi(don)
              : QuyTacTuyenDung.kiemTraMoiNhanViec(don, _viec);
          int soDangCho = tatCaDon
              .where(
                (d) =>
                    d.maViecLam == don.maViecLam &&
                    d.maDon != don.maDon &&
                    d.trangThai == TrangThaiDon.trungTuyen,
              )
              .length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              HieuUngXuatHien(
                chiSo: 0,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnhDaiDienWidget(
                              ten: don.tenUngVien,
                              duongDanUrl: don.anhUngVienUrl,
                              banKinh: 28,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    don.tenUngVien,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Ứng tuyển: ${don.tieuDeViecLam}',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: GiaoDienChung.mauChinhTheoTheme(
                                        context,
                                      ),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  taoNhanTrangThaiDon(don.trangThai, context),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () => _saoChepLienHe('email', don.emailUngVien),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.email_outlined,
                                  size: 16,
                                  color: GiaoDienChung.mauChinhTheoTheme(
                                    context,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text('Email: ${don.emailUngVien}'),
                                ),
                                Icon(
                                  Icons.copy_outlined,
                                  size: 15,
                                  color: GiaoDienChung.mauChinhTheoTheme(
                                    context,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _saoChepLienHe(
                            'số điện thoại',
                            don.soDienThoaiUngVien,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.phone_outlined,
                                  size: 16,
                                  color: GiaoDienChung.mauChinhTheoTheme(
                                    context,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Số điện thoại: ${don.soDienThoaiUngVien}',
                                  ),
                                ),
                                Icon(
                                  Icons.copy_outlined,
                                  size: 15,
                                  color: GiaoDienChung.mauChinhTheoTheme(
                                    context,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ngày nộp đơn: ${DinhDang.dinhDangNgayGio(don.ngayNop)}',
                          style: TextStyle(
                            fontSize: 13,
                            color: GiaoDienChung.mauChuPhuTheoTheme(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (don.ngayPhongVan != null) ...[
                const SizedBox(height: 14),
                Card(
                  color: GiaoDienChung.mauCanhBaoNenTheoTheme(context),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Lịch phỏng vấn đã gửi',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: GiaoDienChung.mauCanhBaoTheoTheme(
                                    context,
                                  ),
                                ),
                              ),
                            ),
                            NhanTrangThai(
                              nhan: don.phanHoiPhongVan.tenHienThi,
                              mauChu: don.phanHoiPhongVan ==
                                      PhanHoiPhongVan.xacNhanThamGia
                                  ? GiaoDienChung.mauThanhCongTheoTheme(context)
                                  : GiaoDienChung.mauCanhBaoTheoTheme(context),
                              mauNen: don.phanHoiPhongVan ==
                                      PhanHoiPhongVan.xacNhanThamGia
                                  ? GiaoDienChung.mauThanhCongNenTheoTheme(
                                      context,
                                    )
                                  : GiaoDienChung.mauCanhBaoNenTheoTheme(
                                      context,
                                    ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Thời gian: ${DinhDang.dinhDangNgayGio(don.ngayPhongVan)}',
                        ),
                        if (don.hinhThucPhongVan.isNotEmpty)
                          Text('Hình thức: ${don.hinhThucPhongVan}'),
                        if (don.diaDiemPhongVan.isNotEmpty)
                          Text('Địa điểm: ${don.diaDiemPhongVan}'),
                        if (don.phanHoiPhongVan ==
                                PhanHoiPhongVan.deXuatDoiLich &&
                            don.deXuatNgayPhongVan != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Ứng viên đề xuất dời sang: ${DinhDang.dinhDangNgayGio(don.deXuatNgayPhongVan)}${don.ghiChuPhanHoiPhongVan.isNotEmpty ? '\nLý do: ${don.ghiChuPhanHoiPhongVan}' : ''}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        if (don.trangThai == TrangThaiDon.phongVan ||
                            don.ketQuaPhongVan != KetQuaPhongVan.chuaGhi) ...[
                          const SizedBox(height: 6),
                          Text('Kết quả: ${don.ketQuaPhongVan.tenHienThi}'),
                        ],
                        if (don.trangThai == TrangThaiDon.phongVan) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              for (KetQuaPhongVan ketQua in const [
                                KetQuaPhongVan.vangMat,
                                KetQuaPhongVan.daPhongVan,
                              ]) ...[
                                if (ketQua == KetQuaPhongVan.daPhongVan)
                                  const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed:
                                        _dangXuLy ||
                                            don.ketQuaPhongVan == ketQua
                                        ? null
                                        : () => _ghiKetQuaPhongVan(don, ketQua),
                                    child: Text(ketQua.tenHienThi),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              HieuUngXuatHien(
                chiSo: 1,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Thông tin CV ứng viên',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: GiaoDienChung.mauChinh,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (viTri.isNotEmpty) ...[
                          const Text(
                            'Vị trí mong muốn:',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          DanhSachNhanRutGon(
                            danhSach: viTri,
                            soHienThiMacDinh: 4,
                            bieuTuongMacDinh: Icons.work_outline,
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (kyNang.isNotEmpty) ...[
                          const Text(
                            'Kỹ năng chuyên môn:',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          DanhSachNhanRutGon(
                            danhSach: kyNang,
                            soHienThiMacDinh: 5,
                            bieuTuongMacDinh: Icons.bolt_outlined,
                          ),
                          const SizedBox(height: 12),
                        ],
                        _dongCv(context, 'Mục tiêu nghề nghiệp', mucTieu),
                        _dongCv(context, 'Kinh nghiệm làm việc', kinhNghiem),
                        _dongCv(context, 'Học vấn & Chứng chỉ', hocVan),
                        if (don.thuGioiThieu.trim().isNotEmpty)
                          _dongCv(context, 'Thư giới thiệu', don.thuGioiThieu),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              HieuUngXuatHien(
                chiSo: 2,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tệp CV đính kèm',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Tên CV: ${don.tenCv}'),
                        Text('Tên tệp: ${don.tenTepCv}'),
                        if (don.duongDanCvTaiXuong.startsWith('http')) ...[
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: don.duongDanCvTaiXuong),
                              );
                              if (context.mounted) {
                                ThongBaoSnackbar.hienThi(
                                  context,
                                  'Đã sao chép đường dẫn tải CV.',
                                  laThanhCong: true,
                                );
                              }
                            },
                            icon: const Icon(Icons.copy, size: 17),
                            label: const Text('Sao chép link tải tệp CV'),
                          ),
                        ],
                        const SizedBox(height: 12),
                        KhungHienThiCv(
                          tenCv: don.tenCv,
                          tenTep: don.tenTepCv,
                          duongDanNoiBo: don.duongDanCvNoiBo,
                          duongDanCloud: don.duongDanCvTaiXuong,
                          tenUngVien: don.tenUngVien,
                          email: don.emailUngVien,
                          soDienThoai: don.soDienThoaiUngVien,
                          viTriMongMuon: viTri,
                          kyNang: kyNang,
                          mucTieuNgheNghiep: mucTieu,
                          kinhNghiem: kinhNghiem,
                          hocVan: hocVan,
                          thuGioiThieu: don.thuGioiThieu,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (don.trangThai != TrangThaiDon.daRut) ...[
                const SizedBox(height: 14),
                ListenableBuilder(
                  listenable: Listenable.merge([
                    _diemChuyenMon,
                    _diemKinhNghiem,
                    _diemThaiDo,
                  ]),
                  builder: (context, _) => _khungDanhGiaSao(don),
                ),
              ],
              const SizedBox(height: 14),
              HieuUngXuatHien(
                chiSo: 3,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ghi chú nội bộ',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Chỉ bạn xem được, ứng viên không thấy phần này.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: GiaoDienChung.mauChuPhuTheoTheme(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _ghiChuController,
                          maxLines: 3,
                          readOnly:
                              _dangTaiGhiChu ||
                              _loiTaiGhiChu ||
                              don.trangThai == TrangThaiDon.daRut,
                          decoration: InputDecoration(
                            hintText: _dangTaiGhiChu
                                ? 'Đang tải ghi chú...'
                                : 'Nhập nhận xét về ứng viên...',
                          ),
                        ),
                        if (_loiTaiGhiChu) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Chưa tải được ghi chú. Kiểm tra kết nối mạng và bản firestore.rules đã publish.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: GiaoDienChung.mauLoiTheoTheme(context),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _taiGhiChuNoiBo,
                              child: const Text('Tải lại'),
                            ),
                          ),
                        ] else if (don.trangThai != TrangThaiDon.daRut) ...[
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: OutlinedButton(
                              onPressed: _dangXuLy || _dangTaiGhiChu
                                  ? null
                                  : _luuGhiChu,
                              child: const Text('Lưu ghi chú'),
                            ),
                          ),
                        ],
                        if (don.ghiChuNhaTuyenDung.trim().isNotEmpty) ...[
                          const Divider(height: 24),
                          const Text(
                            'Lời nhắn ứng viên đang thấy',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(don.ghiChuNhaTuyenDung),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              KhungTraoDoiDon(
                don: don,
                maNguoiHienTai: maNtd,
                tenNguoiHienTai: tenNtd,
                vaiTroNguoiHienTai: 'nha_tuyen_dung',
              ),
              if (don.trangThai == TrangThaiDon.trungTuyen) ...[
                const SizedBox(height: 18),
                const Text(
                  'Đang chờ ứng viên trả lời lời mời nhận việc.',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
              if (don.trangThai.dangXuLy) ...[
                const SizedBox(height: 18),
                const Text(
                  'Quyết định tuyển dụng',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                NutChinhXuLy(
                  nhan: don.trangThai == TrangThaiDon.phongVan
                      ? 'Cập nhật lịch phỏng vấn'
                      : 'Mời phỏng vấn',
                  dangTai: _dangXuLy,
                  mauNen: GiaoDienChung.mauCanhBao,
                  khiBam: _moHopThoaiMoiPhongVan,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: GiaoDienChung.mauThanhCong,
                        ),
                        onPressed: _dangXuLy || loiMoiNhanViec != null
                            ? null
                            : () => _xacNhanKetQua(
                                TrangThaiDon.trungTuyen,
                                canhBao: _viec == null
                                    ? null
                                    : QuyTacTuyenDung.canhBaoMoiDu(
                                        _viec!,
                                        soDangCho,
                                      ),
                              ),
                        child: const Text('Mời nhận việc'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: GiaoDienChung.mauLoiTheoTheme(
                            context,
                          ),
                          side: BorderSide(
                            color: GiaoDienChung.mauLoiTheoTheme(context),
                          ),
                        ),
                        onPressed: _dangXuLy
                            ? null
                            : () => _xacNhanKetQua(TrangThaiDon.tuChoi),
                        child: const Text('Từ chối'),
                      ),
                    ),
                  ],
                ),
                if (loiMoiNhanViec != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    loiMoiNhanViec,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: GiaoDienChung.mauChuPhuTheoTheme(context),
                    ),
                  ),
                ],
              ],
              if (donKhacCungUv.isNotEmpty) ...[
                const SizedBox(height: 14),
                _khungDonKhacCungUngVien(context, donKhacCungUv),
              ],
              const SizedBox(height: 14),
              _khungNhatKyHoatDong(context, don),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  Widget _khungDonKhacCungUngVien(
    BuildContext context,
    List<DonUngTuyen> donKhac,
  ) {
    return Card(
      color: GiaoDienChung.mauCanhBaoNenTheoTheme(context),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.people_alt_outlined,
                  size: 19,
                  color: GiaoDienChung.mauCanhBaoTheoTheme(context),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ứng viên này còn nộp ${donKhac.length} hồ sơ khác tại công ty',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: GiaoDienChung.mauCanhBaoTheoTheme(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...donKhac.map(
              (d) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '• ${d.tieuDeViecLam} — ${d.trangThai.tenHienThi} (${DinhDang.dinhDangNgay(d.ngayNop)})',
                  style: const TextStyle(fontSize: 13, height: 1.35),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _khungNhatKyHoatDong(BuildContext context, DonUngTuyen don) {
    List<MocLichSuTrangThai> lichSuMoiNhat = List<MocLichSuTrangThai>.from(
      don.lichSuHienThi,
    )..sort((a, b) => b.thoiGian.compareTo(a.thoiGian));
    Color mauChinh = GiaoDienChung.mauChinhTheoTheme(context);
    Color mauPhu = GiaoDienChung.mauChuPhuTheoTheme(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history_rounded, size: 20, color: mauChinh),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Nhật ký hoạt động hồ sơ',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${lichSuMoiNhat.length} mốc',
                  style: TextStyle(fontSize: 12, color: mauPhu),
                ),
              ],
            ),
            if (don.tinNhanTraoDoi.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Đã có ${don.tinNhanTraoDoi.length} tin nhắn trao đổi trực tiếp ở mục trên.',
                style: TextStyle(fontSize: 12.5, color: mauPhu),
              ),
            ],
            const SizedBox(height: 12),
            ...lichSuMoiNhat.asMap().entries.map((entry) {
              int idx = entry.key;
              MocLichSuTrangThai moc = entry.value;
              bool cuoiCung = idx == lichSuMoiNhat.length - 1;
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 22,
                      child: Column(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(top: 5),
                            decoration: BoxDecoration(
                              color: idx == 0 ? mauChinh : mauPhu,
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (!cuoiCung)
                            Expanded(
                              child: Container(
                                width: 2,
                                color: GiaoDienChung.mauVienTheoTheme(context),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: cuoiCung ? 0 : 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              moc.tieuDe,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: idx == 0
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                            if (moc.moTa.trim().isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                moc.moTa.trim(),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  height: 1.35,
                                ),
                              ),
                            ],
                            const SizedBox(height: 2),
                            Text(
                              '${moc.nguoiThucHien.isNotEmpty ? '${moc.nguoiThucHien} • ' : ''}${DinhDang.dinhDangNgayGio(moc.thoiGian)}',
                              style: TextStyle(fontSize: 11.5, color: mauPhu),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _khungDanhGiaSao(DonUngTuyen don) {
    double trungBinh =
        (_diemChuyenMon.value + _diemKinhNghiem.value + _diemThaiDo.value) /
        3.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Phiếu đánh giá ứng viên (HR Rubric)',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: GiaoDienChung.mauCanhBaoNenTheoTheme(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'TB: ${trungBinh.toStringAsFixed(1)}/5 ★',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: GiaoDienChung.mauCanhBaoTheoTheme(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _hangChonSao(
              'Chuyên môn',
              _diemChuyenMon.value,
              (v) => _diemChuyenMon.value = v,
            ),
            _hangChonSao(
              'Kinh nghiệm',
              _diemKinhNghiem.value,
              (v) => _diemKinhNghiem.value = v,
            ),
            _hangChonSao(
              'Thái độ & Phù hợp',
              _diemThaiDo.value,
              (v) => _diemThaiDo.value = v,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: _dangLuuDanhGia ? null : () => _luuDanhGiaSao(don),
                icon: const Icon(Icons.star_rate_outlined, size: 18),
                label: Text(
                  _dangLuuDanhGia ? 'Đang lưu...' : 'Lưu đánh giá sao',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hangChonSao(
    String tieuChi,
    double diem,
    ValueChanged<double> khiChon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 128,
            child: Text(
              tieuChi,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Row(
              children: List.generate(5, (i) {
                int muc = i + 1;
                bool sang = diem >= muc;
                return IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    khiChon(muc.toDouble());
                  },
                  icon: Icon(
                    sang ? Icons.star_rounded : Icons.star_border_rounded,
                    color: sang
                        ? const Color(0xFFF59E0B)
                        : GiaoDienChung.mauChuPhuTheoTheme(context),
                    size: 24,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dongCv(BuildContext context, String tieuDe, String noiDung) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tieuDe,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              color: GiaoDienChung.mauChuPhuTheoTheme(context),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            noiDung.trim().isEmpty ? 'Chưa cập nhật' : noiDung,
            style: const TextStyle(fontSize: 14, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _HopThoaiMoiPhongVan extends StatefulWidget {
  final DonUngTuyen don;

  const _HopThoaiMoiPhongVan({required this.don});

  @override
  State<_HopThoaiMoiPhongVan> createState() => _HopThoaiMoiPhongVanState();
}

class _HopThoaiMoiPhongVanState extends State<_HopThoaiMoiPhongVan> {
  DateTime _ngayChon = DateTime.now().add(const Duration(days: 2));
  TimeOfDay _gioChon = const TimeOfDay(hour: 9, minute: 30);
  static const List<String> _dsHinhThuc = [
    'Trực tiếp tại văn phòng',
    'Phỏng vấn trực tuyến (Meet/Zoom)',
  ];
  String _hinhThuc = _dsHinhThuc.first;
  String? _loi;
  late final TextEditingController _diaDiemCtrl;
  late final TextEditingController _ghiChuCtrl;

  @override
  void initState() {
    super.initState();
    DonUngTuyen don = widget.don;
    _ghiChuCtrl = TextEditingController(text: don.ghiChuNhaTuyenDung.trim());
    _diaDiemCtrl = TextEditingController(text: don.diaDiemPhongVan);
    if (_dsHinhThuc.contains(don.hinhThucPhongVan)) {
      _hinhThuc = don.hinhThucPhongVan;
    }
    DateTime? lich = don.phanHoiPhongVan == PhanHoiPhongVan.deXuatDoiLich
        ? don.deXuatNgayPhongVan ?? don.ngayPhongVan
        : don.ngayPhongVan;
    if (lich != null) {
      _ngayChon = lich;
      _gioChon = TimeOfDay.fromDateTime(lich);
    }
  }

  @override
  void dispose() {
    _diaDiemCtrl.dispose();
    _ghiChuCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Mời phỏng vấn'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              onPressed: () async {
                DateTime homNay = DateTime.now();
                DateTime dauHomNay = DateTime(
                  homNay.year,
                  homNay.month,
                  homNay.day,
                );
                DateTime cuoiHan = dauHomNay.add(const Duration(days: 120));
                DateTime ngayBanDau = _ngayChon.isBefore(dauHomNay)
                    ? dauHomNay
                    : (_ngayChon.isAfter(cuoiHan) ? cuoiHan : _ngayChon);
                DateTime? ngay = await showDatePicker(
                  context: context,
                  initialDate: ngayBanDau,
                  firstDate: dauHomNay,
                  lastDate: cuoiHan,
                );
                if (ngay != null && mounted) {
                  setState(() => _ngayChon = ngay);
                }
              },
              icon: const Icon(Icons.calendar_today, size: 17),
              label: Text('Ngày: ${DinhDang.dinhDangNgay(_ngayChon)}'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                TimeOfDay? gio = await showTimePicker(
                  context: context,
                  initialTime: _gioChon,
                );
                if (gio != null && mounted) {
                  setState(() => _gioChon = gio);
                }
              },
              icon: const Icon(Icons.access_time, size: 17),
              label: Text('Giờ: ${_gioChon.format(context)}'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _hinhThuc,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Hình thức',
                isDense: true,
              ),
              items: [
                for (String hinhThuc in _dsHinhThuc)
                  DropdownMenuItem(value: hinhThuc, child: Text(hinhThuc)),
              ],
              onChanged: (v) {
                if (v != null) {
                  setState(() => _hinhThuc = v);
                }
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _diaDiemCtrl,
              decoration: const InputDecoration(
                labelText: 'Địa chỉ hoặc Link phòng họp *',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _ghiChuCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Lời nhắn cho ứng viên',
                isDense: true,
              ),
            ),
            if (_loi != null) ...[
              const SizedBox(height: 8),
              Text(
                _loi!,
                style: TextStyle(
                  fontSize: 12.5,
                  color: GiaoDienChung.mauLoiTheoTheme(context),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () {
            DateTime thoiGian = DateTime(
              _ngayChon.year,
              _ngayChon.month,
              _ngayChon.day,
              _gioChon.hour,
              _gioChon.minute,
            );
            if (thoiGian.isBefore(DateTime.now())) {
              setState(
                () => _loi = 'Thời gian phỏng vấn phải từ hiện tại trở đi.',
              );
              return;
            }
            if (_diaDiemCtrl.text.trim().isEmpty) {
              setState(
                () =>
                    _loi = 'Vui lòng nhập địa điểm hoặc liên kết phỏng vấn.',
              );
              return;
            }
            if (_diaDiemCtrl.text.trim().length > 300) {
              setState(
                () => _loi =
                    'Địa điểm hoặc liên kết phỏng vấn không vượt quá 300 ký tự.',
              );
              return;
            }
            if (_ghiChuCtrl.text.trim().length > 2000) {
              setState(
                () => _loi = 'Lời nhắn không vượt quá 2000 ký tự.',
              );
              return;
            }
            Navigator.pop(
              context,
              _KetQuaMoiPhongVan(
                thoiGian: thoiGian,
                hinhThuc: _hinhThuc,
                diaDiem: _diaDiemCtrl.text.trim(),
                ghiChu: _ghiChuCtrl.text.trim(),
              ),
            );
          },
          child: const Text('Gửi lời mời'),
        ),
      ],
    );
  }
}

class _KetQuaMoiPhongVan {
  final DateTime thoiGian;
  final String hinhThuc;
  final String diaDiem;
  final String ghiChu;

  const _KetQuaMoiPhongVan({
    required this.thoiGian,
    required this.hinhThuc,
    required this.diaDiem,
    required this.ghiChu,
  });
}

class _HopThoaiXacNhanKetQua extends StatefulWidget {
  final String tenUngVien;
  final bool trungTuyen;
  final String? canhBao;

  const _HopThoaiXacNhanKetQua({
    required this.tenUngVien,
    required this.trungTuyen,
    this.canhBao,
  });

  @override
  State<_HopThoaiXacNhanKetQua> createState() =>
      _HopThoaiXacNhanKetQuaState();
}

class _HopThoaiXacNhanKetQuaState extends State<_HopThoaiXacNhanKetQua> {
  final GlobalKey<FormState> _khoaForm = GlobalKey<FormState>();
  late final TextEditingController _loiNhanCtrl;

  @override
  void initState() {
    super.initState();
    _loiNhanCtrl = TextEditingController(
      text: widget.trungTuyen
          ? 'Chúc mừng bạn đã được chọn. Vui lòng nhận hoặc từ chối lời mời ngay trong đơn ứng tuyển này.'
          : 'Cảm ơn bạn đã quan tâm đến vị trí. Hồ sơ được lưu trong ngân hàng ứng viên cho đợt tuyển dụng tiếp theo.',
    );
  }

  @override
  void dispose() {
    _loiNhanCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.trungTuyen ? 'Mời nhận việc' : 'Từ chối hồ sơ',
      ),
      content: Form(
        key: _khoaForm,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.trungTuyen
                  ? 'Gửi lời mời nhận việc cho ${widget.tenUngVien}?'
                  : 'Gửi thông báo từ chối cho ${widget.tenUngVien}?',
            ),
            if (widget.canhBao != null) ...[
              const SizedBox(height: 8),
              Text(
                widget.canhBao!,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: GiaoDienChung.mauCanhBaoTheoTheme(context),
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _loiNhanCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Lời nhắn kèm theo',
              ),
              validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiDa(
                v,
                'Lời nhắn kèm theo',
                2000,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: widget.trungTuyen
                ? GiaoDienChung.mauThanhCong
                : GiaoDienChung.mauLoi,
          ),
          onPressed: () {
            if (!_khoaForm.currentState!.validate()) {
              return;
            }
            Navigator.pop(context, _loiNhanCtrl.text.trim());
          },
          child: Text(widget.trungTuyen ? 'Gửi lời mời' : 'Từ chối'),
        ),
      ],
    );
  }
}
