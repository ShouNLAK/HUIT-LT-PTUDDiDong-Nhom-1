import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../dieu_khien/dieu_khien_ung_tuyen.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/don_ung_tuyen.dart';
import '../../thanh_phan/hieu_ung_xuat_hien.dart';
import '../../thanh_phan/khung_hien_thi_cv.dart';
import '../../thanh_phan/khung_trao_doi_don.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/khung_xuong_tai_du_lieu.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';

class ManHinhDonUngTuyen extends StatefulWidget {
  const ManHinhDonUngTuyen({super.key});

  @override
  State<ManHinhDonUngTuyen> createState() => _ManHinhDonUngTuyenState();
}

class _ManHinhDonUngTuyenState extends State<ManHinhDonUngTuyen> {
  final ValueNotifier<TrangThaiDon?> _locTrangThai = ValueNotifier(null);

  @override
  void dispose() {
    _locTrangThai.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String maUngVien =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';

    return StreamBuilder<List<DonUngTuyen>>(
      initialData: DieuKhienUngTuyen.instance.donCuaUngVienDaTai(maUngVien),
      stream: DieuKhienUngTuyen.instance.luongDonCuaUngVien(maUngVien),
      builder: (context, snapshot) {
        if (!snapshot.hasData &&
            snapshot.connectionState == ConnectionState.waiting) {
          return const DanhSachXuongViecLam();
        }
        if (snapshot.hasError && !snapshot.hasData) {
          return const KhungTrong(
            tieuDe: 'Không tải được đơn ứng tuyển',
            moTa: 'Vui lòng kiểm tra kết nối mạng hoặc thử lại sau.',
            bieuTuong: Icons.cloud_off_outlined,
          );
        }
        List<DonUngTuyen> tatCa = snapshot.data ?? [];

        int choDuyet = tatCa
            .where((d) => d.trangThai == TrangThaiDon.daNop)
            .length;
        int phongVan = tatCa
            .where((d) => d.trangThai == TrangThaiDon.phongVan)
            .length;
        int trungTuyen = tatCa
            .where((d) => d.trangThai == TrangThaiDon.trungTuyen)
            .length;

        return Column(
          children: [
            Container(
              color: GiaoDienChung.mauBeMatTheoTheme(context),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      _theThongKeNho(
                        'Tổng đơn',
                        tatCa.length,
                        GiaoDienChung.mauChinhTheoTheme(context),
                      ),
                      const SizedBox(width: 8),
                      _theThongKeNho(
                        'Đã nộp',
                        choDuyet,
                        GiaoDienChung.mauThongTinTheoTheme(context),
                      ),
                      const SizedBox(width: 8),
                      _theThongKeNho(
                        'Phỏng vấn',
                        phongVan,
                        GiaoDienChung.mauCanhBaoTheoTheme(context),
                      ),
                      const SizedBox(width: 8),
                      _theThongKeNho(
                        'Mời nhận việc',
                        trungTuyen,
                        GiaoDienChung.mauThanhCongTheoTheme(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ValueListenableBuilder<TrangThaiDon?>(
                      valueListenable: _locTrangThai,
                      builder: (context, locHienTai, _) => ListView(
                        key: const PageStorageKey('don_ung_tuyen_chips'),
                        scrollDirection: Axis.horizontal,
                        children: [
                          ChoiceChip(
                            label: const Text('Tất cả'),
                            selected: locHienTai == null,
                            onSelected: (_) => _locTrangThai.value = null,
                          ),
                          const SizedBox(width: 8),
                          ...TrangThaiDon.values.map(
                            (tt) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(tt.tenHienThi),
                                selected: locHienTai == tt,
                                onSelected: (_) => _locTrangThai.value = tt,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ValueListenableBuilder<TrangThaiDon?>(
                valueListenable: _locTrangThai,
                builder: (context, locHienTai, _) {
                  List<DonUngTuyen> hienThi = locHienTai == null
                      ? tatCa
                      : tatCa.where((d) => d.trangThai == locHienTai).toList();
                  if (hienThi.isEmpty) {
                    return const KhungTrong(
                      tieuDe: 'Chưa có đơn ứng tuyển nào',
                      moTa:
                          'Khi bạn ứng tuyển việc làm, tiến độ duyệt hồ sơ và lịch phỏng vấn sẽ hiện tại đây.',
                      bieuTuong: Icons.assignment_outlined,
                    );
                  }
                  return ListView.separated(
                    key: const PageStorageKey('don_ung_tuyen_danh_sach'),
                    padding: const EdgeInsets.all(16),
                    itemCount: hienThi.length,
                    separatorBuilder: (context, i) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      DonUngTuyen don = hienThi[index];
                      return Card(
                        key: ValueKey<String>(don.maDon),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(
                              GiaoDienChung.boGocVua,
                            ),
                            onTap: () {
                              ChuyenTrang.moManHinh(
                                context,
                                ManHinhChiTietDon(donUngTuyen: don),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              don.tieuDeViecLam,
                                              style: const TextStyle(
                                                fontSize: 15.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              don.tenCongTy,
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                color: GiaoDienChung
                                                    .mauChuPhuTheoTheme(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      taoNhanTrangThaiDon(
                                        don.trangThai,
                                        context,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${don.mucLuongHienThi} • ${don.diaDiemViecLam}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: GiaoDienChung.mauNhanTheoTheme(
                                        context,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'CV: ${don.tenCv}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: GiaoDienChung
                                                .mauChuPhuTheoTheme(context),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        DinhDang.dinhDangNgay(don.ngayNop),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: GiaoDienChung
                                              .mauChuPhuTheoTheme(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (don.trangThai == TrangThaiDon.phongVan &&
                                      don.ngayPhongVan != null) ...[
                                    const SizedBox(height: 10),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(10),
                                      decoration: GiaoDienChung.khungTheTheoTheme(
                                        context,
                                        mauNenThe: GiaoDienChung
                                            .mauCanhBaoNenTheoTheme(context),
                                        mauVienThe: GiaoDienChung
                                            .mauCanhBaoTheoTheme(context)
                                            .withValues(alpha: 0.35),
                                      ),
                                      child: Text(
                                        'Lịch phỏng vấn: ${DinhDang.dinhDangNgayGio(don.ngayPhongVan)} (${don.hinhThucPhongVan})',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: GiaoDienChung
                                              .mauCanhBaoTheoTheme(context),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _theThongKeNho(String nhan, int so, Color mau) {
    return Expanded(
      child: Builder(
        builder: (context) {
          bool toi = GiaoDienChung.laCheDoToi(context);
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            decoration: BoxDecoration(
              color: mau.withValues(alpha: toi ? 0.16 : 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  so.toString(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: mau,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  nhan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: GiaoDienChung.mauChuPhuTheoTheme(context),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ManHinhChiTietDon extends StatefulWidget {
  final DonUngTuyen donUngTuyen;

  const ManHinhChiTietDon({super.key, required this.donUngTuyen});

  @override
  State<ManHinhChiTietDon> createState() => _ManHinhChiTietDonState();
}

class _ManHinhChiTietDonState extends State<ManHinhChiTietDon> {
  bool _dangRut = false;
  bool _dangGuiPhanHoi = false;
  bool _dangTraLoi = false;
  late DonUngTuyen _donHienTai;

  @override
  void initState() {
    super.initState();
    _donHienTai = widget.donUngTuyen;
  }

  Future<void> _rutDon(DonUngTuyen don) async {
    bool? xacNhan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rút đơn ứng tuyển'),
        content: const Text(
          'Bạn có chắc muốn rút đơn ứng tuyển khỏi vị trí này?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Không'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: GiaoDienChung.mauLoi,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Rút đơn'),
          ),
        ],
      ),
    );
    if (xacNhan != true || _dangRut) {
      return;
    }
    setState(() => _dangRut = true);
    String? loi = await DieuKhienUngTuyen.instance.rutDonUngTuyen(don);
    if (!mounted) {
      return;
    }
    setState(() => _dangRut = false);
    if (loi != null) {
      ThongBaoSnackbar.hienThi(context, loi, laLoi: true);
      return;
    }
    setState(() => _donHienTai = don.copyWith(trangThai: TrangThaiDon.daRut));
    ThongBaoSnackbar.hienThi(
      context,
      'Đã rút đơn ứng tuyển.',
      laThanhCong: true,
    );
  }

  Future<void> _nhanViec(DonUngTuyen don) async {
    bool? xacNhan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận nhận việc'),
        content: Text(
          'Bạn nhận việc ở vị trí ${don.tieuDeViecLam} tại ${don.tenCongTy}? Sau khi nhận sẽ không đổi lại được.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Đồng ý nhận việc'),
          ),
        ],
      ),
    );
    if (xacNhan == true) {
      await _guiTraLoi(
        don,
        TrangThaiDon.daNhanViec,
        () => DieuKhienUngTuyen.instance.nhanViec(don),
        'Bạn đã nhận việc. Nhà tuyển dụng đã được thông báo.',
      );
    }
  }

  Future<void> _tuChoiNhanViec(DonUngTuyen don) async {
    String? lyDo = await showDialog<String>(
      context: context,
      builder: (_) => const _HopThoaiTuChoiNhanViec(),
    );
    if (lyDo != null) {
      await _guiTraLoi(
        don,
        TrangThaiDon.tuChoiNhanViec,
        () => DieuKhienUngTuyen.instance.tuChoiNhanViec(don, lyDo: lyDo),
        'Đã gửi lời từ chối cho nhà tuyển dụng.',
      );
    }
  }

  Future<void> _guiTraLoi(
    DonUngTuyen don,
    TrangThaiDon trangThaiMoi,
    Future<String?> Function() gui,
    String thongBaoXong,
  ) async {
    if (!mounted || _dangTraLoi) return;
    setState(() => _dangTraLoi = true);
    String? loi = await gui();
    if (!mounted) return;
    setState(() {
      _dangTraLoi = false;
      if (loi == null) {
        _donHienTai = don.copyWith(trangThai: trangThaiMoi);
      }
    });
    ThongBaoSnackbar.hienThi(
      context,
      loi ?? thongBaoXong,
      laLoi: loi != null,
      laThanhCong: loi == null,
    );
  }

  Widget _khungLoiMoiNhanViec(BuildContext context, DonUngTuyen don) {
    return Card(
      color: GiaoDienChung.mauThanhCongNenTheoTheme(context),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lời mời nhận việc',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: GiaoDienChung.mauThanhCongTheoTheme(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${don.tenCongTy} mời bạn nhận việc ở vị trí ${don.tieuDeViecLam}.',
            ),
            const SizedBox(height: 4),
            Text(
              'Suất được tính cho người nhận trước, khi đủ người bạn sẽ không nhận được nữa.',
              style: TextStyle(
                fontSize: 12.5,
                color: GiaoDienChung.mauChuPhuTheoTheme(context),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _dangTraLoi ? null : () => _tuChoiNhanViec(don),
                    child: const Text('Từ chối'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: GiaoDienChung.mauThanhCong,
                    ),
                    onPressed: _dangTraLoi ? null : () => _nhanViec(don),
                    child: const Text('Nhận việc'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _xacNhanThamGiaPhongVan(DonUngTuyen don) async {
    if (_dangGuiPhanHoi) return;
    HapticFeedback.lightImpact();
    setState(() => _dangGuiPhanHoi = true);
    String? loi = await DieuKhienUngTuyen.instance.phanHoiLichPhongVan(
      don: don,
      phanHoi: PhanHoiPhongVan.xacNhanThamGia,
    );
    if (!mounted) return;
    setState(() {
      _dangGuiPhanHoi = false;
      if (loi == null) {
        _donHienTai = don.copyWith(
          phanHoiPhongVan: PhanHoiPhongVan.xacNhanThamGia,
        );
      }
    });
    ThongBaoSnackbar.hienThi(
      context,
      loi ?? 'Đã xác nhận tham gia phỏng vấn với Nhà tuyển dụng.',
      laLoi: loi != null,
      laThanhCong: loi == null,
    );
  }

  Future<void> _moHopThoaiDoiLichPhongVan(DonUngTuyen don) async {
    _KetQuaDoiLichPhongVan? ketQua =
        await showDialog<_KetQuaDoiLichPhongVan>(
          context: context,
          builder: (_) => _HopThoaiDoiLichPhongVan(
            ngayBanDau: (don.ngayPhongVan ?? DateTime.now()).add(
              const Duration(days: 1),
            ),
          ),
        );
    if (ketQua == null || !mounted || _dangGuiPhanHoi) return;

    setState(() => _dangGuiPhanHoi = true);
    String? loi = await DieuKhienUngTuyen.instance.phanHoiLichPhongVan(
      don: don,
      phanHoi: PhanHoiPhongVan.deXuatDoiLich,
      ghiChu: ketQua.ghiChu,
      deXuatNgayMoi: ketQua.deXuatNgay,
    );
    if (!mounted) return;
    setState(() {
      _dangGuiPhanHoi = false;
      if (loi == null) {
        _donHienTai = don.copyWith(
          phanHoiPhongVan: PhanHoiPhongVan.deXuatDoiLich,
          ghiChuPhanHoiPhongVan: ketQua.ghiChu,
          deXuatNgayPhongVan: ketQua.deXuatNgay,
        );
      }
    });
    ThongBaoSnackbar.hienThi(
      context,
      loi ?? 'Đã gửi đề xuất dời lịch cho Nhà tuyển dụng.',
      laLoi: loi != null,
      laThanhCong: loi == null,
    );
  }

  @override
  Widget build(BuildContext context) {
    String maUngVien =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    String tenHienTai =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.hoTen ??
        _donHienTai.tenUngVien;

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết đơn ứng tuyển')),
      body: StreamBuilder<List<DonUngTuyen>>(
        initialData: DieuKhienUngTuyen.instance.donCuaUngVienDaTai(maUngVien),
        stream: DieuKhienUngTuyen.instance.luongDonCuaUngVien(maUngVien),
        builder: (context, snapshot) {
          DonUngTuyen don = _donHienTai;
          for (DonUngTuyen item in (snapshot.data ?? const [])) {
            if (item.maDon == _donHienTai.maDon) {
              don = item;
              break;
            }
          }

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
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    don.tieuDeViecLam,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    don.tenCongTy,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      color: GiaoDienChung.mauChinhTheoTheme(
                                        context,
                                      ),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            taoNhanTrangThaiDon(don.trangThai),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('Mức lương: ${don.mucLuongHienThi}'),
                        Text('Địa điểm: ${don.diaDiemViecLam}'),
                        Text(
                          'Ngày nộp: ${DinhDang.dinhDangNgayGio(don.ngayNop)}',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              HieuUngXuatHien(
                chiSo: 1,
                child: _khungTienDo(context, don),
              ),
              if (don.trangThai == TrangThaiDon.trungTuyen) ...[
                const SizedBox(height: 14),
                _khungLoiMoiNhanViec(context, don),
              ],
              if (don.ngayPhongVan != null) ...[
                const SizedBox(height: 14),
                HieuUngXuatHien(
                  chiSo: 2,
                  child: Card(
                    color: GiaoDienChung.mauCanhBaoNenTheoTheme(context),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Thông tin phỏng vấn',
                                  style: TextStyle(
                                    fontSize: 15.5,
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
                                    ? GiaoDienChung.mauThanhCongTheoTheme(
                                        context,
                                      )
                                    : GiaoDienChung.mauCanhBaoTheoTheme(
                                        context,
                                      ),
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
                          const SizedBox(height: 8),
                          Text(
                            'Thời gian: ${DinhDang.dinhDangNgayGio(don.ngayPhongVan)}',
                          ),
                          if (don.hinhThucPhongVan.isNotEmpty)
                            Text('Hình thức: ${don.hinhThucPhongVan}'),
                          if (don.diaDiemPhongVan.isNotEmpty)
                            Text('Địa điểm / Link: ${don.diaDiemPhongVan}'),
                          if (don.phanHoiPhongVan ==
                                  PhanHoiPhongVan.deXuatDoiLich &&
                              don.deXuatNgayPhongVan != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Đề xuất mới: ${DinhDang.dinhDangNgayGio(don.deXuatNgayPhongVan)}${don.ghiChuPhanHoiPhongVan.isNotEmpty ? ' • ${don.ghiChuPhanHoiPhongVan}' : ''}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          if (don.trangThai == TrangThaiDon.phongVan &&
                              don.phanHoiPhongVan ==
                                  PhanHoiPhongVan.chuaPhanHoi) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: _dangGuiPhanHoi
                                        ? null
                                        : () => _xacNhanThamGiaPhongVan(don),
                                    icon: const Icon(
                                      Icons.check_circle_outline,
                                      size: 17,
                                    ),
                                    label: const Text('Xác nhận'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _dangGuiPhanHoi
                                        ? null
                                        : () =>
                                              _moHopThoaiDoiLichPhongVan(don),
                                    icon: const Icon(
                                      Icons.event_repeat_outlined,
                                      size: 17,
                                    ),
                                    label: const Text('Đề xuất dời'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              if (don.ghiChuNhaTuyenDung.trim().isNotEmpty) ...[
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Phản hồi từ Nhà tuyển dụng',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(don.ghiChuNhaTuyenDung),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _khungLichSuTrangThai(context, don),
              const SizedBox(height: 14),
              KhungTraoDoiDon(
                don: don,
                maNguoiHienTai: maUngVien,
                tenNguoiHienTai: tenHienTai,
                vaiTroNguoiHienTai: 'ung_vien',
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hồ sơ đã nộp',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Tên CV: ${don.tenCv}'),
                      Text('Tệp đính kèm: ${don.tenTepCv}'),
                      Text('Người nộp: ${don.tenUngVien}'),
                      Text('Số điện thoại: ${don.soDienThoaiUngVien}'),
                      if (don.thuGioiThieu.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Thư giới thiệu:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(don.thuGioiThieu),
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
                        viTriMongMuon: don.viTriMongMuon,
                        kyNang: don.kyNangUngVien,
                        mucTieuNgheNghiep: don.mucTieuNgheNghiep,
                        kinhNghiem: don.kinhNghiemUngVien,
                        hocVan: don.hocVanUngVien,
                        thuGioiThieu: don.thuGioiThieu,
                      ),
                    ],
                  ),
                ),
              ),
              if (don.coTheRutDon) ...[
                const SizedBox(height: 20),
                NutChinhXuLy(
                  nhan: 'Rút đơn ứng tuyển',
                  dangTai: _dangRut,
                  mauNen: GiaoDienChung.mauLoi,
                  khiBam: () => _rutDon(don),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _khungLichSuTrangThai(BuildContext context, DonUngTuyen don) {
    List<MocLichSuTrangThai> lichSu = don.lichSuHienThi;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nhật ký thay đổi trạng thái',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ...lichSu.asMap().entries.map((entry) {
              MocLichSuTrangThai moc = entry.value;
              bool cuoi = entry.key == lichSu.length - 1;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Icon(
                        Icons.radio_button_checked,
                        size: 16,
                        color: GiaoDienChung.mauChinhTheoTheme(context),
                      ),
                      if (!cuoi)
                        Container(
                          width: 2,
                          height: 26,
                          color: GiaoDienChung.mauVienTheoTheme(context),
                        ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: cuoi ? 0 : 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            moc.tieuDe,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            DinhDang.dinhDangNgayGio(moc.thoiGian),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: GiaoDienChung.mauChuPhuTheoTheme(context),
                            ),
                          ),
                          if (moc.moTa.isNotEmpty)
                            Text(
                              moc.moTa,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _khungTienDo(BuildContext context, DonUngTuyen don) {
    TrangThaiDon trangThai = don.trangThai;
    bool coPhongVan =
        trangThai == TrangThaiDon.phongVan || don.ngayPhongVan != null;
    int buoc = 1;
    if (trangThai == TrangThaiDon.trungTuyen ||
        trangThai == TrangThaiDon.tuChoi) {
      buoc = 3;
    }
    bool tuChoiViec = trangThai == TrangThaiDon.tuChoiNhanViec;
    if (trangThai == TrangThaiDon.daNhanViec || tuChoiViec) {
      buoc = 4;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tiến trình xử lý hồ sơ',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (trangThai == TrangThaiDon.daRut)
              Text(
                'Bạn đã rút đơn ứng tuyển này.',
                style: TextStyle(
                  color: GiaoDienChung.mauChuPhuTheoTheme(context),
                ),
              )
            else
              Row(
                children: [
                  _oBuocTienDo(
                    context,
                    'Đã nộp',
                    buoc >= 1,
                    GiaoDienChung.mauThongTin,
                    GiaoDienChung.mauThongTinTheoTheme(context),
                  ),
                  _duongNoi(context, coPhongVan),
                  _oBuocTienDo(
                    context,
                    'Phỏng vấn',
                    coPhongVan,
                    GiaoDienChung.mauCanhBao,
                    GiaoDienChung.mauCanhBaoTheoTheme(context),
                  ),
                  _duongNoi(context, buoc >= 3),
                  _oBuocTienDo(
                    context,
                    trangThai == TrangThaiDon.tuChoi ? 'Từ chối' : 'Kết quả',
                    buoc >= 3,
                    trangThai == TrangThaiDon.tuChoi
                        ? GiaoDienChung.mauLoi
                        : GiaoDienChung.mauThanhCong,
                    trangThai == TrangThaiDon.tuChoi
                        ? GiaoDienChung.mauLoiTheoTheme(context)
                        : GiaoDienChung.mauThanhCongTheoTheme(context),
                  ),
                  _duongNoi(context, buoc >= 4),
                  _oBuocTienDo(
                    context,
                    tuChoiViec ? 'Không nhận' : 'Nhận việc',
                    buoc >= 4,
                    tuChoiViec
                        ? GiaoDienChung.mauLoi
                        : GiaoDienChung.mauThanhCong,
                    tuChoiViec
                        ? GiaoDienChung.mauLoiTheoTheme(context)
                        : GiaoDienChung.mauThanhCongTheoTheme(context),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _oBuocTienDo(
    BuildContext context,
    String nhan,
    bool hoanThanh,
    Color mauNenVong,
    Color mauChuNhan,
  ) {
    return Column(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: hoanThanh
              ? mauNenVong
              : GiaoDienChung.mauVienTheoTheme(context),
          child: Icon(
            hoanThanh ? Icons.check : Icons.circle,
            size: 14,
            color: hoanThanh
                ? Colors.white
                : GiaoDienChung.mauChuPhuTheoTheme(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          nhan,
          style: TextStyle(
            fontSize: 12,
            fontWeight: hoanThanh ? FontWeight.w700 : FontWeight.w500,
            color: hoanThanh
                ? mauChuNhan
                : GiaoDienChung.mauChuPhuTheoTheme(context),
          ),
        ),
      ],
    );
  }

  Widget _duongNoi(BuildContext context, bool hoatDong) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 18, left: 4, right: 4),
        color: hoatDong
            ? GiaoDienChung.mauChinhTheoTheme(context)
            : GiaoDienChung.mauVienTheoTheme(context),
      ),
    );
  }
}

class _HopThoaiTuChoiNhanViec extends StatefulWidget {
  const _HopThoaiTuChoiNhanViec();

  @override
  State<_HopThoaiTuChoiNhanViec> createState() =>
      _HopThoaiTuChoiNhanViecState();
}

class _HopThoaiTuChoiNhanViecState extends State<_HopThoaiTuChoiNhanViec> {
  final TextEditingController _lyDo = TextEditingController();

  @override
  void dispose() {
    _lyDo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Từ chối lời mời nhận việc'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sau khi từ chối sẽ không đổi lại được. Nhà tuyển dụng đọc được lý do bạn ghi.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _lyDo,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Lý do (không bắt buộc)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Để sau'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: GiaoDienChung.mauLoi,
          ),
          onPressed: () => Navigator.pop(context, _lyDo.text.trim()),
          child: const Text('Từ chối lời mời'),
        ),
      ],
    );
  }
}

class _HopThoaiDoiLichPhongVan extends StatefulWidget {
  final DateTime ngayBanDau;

  const _HopThoaiDoiLichPhongVan({required this.ngayBanDau});

  @override
  State<_HopThoaiDoiLichPhongVan> createState() =>
      _HopThoaiDoiLichPhongVanState();
}

class _HopThoaiDoiLichPhongVanState extends State<_HopThoaiDoiLichPhongVan> {
  late DateTime _ngayDeXuat;
  TimeOfDay _gioDeXuat = const TimeOfDay(hour: 14, minute: 0);
  final TextEditingController _lyDoCtrl = TextEditingController();
  String? _loi;

  @override
  void initState() {
    super.initState();
    _ngayDeXuat = widget.ngayBanDau;
  }

  @override
  void dispose() {
    _lyDoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Đề xuất đổi lịch phỏng vấn'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Chọn khung giờ mong muốn và nêu rõ lý do để Nhà tuyển dụng sắp xếp lại.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                DateTime homNay = DateTime.now();
                DateTime dauHomNay = DateTime(
                  homNay.year,
                  homNay.month,
                  homNay.day,
                );
                DateTime cuoiHan = dauHomNay.add(const Duration(days: 60));
                DateTime ngayMacDinh = _ngayDeXuat.isBefore(dauHomNay)
                    ? dauHomNay.add(const Duration(days: 1))
                    : (_ngayDeXuat.isAfter(cuoiHan) ? cuoiHan : _ngayDeXuat);
                DateTime? ngay = await showDatePicker(
                  context: context,
                  initialDate: ngayMacDinh,
                  firstDate: dauHomNay,
                  lastDate: cuoiHan,
                );
                if (ngay != null && mounted) {
                  setState(() => _ngayDeXuat = ngay);
                }
              },
              icon: const Icon(Icons.calendar_today, size: 17),
              label: Text('Ngày đề xuất: ${DinhDang.dinhDangNgay(_ngayDeXuat)}'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                TimeOfDay? gio = await showTimePicker(
                  context: context,
                  initialTime: _gioDeXuat,
                );
                if (gio != null && mounted) {
                  setState(() => _gioDeXuat = gio);
                }
              },
              icon: const Icon(Icons.access_time, size: 17),
              label: Text('Giờ đề xuất: ${_gioDeXuat.format(context)}'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _lyDoCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Lý do đổi lịch *',
                hintText: 'Ví dụ: Bận lịch thi/công tác vào khung giờ cũ...',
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
            String lyDo = _lyDoCtrl.text.trim();
            if (lyDo.length < 4) {
              setState(
                () => _loi = 'Vui lòng nhập lý do đổi lịch ngắn gọn.',
              );
              return;
            }
            if (lyDo.length > 500) {
              setState(
                () => _loi = 'Lý do đổi lịch không vượt quá 500 ký tự.',
              );
              return;
            }
            DateTime thoiGianMoi = DateTime(
              _ngayDeXuat.year,
              _ngayDeXuat.month,
              _ngayDeXuat.day,
              _gioDeXuat.hour,
              _gioDeXuat.minute,
            );
            if (thoiGianMoi.isBefore(DateTime.now())) {
              setState(
                () => _loi = 'Vui lòng chọn thời gian đề xuất từ hiện tại trở đi.',
              );
              return;
            }
            Navigator.pop(
              context,
              _KetQuaDoiLichPhongVan(
                deXuatNgay: thoiGianMoi,
                ghiChu: lyDo,
              ),
            );
          },
          child: const Text('Gửi đề xuất'),
        ),
      ],
    );
  }
}

class _KetQuaDoiLichPhongVan {
  final DateTime deXuatNgay;
  final String ghiChu;

  const _KetQuaDoiLichPhongVan({
    required this.deXuatNgay,
    required this.ghiChu,
  });
}
