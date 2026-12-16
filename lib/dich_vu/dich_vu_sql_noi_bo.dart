import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../mo_hinh/lich_su_tim_kiem.dart';

class DichVuSqlNoiBo {
  DichVuSqlNoiBo._();
  static final DichVuSqlNoiBo instance = DichVuSqlNoiBo._();

  static Database? _csdl;
  static Future<Database>? _dangMoCsdl;

  Future<Database> layCoSoDuLieu() async {
    if (_csdl != null) {
      return _csdl!;
    }
    if (_dangMoCsdl != null) {
      return _dangMoCsdl!;
    }
    _dangMoCsdl = _moCoSoDuLieu();
    try {
      _csdl = await _dangMoCsdl!;
      return _csdl!;
    } finally {
      _dangMoCsdl = null;
    }
  }

  Future<Database> _moCoSoDuLieu() async {
    String duongDanThuMuc = await getDatabasesPath();
    String duongDanTep = join(duongDanThuMuc, 'jobconnect_noi_bo.db');
    return await openDatabase(
      duongDanTep,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE lich_su_tim_kiem (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            maNguoiDung TEXT NOT NULL,
            tuKhoa TEXT NOT NULL,
            ngayTim TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE viec_da_xem (
            maViecLam TEXT NOT NULL,
            maNguoiDung TEXT NOT NULL,
            tieuDe TEXT NOT NULL,
            tenCongTy TEXT NOT NULL,
            diaDiem TEXT NOT NULL,
            mucLuong TEXT NOT NULL,
            ngayXem TEXT NOT NULL,
            PRIMARY KEY (maViecLam, maNguoiDung)
          )
        ''');
        await _taoBangBoSungV2(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _taoBangBoSungV2(db);
        }
      },
    );
  }

  Future<void> _taoBangBoSungV2(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cau_hinh_cuc_bo (
        khoa TEXT PRIMARY KEY,
        giaTri TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bo_loc_yeu_thich (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        maNguoiDung TEXT NOT NULL,
        tenBoLoc TEXT NOT NULL,
        duLieuJson TEXT NOT NULL,
        ngayLuu TEXT NOT NULL
      )
    ''');
  }

  Future<void> luuCauHinh(String khoa, String giaTri) async {
    if (khoa.trim().isEmpty) return;
    try {
      Database db = await layCoSoDuLieu();
      await db.insert('cau_hinh_cuc_bo', {
        'khoa': khoa,
        'giaTri': giaTri,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (_) {}
  }

  Future<String?> layCauHinh(String khoa) async {
    try {
      Database db = await layCoSoDuLieu();
      List<Map<String, dynamic>> ketQua = await db.query(
        'cau_hinh_cuc_bo',
        where: 'khoa = ?',
        whereArgs: [khoa],
        limit: 1,
      );
      if (ketQua.isNotEmpty) {
        return ketQua.first['giaTri']?.toString();
      }
    } catch (_) {}
    return null;
  }

  Future<void> luuBoLocYeuThich(
    String maNguoiDung,
    String tenBoLoc,
    Map<String, dynamic> duLieuBoLoc,
  ) async {
    String sachTen = tenBoLoc.trim();
    if (maNguoiDung.isEmpty || sachTen.isEmpty) return;
    if (sachTen.length > 60) {
      sachTen = sachTen.substring(0, 60);
    }
    try {
      Database db = await layCoSoDuLieu();
      await db.delete(
        'bo_loc_yeu_thich',
        where: 'maNguoiDung = ? AND LOWER(tenBoLoc) = ?',
        whereArgs: [maNguoiDung, sachTen.toLowerCase()],
      );
      await db.insert('bo_loc_yeu_thich', {
        'maNguoiDung': maNguoiDung,
        'tenBoLoc': sachTen,
        'duLieuJson': jsonEncode(duLieuBoLoc),
        'ngayLuu': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }

  Future<List<Map<String, dynamic>>> layDanhSachBoLocYeuThich(
    String maNguoiDung,
  ) async {
    if (maNguoiDung.isEmpty) return [];
    try {
      Database db = await layCoSoDuLieu();
      List<Map<String, dynamic>> dong = await db.query(
        'bo_loc_yeu_thich',
        where: 'maNguoiDung = ?',
        whereArgs: [maNguoiDung],
        orderBy: 'id DESC',
        limit: 8,
      );
      List<Map<String, dynamic>> ketQua = [];
      for (Map<String, dynamic> item in dong) {
        try {
          dynamic parsed = jsonDecode((item['duLieuJson'] ?? '{}').toString());
          if (parsed is Map<String, dynamic>) {
            ketQua.add({
              'id': item['id'],
              'tenBoLoc': (item['tenBoLoc'] ?? '').toString(),
              'duLieu': parsed,
            });
          }
        } catch (_) {}
      }
      return ketQua;
    } catch (_) {
      return [];
    }
  }

  Future<void> xoaBoLocYeuThich(int id) async {
    try {
      Database db = await layCoSoDuLieu();
      await db.delete('bo_loc_yeu_thich', where: 'id = ?', whereArgs: [id]);
    } catch (_) {}
  }

  Future<void> xoaViecDaXemTheoMa(String maViecLam) async {
    if (maViecLam.isEmpty) return;
    try {
      Database db = await layCoSoDuLieu();
      await db.delete(
        'viec_da_xem',
        where: 'maViecLam = ?',
        whereArgs: [maViecLam],
      );
    } catch (_) {}
  }

  Future<void> luuTuKhoaTimKiem(String maNguoiDung, String tuKhoa) async {
    String sach = tuKhoa.trim();
    if (sach.isEmpty || maNguoiDung.isEmpty) {
      return;
    }
    if (sach.length > 120) {
      sach = sach.substring(0, 120);
    }
    try {
      Database db = await layCoSoDuLieu();
      await db.delete(
        'lich_su_tim_kiem',
        where: 'maNguoiDung = ? AND LOWER(tuKhoa) = ?',
        whereArgs: [maNguoiDung, sach.toLowerCase()],
      );
      await db.insert('lich_su_tim_kiem', {
        'maNguoiDung': maNguoiDung,
        'tuKhoa': sach,
        'ngayTim': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }

  Future<List<LichSuTimKiem>> layLichSuTimKiem(String maNguoiDung) async {
    if (maNguoiDung.isEmpty) {
      return [];
    }
    try {
      Database db = await layCoSoDuLieu();
      List<Map<String, dynamic>> ketQua = await db.query(
        'lich_su_tim_kiem',
        where: 'maNguoiDung = ?',
        whereArgs: [maNguoiDung],
        orderBy: 'id DESC',
        limit: 12,
      );
      return ketQua.map((dong) => LichSuTimKiem.fromMap(dong)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> xoaMotLichSuTimKiem(int id) async {
    try {
      Database db = await layCoSoDuLieu();
      await db.delete('lich_su_tim_kiem', where: 'id = ?', whereArgs: [id]);
    } catch (_) {}
  }

  Future<void> xoaTatCaLichSuTimKiem(String maNguoiDung) async {
    try {
      Database db = await layCoSoDuLieu();
      await db.delete(
        'lich_su_tim_kiem',
        where: 'maNguoiDung = ?',
        whereArgs: [maNguoiDung],
      );
    } catch (_) {}
  }

  Future<void> luuViecDaXem(ViecDaXem viec) async {
    if (viec.maNguoiDung.isEmpty || viec.maViecLam.isEmpty) {
      return;
    }
    try {
      Database db = await layCoSoDuLieu();
      await db.insert(
        'viec_da_xem',
        viec.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {}
  }

  Future<List<ViecDaXem>> layDanhSachViecDaXem(String maNguoiDung) async {
    if (maNguoiDung.isEmpty) {
      return [];
    }
    try {
      Database db = await layCoSoDuLieu();
      List<Map<String, dynamic>> ketQua = await db.query(
        'viec_da_xem',
        where: 'maNguoiDung = ?',
        whereArgs: [maNguoiDung],
        orderBy: 'ngayXem DESC',
        limit: 8,
      );
      return ketQua.map((dong) => ViecDaXem.fromMap(dong)).toList();
    } catch (_) {
      return [];
    }
  }
}

