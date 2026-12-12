import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path_lib;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../mo_hinh/ho_so_ung_vien.dart';
import '../mo_hinh/nguoi_dung.dart';
import '../tien_ich/dinh_dang.dart';
import '../tien_ich/kiem_tra_du_lieu.dart';

class KetQuaTaiTep {
  final bool thanhCong;
  final String tenTep;
  final String duongDanNoiBo;
  final String duongDanTaiXuong;
  final int kichThuocByte;
  final String thongBaoLoi;
  final String canhBaoCloud;

  const KetQuaTaiTep({
    this.thanhCong = false,
    this.tenTep = '',
    this.duongDanNoiBo = '',
    this.duongDanTaiXuong = '',
    this.kichThuocByte = 0,
    this.thongBaoLoi = '',
    this.canhBaoCloud = '',
  });
}

class TepCvCloud {
  final String maTep;
  final String maUngVien;
  final String tenTep;
  final String loaiNoiDung;
  final Uint8List duLieuBytes;
  final int kichThuocByte;

  const TepCvCloud({
    required this.maTep,
    required this.maUngVien,
    required this.tenTep,
    required this.loaiNoiDung,
    required this.duLieuBytes,
    required this.kichThuocByte,
  });
}

class KetQuaKetXuatPdf {
  final int tongSoTrang;
  final List<Uint8List> danhSachTrangAnh;
  final int chieuRong;
  final int chieuCao;

  const KetQuaKetXuatPdf({
    required this.tongSoTrang,
    required this.danhSachTrangAnh,
    this.chieuRong = 0,
    this.chieuCao = 0,
  });

  List<Uint8List> get danhSachTrangPng => danhSachTrangAnh;
}

class DichVuTepVaAnh {
  DichVuTepVaAnh._();
  static final DichVuTepVaAnh instance = DichVuTepVaAnh._();

  static const String tienToTepFirestore = 'firestore://tep_cv/';
  static const MethodChannel _kenhTrinhXemCv = MethodChannel(
    'jobconnect/cv_trinh_xem',
  );
  static final Map<String, Uint8List> _boNhoTamAnh = {};

  final ImagePicker _boChonAnh = ImagePicker();

  static bool laTepAnh(String tenTep) {
    String chuThuong = tenTep.trim().toLowerCase();
    return chuThuong.endsWith('.png') ||
        chuThuong.endsWith('.jpg') ||
        chuThuong.endsWith('.jpeg');
  }

  static bool laTepPdf(String tenTep) {
    return tenTep.trim().toLowerCase().endsWith('.pdf');
  }

  static bool laTepDocx(String tenTep) {
    return tenTep.trim().toLowerCase().endsWith('.docx');
  }

  static bool laTepVanBan(String tenTep) {
    return tenTep.trim().toLowerCase().endsWith('.txt');
  }

  static Uint8List? giaiMaAnhDataUri(String? duongDan) {
    if (duongDan == null || !duongDan.startsWith('data:image/')) {
      return null;
    }
    Uint8List? daCo = _boNhoTamAnh[duongDan];
    if (daCo != null) {
      return daCo;
    }
    int viTri = duongDan.indexOf('base64,');
    if (viTri == -1) {
      return null;
    }
    try {
      Uint8List bytes = base64Decode(duongDan.substring(viTri + 7));
      if (bytes.isEmpty) {
        return null;
      }
      if (_boNhoTamAnh.length >= 120) {
        _boNhoTamAnh.remove(_boNhoTamAnh.keys.first);
      }
      _boNhoTamAnh[duongDan] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  String _lamSachTenTep(String tenGoc) {
    String khongKhoang = tenGoc.trim().replaceAll(' ', '_');
    String sach = khongKhoang.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    if (sach.isEmpty) {
      return 'tep_cv';
    }
    return sach.length > 80 ? sach.substring(0, 80) : sach;
  }

  String _nhanDangMimeAnh(Uint8List bytes, String duongDan) {
    bool laPng =
        (bytes.length >= 4 &&
            bytes[0] == 0x89 &&
            bytes[1] == 0x50 &&
            bytes[2] == 0x4E &&
            bytes[3] == 0x47) ||
        duongDan.toLowerCase().endsWith('.png');
    return laPng ? 'image/png' : 'image/jpeg';
  }

  String suyLuanContentType(String tenTep) {
    String duoi = tenTep.split('.').last.toLowerCase();
    switch (duoi) {
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'txt':
        return 'text/plain; charset=utf-8';
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      default:
        return 'application/octet-stream';
    }
  }

  Future<_KetQuaCloud> _taiBytesCvLenCloud({
    required Uint8List bytes,
    required String maNguoiDung,
    required String tenTep,
  }) async {
    if (bytes.length > KiemTraDuLieu.dungLuongCvCloudToiDa) {
      return const _KetQuaCloud(
        canhBao:
            'Đã lưu CV trên máy. Tệp lớn hơn 650 KB nên không đồng bộ Cloud Firestore.',
      );
    }
    if (Firebase.apps.isEmpty) {
      return const _KetQuaCloud(
        canhBao: 'Đã lưu tệp CV trên máy (chế độ ngoại tuyến).',
      );
    }
    try {
      String maTep =
          'tep_${maNguoiDung}_${DateTime.now().millisecondsSinceEpoch}';
      String tenTepHopLe = KiemTraDuLieu.rutGonTenTep(tenTep);
      await FirebaseFirestore.instance
          .collection('tep_cv')
          .doc(maTep)
          .set({
            'maTep': maTep,
            'maUngVien': maNguoiDung,
            'tenTep': tenTepHopLe,
            'loaiNoiDung': suyLuanContentType(tenTepHopLe),
            'duLieuBase64': base64Encode(bytes),
            'kichThuocByte': bytes.length,
            'ngayTaiLen': DateTime.now().toIso8601String(),
          })
          .timeout(const Duration(seconds: 20));
      return _KetQuaCloud(urlCloud: '$tienToTepFirestore$maTep');
    } catch (_) {
      return const _KetQuaCloud(
        canhBao: 'Đã lưu tệp CV trên máy. Chưa đồng bộ được lên Cloud Firestore.',
      );
    }
  }

  Future<KetQuaTaiTep> chonVaTaiAnh({
    required String maNguoiDung,
    required ImageSource nguonAnh,
  }) async {
    if (maNguoiDung.trim().isEmpty) {
      return const KetQuaTaiTep(
        thongBaoLoi: 'Phiên đăng nhập không hợp lệ để tải ảnh.',
      );
    }
    try {
      if (nguonAnh == ImageSource.camera) {
        PermissionStatus quyen = await Permission.camera.request();
        if (!quyen.isGranted) {
          return const KetQuaTaiTep(
            thongBaoLoi: 'Vui lòng cấp quyền Camera để chụp ảnh.',
          );
        }
      }
      // Nén ảnh vừa đủ để lưu Data URI trực tiếp lên Cloud Firestore (gói Spark 0đ)
      XFile? tepAnh = await _boChonAnh.pickImage(
        source: nguonAnh,
        maxWidth: 360,
        maxHeight: 360,
        imageQuality: 70,
      );
      if (tepAnh == null) {
        return const KetQuaTaiTep();
      }

      File tepNguon = File(tepAnh.path);
      if (!await tepNguon.exists()) {
        return const KetQuaTaiTep(
          thongBaoLoi: 'Không tìm thấy tệp ảnh đã chọn.',
        );
      }

      Directory thuMucUngDung = await getApplicationDocumentsDirectory();
      Directory thuMucLuu = Directory(
        path_lib.join(thuMucUngDung.path, 'anh_ho_so'),
      );
      if (!await thuMucLuu.exists()) {
        await thuMucLuu.create(recursive: true);
      }

      String tenSach =
          '${maNguoiDung}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      String duongDanDich = path_lib.join(thuMucLuu.path, tenSach);
      File tepDaLuu = await tepNguon.copy(duongDanDich);
      Uint8List bytes = await tepDaLuu.readAsBytes();
      if (bytes.isEmpty || bytes.length > KiemTraDuLieu.dungLuongTepToiDa) {
        return const KetQuaTaiTep(
          thongBaoLoi: 'Ảnh không hợp lệ hoặc vượt quá 10 MB.',
        );
      }

      String urlCloud = '';
      String canhBao = '';
      if (bytes.length <= KiemTraDuLieu.dungLuongAnhCloudToiDa) {
        String mime = _nhanDangMimeAnh(bytes, tepDaLuu.path);
        urlCloud = 'data:$mime;base64,${base64Encode(bytes)}';
      } else {
        canhBao =
            'Đã lưu ảnh trên máy. Ảnh vượt 200 KB nên chưa đồng bộ Cloud Firestore.';
      }

      return KetQuaTaiTep(
        thanhCong: true,
        tenTep: tenSach,
        duongDanNoiBo: tepDaLuu.path,
        duongDanTaiXuong: urlCloud,
        kichThuocByte: bytes.length,
        canhBaoCloud: canhBao,
      );
    } catch (loi) {
      return KetQuaTaiTep(thongBaoLoi: 'Không thể chọn ảnh: $loi');
    }
  }

  Future<KetQuaTaiTep> chonVaTaiTepCv({required String maNguoiDung}) async {
    if (maNguoiDung.trim().isEmpty) {
      return const KetQuaTaiTep(
        thongBaoLoi: 'Phiên đăng nhập không hợp lệ để tải CV.',
      );
    }
    try {
      FilePickerResult? ketQua = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: KiemTraDuLieu.duoiTepCvHopLe,
        withData: true,
      );
      if (ketQua == null || ketQua.files.isEmpty) {
        return const KetQuaTaiTep();
      }

      PlatformFile tepChon = ketQua.files.first;
      String? loiHopLe = KiemTraDuLieu.kiemTraTepCvHopLe(
        tepChon.name,
        tepChon.size,
      );
      if (loiHopLe != null) {
        return KetQuaTaiTep(thongBaoLoi: loiHopLe);
      }

      Directory thuMucUngDung = await getApplicationDocumentsDirectory();
      Directory thuMucCv = Directory(
        path_lib.join(thuMucUngDung.path, 'cv_da_luu'),
      );
      if (!await thuMucCv.exists()) {
        await thuMucCv.create(recursive: true);
      }

      String tenAnToan = _lamSachTenTep(tepChon.name);
      String tenLuu =
          '${maNguoiDung}_${DateTime.now().millisecondsSinceEpoch}_$tenAnToan';
      String duongDanDich = path_lib.join(thuMucCv.path, tenLuu);
      File tepDaLuu;
      Uint8List bytes;
      if (tepChon.path != null &&
          tepChon.path!.isNotEmpty &&
          File(tepChon.path!).existsSync()) {
        tepDaLuu = await File(tepChon.path!).copy(duongDanDich);
        bytes = await tepDaLuu.readAsBytes();
      } else if (tepChon.bytes != null && tepChon.bytes!.isNotEmpty) {
        bytes = tepChon.bytes!;
        tepDaLuu = await File(duongDanDich).writeAsBytes(bytes, flush: true);
      } else {
        return const KetQuaTaiTep(
          thongBaoLoi: 'Không đọc được nội dung tệp CV đã chọn.',
        );
      }
      if (bytes.isEmpty || bytes.length > KiemTraDuLieu.dungLuongTepToiDa) {
        return const KetQuaTaiTep(
          thongBaoLoi: 'Tệp CV không hợp lệ hoặc vượt quá 10 MB.',
        );
      }

      String tenTepHopLe = KiemTraDuLieu.rutGonTenTep(tepChon.name);
      _KetQuaCloud cloud = await _taiBytesCvLenCloud(
        bytes: bytes,
        maNguoiDung: maNguoiDung,
        tenTep: tenTepHopLe,
      );

      return KetQuaTaiTep(
        thanhCong: true,
        tenTep: tenTepHopLe,
        duongDanNoiBo: tepDaLuu.path,
        duongDanTaiXuong: cloud.urlCloud,
        kichThuocByte: bytes.length,
        canhBaoCloud: cloud.canhBao,
      );
    } catch (loi) {
      return KetQuaTaiTep(thongBaoLoi: 'Không thể chọn tệp CV: $loi');
    }
  }

  Future<TepCvCloud?> taiTepCvTuCloud(String duongDanCloud) async {
    if (!duongDanCloud.startsWith(tienToTepFirestore) ||
        Firebase.apps.isEmpty) {
      return null;
    }
    String maTep = duongDanCloud.substring(tienToTepFirestore.length).trim();
    if (maTep.isEmpty) {
      return null;
    }
    try {
      DocumentSnapshot<Map<String, dynamic>> doc = await FirebaseFirestore
          .instance
          .collection('tep_cv')
          .doc(maTep)
          .get();
      Map<String, dynamic>? duLieu = doc.data();
      if (!doc.exists || duLieu == null) {
        return null;
      }
      String maHoa = (duLieu['duLieuBase64'] ?? '').toString();
      if (maHoa.isEmpty) {
        return null;
      }
      Uint8List bytes = base64Decode(maHoa);
      return TepCvCloud(
        maTep: maTep,
        maUngVien: (duLieu['maUngVien'] ?? '').toString(),
        tenTep: (duLieu['tenTep'] ?? 'CV_ung_vien').toString(),
        loaiNoiDung: (duLieu['loaiNoiDung'] ?? '').toString(),
        duLieuBytes: bytes,
        kichThuocByte: bytes.length,
      );
    } catch (_) {
      return null;
    }
  }

  Future<String?> luuBanSaoTepTuCloud(TepCvCloud tepCloud) async {
    try {
      Directory thuMucUngDung = await getApplicationDocumentsDirectory();
      Directory thuMucTai = Directory(
        path_lib.join(thuMucUngDung.path, 'cv_tai_ve'),
      );
      if (!await thuMucTai.exists()) {
        await thuMucTai.create(recursive: true);
      }
      String tenTepSach = _lamSachTenTep(tepCloud.tenTep);
      String maSach = _lamSachTenTep(tepCloud.maTep);
      String duongDanDich = path_lib.join(
        thuMucTai.path,
        '${maSach}_$tenTepSach',
      );
      File tepLuu = await File(duongDanDich).writeAsBytes(tepCloud.duLieuBytes);
      return tepLuu.path;
    } catch (_) {
      return null;
    }
  }

  Future<KetQuaKetXuatPdf?> ketXuatTrangPdf({
    String? duongDanNoiBo,
    Uint8List? duLieuBytes,
    int soTrangToiDa = 8,
    int chieuRongToiDa = 1100,
    String dinhDang = 'png',
    int chatLuong = 92,
  }) async {
    String pathPdf = (duongDanNoiBo ?? '').trim();
    File? tepTam;
    try {
      if ((pathPdf.isEmpty || !File(pathPdf).existsSync()) &&
          duLieuBytes != null &&
          duLieuBytes.isNotEmpty) {
        Directory thuMucTam = await getTemporaryDirectory();
        tepTam = File(
          path_lib.join(
            thuMucTam.path,
            'xem_cv_${DateTime.now().microsecondsSinceEpoch}.pdf',
          ),
        );
        await tepTam.writeAsBytes(duLieuBytes, flush: true);
        pathPdf = tepTam.path;
      }
      if (pathPdf.isEmpty || !File(pathPdf).existsSync()) {
        return null;
      }

      Map<dynamic, dynamic>? ketQua = await _kenhTrinhXemCv
          .invokeMapMethod<dynamic, dynamic>('renderPdfPages', {
            'filePath': pathPdf,
            'maxPages': soTrangToiDa,
            'maxWidth': chieuRongToiDa,
            'format': dinhDang,
            'quality': chatLuong,
          });
      if (ketQua == null) {
        return null;
      }
      List<dynamic> rawPages = (ketQua['pages'] as List<dynamic>?) ?? const [];
      List<Uint8List> pages = rawPages.whereType<Uint8List>().toList();
      if (pages.isEmpty) {
        return null;
      }
      return KetQuaKetXuatPdf(
        tongSoTrang: (ketQua['pageCount'] is num)
            ? (ketQua['pageCount'] as num).toInt()
            : pages.length,
        danhSachTrangAnh: pages,
        chieuRong: (ketQua['width'] is num)
            ? (ketQua['width'] as num).toInt()
            : 0,
        chieuCao: (ketQua['height'] is num)
            ? (ketQua['height'] as num).toInt()
            : 0,
      );
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    } finally {
      if (tepTam != null) {
        try {
          if (tepTam.existsSync()) {
            tepTam.deleteSync();
          }
        } catch (_) {}
      }
    }
  }

  Future<bool> moTepBangUngDungKhac({
    String? duongDanNoiBo,
    Uint8List? duLieuBytes,
    required String tenTep,
  }) async {
    try {
      String pathMo = (duongDanNoiBo ?? '').trim();
      if ((pathMo.isEmpty || !File(pathMo).existsSync()) &&
          duLieuBytes != null &&
          duLieuBytes.isNotEmpty) {
        Directory thuMucTam = await getTemporaryDirectory();
        String tenSach = _lamSachTenTep(tenTep.isEmpty ? 'CV_ung_vien.pdf' : tenTep);
        File tepTam = File(path_lib.join(thuMucTam.path, 'mo_$tenSach'));
        await tepTam.writeAsBytes(duLieuBytes, flush: true);
        pathMo = tepTam.path;
      }
      if (pathMo.isEmpty || !File(pathMo).existsSync()) {
        return false;
      }
      bool? ketQua = await _kenhTrinhXemCv.invokeMethod<bool>(
        'openExternalFile',
        {'filePath': pathMo, 'mimeType': suyLuanContentType(tenTep)},
      );
      return ketQua == true;
    } catch (_) {
      return false;
    }
  }

  String? trichXuatVanBanDocx(Uint8List bytes) {
    if (bytes.length < 30 || bytes.length > KiemTraDuLieu.dungLuongTepToiDa) {
      return null;
    }
    try {
      int readUint16(int offset) => bytes[offset] | (bytes[offset + 1] << 8);
      int readUint32(int offset) =>
          bytes[offset] |
          (bytes[offset + 1] << 8) |
          (bytes[offset + 2] << 16) |
          (bytes[offset + 3] << 24);

      Uint8List? wordXmlBytes;
      int i = 0;
      while (i + 30 <= bytes.length) {
        if (bytes[i] == 0x50 &&
            bytes[i + 1] == 0x4B &&
            bytes[i + 2] == 0x03 &&
            bytes[i + 3] == 0x04) {
          int flags = readUint16(i + 6);
          int method = readUint16(i + 8);
          int compSize = readUint32(i + 18);
          int nameLen = readUint16(i + 26);
          int extraLen = readUint16(i + 28);
          int nameStart = i + 30;
          int dataStart = nameStart + nameLen + extraLen;
          if (nameStart + nameLen > bytes.length || dataStart > bytes.length) {
            break;
          }
          String entryName = utf8.decode(
            bytes.sublist(nameStart, nameStart + nameLen),
            allowMalformed: true,
          );
          int effectiveCompSize = compSize;
          if ((flags & 0x08) != 0 && effectiveCompSize == 0) {
            int scan = dataStart;
            while (scan + 4 <= bytes.length) {
              if (bytes[scan] == 0x50 &&
                  bytes[scan + 1] == 0x4B &&
                  ((bytes[scan + 2] == 0x03 && bytes[scan + 3] == 0x04) ||
                      (bytes[scan + 2] == 0x01 && bytes[scan + 3] == 0x02) ||
                      (bytes[scan + 2] == 0x07 && bytes[scan + 3] == 0x08))) {
                break;
              }
              scan++;
            }
            effectiveCompSize = scan - dataStart;
          }
          if (entryName == 'word/document.xml' &&
              dataStart + effectiveCompSize <= bytes.length) {
            Uint8List raw = bytes.sublist(
              dataStart,
              dataStart + effectiveCompSize,
            );
            if (method == 0) {
              wordXmlBytes = raw;
            } else if (method == 8) {
              wordXmlBytes = Uint8List.fromList(ZLibDecoder(raw: true).convert(raw));
            }
            break;
          }
          i = dataStart + (effectiveCompSize > 0 ? effectiveCompSize : 1);
        } else {
          i++;
        }
      }

      wordXmlBytes ??= _timWordXmlQuaCentralDirectory(bytes);
      if (wordXmlBytes == null) {
        return null;
      }

      String xml = utf8.decode(wordXmlBytes, allowMalformed: true);
      xml = xml
          .replaceAll(RegExp(r'<w:tab[^>]*/>'), '\t')
          .replaceAll(RegExp(r'<w:br[^>]*/>'), '\n')
          .replaceAll(RegExp(r'<w:cr[^>]*/>'), '\n')
          .replaceAll(RegExp(r'</w:p>'), '\n')
          .replaceAll(RegExp(r'</w:tr>'), '\n');
      String text = xml.replaceAll(RegExp(r'<[^>]+>'), '');
      text = text
          .replaceAll('&amp;', '&')
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .replaceAll('&quot;', '"')
          .replaceAll('&apos;', "'")
          .replaceAll(RegExp(r'\n{3,}'), '\n\n')
          .trim();
      return text.isEmpty ? null : text;
    } catch (_) {
      return null;
    }
  }

  Uint8List? _timWordXmlQuaCentralDirectory(Uint8List bytes) {
    int readUint16(int offset) => bytes[offset] | (bytes[offset + 1] << 8);
    int readUint32(int offset) =>
        bytes[offset] |
        (bytes[offset + 1] << 8) |
        (bytes[offset + 2] << 16) |
        (bytes[offset + 3] << 24);
    try {
      for (int i = bytes.length - 22; i >= 0 && i >= bytes.length - 66000; i--) {
        if (bytes[i] == 0x50 &&
            bytes[i + 1] == 0x4B &&
            bytes[i + 2] == 0x05 &&
            bytes[i + 3] == 0x06) {
          int cdOffset = readUint32(i + 16);
          int pos = cdOffset;
          while (pos + 46 <= bytes.length &&
              bytes[pos] == 0x50 &&
              bytes[pos + 1] == 0x4B &&
              bytes[pos + 2] == 0x01 &&
              bytes[pos + 3] == 0x02) {
            int method = readUint16(pos + 10);
            int compSize = readUint32(pos + 20);
            int nameLen = readUint16(pos + 28);
            int extraLen = readUint16(pos + 30);
            int commentLen = readUint16(pos + 32);
            int localOffset = readUint32(pos + 42);
            String name = utf8.decode(
              bytes.sublist(pos + 46, pos + 46 + nameLen),
              allowMalformed: true,
            );
            if (name == 'word/document.xml' && localOffset + 30 <= bytes.length) {
              int lNameLen = readUint16(localOffset + 26);
              int lExtraLen = readUint16(localOffset + 28);
              int dataStart = localOffset + 30 + lNameLen + lExtraLen;
              if (dataStart + compSize <= bytes.length) {
                Uint8List raw = bytes.sublist(dataStart, dataStart + compSize);
                if (method == 0) return raw;
                if (method == 8) {
                  return Uint8List.fromList(ZLibDecoder(raw: true).convert(raw));
                }
              }
            }
            pos += 46 + nameLen + extraLen + commentLen;
          }
        }
      }
    } catch (_) {}
    return null;
  }

  String? docVanBanTuBytes(Uint8List bytes, String tenTep) {
    if (bytes.length > KiemTraDuLieu.dungLuongTepToiDa) {
      return null;
    }
    if (laTepDocx(tenTep)) {
      return trichXuatVanBanDocx(bytes);
    }
    if (tenTep.trim().toLowerCase().endsWith('.doc')) {
      return _trichXuatChuoiDocCoBan(bytes);
    }
    if (!laTepVanBan(tenTep)) {
      return null;
    }
    try {
      return utf8.decode(bytes, allowMalformed: true);
    } catch (_) {
      return null;
    }
  }

  String? _trichXuatChuoiDocCoBan(Uint8List bytes) {
    try {
      String raw = latin1.decode(bytes, allowInvalid: true);
      List<String> doan = RegExp(r'[A-Za-z0-9@.,:;()/\-\s]{6,}')
          .allMatches(raw)
          .map((m) => (m.group(0) ?? '').replaceAll(RegExp(r'\s+'), ' ').trim())
          .where((s) => s.split(' ').length >= 2)
          .toList();
      if (doan.isEmpty) return null;
      return doan.join('\n');
    } catch (_) {
      return null;
    }
  }

  String taoNoiDungCvVanBan(NguoiDung nguoiDung, HoSoUngVien hoSo) {
    return '''
================ HỒ SƠ ỨNG VIÊN (JOBCONNECT) ================
Họ và tên         : ${nguoiDung.hoTen}
Email             : ${nguoiDung.email}
Số điện thoại     : ${hoSo.soDienThoai.isEmpty ? 'Chưa cập nhật' : hoSo.soDienThoai}
Khu vực mong muốn : ${hoSo.diaDiemMongMuon}
Vị trí mong muốn  : ${hoSo.chuoiViTriMongMuon}
Mức lương kỳ vọng : ${hoSo.luongKyVong > 0 ? '${hoSo.luongKyVong.toStringAsFixed(0)} triệu/tháng' : 'Thỏa thuận'}

--- MỤC TIÊU NGHỀ NGHIỆP ---
${hoSo.mucTieuNgheNghiep.isEmpty ? 'Chưa cập nhật' : hoSo.mucTieuNgheNghiep}

--- KỸ NĂNG CHUYÊN MÔN ---
${hoSo.kyNang.isEmpty ? 'Chưa cập nhật' : hoSo.kyNang.join(', ')}

--- KINH NGHIỆM LÀM VIỆC ---
${hoSo.kinhNghiem.isEmpty ? 'Chưa cập nhật' : hoSo.kinhNghiem}

--- HỌC VẤN & CHỨNG CHỈ ---
${hoSo.hocVan.isEmpty ? 'Chưa cập nhật' : hoSo.hocVan}

Ngày xuất: ${DinhDang.dinhDangNgayGio(DateTime.now())}
=============================================================
''';
  }

  Future<String> xuatHoSoCvRaTep(
    NguoiDung nguoiDung,
    HoSoUngVien hoSo,
  ) async {
    Directory thuMuc = await getApplicationDocumentsDirectory();
    String tenTep =
        'CV_${_lamSachTenTep(nguoiDung.hoTen)}_${DateTime.now().millisecondsSinceEpoch}.txt';
    File tep = File(path_lib.join(thuMuc.path, tenTep));
    await tep.writeAsString(taoNoiDungCvVanBan(nguoiDung, hoSo));
    return tep.path;
  }

  Future<KetQuaTaiTep> taoVaTaiTepCvTuHoSo({
    required NguoiDung nguoiDung,
    required HoSoUngVien hoSo,
    String? tenTepTuyChon,
  }) async {
    try {
      String duongDan = await xuatHoSoCvRaTep(nguoiDung, hoSo);
      File tep = File(duongDan);
      Uint8List bytes = await tep.readAsBytes();
      String ten = (tenTepTuyChon ?? '').trim().isNotEmpty
          ? KiemTraDuLieu.rutGonTenTep(tenTepTuyChon!)
          : 'Ho_so_${_lamSachTenTep(nguoiDung.hoTen)}.txt';
      _KetQuaCloud cloud = await _taiBytesCvLenCloud(
        bytes: bytes,
        maNguoiDung: nguoiDung.maNguoiDung,
        tenTep: ten,
      );
      return KetQuaTaiTep(
        thanhCong: true,
        tenTep: ten,
        duongDanNoiBo: duongDan,
        duongDanTaiXuong: cloud.urlCloud,
        kichThuocByte: bytes.length,
        canhBaoCloud: cloud.canhBao,
      );
    } catch (loi) {
      return KetQuaTaiTep(thongBaoLoi: 'Không thể tạo tệp CV từ hồ sơ: $loi');
    }
  }

  Future<KetQuaTaiTep> taoVaTaiTepCvPdf({
    required NguoiDung nguoiDung,
    required HoSoUngVien hoSo,
    required String mauCv,
    required int mauChuDaoHex,
    String chucDanhTuyChon = '',
    String ngonNgu = '',
    String nguoiThamChieu = '',
    bool dongBoCloud = true,
  }) async {
    try {
      Directory thuMuc = await getApplicationDocumentsDirectory();
      Directory thuMucPdf = Directory(path_lib.join(thuMuc.path, 'cv_pdf'));
      if (!await thuMucPdf.exists()) {
        await thuMucPdf.create(recursive: true);
      }
      String tenAnToan = _lamSachTenTep(
        nguoiDung.hoTen.isEmpty ? 'UngVien' : nguoiDung.hoTen,
      );
      String tenTep =
          'CV_${tenAnToan}_${mauCv}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      String duongDanDich = path_lib.join(thuMucPdf.path, tenTep);

      String chucDanh = chucDanhTuyChon.trim().isNotEmpty
          ? chucDanhTuyChon.trim()
          : (hoSo.viTriMongMuon.isNotEmpty
                ? hoSo.viTriMongMuon.first
                : 'Ứng viên chuyên nghiệp');
      String chuoiLuong = hoSo.luongKyVong > 0
          ? '${hoSo.luongKyVong.toStringAsFixed(0)} triệu/tháng'
          : '';
      String? duongDanAnh =
          (nguoiDung.anhDaiDienNoiBo?.isNotEmpty == true)
              ? nguoiDung.anhDaiDienNoiBo
              : (hoSo.anhDaiDienNoiBo.isNotEmpty ? hoSo.anhDaiDienNoiBo : null);
      String? duLieuAnh =
          (nguoiDung.anhDaiDienUrl?.isNotEmpty == true)
              ? nguoiDung.anhDaiDienUrl
              : (hoSo.anhDaiDienUrl.isNotEmpty ? hoSo.anhDaiDienUrl : null);

      bool daTaoNative = false;
      try {
        String? pathKetQua = await _kenhTrinhXemCv.invokeMethod<String>(
          'createPdfCv',
          {
            'duongDanXuat': duongDanDich,
            'mauCv': mauCv,
            'mauChuDaoHex': mauChuDaoHex,
            'hoTen': nguoiDung.hoTen,
            'chucDanh': chucDanh,
            'email': nguoiDung.email,
            'soDienThoai': hoSo.soDienThoai,
            'diaDiem': hoSo.diaDiemMongMuon,
            'luongKyVong': chuoiLuong,
            'mucTieu': hoSo.mucTieuNgheNghiep,
            'kyNang': hoSo.kyNang,
            'viTriMongMuon': hoSo.viTriMongMuon,
            'kinhNghiem': hoSo.kinhNghiem,
            'hocVan': hoSo.hocVan,
            'ngonNgu': ngonNgu,
            'nguoiThamChieu': nguoiThamChieu,
            'duongDanAnh': duongDanAnh,
            'duLieuAnhBase64': duLieuAnh,
          },
        );
        daTaoNative =
            pathKetQua != null &&
            File(pathKetQua).existsSync() &&
            File(pathKetQua).lengthSync() > 100;
      } on MissingPluginException {
        daTaoNative = false;
      } catch (_) {
        daTaoNative = false;
      }

      if (!daTaoNative) {
        Uint8List pdfFallback = taoPdfCoBanDuPhong(
          nguoiDung: nguoiDung,
          hoSo: hoSo,
          chucDanh: chucDanh,
        );
        await File(duongDanDich).writeAsBytes(pdfFallback, flush: true);
      }

      File tepPdf = File(duongDanDich);
      Uint8List bytes = await tepPdf.readAsBytes();
      String urlCloud = '';
      String canhBao = '';
      if (dongBoCloud) {
        _KetQuaCloud cloud = await _taiBytesCvLenCloud(
          bytes: bytes,
          maNguoiDung: nguoiDung.maNguoiDung,
          tenTep: tenTep,
        );
        urlCloud = cloud.urlCloud;
        canhBao = cloud.canhBao;
      }

      return KetQuaTaiTep(
        thanhCong: true,
        tenTep: tenTep,
        duongDanNoiBo: duongDanDich,
        duongDanTaiXuong: urlCloud,
        kichThuocByte: bytes.length,
        canhBaoCloud: canhBao,
      );
    } catch (loi) {
      return KetQuaTaiTep(thongBaoLoi: 'Không thể tạo tệp PDF CV: $loi');
    }
  }

  /// Tạo PDF 1.4 chuẩn tối giản khi chạy ngoài Android (unit test / VM fallback).
  Uint8List taoPdfCoBanDuPhong({
    required NguoiDung nguoiDung,
    required HoSoUngVien hoSo,
    String chucDanh = '',
  }) {
    String boDau(String s) {
      const String coDau =
          'áàạảãâấầậẩẫăắằặẳẵéèẹẻẽêếềệểễóòọỏõôốồộổỗơớờợởỡúùụủũưứừựửữíìịỉĩđýỳỵỷỹÁÀẠẢÃÂẤẦẬẨẪĂẮẰẶẲẴÉÈẸẺẼÊẾỀỆỂỄÓÒỌỎÕÔỐỒỘỔỖƠỚỜỢỞỠÚÙỤỦŨƯỨỪỰỬỮÍÌỊỈĨĐÝỲỴỶỸ';
      const String khongDau =
          'aaaaaaaaaaaaaaaaaeeeeeeeeeeeooooooooooooooooouuuuuuuuuuuiiiiidyyyyyAAAAAAAAAAAAAAAAAEEEEEEEEEEEOOOOOOOOOOOOOOOOOUUUUUUUUUUUIIIIIDYYYYY';
      StringBuffer kq = StringBuffer();
      for (int i = 0; i < s.length; i++) {
        String c = s[i];
        int idx = coDau.indexOf(c);
        kq.write(idx >= 0 ? khongDau[idx] : c);
      }
      return kq
          .toString()
          .replaceAll(r'\', r'\\')
          .replaceAll('(', r'\(')
          .replaceAll(')', r'\)')
          .replaceAll(RegExp(r'[^\x20-\x7E]'), ' ');
    }

    List<String> lines = [
      'HO SO UNG VIEN - ${boDau(nguoiDung.hoTen.toUpperCase())}',
      if (chucDanh.trim().isNotEmpty) 'Vi tri: ${boDau(chucDanh)}',
      'Email: ${boDau(nguoiDung.email)} | SDT: ${boDau(hoSo.soDienThoai)}',
      'Khu vuc: ${boDau(hoSo.diaDiemMongMuon)}',
      if (hoSo.kyNang.isNotEmpty) 'Ky nang: ${boDau(hoSo.kyNang.join(', '))}',
      if (hoSo.mucTieuNgheNghiep.isNotEmpty)
        'Muc tieu: ${boDau(hoSo.mucTieuNgheNghiep)}',
      if (hoSo.kinhNghiem.isNotEmpty) 'Kinh nghiem: ${boDau(hoSo.kinhNghiem)}',
      if (hoSo.hocVan.isNotEmpty) 'Hoc van: ${boDau(hoSo.hocVan)}',
    ];

    StringBuffer streamBuf = StringBuffer()..writeln('BT');
    double y = 780;
    for (int i = 0; i < lines.length && y > 60; i++) {
      String dong = lines[i].length > 92 ? lines[i].substring(0, 92) : lines[i];
      streamBuf.writeln(
        i == 0 ? '/F1 15 Tf' : '/F1 11 Tf',
      );
      streamBuf.writeln('1 0 0 1 48 ${y.toStringAsFixed(0)} Tm');
      streamBuf.writeln('($dong) Tj');
      y -= i == 0 ? 28 : 20;
    }
    streamBuf.writeln('ET');
    String streamStr = streamBuf.toString();

    List<String> objs = [
      '1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n',
      '2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n',
      '3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>\nendobj\n',
      '4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
      '5 0 obj\n<< /Length ${utf8.encode(streamStr).length} >>\nstream\n${streamStr}endstream\nendobj\n',
    ];

    StringBuffer pdf = StringBuffer('%PDF-1.4\n');
    List<int> offsets = [0];
    for (String o in objs) {
      offsets.add(utf8.encode(pdf.toString()).length);
      pdf.write(o);
    }
    int xrefOffset = utf8.encode(pdf.toString()).length;
    pdf.writeln('xref');
    pdf.writeln('0 ${objs.length + 1}');
    pdf.writeln('0000000000 65535 f ');
    for (int j = 1; j < offsets.length; j++) {
      pdf.writeln('${offsets[j].toString().padLeft(10, '0')} 00000 n ');
    }
    pdf.writeln('trailer');
    pdf.writeln('<< /Size ${objs.length + 1} /Root 1 0 R >>');
    pdf.writeln('startxref');
    pdf.writeln('$xrefOffset');
    pdf.write('%%EOF');
    return Uint8List.fromList(utf8.encode(pdf.toString()));
  }

  Future<String?> docNoiDungTepVanBan(String duongDanNoiBo) async {
    if (duongDanNoiBo.trim().isEmpty) {
      return null;
    }
    try {
      File tep = File(duongDanNoiBo);
      if (!await tep.exists()) {
        return null;
      }
      int length = await tep.length();
      if (length > KiemTraDuLieu.dungLuongTepToiDa) {
        return null;
      }
      if (laTepVanBan(duongDanNoiBo)) {
        return await tep.readAsString();
      }
      if (laTepDocx(duongDanNoiBo)) {
        Uint8List bytes = await tep.readAsBytes();
        return trichXuatVanBanDocx(bytes);
      }
    } catch (_) {}
    return null;
  }
}

class _KetQuaCloud {
  final String urlCloud;
  final String canhBao;

  const _KetQuaCloud({this.urlCloud = '', this.canhBao = ''});
}
