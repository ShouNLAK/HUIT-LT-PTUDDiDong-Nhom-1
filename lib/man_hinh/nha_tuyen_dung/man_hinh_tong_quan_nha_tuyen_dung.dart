import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../dieu_khien/dieu_khien_ung_tuyen.dart';
import '../../dieu_khien/dieu_khien_viec_lam.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/don_ung_tuyen.dart';
import '../../mo_hinh/ho_so_cong_ty.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../nghiep_vu/quy_tac_tuyen_dung.dart';
import '../../thanh_phan/hieu_ung_xuat_hien.dart';
import '../../thanh_phan/khung_trao_doi_don.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import 'man_hinh_xem_cv_ung_vien.dart';

class ManHinhTongQuanNhaTuyenDung extends StatefulWidget {
  final VoidCallback khiMoDangTin;
  final VoidCallback khiChuyenQuanLyTin;
  final VoidCallback khiChuyenUngVien;

  const ManHinhTongQuanNhaTuyenDung({
    super.key,
    required this.khiMoDangTin,
    required this.khiChuyenQuanLyTin,
    required this.khiChuyenUngVien,
  });

  @override
  State<ManHinhTongQuanNhaTuyenDung> createState() =>
      _ManHinhTongQuanNhaTuyenDungState();
}

class _ManHinhTongQuanNhaTuyenDungState
    extends State<ManHinhTongQuanNhaTuyenDung> {
  Timer? _henGio;

  @override
  void initState() {
    super.initState();
    _henGio = Timer.periodic(
      const Duration(seconds: 20),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _henGio?.cancel();
    super.dispose();
  }

  Future<void> _saoChepBaoCao(
    BuildContext context,
    List<DonUngTuyen> danhSachDon,
    bool dangCsv,
  ) async {
    String noiDung = DieuKhienUngTuyen.instance.taoNoiDungBaoCaoUngVien(
      danhSachDon,
      dangCsv: dangCsv,
    );
    await Clipboard.setData(ClipboardData(text: noiDung));
    if (!context.mounted) return;
    ThongBaoSnackbar.hienThi(
      context,
      'Đã sao chép báo cáo ${dangCsv ? 'CSV' : 'TXT'} (${danhSachDon.length} hồ sơ) vào bộ nhớ tạm.',
      laThanhCong: true,
    );
  }

  Future<void> _xuatTepBaoCao(
    BuildContext context,
    List<DonUngTuyen> danhSachDon,
    bool dangCsv,
  ) async {
    String? duongDan = await DieuKhienUngTuyen.instance.luuBaoCaoUngVienRaTep(
      danhSachDon,
      dangCsv: dangCsv,
    );
    if (!context.mounted) return;
    if (duongDan == null) {
      ThongBaoSnackbar.hienThi(
        context,
        'Không thể lưu tệp báo cáo lúc này.',
        laLoi: true,
      );
      return;
    }
    ThongBaoSnackbar.hienThi(
      context,
      'Đã xuất báo cáo ra tệp:\n$duongDan',
      laThanhCong: true,
    );
  }

  Future<void> _giaHanNhanh(BuildContext context, ViecLam viec) async {
    HapticFeedback.lightImpact();
    String? loi = await DieuKhienViecLam.instance.giaHanViecLam(viec.maViecLam);
    if (!context.mounted) return;
    ThongBaoSnackbar.hienThi(
      context,
      loi ?? 'Đã gia hạn tin "${viec.tieuDe}" thêm 15 ngày.',
      laLoi: loi != null,
      laThanhCong: loi == null,
    );
  }

  @override
  Widget build(BuildContext context) {
    String maNtd =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    HoSoCongTy? congTy = DieuKhienXacThuc.instance.hoSoCongTyHienTai;
    String tenCongTy = (congTy != null && congTy.tenCongTy.isNotEmpty)
        ? congTy.tenCongTy
        : (DieuKhienXacThuc.instance.nguoiDungHienTai?.hoTen ??
              'Nhà tuyển dụng');

    return StreamBuilder<List<ViecLam>>(
      initialData: DieuKhienViecLam.instance.viecTheoNhaTuyenDungDaTai(maNtd),
      stream: DieuKhienViecLam.instance.luongViecTheoNhaTuyenDung(maNtd),
      builder: (context, viecSnap) {
        List<ViecLam> danhSachViec = viecSnap.data ?? [];
        int tinDangMo = danhSachViec.where((v) => v.dangNhanHoSo).length;
        List<ViecLam> viecSapHetHan = danhSachViec
            .where((v) => v.dangNhanHoSo && v.sapHetHan)
            .toList();
        List<ViecLam> topThuHut =
            danhSachViec.where((v) => v.soLuongUngVien > 0).toList()..sort(
              (a, b) => b.soLuongUngVien.compareTo(a.soLuongUngVien),
            );

        return StreamBuilder<List<DonUngTuyen>>(
          initialData: DieuKhienUngTuyen.instance.donCuaNhaTuyenDungDaTai(
            maNtd,
          ),
          stream: DieuKhienUngTuyen.instance.luongDonCuaNhaTuyenDung(maNtd),
          builder: (context, donSnap) {
            if ((viecSnap.hasError && !viecSnap.hasData) ||
                (donSnap.hasError && !donSnap.hasData)) {
              return const KhungTrong(
                tieuDe: 'Không tải được dữ liệu tổng quan',
                moTa: 'Vui lòng kiểm tra kết nối mạng hoặc thử lại sau.',
                bieuTuong: Icons.cloud_off_outlined,
              );
            }
            List<DonUngTuyen> danhSachDon = donSnap.data ?? [];
            int choDuyet = danhSachDon
                .where((d) => d.trangThai == TrangThaiDon.daNop)
                .length;
            int phongVan = danhSachDon
                .where((d) => d.trangThai == TrangThaiDon.phongVan)
                .length;
            PheuTuyenDung pheu = QuyTacTuyenDung.tinhPheu(danhSachDon);
            List<DonUngTuyen> donMoiNhat = danhSachDon.take(5).toList();
            DateTime bayGio = DateTime.now();
            List<DonUngTuyen> lichPhongVan = QuyTacTuyenDung.lichSapToi(
              danhSachDon,
              bayGio,
            );
            List<DonUngTuyen> choGhiKetQua = QuyTacTuyenDung.choGhiKetQua(
              danhSachDon,
              bayGio,
            );

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const ThanhTrangThaiMang(),
                HieuUngXuatHien(
                  chiSo: 0,
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: GiaoDienChung.gradientChinh,
                      borderRadius: BorderRadius.circular(
                        GiaoDienChung.boGocVua,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: GiaoDienChung.mauChinh.withValues(alpha: 0.2),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AnhDaiDienWidget(
                              ten: tenCongTy,
                              duongDanUrl: congTy?.logoUrl,
                              duongDanNoiBo: congTy?.logoNoiBo,
                              banKinh: 24,
                              dangVuong: true,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tenCongTy,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    (congTy != null && congTy.diaChi.isNotEmpty)
                                        ? congTy.diaChi
                                        : 'Chưa ghim địa chỉ công ty trên bản đồ',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Bạn đang có $tinDangMo tin tuyển dụng mở và $choDuyet hồ sơ chờ duyệt',
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: GiaoDienChung.mauChinh,
                                ),
                                onPressed: widget.khiMoDangTin,
                                child: const Text('+ Đăng tin mới'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white70),
                                ),
                                onPressed: widget.khiChuyenUngVien,
                                child: const Text('Duyệt hồ sơ'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                HieuUngXuatHien(
                  chiSo: 1,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      int soCot = constraints.maxWidth >= 600 ? 4 : 2;
                      double chieuRong =
                          (constraints.maxWidth - (soCot - 1) * 10) / soCot;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _theThongKe(
                            chieuRong,
                            'Tin đang mở',
                            '$tinDangMo/${danhSachViec.length}',
                            GiaoDienChung.mauChinhTheoTheme(context),
                            widget.khiChuyenQuanLyTin,
                          ),
                          _theThongKe(
                            chieuRong,
                            'Hồ sơ chờ duyệt',
                            choDuyet.toString(),
                            GiaoDienChung.mauThongTinTheoTheme(context),
                            widget.khiChuyenUngVien,
                          ),
                          _theThongKe(
                            chieuRong,
                            'Lịch phỏng vấn',
                            phongVan.toString(),
                            GiaoDienChung.mauCanhBaoTheoTheme(context),
                            widget.khiChuyenUngVien,
                          ),
                          _theThongKe(
                            chieuRong,
                            'Đã nhận việc',
                            pheu.daNhanViec.toString(),
                            GiaoDienChung.mauThanhCongTheoTheme(context),
                            widget.khiChuyenUngVien,
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (danhSachDon.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  HieuUngXuatHien(
                    chiSo: 2,
                    child: _khungTyLeTuyenDung(
                      context,
                      danhSachDon: danhSachDon,
                      pheu: pheu,
                    ),
                  ),
                ],
                if (viecSapHetHan.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  HieuUngXuatHien(
                    chiSo: 2,
                    child: Card(
                      color: GiaoDienChung.mauCanhBaoNenTheoTheme(context),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.timer_outlined,
                                  color: GiaoDienChung.mauCanhBaoTheoTheme(
                                    context,
                                  ),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${viecSapHetHan.length} tin sắp hết hạn nộp hồ sơ',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: GiaoDienChung.mauCanhBaoTheoTheme(
                                        context,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ...viecSapHetHan.take(3).map(
                              (v) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            v.tieuDe,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            'Còn ${v.soNgayConLai < 0 ? 0 : v.soNgayConLai} ngày • ${v.soLuongUngVien} ứng viên',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: GiaoDienChung
                                                  .mauChuPhuTheoTheme(context),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    FilledButton.tonal(
                                      onPressed: () =>
                                          _giaHanNhanh(context, v),
                                      child: const Text('+15 ngày'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                if (topThuHut.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  HieuUngXuatHien(
                    chiSo: 3,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tin thu hút nhiều ứng viên nhất',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...topThuHut.take(3).map((v) {
                              int maxUv = topThuHut.first.soLuongUngVien;
                              double tyLe = maxUv > 0
                                  ? v.soLuongUngVien / maxUv
                                  : 0;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            v.tieuDe,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${v.soLuongUngVien} HS',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: GiaoDienChung
                                                .mauChinhTheoTheme(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    TweenAnimationBuilder<double>(
                                      tween: Tween(
                                        begin: 0,
                                        end: tyLe.clamp(0.0, 1.0),
                                      ),
                                      duration: const Duration(
                                        milliseconds: 650,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      builder: (context, val, _) =>
                                          LinearProgressIndicator(
                                            value: val,
                                            minHeight: 6,
                                            borderRadius: BorderRadius.circular(
                                              8,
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
                    ),
                  ),
                ],
                if (choGhiKetQua.isNotEmpty)
                  ..._danhSachLichHen(
                    context,
                    'Chờ ghi kết quả (${choGhiKetQua.length})',
                    choGhiKetQua,
                    Icons.rate_review_outlined,
                  ),
                if (lichPhongVan.isNotEmpty)
                  ..._danhSachLichHen(
                    context,
                    'Lịch phỏng vấn sắp tới',
                    lichPhongVan,
                    Icons.event_note,
                  ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Ứng viên mới nhất',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (danhSachDon.isNotEmpty)
                      TextButton(
                        onPressed: widget.khiChuyenUngVien,
                        child: const Text('Xem tất cả'),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                if (donMoiNhat.isEmpty)
                  const KhungTrong(
                    tieuDe: 'Chưa có ứng viên nào nộp hồ sơ',
                    moTa:
                        'Hãy đăng tin tuyển dụng hấp dẫn để thu hút ứng viên tiềm năng.',
                  )
                else
                  ...donMoiNhat.asMap().entries.map(
                    (entry) => HieuUngXuatHien(
                      chiSo: entry.key + 3,
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: AnhDaiDienWidget(
                            ten: entry.value.tenUngVien,
                            duongDanUrl: entry.value.anhUngVienUrl,
                          ),
                          title: Text(
                            entry.value.tenUngVien,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${entry.value.tieuDeViecLam} • ${DinhDang.thoiGianTuongDoi(entry.value.ngayNop)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: taoNhanTrangThaiDon(entry.value.trangThai),
                          onTap: () {
                            ChuyenTrang.moManHinh(
                              context,
                              ManHinhXemCvUngVien(donUngTuyen: entry.value),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _theThongKe(
    double chieuRong,
    String nhan,
    String giaTri,
    Color mau,
    VoidCallback khiBam,
  ) {
    return SizedBox(
      width: chieuRong,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(GiaoDienChung.boGocVua),
          onTap: khiBam,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Builder(
              builder: (context) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    giaTri,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: mau,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nhan,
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
      ),
    );
  }

  List<Widget> _danhSachLichHen(
    BuildContext context,
    String tieuDe,
    List<DonUngTuyen> danhSach,
    IconData bieuTuong,
  ) {
    return [
      const SizedBox(height: 18),
      Text(
        tieuDe,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      ...danhSach.take(3).map(
        (don) => Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: GiaoDienChung.mauCanhBaoNenTheoTheme(context),
              child: Icon(
                bieuTuong,
                color: GiaoDienChung.mauCanhBaoTheoTheme(context),
                size: 20,
              ),
            ),
            title: Text(
              don.tenUngVien,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${don.tieuDeViecLam}\n${DinhDang.dinhDangNgayGio(don.ngayPhongVan)} • ${don.hinhThucPhongVan}',
            ),
            isThreeLine: true,
            onTap: () {
              ChuyenTrang.moManHinh(
                context,
                ManHinhXemCvUngVien(donUngTuyen: don),
              );
            },
          ),
        ),
      ),
    ];
  }

  List<Widget> _mucPheu(
    BuildContext context,
    String nhan,
    int so,
    int tong,
    Color mau,
    Color mauNen,
  ) {
    double tyLe = tong > 0 ? so / tong : 0;
    return [
      const SizedBox(height: 10),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('$nhan ($so/$tong)'),
          Text('${(tyLe * 100).toStringAsFixed(0)}%'),
        ],
      ),
      const SizedBox(height: 5),
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: tyLe),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (context, val, _) => LinearProgressIndicator(
          value: val,
          color: mau,
          backgroundColor: mauNen,
          minHeight: 7,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ];
  }

  Widget _khungTyLeTuyenDung(
    BuildContext context, {
    required List<DonUngTuyen> danhSachDon,
    required PheuTuyenDung pheu,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Phễu lọc hồ sơ tuyển dụng',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Xuất báo cáo ứng viên',
                  onSelected: (chon) {
                    if (chon == 'copy_csv') {
                      _saoChepBaoCao(context, danhSachDon, true);
                    } else if (chon == 'copy_txt') {
                      _saoChepBaoCao(context, danhSachDon, false);
                    } else if (chon == 'file_csv') {
                      _xuatTepBaoCao(context, danhSachDon, true);
                    } else if (chon == 'file_txt') {
                      _xuatTepBaoCao(context, danhSachDon, false);
                    }
                  },
                  itemBuilder: (ctx) => const [
                    PopupMenuItem(
                      value: 'file_csv',
                      child: Text('Xuất tệp CSV (.csv)'),
                    ),
                    PopupMenuItem(
                      value: 'file_txt',
                      child: Text('Xuất tệp TXT (.txt)'),
                    ),
                    PopupMenuItem(
                      value: 'copy_csv',
                      child: Text('Sao chép bảng CSV'),
                    ),
                    PopupMenuItem(
                      value: 'copy_txt',
                      child: Text('Sao chép báo cáo TXT'),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: GiaoDienChung.mauChinhNenTheoTheme(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.file_download_outlined,
                          size: 16,
                          color: GiaoDienChung.mauChinhTheoTheme(context),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Xuất DS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: GiaoDienChung.mauChinhTheoTheme(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('Đã nộp: ${pheu.tong} hồ sơ'),
            ..._mucPheu(
              context,
              'Được mời phỏng vấn',
              pheu.phongVan,
              pheu.tong,
              GiaoDienChung.mauCanhBaoTheoTheme(context),
              GiaoDienChung.mauCanhBaoNenTheoTheme(context),
            ),
            ..._mucPheu(
              context,
              'Được mời nhận việc',
              pheu.moiNhanViec,
              pheu.tong,
              GiaoDienChung.mauThongTinTheoTheme(context),
              GiaoDienChung.mauThongTinNenTheoTheme(context),
            ),
            ..._mucPheu(
              context,
              'Đã nhận việc',
              pheu.daNhanViec,
              pheu.tong,
              GiaoDienChung.mauThanhCongTheoTheme(context),
              GiaoDienChung.mauThanhCongNenTheoTheme(context),
            ),
          ],
        ),
      ),
    );
  }
}
