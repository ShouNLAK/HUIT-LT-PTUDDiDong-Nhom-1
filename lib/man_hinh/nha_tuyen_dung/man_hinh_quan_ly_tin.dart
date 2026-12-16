import 'package:flutter/material.dart';
import '../../dieu_khien/dieu_khien_viec_lam.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../thanh_phan/hieu_ung_xuat_hien.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import 'man_hinh_bieu_mau_tin.dart';
import 'man_hinh_chi_tiet_tin_nha_tuyen_dung.dart';

class ManHinhQuanLyTin extends StatefulWidget {
  final VoidCallback khiMoDangTin;

  const ManHinhQuanLyTin({super.key, required this.khiMoDangTin});

  @override
  State<ManHinhQuanLyTin> createState() => _ManHinhQuanLyTinState();
}

class _ManHinhQuanLyTinState extends State<ManHinhQuanLyTin> {
  final TextEditingController _timKiem = TextEditingController();
  final ValueNotifier<String> _boLocTrangThai = ValueNotifier('tat_ca');

  @override
  void dispose() {
    _timKiem.dispose();
    _boLocTrangThai.dispose();
    super.dispose();
  }

  Future<void> _xacNhanXoaTin(ViecLam viec) async {
    bool? xacNhan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa tin tuyển dụng'),
        content: Text(
          'Bạn có chắc muốn xóa tin "${viec.tieuDe}"? Thao tác này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: GiaoDienChung.mauLoi,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa tin'),
          ),
        ],
      ),
    );
    if (xacNhan != true) {
      return;
    }
    String? loi = await DieuKhienViecLam.instance.xoaViecLam(viec.maViecLam);
    if (!mounted) {
      return;
    }
    if (loi != null && loi.startsWith('Tin đang có ')) {
      final String thongBaoCanhBao = loi;
      String? luaChon = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Cảnh báo còn đơn ứng tuyển'),
          content: Text(thongBaoCanhBao),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'huy'),
              child: const Text('Hủy'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, 'dong'),
              child: const Text('Đóng tin thay thế'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: GiaoDienChung.mauLoi,
              ),
              onPressed: () => Navigator.pop(ctx, 'xoa'),
              child: const Text('Vẫn xóa tin'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (luaChon == 'dong') {
        String? loiDong = await DieuKhienViecLam.instance.doiTrangThaiViecLam(
          viec.maViecLam,
          TrangThaiViecLam.daDong,
        );
        if (!mounted) return;
        ThongBaoSnackbar.hienThi(
          context,
          loiDong ?? 'Đã đóng tuyển dụng để giữ nguyên lịch sử ứng viên.',
          laLoi: loiDong != null,
          laThanhCong: loiDong == null,
        );
        return;
      } else if (luaChon == 'xoa') {
        loi = await DieuKhienViecLam.instance.xoaViecLam(
          viec.maViecLam,
          xacNhanXoaNeuCoDon: true,
        );
        if (!mounted) return;
      } else {
        return;
      }
    }
    if (loi != null) {
      ThongBaoSnackbar.hienThi(context, loi, laLoi: true);
    } else {
      ThongBaoSnackbar.hienThi(context, 'Đã xóa tin tuyển dụng.');
    }
  }

  @override
  Widget build(BuildContext context) {
    String maNtd =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';

    return Column(
      children: [
        Container(
          color: GiaoDienChung.mauBeMatTheoTheme(context),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Column(
            children: [
              TextField(
                controller: _timKiem,
                decoration: InputDecoration(
                  hintText: 'Tìm theo tiêu đề, địa điểm, ngành nghề...',
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _timKiem,
                    builder: (context, giaTri, _) => giaTri.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: _timKiem.clear,
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              StreamBuilder<List<ViecLam>>(
                initialData: DieuKhienViecLam.instance.viecTheoNhaTuyenDungDaTai(
                  maNtd,
                ),
                stream: DieuKhienViecLam.instance.luongViecTheoNhaTuyenDung(
                  maNtd,
                ),
                builder: (context, snapDem) {
                  int tongTin = snapDem.data?.length ?? 0;
                  return ValueListenableBuilder<String>(
                    valueListenable: _boLocTrangThai,
                    builder: (context, boLocHienTai, _) => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: Text('Tất cả ($tongTin)'),
                            selected: boLocHienTai == 'tat_ca',
                            onSelected: (_) => _boLocTrangThai.value = 'tat_ca',
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('Đang mở'),
                            selected: boLocHienTai == 'dang_mo',
                            onSelected: (_) =>
                                _boLocTrangThai.value = 'dang_mo',
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('Đã đóng / Hết hạn'),
                            selected: boLocHienTai == 'da_dong',
                            onSelected: (_) =>
                                _boLocTrangThai.value = 'da_dong',
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<ViecLam>>(
            initialData: DieuKhienViecLam.instance.viecTheoNhaTuyenDungDaTai(
              maNtd,
            ),
            stream: DieuKhienViecLam.instance.luongViecTheoNhaTuyenDung(maNtd),
            builder: (context, snapshot) {
              if (!snapshot.hasData &&
                  snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError && !snapshot.hasData) {
                return const KhungTrong(
                  tieuDe: 'Không tải được danh sách tin',
                  moTa: 'Vui lòng kiểm tra kết nối mạng hoặc thử lại sau.',
                  bieuTuong: Icons.cloud_off_outlined,
                );
              }
              List<ViecLam> tatCa = snapshot.data ?? [];
              return ListenableBuilder(
                listenable: Listenable.merge([_timKiem, _boLocTrangThai]),
                builder: (context, _) {
                  String tuKhoa = DinhDang.chuanHoaChuoiTimKiem(_timKiem.text);
                  String boLoc = _boLocTrangThai.value;
                  List<ViecLam> hienThi = tatCa.where((v) {
                    if (boLoc == 'dang_mo' && !v.dangNhanHoSo) {
                      return false;
                    }
                    if (boLoc == 'da_dong' && v.dangNhanHoSo) {
                      return false;
                    }
                    if (tuKhoa.isNotEmpty) {
                      String noiDung = DinhDang.chuanHoaChuoiTimKiem(
                        '${v.tieuDe} ${v.diaDiem} ${v.nganhNghe}',
                      );
                      if (!noiDung.contains(tuKhoa)) {
                        return false;
                      }
                    }
                    return true;
                  }).toList();

                  if (hienThi.isEmpty) {
                    return KhungTrong(
                      tieuDe: 'Chưa có tin tuyển dụng nào',
                      moTa:
                          'Bấm nút bên dưới để đăng tin tuyển dụng đầu tiên.',
                      nhanNut: 'Đăng tin mới',
                      khiBamNut: widget.khiMoDangTin,
                    );
                  }
                  return ListView.separated(
                    key: const PageStorageKey('quan_ly_tin_danh_sach'),
                    padding: const EdgeInsets.all(16),
                    itemCount: hienThi.length,
                    separatorBuilder: (context, i) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      ViecLam viec = hienThi[index];
                      bool mo = viec.dangNhanHoSo;
                      return HieuUngXuatHien(
                        key: ValueKey<String>(viec.maViecLam),
                        chiSo: index,
                        child: Card(
                          child: InkWell(
                              borderRadius: BorderRadius.circular(
                                GiaoDienChung.boGocVua,
                              ),
                              onTap: () {
                                ChuyenTrang.moManHinh(
                                  context,
                                  ManHinhChiTietTinNhaTuyenDung(viecLam: viec),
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
                                          child: Text(
                                            viec.tieuDe,
                                            style: const TextStyle(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        NhanTrangThai(
                                          nhan: mo
                                              ? 'Đang mở'
                                              : (viec.daHetHan
                                                    ? 'Hết hạn'
                                                    : 'Đã đóng'),
                                          mauChu: mo
                                              ? GiaoDienChung
                                                    .mauThanhCongTheoTheme(
                                                  context,
                                                )
                                              : GiaoDienChung.mauLoiTheoTheme(
                                                  context,
                                                ),
                                          mauNen: mo
                                              ? GiaoDienChung
                                                    .mauThanhCongNenTheoTheme(
                                                  context,
                                                )
                                              : GiaoDienChung
                                                    .mauLoiNenTheoTheme(
                                                  context,
                                                ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${viec.chuoiMucLuong} • ${viec.diaDiem} • ${viec.hinhThucLamViec}',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        color: GiaoDienChung.mauChuPhuTheoTheme(
                                          context,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${viec.soLuongUngVien} ứng viên • Hạn: ${DinhDang.dinhDangNgay(viec.hanNop)}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                              color: GiaoDienChung
                                                  .mauChinhTheoTheme(context),
                                            ),
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (lenh) async {
                                            if (lenh == 'sua') {
                                              ChuyenTrang.moManHinh(
                                                context,
                                                ManHinhBieuMauViecLam(
                                                  viecCanSua: viec,
                                                ),
                                              );
                                            } else if (lenh == 'nhan_ban') {
                                              ChuyenTrang.moManHinh(
                                                context,
                                                ManHinhBieuMauViecLam(
                                                  viecCanSua: viec,
                                                  laNhanBan: true,
                                                ),
                                              );
                                            } else if (lenh == 'trang_thai') {
                                              TrangThaiViecLam moi =
                                                  viec.trangThai ==
                                                          TrangThaiViecLam
                                                              .dangMo
                                                      ? TrangThaiViecLam.daDong
                                                      : TrangThaiViecLam.dangMo;
                                              String? loi =
                                                  await DieuKhienViecLam
                                                      .instance
                                                      .doiTrangThaiViecLam(
                                                        viec.maViecLam,
                                                        moi,
                                                      );
                                              if (!context.mounted) {
                                                return;
                                              }
                                              ThongBaoSnackbar.hienThi(
                                                context,
                                                loi ??
                                                    (moi ==
                                                            TrangThaiViecLam
                                                                .daDong
                                                        ? 'Đã đóng tuyển dụng.'
                                                        : 'Đã mở lại tuyển dụng.'),
                                                laLoi: loi != null,
                                                laThanhCong: loi == null,
                                              );
                                            } else if (lenh == 'xoa') {
                                              _xacNhanXoaTin(viec);
                                            }
                                          },
                                          itemBuilder: (ctx) => [
                                            const PopupMenuItem(
                                              value: 'sua',
                                              child: Text('Chỉnh sửa tin'),
                                            ),
                                            const PopupMenuItem(
                                              value: 'nhan_ban',
                                              child: Text('Nhân bản tin mới'),
                                            ),
                                            PopupMenuItem(
                                              value: 'trang_thai',
                                              child: Text(
                                                viec.trangThai ==
                                                        TrangThaiViecLam.dangMo
                                                    ? 'Đóng tuyển dụng'
                                                    : 'Mở lại tuyển dụng',
                                              ),
                                            ),
                                            PopupMenuItem(
                                              value: 'xoa',
                                              child: Text(
                                                'Xóa tin',
                                                style: TextStyle(
                                                  color: GiaoDienChung
                                                      .mauLoiTheoTheme(context),
                                                ),
                                              ),
                                            ),
                                          ],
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
                    );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

