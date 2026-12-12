import 'dart:async';

/// Kênh luồng nhớ giá trị mới nhất giúp nhiều StreamBuilder dùng chung một
/// truy vấn và tránh quay lại trạng thái đang tải khi lọc hoặc cập nhật cục bộ.
class KenhLuongNhoTrangThai<T> {
  final Stream<T> Function() _taoLuongNguon;
  final Set<MultiStreamController<T>> _nguoiNghe = <MultiStreamController<T>>{};
  StreamSubscription<T>? _dangKyNguon;
  T? _giaTriCuoi;
  bool _daCoDuLieu = false;

  KenhLuongNhoTrangThai(this._taoLuongNguon);

  T? get giaTriHienTai => _giaTriCuoi;
  bool get daCoDuLieu => _daCoDuLieu;

  late final Stream<T> luong = Stream<T>.multi((boDieuKhien) {
    _nguoiNghe.add(boDieuKhien);
    if (_daCoDuLieu) {
      boDieuKhien.add(_giaTriCuoi as T);
    }
    _damBaoKetNoiNguon();

    boDieuKhien.onCancel = () {
      _nguoiNghe.remove(boDieuKhien);
      if (_nguoiNghe.isEmpty) {
        _dangKyNguon?.cancel();
        _dangKyNguon = null;
      }
    };
  });

  void _damBaoKetNoiNguon() {
    if (_dangKyNguon != null) {
      return;
    }
    try {
      _dangKyNguon = _taoLuongNguon().listen(
        (duLieu) {
          _giaTriCuoi = duLieu;
          _daCoDuLieu = true;
          for (final MultiStreamController<T> c in List.of(_nguoiNghe)) {
            if (!c.isClosed) {
              c.add(duLieu);
            }
          }
        },
        onError: (Object loi, StackTrace nganXep) {
          for (final MultiStreamController<T> c in List.of(_nguoiNghe)) {
            if (!c.isClosed) {
              c.addError(loi, nganXep);
            }
          }
        },
        onDone: () {
          _dangKyNguon = null;
        },
      );
    } catch (loi, nganXep) {
      _dangKyNguon = null;
      for (final MultiStreamController<T> c in List.of(_nguoiNghe)) {
        if (!c.isClosed) {
          c.addError(loi, nganXep);
        }
      }
    }
  }

  /// Đặt lại trạng thái cache và đóng kết nối nguồn khi đăng xuất hoặc đổi ngữ cảnh.
  void datLai() {
    _dangKyNguon?.cancel();
    _dangKyNguon = null;
    _daCoDuLieu = false;
    _giaTriCuoi = null;
  }
}

/// Kho quản lý nhiều KenhLuongNhoTrangThai theo khóa định danh.
class KhoLuongTheoKhoa<K, T> {
  final Map<K, KenhLuongNhoTrangThai<T>> _cacKenh = {};

  Stream<T> layLuong(K khoa, Stream<T> Function() taoLuongNguon) {
    return _cacKenh
        .putIfAbsent(khoa, () => KenhLuongNhoTrangThai<T>(taoLuongNguon))
        .luong;
  }

  T? layGiaTriHienTai(K khoa) {
    KenhLuongNhoTrangThai<T>? kenh = _cacKenh[khoa];
    if (kenh == null || !kenh.daCoDuLieu) {
      return null;
    }
    return kenh.giaTriHienTai;
  }

  void datLaiTheoKhoa(K khoa) {
    _cacKenh.remove(khoa)?.datLai();
  }

  void datLaiTatCa() {
    for (final KenhLuongNhoTrangThai<T> kenh in _cacKenh.values) {
      kenh.datLai();
    }
    _cacKenh.clear();
  }
}
