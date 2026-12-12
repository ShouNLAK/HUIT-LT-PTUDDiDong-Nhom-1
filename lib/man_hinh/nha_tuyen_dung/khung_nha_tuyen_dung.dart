import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../dieu_khien/dieu_khien_thong_bao.dart';
import '../../dieu_khien/dieu_khien_xac_thuc.dart';
import '../../thanh_phan/thanh_menu_chinh.dart';
import '../../tien_ich/chuyen_trang.dart';
import '../../tien_ich/giao_dien_chung.dart';
import '../chung/man_hinh_thong_bao.dart';
import 'man_hinh_bieu_mau_tin.dart';
import 'man_hinh_ho_so_cong_ty.dart';
import 'man_hinh_quan_ly_tin.dart';
import 'man_hinh_quan_ly_ung_vien.dart';
import 'man_hinh_tong_quan_nha_tuyen_dung.dart';

class KhungChinhNhaTuyenDung extends StatefulWidget {
  const KhungChinhNhaTuyenDung({super.key});

  @override
  State<KhungChinhNhaTuyenDung> createState() => _KhungChinhNhaTuyenDungState();
}

class _KhungChinhNhaTuyenDungState extends State<KhungChinhNhaTuyenDung> {
  final ValueNotifier<int> _chiMucTab = ValueNotifier<int>(0);
  late final List<Widget> _cacManHinh;

  static const List<String> _tieuDeTab = [
    'Tổng quan tuyển dụng',
    'Quản lý tin đăng',
    'Hồ sơ ứng viên',
    'Thông tin công ty',
  ];

  @override
  void initState() {
    super.initState();
    _cacManHinh = [
      ManHinhTongQuanNhaTuyenDung(
        khiMoDangTin: _moDangTinMoi,
        khiChuyenQuanLyTin: () => _chuyenTab(1),
        khiChuyenUngVien: () => _chuyenTab(2),
      ),
      ManHinhQuanLyTin(khiMoDangTin: _moDangTinMoi),
      const ManHinhQuanLyUngVien(),
      const ManHinhHoSoCongTy(),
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

  void _moDangTinMoi() {
    ChuyenTrang.moManHinh(context, const ManHinhBieuMauViecLam());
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
                tooltip: 'Đăng tin tuyển dụng mới',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: _moDangTinMoi,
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
      drawer: MenuBenUngDung(khiMoHoSo: () => _chuyenTab(3)),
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
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Tổng quan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.work_outline),
              activeIcon: Icon(Icons.work),
              label: 'Tin đăng',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people),
              label: 'Ứng viên',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.business_outlined),
              activeIcon: Icon(Icons.business),
              label: 'Công ty',
            ),
          ],
        ),
      ),
    );
  }
}

