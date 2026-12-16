import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../dieu_khien/dieu_khien_thong_bao.dart';
import '../../dieu_khien/dieu_khien_ung_tuyen.dart';
import '../../dieu_khien/dieu_khien_viec_lam.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../mo_hinh/viec_lam.dart';
import '../../thanh_phan/khung_trong.dart';
import '../../thanh_phan/thanh_menu_chinh.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../chung/man_hinh_ban_do.dart';
import '../chung/man_hinh_thong_bao.dart';
import 'man_hinh_chi_tiet_viec.dart';
import 'man_hinh_don_ung_tuyen.dart';
import 'man_hinh_ho_so_ung_vien.dart';
import 'man_hinh_kham_pha.dart';
import 'man_hinh_tim_kiem.dart';
import 'man_hinh_viec_da_luu.dart';

class KhungChinhUngVien extends StatefulWidget {
  const KhungChinhUngVien({super.key});

  @override
  State<KhungChinhUngVien> createState() => _KhungChinhUngVienState();
}

class _KhungChinhUngVienState extends State<KhungChinhUngVien> {
  final ValueNotifier<int> _chiMucTab = ValueNotifier<int>(0);
  late final List<Widget> _cacManHinh;

  static const List<String> _tieuDeTab = [
    'Khám phá việc làm',
    'Tìm kiếm & Lọc',
    'Việc đã lưu',
    'Đơn ứng tuyển',
    'Hồ sơ & CV',
  ];

  @override
  void initState() {
    super.initState();
    DieuKhienUngTuyen.instance.capQuyenXemCvDonCu(
      DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '',
    );
    _cacManHinh = [
      ManHinhKhamPha(
        khiMoTimKiem: () => _chuyenTab(1),
        khiMoHoSo: () => _chuyenTab(4),
      ),
      const ManHinhTimKiem(),
      const ManHinhViecDaLuu(),
      const ManHinhDonUngTuyen(),
      const ManHinhHoSoUngVien(),
    ];
  }

  @override
  void dispose() {
    _chiMucTab.dispose();
    super.dispose();
  }

  void _chuyenTab(int chiMuc) {
    if (_chiMucTab.value != chiMuc) {
      HapticFeedback.selectionClick();
      _chiMucTab.value = chiMuc;
    }
  }

  Future<void> _moBanDoViecLam() async {
    List<ViecLam> danhSach;
    List<ViecLam>? daTai = DieuKhienViecLam.instance.danhSachViecDaTai;
    if (daTai != null) {
      danhSach = daTai;
    } else {
      try {
        danhSach = await DieuKhienViecLam.instance
            .luongTatCaViecLam()
            .first
            .timeout(const Duration(seconds: 8));
      } catch (_) {
        if (!mounted) {
          return;
        }
        ThongBaoSnackbar.hienThi(
          context,
          'Chưa thể tải dữ liệu bản đồ việc làm. Vui lòng thử lại.',
          laLoi: true,
        );
        return;
      }
    }
    if (!mounted) {
      return;
    }
    List<ViecLam> dangMo = danhSach.where((v) => v.dangNhanHoSo).toList();
    ChuyenTrang.moManHinh(
      context,
      ManHinhBanDoViecLam(
        danhSachViecLam: dangMo,
        khiChonViecLam: (viec) {
          Navigator.pop(context);
          ChuyenTrang.moManHinh(
            context,
            ManHinhChiTietViecLam(viecLam: viec),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String maNguoiDung =
        DieuKhienXacThuc.instance.nguoiDungHienTai?.maNguoiDung ?? '';

    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder<int>(
          valueListenable: _chiMucTab,
          builder: (context, chiMuc, _) => Text(_tieuDeTab[chiMuc]),
        ),
        actions: [
          ValueListenableBuilder<int>(
            valueListenable: _chiMucTab,
            builder: (context, chiMuc, _) {
              if (chiMuc != 0 && chiMuc != 1) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: 'Bản đồ việc làm',
                icon: const Icon(Icons.map_outlined),
                onPressed: _moBanDoViecLam,
              );
            },
          ),
          StreamBuilder<int>(
            initialData: DieuKhienThongBao.instance.soChuaDocDaTai(
              maNguoiDung,
            ),
            stream: DieuKhienThongBao.instance.luongSoChuaDoc(maNguoiDung),
            builder: (context, snapshot) {
              int chuaDoc = snapshot.data ?? 0;
              return IconButton(
                tooltip: 'Thông báo',
                onPressed: () {
                  ChuyenTrang.moManHinh(context, const ManHinhThongBao());
                },
                icon: Badge(
                  isLabelVisible: chuaDoc > 0,
                  backgroundColor: GiaoDienChung.mauLoi,
                  label: Text(
                    chuaDoc > 9 ? '9+' : chuaDoc.toString(),
                    style: const TextStyle(fontSize: 10),
                  ),
                  child: const Icon(Icons.notifications_none),
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: MenuBenUngDung(
        khiMoBanDo: _moBanDoViecLam,
        khiMoHoSo: () => _chuyenTab(4),
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: _chiMucTab,
        builder: (context, chiMuc, _) =>
            IndexedStack(index: chiMuc, children: _cacManHinh),
      ),
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: _chiMucTab,
        builder: (context, chiMuc, _) => BottomNavigationBar(
          currentIndex: chiMuc,
          onTap: _chuyenTab,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore),
              label: 'Khám phá',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              activeIcon: Icon(Icons.search),
              label: 'Tìm kiếm',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark_border),
              activeIcon: Icon(Icons.bookmark),
              label: 'Đã lưu',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              activeIcon: Icon(Icons.assignment),
              label: 'Ứng tuyển',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Hồ sơ',
            ),
          ],
        ),
      ),
    );
  }
}
