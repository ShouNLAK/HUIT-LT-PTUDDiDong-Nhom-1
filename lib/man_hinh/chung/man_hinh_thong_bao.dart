import 'package:flutter/material.dart';
import '../../dieu_khien/dieu_khien_thong_bao.dart';
import '../../dieu_khien/dieu_khien_ung_tuyen.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/don_ung_tuyen.dart';
import '../../mo_hinh/nguoi_dung.dart';
import '../../mo_hinh/thong_bao.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../nha_tuyen_dung/man_hinh_xem_cv_ung_vien.dart';
import '../ung_vien/man_hinh_don_ung_tuyen.dart';

class ManHinhThongBao extends StatelessWidget {
  const ManHinhThongBao({super.key});

  IconData _chonBieuTuong(LoaiThongBao loai) {
    switch (loai) {
      case LoaiThongBao.ungTuyenMoi:
        return Icons.assignment_ind_outlined;
      case LoaiThongBao.moiPhongVan:
        return Icons.event_available_outlined;
      case LoaiThongBao.trungTuyen:
        return Icons.verified_outlined;
      case LoaiThongBao.tuChoi:
        return Icons.info_outline;
      case LoaiThongBao.phanHoiPhongVan:
        return Icons.event_repeat_outlined;
      case LoaiThongBao.phanHoiNhanViec:
        return Icons.how_to_reg_outlined;
      case LoaiThongBao.tinNhanDon:
        return Icons.forum_outlined;
      case LoaiThongBao.heThong:
        return Icons.notifications_none;
    }
  }

  Color _chonMau(BuildContext context, LoaiThongBao loai) {
    switch (loai) {
      case LoaiThongBao.ungTuyenMoi:
        return GiaoDienChung.mauChinhTheoTheme(context);
      case LoaiThongBao.moiPhongVan:
        return GiaoDienChung.mauCanhBaoTheoTheme(context);
      case LoaiThongBao.trungTuyen:
        return GiaoDienChung.mauThanhCongTheoTheme(context);
      case LoaiThongBao.tuChoi:
        return GiaoDienChung.mauLoiTheoTheme(context);
      case LoaiThongBao.phanHoiPhongVan:
        return GiaoDienChung.mauNhanTheoTheme(context);
      case LoaiThongBao.phanHoiNhanViec:
        return GiaoDienChung.mauThanhCongTheoTheme(context);
      case LoaiThongBao.tinNhanDon:
        return GiaoDienChung.mauThongTinTheoTheme(context);
      case LoaiThongBao.heThong:
        return GiaoDienChung.mauChuPhuTheoTheme(context);
    }
  }

  Future<void> _moChiTietThongBao(
    BuildContext context,
    ThongBaoUngDung tb,
  ) async {
    if (!tb.daDoc) {
      await DieuKhienThongBao.instance.danhDauDaDoc(tb.maThongBao);
    }
    String? maLienKet = tb.maLienKet?.trim();
    if (maLienKet == null || maLienKet.isEmpty) {
      if (context.mounted) {
        ThongBaoSnackbar.hienThi(context, tb.tieuDe);
      }
      return;
    }

    DonUngTuyen? don = await DieuKhienUngTuyen.instance.layDonTheoMa(
      maLienKet,
    );
    if (!context.mounted) {
      return;
    }
    if (don == null) {
      ThongBaoSnackbar.hienThi(
        context,
        'Đơn ứng tuyển hoặc tài liệu liên quan đã bị xóa hoặc không còn khả dụng.',
        laLoi: true,
      );
      return;
    }

    NguoiDung? nguoiDung = DieuKhienXacThuc.instance.nguoiDungHienTai;
    bool laNhaTuyenDungNhan =
        nguoiDung != null && don.maNhaTuyenDung == nguoiDung.maNguoiDung;

    if (laNhaTuyenDungNhan) {
      await ChuyenTrang.moManHinh(
        context,
        ManHinhXemCvUngVien(donUngTuyen: don),
      );
    } else {
      await ChuyenTrang.moManHinh(
        context,
        ManHinhChiTietDon(donUngTuyen: don),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String maNguoiDung =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        actions: [
          if (maNguoiDung.isNotEmpty)
            TextButton(
              onPressed: () async {
                String? loi = await DieuKhienThongBao.instance
                    .danhDauTatCaDaDoc(maNguoiDung);
                if (context.mounted) {
                  ThongBaoSnackbar.hienThi(
                    context,
                    loi ?? 'Đã đánh dấu tất cả là đã đọc',
                    laLoi: loi != null,
                    laThanhCong: loi == null,
                  );
                }
              },
              child: const Text('Đọc tất cả'),
            ),
        ],
      ),
      body: StreamBuilder<List<ThongBaoUngDung>>(
        initialData: DieuKhienThongBao.instance.thongBaoDaTai(maNguoiDung),
        stream: DieuKhienThongBao.instance.luongThongBao(maNguoiDung),
        builder: (context, snapshot) {
          if (!snapshot.hasData &&
              snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError && !snapshot.hasData) {
            return const KhungTrong(
              tieuDe: 'Không tải được thông báo',
              moTa: 'Vui lòng kiểm tra kết nối mạng hoặc thử lại sau.',
              bieuTuong: Icons.cloud_off_outlined,
            );
          }
          List<ThongBaoUngDung> danhSach = snapshot.data ?? [];
          if (danhSach.isEmpty) {
            return const KhungTrong(
              tieuDe: 'Chưa có thông báo nào',
              moTa:
                  'Thông báo về đơn ứng tuyển và lịch phỏng vấn sẽ hiển thị tại đây.',
              bieuTuong: Icons.notifications_off_outlined,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: danhSach.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              ThongBaoUngDung tb = danhSach[index];
              Color mau = _chonMau(context, tb.loai);
              return Card(
                color: tb.daDoc
                    ? GiaoDienChung.mauBeMatTheoTheme(context)
                    : (GiaoDienChung.laCheDoToi(context)
                          ? const Color(0xFF172554)
                          : GiaoDienChung.mauThongTinNen.withValues(
                              alpha: 0.45,
                            )),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: mau.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_chonBieuTuong(tb.loai), color: mau, size: 22),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          tb.tieuDe,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: tb.daDoc
                                ? FontWeight.w600
                                : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!tb.daDoc)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: GiaoDienChung.mauChinhTheoTheme(context),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        tb.noiDung,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: GiaoDienChung.mauChuPhuTheoTheme(context),
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        DinhDang.thoiGianTuongDoi(tb.ngayTao),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: GiaoDienChung.mauChuPhuTheoTheme(context),
                        ),
                      ),
                    ],
                  ),
                  onTap: () => _moChiTietThongBao(context, tb),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      DieuKhienThongBao.instance.xoaThongBao(tb.maThongBao);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
