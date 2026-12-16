import 'package:flutter_test/flutter_test.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/don_ung_tuyen.dart';
import 'package:huit_lt_ptuddidong_nhom_1/mo_hinh/viec_lam.dart';
import 'package:huit_lt_ptuddidong_nhom_1/nghiep_vu/quy_tac_tuyen_dung.dart';
import 'du_lieu_thu.dart';

void main() {
  const String daDu = 'Vị trí này đã tuyển đủ người.';

  group('Số lượng cần tuyển của tin', () {
    test('đủ người thì ngừng nhận hồ sơ, tăng số lượng thì nhận lại', () {
      ViecLam viec = taoViec(soLuongTuyen: 2, soLuongDaTuyen: 2);
      expect(viec.daTuyenDu, isTrue);
      expect(viec.dangNhanHoSo, isFalse);
      expect(viec.copyWith(soLuongTuyen: 3).dangNhanHoSo, isTrue);
    });

    test('số chỗ còn lại', () {
      expect(taoViec(soLuongTuyen: 3, soLuongDaTuyen: 1).chuoiSoCho, 'Còn 2/3 chỗ');
      expect(taoViec(soLuongTuyen: 2, soLuongDaTuyen: 5).soChoConLai, 0);
    });

    test('tin cũ thiếu trường số lượng không tự đóng và không hiện số chỗ', () {
      Map<String, dynamic> cu = taoViec().toMap()
        ..remove('soLuongTuyen')
        ..remove('soLuongDaTuyen');
      ViecLam viec = ViecLam.fromMap(cu);
      expect(viec.soLuongTuyen, 0);
      expect(viec.soLuongDaTuyen, 0);
      expect(viec.daTuyenDu, isFalse);
      expect(viec.dangNhanHoSo, isTrue);
      expect(viec.chuoiSoCho, isEmpty);
      expect(
        ViecLam.fromMap(
          taoViec(soLuongTuyen: 4, soLuongDaTuyen: 1).toMap(),
        ).soChoConLai,
        3,
      );
    });

    test('nhãn tình trạng theo thứ tự ưu tiên', () {
      DateTime daQua = DateTime.now().subtract(const Duration(days: 2));
      expect(taoViec().nhanTinhTrang, 'Đang mở');
      expect(taoViec(hanNop: daQua).nhanTinhTrang, 'Hết hạn');
      expect(
        taoViec(soLuongDaTuyen: 2, hanNop: daQua).nhanTinhTrang,
        'Đã tuyển đủ',
      );
      expect(
        taoViec(
          soLuongDaTuyen: 2,
          trangThai: TrangThaiViecLam.daDong,
        ).nhanTinhTrang,
        'Đã đóng',
      );
    });

    test('ô nhập số lượng', () {
      expect(QuyTacTuyenDung.kiemTraSoLuongTuyen('1'), isNull);
      expect(QuyTacTuyenDung.kiemTraSoLuongTuyen(' 999 '), isNull);
      for (String? sai in [null, '', '0', '-1', '1000', '1.5', 'hai']) {
        expect(QuyTacTuyenDung.kiemTraSoLuongTuyen(sai), isNotNull);
      }
      expect(
        QuyTacTuyenDung.kiemTraSoLuongTuyen('1', daTuyen: 2),
        'Đã có 2 người nhận việc, số lượng không được nhỏ hơn.',
      );
      expect(QuyTacTuyenDung.kiemTraSoLuongTuyen('2', daTuyen: 2), isNull);
    });
  });

  group('Ứng viên trả lời lời mời', () {
    DonUngTuyen duocMoi = taoDon(TrangThaiDon.trungTuyen);

    test('nhận được suất cuối, hết suất thì báo đủ người', () {
      expect(
        QuyTacTuyenDung.kiemTraNhanViec(duocMoi, taoViec(soLuongDaTuyen: 1)),
        isNull,
      );
      expect(
        QuyTacTuyenDung.kiemTraNhanViec(duocMoi, taoViec(soLuongDaTuyen: 2)),
        daDu,
      );
    });

    test('tin đóng tay, hết hạn hoặc chưa đặt số lượng vẫn nhận việc được', () {
      expect(
        QuyTacTuyenDung.kiemTraNhanViec(
          duocMoi,
          taoViec(
            trangThai: TrangThaiViecLam.daDong,
            hanNop: DateTime.now().subtract(const Duration(days: 5)),
          ),
        ),
        isNull,
      );
      expect(
        QuyTacTuyenDung.kiemTraNhanViec(
          duocMoi,
          taoViec(soLuongTuyen: 0, soLuongDaTuyen: 7),
        ),
        isNull,
      );
    });

    test('tin đã bị xoá', () {
      expect(
        QuyTacTuyenDung.kiemTraNhanViec(duocMoi, null),
        'Tin tuyển dụng đã bị gỡ, hãy liên hệ nhà tuyển dụng.',
      );
    });

    test('chỉ trả lời được khi đang có lời mời', () {
      for (TrangThaiDon tt in TrangThaiDon.values) {
        bool cho = tt == TrangThaiDon.trungTuyen;
        expect(
          QuyTacTuyenDung.kiemTraNhanViec(taoDon(tt), taoViec()) == null,
          cho,
          reason: tt.ma,
        );
        expect(
          QuyTacTuyenDung.kiemTraTuChoiNhanViec(taoDon(tt)) == null,
          cho,
          reason: tt.ma,
        );
      }
      expect(
        QuyTacTuyenDung.kiemTraNhanViec(
          taoDon(TrangThaiDon.daNhanViec),
          taoViec(),
        ),
        'Bạn đã trả lời lời mời này.',
      );
    });

    test('đã nhận việc thì không nộp lại, từ chối thì nộp lại được', () {
      expect(taoDon(TrangThaiDon.daNhanViec).laDonDangHoatDong, isTrue);
      expect(taoDon(TrangThaiDon.tuChoiNhanViec).laDonDangHoatDong, isFalse);
      expect(taoDon(TrangThaiDon.trungTuyen).coTheRutDon, isFalse);
      expect(TrangThaiDon.trungTuyen.tenHienThi, 'Mời nhận việc');
    });
  });

  group('Nhà tuyển dụng mời nhận việc và ghi kết quả phỏng vấn', () {
    test('sau phỏng vấn phải ghi kết quả mới mời được', () {
      expect(
        QuyTacTuyenDung.kiemTraMoiNhanViec(
          taoDon(TrangThaiDon.phongVan),
          taoViec(),
        ),
        'Hãy ghi kết quả "Đã phỏng vấn" trước khi mời nhận việc.',
      );
      expect(
        QuyTacTuyenDung.kiemTraMoiNhanViec(
          taoDon(TrangThaiDon.phongVan, ketQua: KetQuaPhongVan.vangMat),
          taoViec(),
        ),
        'Ứng viên vắng mặt. Hãy hẹn lại lịch hoặc từ chối hồ sơ.',
      );
      expect(
        QuyTacTuyenDung.kiemTraMoiNhanViec(
          taoDon(TrangThaiDon.phongVan, ketQua: KetQuaPhongVan.daPhongVan),
          taoViec(),
        ),
        isNull,
      );
    });

    test('mời thẳng từ đơn mới nộp, không mời khi đã đủ người', () {
      DonUngTuyen moi = taoDon(TrangThaiDon.daNop);
      expect(QuyTacTuyenDung.kiemTraMoiNhanViec(moi, taoViec()), isNull);
      expect(
        QuyTacTuyenDung.kiemTraMoiNhanViec(moi, taoViec(soLuongDaTuyen: 2)),
        isNotNull,
      );
      expect(QuyTacTuyenDung.kiemTraMoiNhanViec(moi, null), isNotNull);
      expect(
        QuyTacTuyenDung.kiemTraMoiNhanViec(
          taoDon(TrangThaiDon.trungTuyen),
          taoViec(),
        ),
        isNotNull,
      );
    });

    test('cảnh báo mời nhiều hơn số chỗ còn lại', () {
      expect(
        QuyTacTuyenDung.canhBaoMoiDu(taoViec(soLuongDaTuyen: 1), 2),
        'Còn 1 chỗ, đang có 2 người chờ trả lời. Ai nhận trước sẽ được.',
      );
      expect(QuyTacTuyenDung.canhBaoMoiDu(taoViec(), 1), isNull);
      expect(
        QuyTacTuyenDung.canhBaoMoiDu(taoViec(soLuongTuyen: 0), 9),
        isNull,
      );
    });

    test('chỉ ghi kết quả khi đang phỏng vấn và đã tới giờ hẹn', () {
      DonUngTuyen don(DateTime luc) =>
          taoDon(TrangThaiDon.phongVan, ngayPhongVan: luc);
      expect(QuyTacTuyenDung.kiemTraGhiKetQua(don(bayGio), bayGio), isNull);
      expect(
        QuyTacTuyenDung.kiemTraGhiKetQua(
          don(bayGio.add(const Duration(minutes: 1))),
          bayGio,
        ),
        'Chưa tới giờ phỏng vấn nên chưa ghi được kết quả.',
      );
      expect(
        QuyTacTuyenDung.kiemTraGhiKetQua(
          taoDon(TrangThaiDon.tuChoi, ngayPhongVan: bayGio),
          bayGio,
        ),
        isNotNull,
      );
    });

    test('đơn cũ thiếu trường kết quả đọc là chưa ghi', () {
      Map<String, dynamic> cu = taoDon(TrangThaiDon.phongVan).toMap()
        ..remove('ketQuaPhongVan');
      expect(DonUngTuyen.fromMap(cu).ketQuaPhongVan, KetQuaPhongVan.chuaGhi);
      expect(
        DonUngTuyen.fromMap(
          taoDon(
            TrangThaiDon.phongVan,
            ketQua: KetQuaPhongVan.vangMat,
          ).toMap(),
        ).ketQuaPhongVan,
        KetQuaPhongVan.vangMat,
      );
    });
  });

  group('Số liệu tổng quan', () {
    test('phễu tính cả người bị từ chối sau phỏng vấn', () {
      PheuTuyenDung pheu = QuyTacTuyenDung.tinhPheu([
        taoDon(TrangThaiDon.daNop),
        taoDon(TrangThaiDon.phongVan, ngayPhongVan: bayGio),
        taoDon(TrangThaiDon.tuChoi, ngayPhongVan: bayGio),
        taoDon(TrangThaiDon.tuChoi),
        taoDon(TrangThaiDon.trungTuyen, ngayPhongVan: bayGio),
        taoDon(TrangThaiDon.daNhanViec, ngayPhongVan: bayGio),
        taoDon(TrangThaiDon.tuChoiNhanViec),
      ]);
      expect(pheu.tong, 7);
      expect(pheu.phongVan, 4);
      expect(pheu.moiNhanViec, 3);
      expect(pheu.daNhanViec, 1);
    });

    test('lịch đã qua chuyển sang danh sách chờ ghi kết quả', () {
      DonUngTuyen don(String ma, int gio, [KetQuaPhongVan? ketQua]) => taoDon(
        TrangThaiDon.phongVan,
        ma: ma,
        ngayPhongVan: bayGio.add(Duration(hours: gio)),
        ketQua: ketQua ?? KetQuaPhongVan.chuaGhi,
      );
      List<DonUngTuyen> ds = [
        don('mai', 24),
        don('hom_qua', -24),
        don('chieu_nay', 5),
        don('sang_nay', -1),
        don('da_ghi', -2, KetQuaPhongVan.daPhongVan),
        taoDon(TrangThaiDon.tuChoi, ma: 'tu_choi', ngayPhongVan: bayGio),
      ];
      expect(
        QuyTacTuyenDung.lichSapToi(ds, bayGio).map((d) => d.maDon),
        ['chieu_nay', 'mai'],
      );
      expect(
        QuyTacTuyenDung.choGhiKetQua(ds, bayGio).map((d) => d.maDon),
        ['hom_qua', 'sang_nay'],
      );
    });
  });
}
