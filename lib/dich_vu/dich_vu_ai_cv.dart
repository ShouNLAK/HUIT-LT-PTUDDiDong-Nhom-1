import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../mo_hinh/ho_so_ung_vien.dart';
import '../tien_ich/hang_so.dart';
import 'dich_vu_ban_do.dart';
import 'dich_vu_tep_va_anh.dart';

class MucKinhNghiemAi {
  final String thoiGian;
  final String congTy;
  final String chucDanh;
  final String moTaTiengViet;

  const MucKinhNghiemAi({
    this.thoiGian = '',
    this.congTy = '',
    this.chucDanh = '',
    this.moTaTiengViet = '',
  });

  factory MucKinhNghiemAi.fromMap(Map<String, dynamic> map) {
    return MucKinhNghiemAi(
      thoiGian: (map['thoiGian'] ?? '').toString().trim(),
      congTy: (map['congTy'] ?? '').toString().trim(),
      chucDanh: (map['chucDanh'] ?? '').toString().trim(),
      moTaTiengViet: (map['moTaTiengViet'] ?? '').toString().trim(),
    );
  }

  String dinhDangHienThi() {
    String tieuDe = [
      if (chucDanh.isNotEmpty) chucDanh,
      if (congTy.isNotEmpty) congTy,
      if (thoiGian.isNotEmpty) '($thoiGian)',
    ].join(' - ');
    if (moTaTiengViet.isEmpty) return tieuDe;
    if (tieuDe.isEmpty) return moTaTiengViet;
    return '$tieuDe\n$moTaTiengViet';
  }
}

class KetQuaDocCvAi {
  final bool thanhCong;
  final String thongBaoLoi;
  final String moHinhDaDung;
  final String ngonNguGoc;
  final String hoTen;
  final String viTriUngTuyen;
  final String email;
  final String soDienThoai;
  final String diaChi;
  final String tomTatTiengViet;
  final List<String> kyNang;
  final List<String> viTriPhuHop;
  final List<String> ngoaiNgu;
  final List<String> hocVan;
  final List<MucKinhNghiemAi> kinhNghiemLamViec;
  final List<String> nguoiThamChieu;
  final String banDichDayDuTiengViet;

  const KetQuaDocCvAi({
    this.thanhCong = false,
    this.thongBaoLoi = '',
    this.moHinhDaDung = '',
    this.ngonNguGoc = '',
    this.hoTen = '',
    this.viTriUngTuyen = '',
    this.email = '',
    this.soDienThoai = '',
    this.diaChi = '',
    this.tomTatTiengViet = '',
    this.kyNang = const [],
    this.viTriPhuHop = const [],
    this.ngoaiNgu = const [],
    this.hocVan = const [],
    this.kinhNghiemLamViec = const [],
    this.nguoiThamChieu = const [],
    this.banDichDayDuTiengViet = '',
  });

  KetQuaDocCvAi copyWith({String? moHinhDaDung}) {
    return KetQuaDocCvAi(
      thanhCong: thanhCong,
      thongBaoLoi: thongBaoLoi,
      moHinhDaDung: moHinhDaDung ?? this.moHinhDaDung,
      ngonNguGoc: ngonNguGoc,
      hoTen: hoTen,
      viTriUngTuyen: viTriUngTuyen,
      email: email,
      soDienThoai: soDienThoai,
      diaChi: diaChi,
      tomTatTiengViet: tomTatTiengViet,
      kyNang: kyNang,
      viTriPhuHop: viTriPhuHop,
      ngoaiNgu: ngoaiNgu,
      hocVan: hocVan,
      kinhNghiemLamViec: kinhNghiemLamViec,
      nguoiThamChieu: nguoiThamChieu,
      banDichDayDuTiengViet: banDichDayDuTiengViet,
    );
  }

  factory KetQuaDocCvAi.fromJson(
    Map<String, dynamic> map, {
    String moHinhDaDung = '',
  }) {
    List<String> docList(dynamic v) {
      if (v is List) {
        return v
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      if (v is String && v.trim().isNotEmpty) {
        return v
            .split(RegExp(r'[,;\n]+'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return const [];
    }

    List<MucKinhNghiemAi> dsKn = [];
    dynamic rawKn = map['kinhNghiemLamViec'];
    if (rawKn is List) {
      for (dynamic item in rawKn) {
        if (item is Map) {
          dsKn.add(MucKinhNghiemAi.fromMap(Map<String, dynamic>.from(item)));
        } else if (item != null && item.toString().trim().isNotEmpty) {
          dsKn.add(MucKinhNghiemAi(moTaTiengViet: item.toString().trim()));
        }
      }
    }

    return KetQuaDocCvAi(
      thanhCong: true,
      moHinhDaDung: moHinhDaDung,
      ngonNguGoc: (map['ngonNguGoc'] ?? 'Không rõ').toString().trim(),
      hoTen: (map['hoTen'] ?? '').toString().trim(),
      viTriUngTuyen: (map['viTriUngTuyen'] ?? '').toString().trim(),
      email: (map['email'] ?? '').toString().trim(),
      soDienThoai: (map['soDienThoai'] ?? '').toString().trim(),
      diaChi: (map['diaChi'] ?? '').toString().trim(),
      tomTatTiengViet: (map['tomTatTiengViet'] ?? '').toString().trim(),
      kyNang: docList(map['kyNang']),
      viTriPhuHop: docList(map['viTriPhuHop']),
      ngoaiNgu: docList(map['ngoaiNgu']),
      hocVan: docList(map['hocVan']),
      kinhNghiemLamViec: dsKn,
      nguoiThamChieu: docList(map['nguoiThamChieu']),
      banDichDayDuTiengViet: (map['banDichDayDuTiengViet'] ?? '')
          .toString()
          .trim(),
    );
  }

  String taoVanBanDichTongHop() {
    if (banDichDayDuTiengViet.isNotEmpty) {
      return banDichDayDuTiengViet;
    }
    StringBuffer buf = StringBuffer();
    if (hoTen.isNotEmpty) buf.writeln('Họ và tên: $hoTen');
    if (viTriUngTuyen.isNotEmpty) {
      buf.writeln('Vị trí ứng tuyển: $viTriUngTuyen');
    }
    if (ngonNguGoc.isNotEmpty) buf.writeln('Ngôn ngữ gốc: $ngonNguGoc');
    if (email.isNotEmpty) buf.writeln('Email: $email');
    if (soDienThoai.isNotEmpty) buf.writeln('Điện thoại: $soDienThoai');
    if (diaChi.isNotEmpty) buf.writeln('Địa chỉ: $diaChi');
    if (tomTatTiengViet.isNotEmpty) {
      buf.writeln('\nGIỚI THIỆU:\n$tomTatTiengViet');
    }
    if (kyNang.isNotEmpty) {
      buf.writeln('\nKỸ NĂNG:\n- ${kyNang.join('\n- ')}');
    }
    if (kinhNghiemLamViec.isNotEmpty) {
      buf.writeln(
        '\nKINH NGHIỆM LÀM VIỆC:\n${kinhNghiemLamViec.map((e) => e.dinhDangHienThi()).join('\n\n')}',
      );
    }
    if (hocVan.isNotEmpty) {
      buf.writeln('\nHỌC VẤN:\n- ${hocVan.join('\n- ')}');
    }
    if (ngoaiNgu.isNotEmpty) {
      buf.writeln('\nNGOẠI NGỮ:\n- ${ngoaiNgu.join('\n- ')}');
    }
    if (nguoiThamChieu.isNotEmpty) {
      buf.writeln('\nNGƯỜI THAM CHIẾU:\n- ${nguoiThamChieu.join('\n- ')}');
    }
    return buf.toString().trim();
  }

  HoSoUngVien apDungVaoHoSo(
    HoSoUngVien hoSoGoc, {
    bool thayTheDanhSach = false,
  }) {
    List<String> catDanhSach(List<String> nguon, int soLuongToiDa) {
      List<String> kq = [];
      for (String muc in nguon) {
        String sach = muc.trim();
        if (sach.isEmpty) continue;
        if (sach.length > 80) {
          sach = sach.substring(0, 80).trim();
        }
        if (sach.isNotEmpty && !kq.contains(sach)) {
          kq.add(sach);
        }
        if (kq.length >= soLuongToiDa) {
          break;
        }
      }
      return kq;
    }

    String catChuoi(String nguon, int doDaiToiDa) {
      String sach = nguon.trim();
      return sach.length > doDaiToiDa ? sach.substring(0, doDaiToiDa) : sach;
    }

    List<String> viTriTuCv = <String>{
      ...viTriPhuHop,
      if (viTriUngTuyen.isNotEmpty && viTriPhuHop.isEmpty) viTriUngTuyen,
    }.where((e) => e.trim().isNotEmpty).toList();

    List<String> viTriMoi = catDanhSach(
      (thayTheDanhSach && viTriTuCv.isNotEmpty)
          ? viTriTuCv
          : [...hoSoGoc.viTriMongMuon, ...viTriTuCv],
      30,
    );

    List<String> kyNangTuCv = <String>{
      ...kyNang,
      ...ngoaiNgu,
    }.where((e) => e.trim().isNotEmpty).toList();

    List<String> kyNangMoi = catDanhSach(
      (thayTheDanhSach && kyNangTuCv.isNotEmpty)
          ? kyNangTuCv
          : [...hoSoGoc.kyNang, ...kyNangTuCv],
      50,
    );

    String kinhNghiemMoi = catChuoi(
      kinhNghiemLamViec.isNotEmpty
          ? kinhNghiemLamViec.map((e) => e.dinhDangHienThi()).join('\n\n')
          : hoSoGoc.kinhNghiem,
      3000,
    );
    String hocVanMoi = catChuoi(
      hocVan.isNotEmpty ? hocVan.join('\n') : hoSoGoc.hocVan,
      2000,
    );
    String mucTieuMoi = catChuoi(
      tomTatTiengViet.isNotEmpty ? tomTatTiengViet : hoSoGoc.mucTieuNgheNghiep,
      2000,
    );

    String diaDiemMoi = hoSoGoc.diaDiemMongMuon;
    String diaChiSach = diaChi.trim();
    if (diaChiSach.isNotEmpty) {
      String? tinhNhanDien = DichVuBanDo.instance.nhanDangTinhThanhTuDiaChi(
        diaChiSach,
      );
      if (tinhNhanDien != null &&
          DuLieuHangSo.danhSach34TinhThanh.contains(tinhNhanDien)) {
        diaDiemMoi = tinhNhanDien;
      } else {
        diaDiemMoi = DuLieuHangSo.chuanHoaGiaTriDanhMuc(
          diaChiSach,
          DuLieuHangSo.danhSachDiaDiemDangTin,
          macDinh: 'Làm từ xa',
        );
      }
    }
    diaDiemMoi = catChuoi(diaDiemMoi, 100);
    if (diaDiemMoi.isEmpty) {
      diaDiemMoi = 'Làm từ xa';
    }

    String sdtMoi = _chuanHoaSoDienThoaiTuAi(
      soDienThoai,
      macDinh: hoSoGoc.soDienThoai,
    );

    return hoSoGoc.copyWith(
      soDienThoai: sdtMoi,
      viTriMongMuon: viTriMoi,
      kyNang: kyNangMoi,
      kinhNghiem: kinhNghiemMoi,
      hocVan: hocVanMoi,
      mucTieuNgheNghiep: mucTieuMoi,
      diaDiemMongMuon: diaDiemMoi,
    );
  }

  static String _chuanHoaSoDienThoaiTuAi(
    String dauVao, {
    required String macDinh,
  }) {
    String sach = dauVao.trim().replaceAll(RegExp(r'[\s.\-()]'), '');
    if (sach.isEmpty) {
      return macDinh;
    }
    if (sach.startsWith('+84')) {
      sach = '0${sach.substring(3)}';
    } else if (sach.startsWith('84') && sach.length >= 11) {
      sach = '0${sach.substring(2)}';
    } else if (sach.startsWith('+')) {
      String phanSo = sach.substring(1);
      if (RegExp(r'^[0-9]{9,10}$').hasMatch(phanSo)) {
        sach = '0$phanSo';
      }
    }
    if (RegExp(r'^0[0-9]{9,10}$').hasMatch(sach)) {
      return sach;
    }
    return macDinh;
  }
}

class DichVuAiCv {
  DichVuAiCv._();
  static final DichVuAiCv instance = DichVuAiCv._();

  static const String tenMoHinh = 'gemma-4-31b-it';

  /// Danh sách model theo thứ tự ưu tiên:
  /// 1) `gemma-4-31b-it` (mặc định theo yêu cầu)
  /// 2) Tự động chuyển dự phòng sang `gemma-4-26b-a4b-it`, `gemini-flash-lite-latest`,
  ///    `gemini-3.8-flash` khi Google AI Studio quá tải 503/500 hoặc timeout.
  static const List<String> danhSachMoHinhDuPhong = [
    'gemma-4-31b-it',
    'gemma-4-26b-a4b-it',
    'gemini-flash-lite-latest',
    'gemini-3.8-flash',
  ];

  static const String _urlCoSo =
      'https://generativelanguage.googleapis.com/v1beta/models';

  // Hỗ trợ ghi đè qua --dart-define=GOOGLE_AI_STUDIO_KEY=... khi build phát hành
  static const String _khoaMacDinh = String.fromEnvironment(
    'GOOGLE_AI_STUDIO_KEY',
    defaultValue: '',
  );

  static String? _khoaTuyChinh;
  static final Map<String, KetQuaDocCvAi> _boNhoTam = {};

  static void datKhoaApi(String? khoaMoi) {
    _khoaTuyChinh = (khoaMoi ?? '').trim().isEmpty ? null : khoaMoi!.trim();
    _boNhoTam.clear();
  }

  static String get khoaHienTai => (_khoaTuyChinh ?? _khoaMacDinh).trim();

  static bool get dangDungKhoaTuyChinh =>
      _khoaTuyChinh != null && _khoaTuyChinh!.isNotEmpty;

  static void xoaBoNhoTam() => _boNhoTam.clear();

  static const String _cauLenhPhanTichCv = '''
Bạn là chuyên gia phân tích và biên dịch hồ sơ tuyển dụng (CV/Resume) đa ngôn ngữ sang Tiếng Việt.
QUY TẮC BẮT BUỘC:
1. Đọc chính xác toàn bộ thông tin trong CV được đính kèm (ảnh, PDF hoặc văn bản) dù CV viết bằng bất kỳ ngôn ngữ nào (Tiếng Anh, Nhật, Hàn, Trung, Pháp, Đức, Việt...).
2. BẮT BUỘC DỊCH 100% nội dung sang Tiếng Việt tự nhiên, chuyên nghiệp trong TẤT CẢ các trường JSON (ví dụ: viết "Tiếng Anh" thay vì "English", "Tiếng Pháp" thay vì "French", "Đại diện Kinh doanh" thay vì "Sales Representative", "Bán lẻ" thay vì "Retail", dịch toàn bộ mô tả kinh nghiệm & học vấn sang tiếng Việt; giữ nguyên tên riêng người/công ty/trường học và kèm giải thích tiếng Việt cho thuật ngữ chuyên ngành nếu cần).
3. Chỉ trả về DUY NHẤT một đối tượng JSON hợp lệ theo cấu trúc sau (không thêm lời bình bên ngoài JSON):
{
  "ngonNguGoc": "Tên ngôn ngữ gốc bằng tiếng Việt, vd: Tiếng Anh",
  "hoTen": "Họ tên đầy đủ của ứng viên",
  "viTriUngTuyen": "Chức danh / Vị trí ứng tuyển đã dịch sang tiếng Việt",
  "email": "Email liên hệ hoặc chuỗi rỗng",
  "soDienThoai": "Số điện thoại hoặc chuỗi rỗng",
  "diaChi": "Địa chỉ / khu vực dịch sang tiếng Việt hoặc chuỗi rỗng",
  "tomTatTiengViet": "Tóm tắt mục tiêu và giới thiệu bản thân bằng tiếng Việt (2-4 câu)",
  "kyNang": ["Danh sách kỹ năng chuyên môn bằng tiếng Việt"],
  "viTriPhuHop": ["1-3 vị trí tuyển dụng phù hợp bằng tiếng Việt"],
  "ngoaiNgu": ["Ngoại ngữ dịch sang tiếng Việt"],
  "hocVan": ["Trình độ học vấn, trường học, thời gian dịch sang tiếng Việt"],
  "kinhNghiemLamViec": [
    {
      "thoiGian": "Thời gian làm việc dịch sang tiếng Việt",
      "congTy": "Tên công ty / tổ chức",
      "chucDanh": "Chức danh đã dịch sang tiếng Việt",
      "moTaTiengViet": "Tóm tắt trách nhiệm & thành tựu bằng tiếng Việt"
    }
  ],
  "nguoiThamChieu": ["Thông tin người tham chiếu dịch sang tiếng Việt nếu có"],
  "banDichDayDuTiengViet": "Bản dịch đầy đủ, mạch lạc toàn bộ nội dung CV sang tiếng Việt theo từng mục rõ ràng"
}
''';

  Future<KetQuaDocCvAi> phanTichVaDichCv({
    required String tenTep,
    String? duongDanNoiBo,
    Uint8List? duLieuBytes,
    String noiDungVanBanBoSung = '',
    String? maKhoaCache,
    http.Client? httpClient,
  }) async {
    String khoa = khoaHienTai;
    if (khoa.isEmpty) {
      return const KetQuaDocCvAi(
        thongBaoLoi: 'Chưa cấu hình API Key Google AI Studio.',
      );
    }

    String khoaCache = maKhoaCache ?? '';
    if (khoaCache.isEmpty) {
      // Khoá phải đổi khi nội dung tệp đổi: hai tệp cùng tên không được
      // dùng chung kết quả.
      String dauVetTep = '';
      if (duLieuBytes != null && duLieuBytes.isNotEmpty) {
        int mau = duLieuBytes.length < 2048 ? duLieuBytes.length : 2048;
        dauVetTep =
            '${duLieuBytes.length}_'
            '${Object.hashAll(duLieuBytes.sublist(0, mau))}_'
            '${Object.hashAll(duLieuBytes.sublist(duLieuBytes.length - mau))}';
      } else if (duongDanNoiBo != null && duongDanNoiBo.trim().isNotEmpty) {
        try {
          FileStat tt = await File(duongDanNoiBo.trim()).stat();
          dauVetTep =
              '${duongDanNoiBo.trim()}_${tt.size}_${tt.modified.millisecondsSinceEpoch}';
        } catch (_) {
          dauVetTep = duongDanNoiBo.trim();
        }
      }
      khoaCache = '${tenTep}_${dauVetTep}_${noiDungVanBanBoSung.hashCode}';
    }
    KetQuaDocCvAi? daLuu = _boNhoTam[khoaCache];
    if (daLuu != null) {
      return daLuu;
    }

    try {
      Uint8List? bytes = duLieuBytes;
      if ((bytes == null || bytes.isEmpty) &&
          duongDanNoiBo != null &&
          duongDanNoiBo.trim().isNotEmpty) {
        File tep = File(duongDanNoiBo.trim());
        if (await tep.exists()) {
          int len = await tep.length();
          if (len > 0 && len <= 10 * 1024 * 1024) {
            bytes = await tep.readAsBytes();
          }
        }
      }

      List<Map<String, dynamic>> phanDaPhuongTien = [];
      Uint8List? pdfThoKhongAnh;
      StringBuffer vanBanKiemTra = StringBuffer();

      if (DichVuTepVaAnh.laTepAnh(tenTep) &&
          bytes != null &&
          bytes.isNotEmpty) {
        String mime = tenTep.toLowerCase().endsWith('.png')
            ? 'image/png'
            : 'image/jpeg';
        phanDaPhuongTien.add({
          'inline_data': {'mime_type': mime, 'data': base64Encode(bytes)},
        });
      } else if (DichVuTepVaAnh.laTepPdf(tenTep)) {
        KetQuaKetXuatPdf? pdfAnh = await DichVuTepVaAnh.instance
            .ketXuatTrangPdf(
              duongDanNoiBo: duongDanNoiBo,
              duLieuBytes: bytes,
              soTrangToiDa: 3,
              chieuRongToiDa: 900,
              dinhDang: 'jpeg',
              chatLuong: 82,
            );
        if (pdfAnh != null && pdfAnh.danhSachTrangAnh.isNotEmpty) {
          for (Uint8List trangBytes in pdfAnh.danhSachTrangAnh) {
            phanDaPhuongTien.add({
              'inline_data': {
                'mime_type': 'image/jpeg',
                'data': base64Encode(trangBytes),
              },
            });
          }
        } else if (bytes != null && bytes.isNotEmpty) {
          String tho = trichXuatChuoiPdfCoBan(bytes);
          if (tho.isNotEmpty) {
            vanBanKiemTra.writeln('Nội dung văn bản trích xuất từ PDF:\n$tho');
          }
          pdfThoKhongAnh = bytes;
        }
      } else if (bytes != null && bytes.isNotEmpty) {
        String? docTxt = DichVuTepVaAnh.instance.docVanBanTuBytes(
          bytes,
          tenTep,
        );
        if (docTxt != null && docTxt.trim().isNotEmpty) {
          vanBanKiemTra.writeln('Nội dung tệp CV ($tenTep):\n$docTxt');
        }
      }

      if (noiDungVanBanBoSung.trim().isNotEmpty) {
        vanBanKiemTra.writeln('\nThông tin bổ sung:\n$noiDungVanBanBoSung');
      }

      if (phanDaPhuongTien.isEmpty &&
          pdfThoKhongAnh == null &&
          vanBanKiemTra.isEmpty) {
        return const KetQuaDocCvAi(
          thongBaoLoi:
              'Không có nội dung tệp CV hợp lệ để Google AI Studio phân tích.',
        );
      }

      String promptCuoi = vanBanKiemTra.isEmpty
          ? _cauLenhPhanTichCv
          : '$_cauLenhPhanTichCv\n\nDỮ LIỆU VĂN BẢN CV:\n${vanBanKiemTra.toString()}';

      http.Client client = httpClient ?? http.Client();
      try {
        String loiCuoi = 'Không nhận được phản hồi từ Google AI Studio.';

        for (int i = 0; i < danhSachMoHinhDuPhong.length; i++) {
          String model = danhSachMoHinhDuPhong[i];
          bool laGemma = model.startsWith('gemma-');

          // Gemma 4 chi ho tro anh/van ban; khong gui mime application/pdf truc tiep cho gemma-*
          if (laGemma && phanDaPhuongTien.isEmpty && vanBanKiemTra.isEmpty) {
            continue;
          }

          List<Map<String, dynamic>> parts = [...phanDaPhuongTien];
          if (!laGemma && phanDaPhuongTien.isEmpty && pdfThoKhongAnh != null) {
            parts.add({
              'inline_data': {
                'mime_type': 'application/pdf',
                'data': base64Encode(pdfThoKhongAnh),
              },
            });
          }
          parts.add({'text': promptCuoi});

          Map<String, dynamic> payload = {
            'contents': [
              {'parts': parts},
            ],
            'generationConfig': {'temperature': 0.2},
          };

          Uri endpoint = Uri.parse(
            '$_urlCoSo/$model:generateContent?key=${Uri.encodeQueryComponent(khoa)}',
          );

          try {
            Duration timeout = model == tenMoHinh
                ? const Duration(seconds: 42)
                : const Duration(seconds: 30);
            http.Response phanHoi = await client
                .post(
                  endpoint,
                  headers: const {
                    'Content-Type': 'application/json; charset=utf-8',
                  },
                  body: utf8.encode(jsonEncode(payload)),
                )
                .timeout(timeout);

            if (phanHoi.statusCode == 200) {
              Map<String, dynamic> jsonThan =
                  jsonDecode(utf8.decode(phanHoi.bodyBytes))
                      as Map<String, dynamic>;
              KetQuaDocCvAi ketQua = phanTichPhanHoiGemma(
                jsonThan,
                moHinhDaDung: model,
              );
              if (ketQua.thanhCong) {
                if (_boNhoTam.length >= 30) {
                  _boNhoTam.remove(_boNhoTam.keys.first);
                }
                _boNhoTam[khoaCache] = ketQua;
                return ketQua;
              }
              loiCuoi = ketQua.thongBaoLoi;
            } else {
              loiCuoi = _dichLoiApi(phanHoi.statusCode, phanHoi.body, model);
              // Chi dung vong lap ngay neu API key sai/het quyen (401/403)
              if (phanHoi.statusCode == 401 || phanHoi.statusCode == 403) {
                return KetQuaDocCvAi(thongBaoLoi: loiCuoi);
              }
            }
          } on TimeoutException {
            loiCuoi = 'Model $model phản hồi quá chậm (hết thời gian chờ).';
          } catch (loi) {
            loiCuoi = _anThongTinNhayCam(
              'Lỗi kết nối $model: $loi',
            );
          }

          if (i < danhSachMoHinhDuPhong.length - 1) {
            await Future<void>.delayed(const Duration(milliseconds: 350));
          }
        }

        return KetQuaDocCvAi(thongBaoLoi: loiCuoi);
      } finally {
        if (httpClient == null) {
          client.close();
        }
      }
    } catch (loi) {
      return KetQuaDocCvAi(
        thongBaoLoi: _anThongTinNhayCam(
          'Không thể đọc CV qua Google AI Studio: $loi',
        ),
      );
    }
  }

  /// Giải mã payload trả về từ Google AI Studio (bỏ qua các phần `thought: true`).
  KetQuaDocCvAi phanTichPhanHoiGemma(
    Map<String, dynamic> phanHoiJson, {
    String moHinhDaDung = tenMoHinh,
  }) {
    List<dynamic> candidates =
        (phanHoiJson['candidates'] as List<dynamic>?) ?? const [];
    if (candidates.isEmpty) {
      return const KetQuaDocCvAi(
        thongBaoLoi: 'AI không trả về nội dung phân tích CV.',
      );
    }
    Map<String, dynamic> ungVien0 = Map<String, dynamic>.from(
      candidates.first as Map,
    );
    Map<String, dynamic> content = Map<String, dynamic>.from(
      (ungVien0['content'] as Map?) ?? const {},
    );
    List<dynamic> parts = (content['parts'] as List<dynamic>?) ?? const [];

    StringBuffer vanBanChinh = StringBuffer();
    StringBuffer vanBanDuPhong = StringBuffer();
    for (dynamic raw in parts) {
      if (raw is! Map) continue;
      String text = (raw['text'] ?? '').toString();
      if (text.isEmpty) continue;
      if (raw['thought'] == true) {
        vanBanDuPhong.writeln(text);
      } else {
        vanBanChinh.writeln(text);
      }
    }

    String chuoiTho = vanBanChinh.toString().trim();
    if (chuoiTho.isEmpty) {
      chuoiTho = vanBanDuPhong.toString().trim();
    }
    if (chuoiTho.isEmpty) {
      return const KetQuaDocCvAi(
        thongBaoLoi: 'Nội dung trả về từ Google AI Studio bị rỗng.',
      );
    }

    Map<String, dynamic>? jsonCv = _trichXuatDoiTuongJson(chuoiTho);
    if (jsonCv == null) {
      return KetQuaDocCvAi(
        thanhCong: true,
        moHinhDaDung: moHinhDaDung,
        ngonNguGoc: 'Đã dịch bằng AI ($moHinhDaDung)',
        banDichDayDuTiengViet: chuoiTho,
      );
    }
    return KetQuaDocCvAi.fromJson(jsonCv, moHinhDaDung: moHinhDaDung);
  }

  Map<String, dynamic>? _trichXuatDoiTuongJson(String chuoi) {
    String sach = chuoi
        .replaceAll(RegExp(r'^```json\s*', multiLine: true), '')
        .replaceAll(RegExp(r'^```\s*', multiLine: true), '')
        .replaceAll('```', '')
        .trim();
    try {
      dynamic decoded = jsonDecode(sach);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}

    int batDau = sach.indexOf('{');
    int ketThuc = sach.lastIndexOf('}');
    if (batDau != -1 && ketThuc > batDau) {
      try {
        dynamic decoded = jsonDecode(sach.substring(batDau, ketThuc + 1));
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }
    return null;
  }

  /// Trích xuất nhanh chuỗi văn bản từ PDF đơn giản khi không dùng được PdfRenderer.
  static String trichXuatChuoiPdfCoBan(Uint8List bytes) {
    try {
      String raw = latin1.decode(bytes, allowInvalid: true);
      Iterable<RegExpMatch> matches = RegExp(
        r'\(([^\(\)\\]{2,120})\)',
      ).allMatches(raw);
      List<String> dong = [];
      for (RegExpMatch m in matches) {
        String s = (m.group(1) ?? '').trim();
        if (s.isNotEmpty && !s.startsWith('PDF')) {
          dong.add(s);
        }
      }
      return dong.join('\n').trim();
    } catch (_) {
      return '';
    }
  }

  String _dichLoiApi(int maTrangThai, String body, String model) {
    String thongDiep = '';
    try {
      dynamic json = jsonDecode(body);
      if (json is Map && json['error'] is Map) {
        thongDiep = (json['error']['message'] ?? '').toString();
      }
    } catch (_) {}
    if (maTrangThai == 401 || maTrangThai == 403) {
      return 'API Key Google AI Studio chưa hợp lệ hoặc bị hạn chế quyền ($maTrangThai). Bạn có thể bấm biểu tượng Chìa khóa để nhập API Key khác.';
    }
    if (maTrangThai == 429) {
      return 'API Key tạm thời chạm giới hạn lượt gọi (429). Vui lòng đợi ít giây hoặc đổi API Key Google AI Studio khác.';
    }
    if (maTrangThai == 503 || maTrangThai == 500) {
      return 'Máy chủ Google AI Studio ($model) đang quá tải tạm thời ($maTrangThai). Vui lòng thử lại sau ít giây.';
    }
    return _anThongTinNhayCam(
      'Lỗi Google AI Studio ($model • $maTrangThai): ${thongDiep.isEmpty ? 'Vui lòng thử lại' : thongDiep}',
    );
  }

  String _anThongTinNhayCam(String input) {
    return input.replaceAll(RegExp(r'key=[^&\s)]+'), 'key=***');
  }
}
