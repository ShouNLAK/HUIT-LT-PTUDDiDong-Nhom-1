import 'package:flutter/material.dart';
import '../dich_vu/dich_vu_khoi_phuc_firebase.dart';
import '../dieu_khien/dieu_khien_xac_thuc.dart';
import '../man_hinh/chung/man_hinh_doi_mat_khau.dart';
import '../man_hinh/chung/man_hinh_thong_bao.dart';
import '../man_hinh/nha_tuyen_dung/khung_nha_tuyen_dung.dart';
import '../man_hinh/ung_vien/khung_ung_vien.dart';
import '../man_hinh/xac_thuc/man_hinh_dang_nhap.dart';
import '../mo_hinh/nguoi_dung.dart';
import '../tien_ich/chuyen_trang.dart';
import '../tien_ich/giao_dien_chung.dart';
import '../tien_ich/hang_so.dart';
import '../tien_ich/kiem_tra_du_lieu.dart';
import 'khung_trong.dart';

class MenuBenUngDung extends StatelessWidget {
  final VoidCallback? khiMoBanDo;
  final VoidCallback? khiMoHoSo;

  const MenuBenUngDung({super.key, this.khiMoBanDo, this.khiMoHoSo});

  Future<void> _xuLyChuyenVaiTro(BuildContext context) async {
    NguoiDung? hienTai = DieuKhienXacThuc.instance.nguoiDungHienTai;
    if (hienTai == null) {
      return;
    }
    VaiTroNguoiDung vaiTroDich = hienTai.vaiTro == VaiTroNguoiDung.ungVien
        ? VaiTroNguoiDung.nhaTuyenDung
        : VaiTroNguoiDung.ungVien;

    _KetQuaChuyenVaiTro? ketQua = await showDialog<_KetQuaChuyenVaiTro>(
      context: context,
      builder: (_) => _HopThoaiChuyenVaiTro(vaiTroDich: vaiTroDich),
    );
    if (ketQua == null || !ketQua.xacNhan || !context.mounted) {
      return;
    }

    // context của Drawer bị gỡ khỏi cây khi menu đóng, nên giữ context của
    // Navigator để còn báo lỗi và chuyển màn hình sau khi chờ Firestore.
    NavigatorState dieuHuong = Navigator.of(context);
    BuildContext contextGoc = dieuHuong.context;
    dieuHuong.pop();
    String? loi = await DieuKhienXacThuc.instance.chuyenVaiTro(
      vaiTroMoi: vaiTroDich,
      tenCongTy: ketQua.tenCongTy,
    );
    if (!contextGoc.mounted) {
      return;
    }
    if (loi != null) {
      ThongBaoSnackbar.hienThi(contextGoc, loi, laLoi: true);
      return;
    }
    ChuyenTrang.datLamManHinhGoc(
      contextGoc,
      vaiTroDich == VaiTroNguoiDung.nhaTuyenDung
          ? const KhungChinhNhaTuyenDung()
          : const KhungChinhUngVien(),
    );
  }

  Future<void> _moQuanLySaoLuuFirebase(BuildContext context) async {
    Navigator.pop(context);
    bool dangXuLy = false;
    String thongTin = '';

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          Future<void> chayTacVu(Future<String> Function() tacVu) async {
            setModalState(() {
              dangXuLy = true;
              thongTin = 'Đang xử lý đồng bộ dữ liệu...';
            });
            try {
              String ketQua = await tacVu();
              if (!ctx.mounted) {
                return;
              }
              setModalState(() {
                dangXuLy = false;
                thongTin = ketQua;
              });
            } catch (loi) {
              if (!ctx.mounted) {
                return;
              }
              setModalState(() {
                dangXuLy = false;
                thongTin = 'Thao tác thất bại: $loi';
              });
            }
          }

          return AlertDialog(
            title: const Text('Dữ liệu & Sao lưu Firebase'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Danh mục nghề nghiệp, 34 tỉnh thành mới và việc làm được đồng bộ từ Cloud Firestore và tệp khôi phục:',
                    style: TextStyle(fontSize: 13.5),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    DichVuKhoiPhucFirebase.duongDanTepKhoiPhuc,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: GiaoDienChung.mauChinhTheoTheme(ctx),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: dangXuLy
                          ? null
                          : () => chayTacVu(
                              () => DichVuKhoiPhucFirebase.instance
                                  .khoiPhucDuLieuLenFirebase(ghiDe: false),
                            ),
                      icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                      label: const Text('Bổ sung dữ liệu còn thiếu lên Firebase'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: dangXuLy
                          ? null
                          : () => chayTacVu(
                              () => DichVuKhoiPhucFirebase.instance
                                  .khoiPhucDuLieuLenFirebase(ghiDe: true),
                            ),
                      icon: const Icon(Icons.restore, size: 18),
                      label: const Text('Khôi phục chuẩn & Ghi đè lên Firebase'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: dangXuLy
                          ? null
                          : () => chayTacVu(() async {
                              String duongDan = await DichVuKhoiPhucFirebase
                                  .instance
                                  .xuatBanSaoLuuRaMay();
                              return 'Đã xuất tệp sao lưu JSON tại:\n$duongDan';
                            }),
                      icon: const Icon(Icons.download_outlined, size: 18),
                      label: const Text('Xuất bản sao lưu JSON về máy'),
                    ),
                  ),
                  if (thongTin.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: GiaoDienChung.mauChinhNenTheoTheme(ctx),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SelectableText(
                        thongTin,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: GiaoDienChung.mauChuChinhTheoTheme(ctx),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: dangXuLy ? null : () => Navigator.pop(ctx),
                child: const Text('Đóng'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _xuLyDangXuat(BuildContext context) async {
    bool? xacNhan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc muốn đăng xuất khỏi tài khoản?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (xacNhan == true) {
      await DieuKhienXacThuc.instance.dangXuat();
      if (context.mounted) {
        ChuyenTrang.datLamManHinhGoc(context, const ManHinhDangNhap());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    String tenHienThi = nguoiDung?.hoTen ?? 'Người dùng';
    String email = nguoiDung?.email ?? '';
    bool laUngVien = nguoiDung?.vaiTro != VaiTroNguoiDung.nhaTuyenDung;

    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
            decoration: const BoxDecoration(
              gradient: GiaoDienChung.gradientChinh,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnhDaiDienWidget(
                  ten: tenHienThi,
                  duongDanUrl: nguoiDung?.anhDaiDienUrl,
                  duongDanNoiBo: nguoiDung?.anhDaiDienNoiBo,
                  banKinh: 30,
                ),
                const SizedBox(height: 12),
                Text(
                  tenHienThi,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    nguoiDung?.vaiTro.tenHienThi ?? 'Ứng viên',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_none),
                  title: const Text('Thông báo'),
                  onTap: () {
                    Navigator.pop(context);
                    ChuyenTrang.moManHinh(context, const ManHinhThongBao());
                  },
                ),
                if (khiMoBanDo != null)
                  ListTile(
                    leading: const Icon(Icons.map_outlined),
                    title: const Text('Bản đồ việc làm'),
                    onTap: () {
                      Navigator.pop(context);
                      khiMoBanDo!();
                    },
                  ),
                if (khiMoHoSo != null)
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: const Text('Hồ sơ cá nhân'),
                    onTap: () {
                      Navigator.pop(context);
                      khiMoHoSo!();
                    },
                  ),
                ListTile(
                  leading: Icon(
                    laUngVien ? Icons.business_center_outlined : Icons.work_outline,
                    color: GiaoDienChung.mauChinhTheoTheme(context),
                  ),
                  title: Text(
                    laUngVien
                        ? 'Chuyển sang Nhà tuyển dụng (Đăng tin)'
                        : 'Chuyển sang Ứng viên (Tìm việc)',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: GiaoDienChung.mauChinhTheoTheme(context),
                    ),
                  ),
                  onTap: () => _xuLyChuyenVaiTro(context),
                ),
                ListTile(
                  leading: const Icon(Icons.cloud_sync_outlined),
                  title: const Text('Dữ liệu & Sao lưu Firebase'),
                  onTap: () => _moQuanLySaoLuuFirebase(context),
                ),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: DieuKhienXacThuc.cheDoGiaoDien,
                  builder: (context, cheDo, child) {
                    bool dangToi = cheDo == ThemeMode.dark;
                    return SwitchListTile(
                      secondary: Icon(
                        dangToi ? Icons.dark_mode : Icons.light_mode_outlined,
                        color: GiaoDienChung.mauChinhTheoTheme(context),
                      ),
                      title: const Text('Giao diện tối'),
                      subtitle: Text(
                        dangToi ? 'Đang bật chế độ ban đêm' : 'Chế độ ban ngày',
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: dangToi,
                      onChanged: (bat) {
                        DieuKhienXacThuc.instance.chuyenCheDoGiaoDien(
                          bat ? ThemeMode.dark : ThemeMode.light,
                        );
                      },
                    );
                  },
                ),
                if (nguoiDung?.kenhDangNhap == KenhDangNhap.email)
                  ListTile(
                    leading: const Icon(Icons.lock_outline),
                    title: const Text('Đổi mật khẩu'),
                    onTap: () {
                      Navigator.pop(context);
                      ChuyenTrang.moManHinh(
                        context,
                        const ManHinhDoiMatKhau(),
                      );
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Thông tin ứng dụng'),
                  onTap: () {
                    Navigator.pop(context);
                    showAboutDialog(
                      context: context,
                      applicationName: DuLieuHangSo.tenUngDung,
                      applicationVersion: '1.1.0',
                      children: const [
                        Text(
                          'Ứng dụng kết nối tuyển dụng JobConnect - Đồ án môn Lập trình phát triển ứng dụng di động (Nhóm 1 - HUIT).',
                        ),
                      ],
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    Icons.logout,
                    color: GiaoDienChung.mauLoiTheoTheme(context),
                  ),
                  title: Text(
                    'Đăng xuất',
                    style: TextStyle(
                      color: GiaoDienChung.mauLoiTheoTheme(context),
                    ),
                  ),
                  onTap: () => _xuLyDangXuat(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HopThoaiChuyenVaiTro extends StatefulWidget {
  final VaiTroNguoiDung vaiTroDich;

  const _HopThoaiChuyenVaiTro({required this.vaiTroDich});

  @override
  State<_HopThoaiChuyenVaiTro> createState() => _HopThoaiChuyenVaiTroState();
}

class _HopThoaiChuyenVaiTroState extends State<_HopThoaiChuyenVaiTro> {
  final GlobalKey<FormState> _khoaForm = GlobalKey<FormState>();
  final TextEditingController _tenCongTyCtrl = TextEditingController();

  @override
  void dispose() {
    _tenCongTyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool sangNtd = widget.vaiTroDich == VaiTroNguoiDung.nhaTuyenDung;
    return AlertDialog(
      title: Text('Chuyển sang ${widget.vaiTroDich.tenHienThi}'),
      content: Form(
        key: _khoaForm,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sangNtd
                  ? 'Bạn muốn kích hoạt giao diện Nhà tuyển dụng để đăng tin tuyển dụng và duyệt hồ sơ ứng viên?'
                  : 'Bạn muốn chuyển về giao diện Ứng viên để tìm việc làm và quản lý CV?',
            ),
            if (sangNtd) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _tenCongTyCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tên công ty (nếu mới tạo)',
                  hintText: 'Để trống nếu đã có hồ sơ công ty',
                ),
                validator: (v) => KiemTraDuLieu.kiemTraDoDaiToiDa(
                  v,
                  'Tên công ty',
                  200,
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
            if (!_khoaForm.currentState!.validate()) {
              return;
            }
            Navigator.pop(
              context,
              _KetQuaChuyenVaiTro(
                xacNhan: true,
                tenCongTy: _tenCongTyCtrl.text.trim(),
              ),
            );
          },
          child: const Text('Xác nhận'),
        ),
      ],
    );
  }
}

class _KetQuaChuyenVaiTro {
  final bool xacNhan;
  final String tenCongTy;

  const _KetQuaChuyenVaiTro({
    required this.xacNhan,
    required this.tenCongTy,
  });
}
