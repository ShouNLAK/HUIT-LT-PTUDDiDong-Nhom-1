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

class ManHinhThongBao extends StatefulWidget {
  const ManHinhThongBao({super.key});

  @override
  State<ManHinhThongBao> createState() => _ManHinhThongBaoState();
}

class _ManHinhThongBaoState extends State<ManHinhThongBao> {
  String _boLocVaiTro = 'tat_ca';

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

  Color _chonMauVaiTro(BuildContext context, String vaiTro) {
    if (vaiTro == 'Nhà tuyển dụng') {
      return GiaoDienChung.mauNhanTheoTheme(context);
    }
    if (vaiTro == 'Ứng viên') {
      return GiaoDienChung.mauChinhTheoTheme(context);
    }
    return GiaoDienChung.mauChuPhuTheoTheme(context);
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
        ThongBaoSnackbar.hienThi(context, tb.tieuDeKhongNhan);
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
    bool cungMotTaiKhoan = don.maNhaTuyenDung == don.maUngVien;
    bool laNhaTuyenDungNhan = cungMotTaiKhoan
        ? tb.vaiTroNguoiNhan == 'Nhà tuyển dụng'
        : (nguoiDung != null && don.maNhaTuyenDung == nguoiDung.maNguoiDung);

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

  Widget _nutLocVaiTro({
    required String ma,
    required String nhan,
    required int soLuong,
  }) {
    bool dangChon = _boLocVaiTro == ma;
    return ChoiceChip(
      selected: dangChon,
      label: Text('$nhan ($soLuong)'),
      onSelected: (_) => setState(() => _boLocVaiTro = ma),
    );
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
          List<ThongBaoUngDung> tatCa = snapshot.data ?? [];
          if (tatCa.isEmpty) {
            return const KhungTrong(
              tieuDe: 'Chưa có thông báo nào',
              moTa:
                  'Thông báo về đơn ứng tuyển và lịch phỏng vấn sẽ hiển thị tại đây.',
              bieuTuong: Icons.notifications_off_outlined,
            );
          }

          int soUngVien = tatCa
              .where((tb) => tb.vaiTroNguoiNhan == 'Ứng viên')
              .length;
          int soNhaTuyenDung = tatCa
              .where((tb) => tb.vaiTroNguoiNhan == 'Nhà tuyển dụng')
              .length;

          List<ThongBaoUngDung> danhSachLoc = tatCa.where((tb) {
            if (_boLocVaiTro == 'ung_vien') {
              return tb.vaiTroNguoiNhan == 'Ứng viên';
            }
            if (_boLocVaiTro == 'nha_tuyen_dung') {
              return tb.vaiTroNguoiNhan == 'Nhà tuyển dụng';
            }
            return true;
          }).toList();

          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    _nutLocVaiTro(
                      ma: 'tat_ca',
                      nhan: 'Tất cả',
                      soLuong: tatCa.length,
                    ),
                    const SizedBox(width: 8),
                    _nutLocVaiTro(
                      ma: 'ung_vien',
                      nhan: 'Ứng viên',
                      soLuong: soUngVien,
                    ),
                    const SizedBox(width: 8),
                    _nutLocVaiTro(
                      ma: 'nha_tuyen_dung',
                      nhan: 'Nhà tuyển dụng',
                      soLuong: soNhaTuyenDung,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: danhSachLoc.isEmpty
                    ? const KhungTrong(
                        tieuDe: 'Không có thông báo ở vai trò này',
                        moTa: 'Chọn "Tất cả" để xem toàn bộ thông báo của cả hai vai trò.',
                        bieuTuong: Icons.filter_list_off_outlined,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: danhSachLoc.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          ThongBaoUngDung tb = danhSachLoc[index];
                          Color mau = _chonMau(context, tb.loai);
                          String vaiTroNhan = tb.vaiTroNguoiNhan;
                          Color mauVaiTro = _chonMauVaiTro(context, vaiTroNhan);

                          return Card(
                            color: tb.daDoc
                                ? GiaoDienChung.mauBeMatTheoTheme(context)
                                : (GiaoDienChung.laCheDoToi(context)
                                      ? const Color(0xFF172554)
                                      : GiaoDienChung.mauThongTinNen
                                            .withValues(alpha: 0.45)),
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
                                child: Icon(
                                  _chonBieuTuong(tb.loai),
                                  color: mau,
                                  size: 22,
                                ),
                              ),
                              title: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 4),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: mauVaiTro.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: mauVaiTro.withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Text(
                                      vaiTroNhan == 'Chung'
                                          ? 'Thông báo chung'
                                          : 'Dành cho: $vaiTroNhan',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: mauVaiTro,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          tb.tieuDeKhongNhan,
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
                                            color: GiaoDienChung
                                                .mauChinhTheoTheme(context),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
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
                                      color: GiaoDienChung.mauChuPhuTheoTheme(
                                        context,
                                      ),
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    DinhDang.thoiGianTuongDoi(tb.ngayTao),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: GiaoDienChung.mauChuPhuTheoTheme(
                                        context,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () => _moChiTietThongBao(context, tb),
                              trailing: IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () {
                                  DieuKhienThongBao.instance.xoaThongBao(
                                    tb.maThongBao,
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
