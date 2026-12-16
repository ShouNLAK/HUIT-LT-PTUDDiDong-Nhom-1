import 'package:flutter/material.dart';
import '../../dich_vu/dich_vu_sql_noi_bo.dart';
import '../../dieu_khien/dieu_khien_viec_lam.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/ho_so_ung_vien.dart';
import '../../mo_hinh/lich_su_tim_kiem.dart';
import '../../mo_hinh/nguoi_dung.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../thanh_phan/hieu_ung_xuat_hien.dart';
import '../../thanh_phan/huy_hieu_phu_hop.dart';
import '../../thanh_phan/khung_trao_doi_don.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/khung_xuong_tai_du_lieu.dart';
import '../../thanh_phan/the_viec_lam.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../../tien_ich/hang_so.dart';
import '../chung/man_hinh_ban_do.dart';
import 'man_hinh_chi_tiet_viec.dart';

class ManHinhKhamPha extends StatefulWidget {
  final VoidCallback khiMoTimKiem;
  final VoidCallback khiMoHoSo;

  const ManHinhKhamPha({
    super.key,
    required this.khiMoTimKiem,
    required this.khiMoHoSo,
  });

  @override
  State<ManHinhKhamPha> createState() => _ManHinhKhamPhaState();
}

class _ManHinhKhamPhaState extends State<ManHinhKhamPha> {
  final ValueNotifier<String> _nganhDangChon = ValueNotifier('Tất cả');
  final ValueNotifier<List<ViecDaXem>> _viecDaXemGanDay = ValueNotifier(
    const [],
  );

  @override
  void initState() {
    super.initState();
    _taiViecDaXem();
  }

  @override
  void dispose() {
    _nganhDangChon.dispose();
    _viecDaXemGanDay.dispose();
    super.dispose();
  }

  Future<void> _taiViecDaXem() async {
    String maNguoiDung =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    List<ViecDaXem> ds = await DichVuSqlNoiBo.instance.layDanhSachViecDaXem(
      maNguoiDung,
    );
    if (mounted) {
      _viecDaXemGanDay.value = ds;
    }
  }

  Future<void> _moChiTietViec(ViecLam viec) async {
    String maNguoiDung =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    await DichVuSqlNoiBo.instance.luuViecDaXem(
      ViecDaXem(
        maViecLam: viec.maViecLam,
        maNguoiDung: maNguoiDung,
        tieuDe: viec.tieuDe,
        tenCongTy: viec.tenCongTy,
        diaDiem: viec.diaDiem,
        mucLuong: viec.chuoiMucLuong,
        ngayXem: DateTime.now(),
      ),
    );
    if (!mounted) {
      return;
    }
    await ChuyenTrang.moManHinh(
      context,
      ManHinhChiTietViecLam(viecLam: viec),
    );
    _taiViecDaXem();
  }

  void _moBanDoViecLam(List<ViecLam> danhSachViec) {
    ChuyenTrang.moManHinh(
      context,
      ManHinhBanDoViecLam(
        danhSachViecLam: danhSachViec,
        khiChonViecLam: (viec) {
          Navigator.pop(context);
          _moChiTietViec(viec);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    String maUngVien = nguoiDung?.maNguoiDung ?? '';

    return StreamBuilder<List<ViecLam>>(
      initialData: DieuKhienViecLam.instance.danhSachViecDaTai,
      stream: DieuKhienViecLam.instance.luongTatCaViecLam(),
      builder: (context, viecSnap) {
        if (!viecSnap.hasData &&
            viecSnap.connectionState == ConnectionState.waiting) {
          return const DanhSachXuongViecLam();
        }
        if (viecSnap.hasError && !viecSnap.hasData) {
          return const KhungTrong(
            tieuDe: 'Không tải được danh sách việc làm',
            moTa: 'Vui lòng kiểm tra kết nối mạng hoặc thử lại sau.',
            bieuTuong: Icons.cloud_off_outlined,
          );
        }
        return ValueListenableBuilder<int>(
          valueListenable: DieuKhienXacThuc.boDemCapNhatHoSo,
          builder: (context, capNhat, child) {
            HoSoUngVien? hoSo = DieuKhienXacThuc.instance.hoSoUngVienHienTai;
            List<ViecLam> tatCaViec = viecSnap.data ?? [];
            List<ViecLam> viecDangMo = tatCaViec
                .where((v) => v.dangNhanHoSo)
                .toList();
            List<ViecLam> viecPhuHop = DieuKhienViecLam.instance
                .goiYViecLamPhuHop(viecDangMo, hoSo);

            return RefreshIndicator(
              onRefresh: _taiViecDaXem,
              child: ListView(
                key: const PageStorageKey('kham_pha_tong_the'),
                padding: const EdgeInsets.all(16),
                children: [
                  const ThanhTrangThaiMang(),
                  _xayDungBannerChao(nguoiDung, hoSo, viecDangMo.length),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _nutLoiTat(
                          tieuDe: 'Bản đồ việc làm',
                          phuDe: '${viecDangMo.length} vị trí gần bạn',
                          bieuTuong: Icons.map_outlined,
                          mauBieuTuong: GiaoDienChung.mauChinhTheoTheme(context),
                          khiBam: () => _moBanDoViecLam(viecDangMo),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _nutLoiTat(
                          tieuDe: 'Hồ sơ & CV',
                          phuDe: 'Hoàn thiện ${hoSo?.phanTramHoanThien ?? 0}%',
                          bieuTuong: Icons.badge_outlined,
                          mauBieuTuong: GiaoDienChung.mauNhanTheoTheme(context),
                          khiBam: widget.khiMoHoSo,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (viecPhuHop.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Phù hợp với hồ sơ của bạn',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: widget.khiMoHoSo,
                          child: const Text('Sửa vị trí'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 188,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: viecPhuHop.length,
                        separatorBuilder: (context, i) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          ViecLam viec = viecPhuHop[index];
                          int diemPhuHop = DieuKhienViecLam.instance
                              .tinhDiemPhuHop(viec, hoSo);
                          bool phuHopChuan = diemPhuHop > 0;
                          return SizedBox(
                            width: 288,
                            child: Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                  GiaoDienChung.boGocVua,
                                ),
                                onTap: () => _moChiTietViec(viec),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (phuHopChuan)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 8,
                                          ),
                                          child: HuyHieuPhuHop(
                                            phanTram: diemPhuHop,
                                          ),
                                        ),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AnhDaiDienWidget(
                                            ten: viec.tenCongTy,
                                            duongDanUrl: viec.logoCongTyUrl,
                                            banKinh: 20,
                                            dangVuong: true,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  viec.tieuDe,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 14.5,
                                                    fontWeight: FontWeight.w700,
                                                    height: 1.25,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  viec.tenCongTy,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    color: GiaoDienChung
                                                        .mauChuPhuTheoTheme(
                                                      context,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      const Divider(height: 14),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: GiaoDienChung
                                                  .mauNhanNenTheoTheme(context),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              viec.chuoiMucLuong,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: GiaoDienChung
                                                    .mauNhanTheoTheme(context),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              viec.diaDiem,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: GiaoDienChung
                                                    .mauChuPhuTheoTheme(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  ValueListenableBuilder<List<ViecDaXem>>(
                    valueListenable: _viecDaXemGanDay,
                    builder: (context, viecDaXemGanDay, _) {
                      if (viecDaXemGanDay.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Việc đã xem gần đây',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 88,
                            child: ListView.separated(
                              key: const PageStorageKey('kham_pha_da_xem'),
                              scrollDirection: Axis.horizontal,
                              itemCount: viecDaXemGanDay.length,
                              separatorBuilder: (context, i) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (context, index) {
                                ViecDaXem daXem = viecDaXemGanDay[index];
                                ViecLam? timThay;
                                for (ViecLam v in tatCaViec) {
                                  if (v.maViecLam == daXem.maViecLam) {
                                    timThay = v;
                                    break;
                                  }
                                }
                                return InkWell(
                                  key: ValueKey('dx_${daXem.maViecLam}'),
                                  onTap: timThay == null
                                      ? null
                                      : () => _moChiTietViec(timThay!),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 215,
                                    padding: const EdgeInsets.all(10),
                                    decoration: GiaoDienChung.khungTheTheoTheme(
                                      context,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          daXem.tieuDe,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${daXem.tenCongTy} • ${daXem.mucLuong}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color:
                                                GiaoDienChung.mauChuPhuTheoTheme(
                                                  context,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                      );
                    },
                  ),
                  const Text(
                    'Khám phá theo ngành nghề',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 38,
                    child: ValueListenableBuilder<String>(
                      valueListenable: _nganhDangChon,
                      builder: (context, nganhDangChon, _) =>
                          ListView.separated(
                            key: const PageStorageKey('kham_pha_nganh_chips'),
                            scrollDirection: Axis.horizontal,
                            itemCount: DuLieuHangSo.danhSachNganhNghe.length,
                            separatorBuilder: (context, i) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              String nganh =
                                  DuLieuHangSo.danhSachNganhNghe[index];
                              bool laTatCa = DinhDang.laTatCa(nganh);
                              int soLuong = laTatCa
                                  ? viecDangMo.length
                                  : viecDangMo
                                        .where(
                                          (v) =>
                                              DinhDang.chuanHoaChuoiTimKiem(
                                                v.nganhNghe,
                                              ) ==
                                              DinhDang.chuanHoaChuoiTimKiem(
                                                nganh,
                                              ),
                                        )
                                        .length;
                              bool daChon =
                                  DinhDang.chuanHoaChuoiTimKiem(
                                    nganhDangChon,
                                  ) ==
                                  DinhDang.chuanHoaChuoiTimKiem(nganh);
                              return ChoiceChip(
                                label: Text(
                                  soLuong > 0 ? '$nganh ($soLuong)' : nganh,
                                ),
                                selected: daChon,
                                onSelected: (_) {
                                  _nganhDangChon.value = nganh;
                                },
                              );
                            },
                          ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ValueListenableBuilder<String>(
                    valueListenable: _nganhDangChon,
                    builder: (context, nganhDangChon, _) {
                      List<ViecLam> viecTheoNganh =
                          DinhDang.laTatCa(nganhDangChon)
                          ? viecDangMo
                          : viecDangMo
                                .where(
                                  (v) =>
                                      DinhDang.chuanHoaChuoiTimKiem(
                                        v.nganhNghe,
                                      ) ==
                                      DinhDang.chuanHoaChuoiTimKiem(
                                        nganhDangChon,
                                      ),
                                )
                                .toList();
                      if (viecTheoNganh.isEmpty) {
                        return const KhungTrong(
                          tieuDe: 'Chưa có tin tuyển dụng trong ngành này',
                          moTa: 'Hãy thử chọn tất cả ngành nghề hoặc tìm kiếm.',
                        );
                      }
                      return StreamBuilder<Set<String>>(
                        initialData: DieuKhienViecLam.instance
                            .maViecDaLuuDaTai(maUngVien),
                        stream: DieuKhienViecLam.instance.luongMaViecDaLuu(
                          maUngVien,
                        ),
                        builder: (context, luuSnap) {
                          Set<String> tapDaLuu = luuSnap.data ?? <String>{};
                          return Column(
                            children: viecTheoNganh.asMap().entries.map((entry) {
                              ViecLam viec = entry.value;
                              bool daLuu = tapDaLuu.contains(viec.maViecLam);
                              int diemPhuHop = DieuKhienViecLam.instance
                                  .tinhDiemPhuHop(viec, hoSo);
                              return TheViecLam(
                                key: ValueKey<String>(
                                  'kham_pha_${viec.maViecLam}',
                                ),
                                viecLam: viec,
                                daLuu: daLuu,
                                hienThiPhuHop: diemPhuHop >= 55 && hoSo != null,
                                phanTramPhuHop: hoSo == null ? null : diemPhuHop,
                                chiSoHieuUng: entry.key,
                                khiBamVao: () => _moChiTietViec(viec),
                                khiBamLuu: () async {
                                  bool? trangThaiMoi = await DieuKhienViecLam
                                      .instance
                                      .chuyenTrangThaiLuuViec(
                                        maUngVien: maUngVien,
                                        maViecLam: viec.maViecLam,
                                        dangLuu: daLuu,
                                      );
                                  if (!context.mounted) {
                                    return;
                                  }
                                  if (trangThaiMoi == null) {
                                    ThongBaoSnackbar.hienThi(
                                      context,
                                      'Không thể cập nhật việc đã lưu.',
                                      laLoi: true,
                                    );
                                    return;
                                  }
                                  ThongBaoSnackbar.hienThi(
                                    context,
                                    trangThaiMoi
                                        ? 'Đã lưu việc làm.'
                                        : 'Đã bỏ lưu việc làm.',
                                  );
                                },
                              );
                            }).toList(),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _nutLoiTat({
    required String tieuDe,
    required String phuDe,
    required IconData bieuTuong,
    required Color mauBieuTuong,
    required VoidCallback khiBam,
  }) {
    return Card(
      child: InkWell(
        onTap: khiBam,
        borderRadius: BorderRadius.circular(GiaoDienChung.boGocVua),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: mauBieuTuong.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(bieuTuong, size: 19, color: mauBieuTuong),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tieuDe,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      phuDe,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: GiaoDienChung.mauChuPhuTheoTheme(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _xayDungBannerChao(
    NguoiDung? nguoiDung,
    HoSoUngVien? hoSo,
    int tongViecMo,
  ) {
    int hoanThien = hoSo?.phanTramHoanThien ?? 0;
    return HieuUngXuatHien(
      chiSo: 0,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: GiaoDienChung.gradientChinh,
          borderRadius: BorderRadius.circular(GiaoDienChung.boGocLon),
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
                Expanded(
                  child: Text(
                    'Xin chào, ${nguoiDung?.hoTen ?? 'Bạn'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$tongViecMo việc mở',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              hoSo != null && hoSo.viTriMongMuon.isNotEmpty
                  ? 'Đang gợi ý cho ${hoSo.viTriMongMuon.length} vị trí mong muốn của bạn'
                  : 'Cập nhật vị trí mong muốn để nhận gợi ý việc làm chính xác hơn',
              style: const TextStyle(fontSize: 13, color: Colors.white70),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: widget.khiMoTimKiem,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: GiaoDienChung.mauBeMatTheoTheme(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      color: GiaoDienChung.mauChuPhuTheoTheme(context),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tìm vị trí, công ty, kỹ năng...',
                        style: TextStyle(
                          fontSize: 14,
                          color: GiaoDienChung.mauChuPhuTheoTheme(context),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.tune,
                      color: GiaoDienChung.mauChinhTheoTheme(context),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
            if (hoanThien < 85) ...[
              const SizedBox(height: 12),
              InkWell(
                onTap: widget.khiMoHoSo,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Mức độ hoàn thiện hồ sơ: $hoanThien% - Cập nhật ngay',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 13,
                          color: Colors.white,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (hoanThien / 100).clamp(0.0, 1.0),
                        minHeight: 5,
                        backgroundColor: Colors.white.withValues(alpha: 0.24),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

