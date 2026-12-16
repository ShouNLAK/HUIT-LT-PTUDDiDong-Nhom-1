import 'dart:async';
import 'package:flutter/material.dart';
import '../../dieu_khien/dieu_khien_ung_tuyen.dart';
import '../../dieu_khien/dieu_khien_viec_lam.dart';
import '../../mo_hinh/don_ung_tuyen.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../thanh_phan/hieu_ung_xuat_hien.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/nut_bam_xu_ly.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import 'man_hinh_bieu_mau_tin.dart';
import 'man_hinh_xem_cv_ung_vien.dart';

class ManHinhChiTietTinNhaTuyenDung extends StatefulWidget {
  final ViecLam viecLam;

  const ManHinhChiTietTinNhaTuyenDung({super.key, required this.viecLam});

  @override
  State<ManHinhChiTietTinNhaTuyenDung> createState() =>
      _ManHinhChiTietTinNhaTuyenDungState();
}

class _ManHinhChiTietTinNhaTuyenDungState
    extends State<ManHinhChiTietTinNhaTuyenDung> {
  late ViecLam _viecHienTai;
  StreamSubscription<List<ViecLam>>? _ngheTin;

  @override
  void initState() {
    super.initState();
    _viecHienTai = widget.viecLam;
    _ngheTin = DieuKhienViecLam.instance
        .luongViecTheoNhaTuyenDung(widget.viecLam.maNhaTuyenDung)
        .listen((danhSach) {
          for (ViecLam viec in danhSach) {
            if (viec.maViecLam == _viecHienTai.maViecLam && mounted) {
              setState(() => _viecHienTai = viec);
            }
          }
        }, onError: (_) {});
  }

  @override
  void dispose() {
    _ngheTin?.cancel();
    super.dispose();
  }

  Future<void> _chuyenTrangThai() async {
    TrangThaiViecLam moi = _viecHienTai.trangThai == TrangThaiViecLam.dangMo
        ? TrangThaiViecLam.daDong
        : TrangThaiViecLam.dangMo;
    String? loi = await DieuKhienViecLam.instance.doiTrangThaiViecLam(
      _viecHienTai.maViecLam,
      moi,
    );
    if (!mounted) {
      return;
    }
    if (loi != null) {
      ThongBaoSnackbar.hienThi(context, loi, laLoi: true);
      return;
    }
    setState(() => _viecHienTai = _viecHienTai.copyWith(trangThai: moi));
    ThongBaoSnackbar.hienThi(
      context,
      moi == TrangThaiViecLam.daDong
          ? 'Đã đóng tin tuyển dụng.'
          : 'Đã mở lại tin tuyển dụng.',
    );
  }

  @override
  Widget build(BuildContext context) {
    bool mo = _viecHienTai.dangNhanHoSo;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết tin tuyển dụng'),
        actions: [
          IconButton(
            tooltip: 'Sửa tin',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => ChuyenTrang.moManHinh<ViecLam>(
              context,
              ManHinhBieuMauViecLam(viecCanSua: _viecHienTai),
            ),
          ),
          IconButton(
            tooltip: _viecHienTai.trangThai == TrangThaiViecLam.dangMo
                ? 'Đóng tin'
                : 'Mở lại tin',
            icon: Icon(
              _viecHienTai.trangThai == TrangThaiViecLam.dangMo
                  ? Icons.pause_circle_outline
                  : Icons.play_circle_outline,
            ),
            onPressed: _chuyenTrangThai,
          ),
        ],
      ),
      body: StreamBuilder<List<DonUngTuyen>>(
        initialData: DieuKhienUngTuyen.instance.donTheoViecLamDaTai(
          _viecHienTai.maViecLam,
          maNhaTuyenDung: _viecHienTai.maNhaTuyenDung,
        ),
        stream: DieuKhienUngTuyen.instance.luongDonTheoViecLam(
          _viecHienTai.maViecLam,
          maNhaTuyenDung: _viecHienTai.maNhaTuyenDung,
        ),
        builder: (context, snapshot) {
          if (snapshot.hasError && !snapshot.hasData) {
            return const KhungTrong(
              tieuDe: 'Không tải được danh sách ứng viên',
              moTa: 'Vui lòng kiểm tra kết nối mạng hoặc thử lại sau.',
              bieuTuong: Icons.cloud_off_outlined,
            );
          }
          List<DonUngTuyen> ungVien = snapshot.data ?? [];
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
                              child: Text(
                                _viecHienTai.tieuDe,
                                style: const TextStyle(
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            NhanTrangThai(
                              nhan: _viecHienTai.nhanTinhTrang,
                              mauChu: mo
                                  ? GiaoDienChung.mauThanhCongTheoTheme(context)
                                  : GiaoDienChung.mauLoiTheoTheme(context),
                              mauNen: mo
                                  ? GiaoDienChung.mauThanhCongNenTheoTheme(
                                      context,
                                    )
                                  : GiaoDienChung.mauLoiNenTheoTheme(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_viecHienTai.chuoiMucLuong} • ${_viecHienTai.diaDiem} • ${_viecHienTai.hinhThucLamViec}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: GiaoDienChung.mauNhanTheoTheme(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Cấp bậc: ${_viecHienTai.capBac} • Hạn nộp: ${DinhDang.dinhDangNgay(_viecHienTai.hanNop)}',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: GiaoDienChung.mauChuPhuTheoTheme(context),
                          ),
                        ),
                        if (_viecHienTai.soLuongTuyen > 0) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Đã tuyển ${_viecHienTai.soLuongDaTuyen}/${_viecHienTai.soLuongTuyen} người',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Danh sách ứng viên ứng tuyển (${ungVien.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              if (ungVien.isEmpty)
                const KhungTrong(
                  tieuDe: 'Chưa có ứng viên nộp đơn',
                  moTa: 'Hồ sơ nộp vào tin này sẽ tự động hiển thị tại đây.',
                )
              else
                ...ungVien.asMap().entries.map(
                  (entry) => HieuUngXuatHien(
                    chiSo: entry.key + 1,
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
                          'CV: ${entry.value.tenCv} • ${DinhDang.dinhDangNgay(entry.value.ngayNop)}',
                          maxLines: 1,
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
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nội dung mô tả công việc',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(_viecHienTai.moTa),
                      const SizedBox(height: 12),
                      const Text(
                        'Yêu cầu ứng viên',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(_viecHienTai.yeuCau),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
