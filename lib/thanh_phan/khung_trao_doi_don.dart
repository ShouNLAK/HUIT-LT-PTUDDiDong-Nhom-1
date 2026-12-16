import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../dieu_khien/dieu_khien_ung_tuyen.dart';
import '../mo_hinh/don_ung_tuyen.dart';
import '../tien_ich/dinh_dang.dart';
import '../tien_ich/giao_dien_chung.dart';
import 'khung_trong.dart';

class ThanhTrangThaiMang extends StatefulWidget {
  final bool tuDongKiemTra;

  const ThanhTrangThaiMang({super.key, this.tuDongKiemTra = true});

  @override
  State<ThanhTrangThaiMang> createState() => _ThanhTrangThaiMangState();
}

class _ThanhTrangThaiMangState extends State<ThanhTrangThaiMang> {
  bool _ngoaiTuyen = false;
  Timer? _boDemHetGio;

  @override
  void initState() {
    super.initState();
    if (widget.tuDongKiemTra && !kIsWeb) {
      unawaited(_kiemTraMang());
    }
  }

  @override
  void dispose() {
    _boDemHetGio?.cancel();
    super.dispose();
  }

  Future<void> _kiemTraMang() async {
    bool daXuLy = false;
    _boDemHetGio?.cancel();
    _boDemHetGio = Timer(const Duration(seconds: 3), () {
      if (!daXuLy && mounted) {
        daXuLy = true;
        setState(() => _ngoaiTuyen = true);
      }
    });
    try {
      List<InternetAddress> ketQua = await InternetAddress.lookup(
        'firestore.googleapis.com',
      );
      _boDemHetGio?.cancel();
      if (!daXuLy && mounted) {
        daXuLy = true;
        setState(() => _ngoaiTuyen = ketQua.isEmpty);
      }
    } catch (_) {
      _boDemHetGio?.cancel();
      if (!daXuLy && mounted) {
        daXuLy = true;
        setState(() => _ngoaiTuyen = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ngoaiTuyen) {
      return const SizedBox.shrink();
    }
    Color mauCanhBao = GiaoDienChung.mauCanhBaoTheoTheme(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: GiaoDienChung.mauCanhBaoNenTheoTheme(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: mauCanhBao.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.wifi_off,
            size: 18,
            color: mauCanhBao,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Kết nối mạng yếu hoặc ngoại tuyến. Dữ liệu sẽ tự đồng bộ khi có mạng.',
              style: TextStyle(
                fontSize: 12.5,
                color: mauCanhBao,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: _kiemTraMang,
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}

class KhungTraoDoiDon extends StatefulWidget {
  final DonUngTuyen don;
  final String maNguoiHienTai;
  final String tenNguoiHienTai;
  final String vaiTroNguoiHienTai;

  const KhungTraoDoiDon({
    super.key,
    required this.don,
    required this.maNguoiHienTai,
    required this.tenNguoiHienTai,
    required this.vaiTroNguoiHienTai,
  });

  @override
  State<KhungTraoDoiDon> createState() => _KhungTraoDoiDonState();
}

class _KhungTraoDoiDonState extends State<KhungTraoDoiDon> {
  final TextEditingController _noiDungCtrl = TextEditingController();
  bool _dangGui = false;

  @override
  void dispose() {
    _noiDungCtrl.dispose();
    super.dispose();
  }

  Future<void> _gui([String? mau]) async {
    String noiDung = (mau ?? _noiDungCtrl.text).trim();
    if (noiDung.isEmpty || _dangGui) return;
    if (noiDung.length > 1000) {
      ThongBaoSnackbar.hienThi(
        context,
        'Nội dung tin nhắn không vượt quá 1000 ký tự.',
        laLoi: true,
      );
      return;
    }
    setState(() => _dangGui = true);
    String? loi = await DieuKhienUngTuyen.instance.guiTinNhanTraoDoi(
      don: widget.don,
      noiDung: noiDung,
      tenNguoiGui: widget.tenNguoiHienTai,
      vaiTroNguoiGui: widget.vaiTroNguoiHienTai,
    );
    if (!mounted) return;
    setState(() => _dangGui = false);
    if (loi != null) {
      ThongBaoSnackbar.hienThi(context, loi, laLoi: true);
    } else if (mau == null) {
      _noiDungCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    List<TinNhanDon> tinNhan = widget.don.tinNhanTraoDoi;
    bool khoaTraoDoi = widget.don.trangThai == TrangThaiDon.daRut;
    List<String> goiY = widget.vaiTroNguoiHienTai == 'nha_tuyen_dung'
        ? const [
            'Mời bạn kiểm tra kỹ lịch phỏng vấn nhé.',
            'Hồ sơ của bạn rất phù hợp với đội ngũ.',
          ]
        : const [
            'Em đã nhận thông tin và sẵn sàng trao đổi.',
            'Xin hỏi thêm về thời gian nhận việc dự kiến?',
          ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: GiaoDienChung.khungTheTheoTheme(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.forum_outlined,
                color: GiaoDienChung.mauChinh,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Trao đổi trực tiếp 2 chiều',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${tinNhan.length} tin',
                style: TextStyle(
                  fontSize: 12,
                  color: GiaoDienChung.mauChuPhuTheoTheme(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (tinNhan.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Chưa có tin nhắn nào. Hai bên có thể hỏi đáp nhanh về lịch phỏng vấn hoặc công việc tại đây.',
                style: TextStyle(
                  fontSize: 13,
                  color: GiaoDienChung.mauChuPhuTheoTheme(context),
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: tinNhan.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  TinNhanDon tn = tinNhan[index];
                  bool laCuaToi = tn.maNguoiGui == widget.maNguoiHienTai;
                  return Align(
                    alignment: laCuaToi
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 270),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: laCuaToi
                            ? GiaoDienChung.mauChinh
                            : GiaoDienChung.mauNenChipTheoTheme(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            laCuaToi ? 'Bạn' : tn.tenNguoiGui,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: laCuaToi
                                  ? Colors.white70
                                  : GiaoDienChung.mauChinhTheoTheme(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tn.noiDung,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: laCuaToi
                                  ? Colors.white
                                  : GiaoDienChung.mauChuChinhTheoTheme(context),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            DinhDang.dinhDangNgayGio(tn.thoiGian),
                            style: TextStyle(
                              fontSize: 10.5,
                              color: laCuaToi
                                  ? Colors.white60
                                  : GiaoDienChung.mauChuPhuTheoTheme(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          if (!khoaTraoDoi) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: goiY.map((g) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(g, style: const TextStyle(fontSize: 11.5)),
                      onPressed: _dangGui ? null : () => _gui(g),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _noiDungCtrl,
                    maxLines: 2,
                    minLines: 1,
                    decoration: const InputDecoration(
                      hintText: 'Nhập tin nhắn trao đổi...',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _dangGui ? null : () => _gui(),
                  icon: _dangGui
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

