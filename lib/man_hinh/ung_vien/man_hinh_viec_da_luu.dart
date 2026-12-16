import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../dieu_khien/dieu_khien_viec_lam.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/ho_so_ung_vien.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/khung_xuong_tai_du_lieu.dart';
import '../../thanh_phan/the_viec_lam.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/dinh_dang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import 'man_hinh_chi_tiet_viec.dart';

class ManHinhViecDaLuu extends StatefulWidget {
  const ManHinhViecDaLuu({super.key});

  @override
  State<ManHinhViecDaLuu> createState() => _ManHinhViecDaLuuState();
}

class _ManHinhViecDaLuuState extends State<ManHinhViecDaLuu> {
  final ValueNotifier<bool> _cheDoSoSanh = ValueNotifier(false);
  final ValueNotifier<Set<String>> _maDaChon = ValueNotifier(<String>{});

  @override
  void initState() {
    super.initState();
    DieuKhienXacThuc.boDemCapNhatHoSo.addListener(_tinhLaiPhuHop);
  }

  void _tinhLaiPhuHop() => setState(() {});

  @override
  void dispose() {
    DieuKhienXacThuc.boDemCapNhatHoSo.removeListener(_tinhLaiPhuHop);
    _cheDoSoSanh.dispose();
    _maDaChon.dispose();
    super.dispose();
  }

  void _chuyenChonViec(String maViec) {
    HapticFeedback.selectionClick();
    Set<String> capNhat = Set<String>.from(_maDaChon.value);
    if (capNhat.contains(maViec)) {
      capNhat.remove(maViec);
    } else {
      if (capNhat.length >= 3) {
        ThongBaoSnackbar.hienThi(
          context,
          'Chỉ có thể so sánh tối đa 3 việc làm cùng lúc.',
        );
        return;
      }
      capNhat.add(maViec);
    }
    _maDaChon.value = capNhat;
  }

  void _moBangSoSanh(List<ViecLam> danhSachDaChon, HoSoUngVien? hoSo) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        expand: false,
        builder: (context, scrollCtrl) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'So sánh ${danhSachDaChon.length} việc làm',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollCtrl,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowHeight: 74,
                        dataRowMinHeight: 48,
                        dataRowMaxHeight: 96,
                        columnSpacing: 18,
                        columns: [
                          const DataColumn(
                            label: Text(
                              'Tiêu chí',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          ...danhSachDaChon.map(
                            (v) => DataColumn(
                              label: SizedBox(
                                width: 145,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      v.tieuDe,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: GiaoDienChung.mauChinhTheoTheme(
                                          context,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      v.tenCongTy,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 11.5),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                        rows: [
                          _dongSoSanh('Mức lương', danhSachDaChon, (v) => v.chuoiMucLuong, noiBat: true),
                          _dongSoSanh('Địa điểm', danhSachDaChon, (v) => v.diaDiem),
                          _dongSoSanh('Hình thức', danhSachDaChon, (v) => v.hinhThucLamViec),
                          _dongSoSanh('Cấp bậc', danhSachDaChon, (v) => v.capBac),
                          _dongSoSanh(
                            'Hạn nộp',
                            danhSachDaChon,
                            (v) => '${DinhDang.dinhDangNgay(v.hanNop)} (${v.soNgayConLai < 0 ? 0 : v.soNgayConLai} ngày)',
                          ),
                          _dongSoSanh(
                            'Tình trạng',
                            danhSachDaChon,
                            (v) => v.dangNhanHoSo && v.chuoiSoCho.isNotEmpty
                                ? v.chuoiSoCho
                                : v.nhanTinhTrang,
                          ),
                          if (hoSo != null)
                            _dongSoSanh(
                              'Mức phù hợp',
                              danhSachDaChon,
                              (v) => v.dangNhanHoSo
                                  ? '${DieuKhienViecLam.instance.tinhDiemPhuHop(v, hoSo)}%'
                                  : 'Không tính',
                              noiBat: true,
                            ),
                          _dongSoSanh(
                            'Kỹ năng',
                            danhSachDaChon,
                            (v) => v.kyNangYeuCau.isEmpty
                                ? 'Không yêu cầu'
                                : v.kyNangYeuCau.take(4).join(', '),
                          ),
                          DataRow(
                            cells: [
                              const DataCell(Text('Hành động')),
                              ...danhSachDaChon.map(
                                (v) => DataCell(
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      ChuyenTrang.moManHinh(
                                        this.context,
                                        ManHinhChiTietViecLam(viecLam: v),
                                      );
                                    },
                                    child: const Text('Xem chi tiết'),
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  DataRow _dongSoSanh(
    String tieuChi,
    List<ViecLam> danhSach,
    String Function(ViecLam) layGiaTri, {
    bool noiBat = false,
  }) {
    return DataRow(
      cells: [
        DataCell(
          Text(tieuChi, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        ...danhSach.map(
          (v) => DataCell(
            SizedBox(
              width: 145,
              child: Text(
                layGiaTri(v),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: noiBat ? FontWeight.w700 : FontWeight.w500,
                  color: noiBat
                      ? GiaoDienChung.mauNhanTheoTheme(context)
                      : null,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    String maUngVien =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';
    HoSoUngVien? hoSo = DieuKhienXacThuc.instance.hoSoUngVienHienTai;

    return StreamBuilder<Set<String>>(
      initialData: DieuKhienViecLam.instance.maViecDaLuuDaTai(maUngVien),
      stream: DieuKhienViecLam.instance.luongMaViecDaLuu(maUngVien),
      builder: (context, luuSnap) {
        Set<String> tapDaLuu = luuSnap.data ?? <String>{};
        return StreamBuilder<List<ViecLam>>(
          initialData: DieuKhienViecLam.instance.danhSachViecDaTai,
          stream: DieuKhienViecLam.instance.luongTatCaViecLam(),
          builder: (context, viecSnap) {
            if (!viecSnap.hasData &&
                !luuSnap.hasData &&
                viecSnap.connectionState == ConnectionState.waiting &&
                luuSnap.connectionState == ConnectionState.waiting) {
              return const DanhSachXuongViecLam();
            }
            if ((viecSnap.hasError && !viecSnap.hasData) ||
                (luuSnap.hasError && !luuSnap.hasData)) {
              return const KhungTrong(
                tieuDe: 'Không tải được việc làm đã lưu',
                moTa: 'Vui lòng kiểm tra kết nối mạng hoặc thử lại sau.',
                bieuTuong: Icons.cloud_off_outlined,
              );
            }
            List<ViecLam> danhSachDaLuu = (viecSnap.data ?? [])
                .where((v) => tapDaLuu.contains(v.maViecLam))
                .toList();

            if (danhSachDaLuu.isEmpty) {
              return const KhungTrong(
                tieuDe: 'Chưa có việc làm đã lưu',
                moTa:
                    'Nhấn biểu tượng lưu trên mỗi tin tuyển dụng để xem lại và ứng tuyển sau.',
                bieuTuong: Icons.bookmark_border,
              );
            }

            return Column(
              children: [
                if (danhSachDaLuu.length >= 2)
                  ListenableBuilder(
                    listenable: Listenable.merge([_cheDoSoSanh, _maDaChon]),
                    builder: (context, _) {
                      bool cheDoSoSanh = _cheDoSoSanh.value;
                      Set<String> maDaChon = _maDaChon.value;
                      List<ViecLam> danhSachSoSanh = danhSachDaLuu
                          .where((v) => maDaChon.contains(v.maViecLam))
                          .toList();
                      return Container(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                        color: GiaoDienChung.mauBeMatTheoTheme(context),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                cheDoSoSanh
                                    ? 'Đã chọn ${danhSachSoSanh.length}/3 việc để so sánh'
                                    : '${danhSachDaLuu.length} việc làm đã lưu',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: GiaoDienChung.mauChuPhuTheoTheme(
                                    context,
                                  ),
                                ),
                              ),
                            ),
                            if (cheDoSoSanh && danhSachSoSanh.length >= 2)
                              FilledButton.icon(
                                onPressed: () =>
                                    _moBangSoSanh(danhSachSoSanh, hoSo),
                                icon: const Icon(Icons.compare_arrows, size: 17),
                                label: const Text('So sánh'),
                              ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () {
                                bool moi = !cheDoSoSanh;
                                _cheDoSoSanh.value = moi;
                                if (!moi) {
                                  _maDaChon.value = <String>{};
                                }
                              },
                              child: Text(cheDoSoSanh ? 'Xong' : 'So sánh'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                Expanded(
                  child: ListView.builder(
                    key: const PageStorageKey('viec_da_luu_danh_sach'),
                    padding: const EdgeInsets.all(16),
                    itemCount: danhSachDaLuu.length,
                    itemBuilder: (context, index) {
                      ViecLam viec = danhSachDaLuu[index];
                      int? phanTram = hoSo == null
                          ? null
                          : DieuKhienViecLam.instance.tinhDiemPhuHop(
                              viec,
                              hoSo,
                            );
                      return Row(
                        key: ValueKey<String>(viec.maViecLam),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListenableBuilder(
                            listenable: Listenable.merge([
                              _cheDoSoSanh,
                              _maDaChon,
                            ]),
                            builder: (context, _) {
                              if (!_cheDoSoSanh.value) {
                                return const SizedBox.shrink();
                              }
                              bool daChon = _maDaChon.value.contains(
                                viec.maViecLam,
                              );
                              return Padding(
                                padding: const EdgeInsets.only(
                                  top: 14,
                                  right: 4,
                                ),
                                child: Checkbox(
                                  value: daChon,
                                  onChanged: (_) =>
                                      _chuyenChonViec(viec.maViecLam),
                                ),
                              );
                            },
                          ),
                          Expanded(
                            child: TheViecLam(
                              viecLam: viec,
                              daLuu: true,
                              chiSoHieuUng: index,
                              hienThiPhuHop:
                                  phanTram != null && phanTram >= 55,
                              phanTramPhuHop: phanTram,
                              khiBamVao: () {
                                if (_cheDoSoSanh.value) {
                                  _chuyenChonViec(viec.maViecLam);
                                  return;
                                }
                                ChuyenTrang.moManHinh(
                                  context,
                                  ManHinhChiTietViecLam(viecLam: viec),
                                );
                              },
                              khiBamLuu: () async {
                                bool? ketQua = await DieuKhienViecLam.instance
                                    .chuyenTrangThaiLuuViec(
                                      maUngVien: maUngVien,
                                      maViecLam: viec.maViecLam,
                                      dangLuu: true,
                                    );
                                if (!context.mounted) {
                                  return;
                                }
                                if (ketQua == null) {
                                  ThongBaoSnackbar.hienThi(
                                    context,
                                    'Không thể xóa khỏi danh sách đã lưu.',
                                    laLoi: true,
                                  );
                                } else {
                                  Set<String> sauXoa = Set<String>.from(
                                    _maDaChon.value,
                                  )..remove(viec.maViecLam);
                                  _maDaChon.value = sauXoa;
                                  ThongBaoSnackbar.hienThi(
                                    context,
                                    'Đã xóa khỏi danh sách đã lưu.',
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
