import 'dart:io';
import 'dart:convert';

abstract class HoaDon {
  String? _maKH, _tenKH;
  int? _soLuong;
  double? _giaBan;
  static double phanTramThue = 0.1;
  static final RegExp makh = RegExp(r'^KH\d{4}$');

  String get maKH => _maKH ?? "";
  set maKH(String ma) {
    if (makh.hasMatch(ma)) {
      _maKH = ma;
    } else {
      throw FormatException("Mã khách hàng sai định dạng (VD: KH0000).");
    }
  }

  String get tenKH => _tenKH ?? "";
  set tenKH(String ten) {
    if (ten.isEmpty) throw Exception("Tên khách hàng không được để trống.");
    _tenKH = ten;
  }

  int get soLuong => _soLuong ?? 0;
  set soLuong(int sl) {
    if (sl <= 0) throw Exception("Số lượng phải lớn hơn 0.");
    _soLuong = sl;
  }

  double get giaBan => _giaBan ?? 0.0;
  set giaBan(double gb) {
    if (gb <= 0) throw Exception("Giá bán phải lớn hơn 0.");
    _giaBan = gb;
  }

  double get thueVAT => (soLuong * giaBan) * phanTramThue;

  HoaDon() {
    maKH = "KH0000";
    tenKH = "Không biết";
    soLuong = 1;
    giaBan = 1;
  }

  HoaDon.fullPara(String ma, String ten, int sl, double gb) {
    maKH = ma;
    tenKH = ten;
    soLuong = sl;
    giaBan = gb;
  }

  double chietKhau();
  double troGia();

  double thanhTien() => soLuong * giaBan - chietKhau() - troGia() + thueVAT;

  void nhap() {
    while (true) {
      try {
        stdout.write("Nhập mã KH (định dạng KHxxxx): ");
        maKH = stdin.readLineSync() ?? "";
        break;
      } catch (e) {
        print("$e Vui lòng thử lại.");
      }
    }

    while (true) {
      try {
        stdout.write("Nhập tên KH: ");
        tenKH = stdin.readLineSync(encoding: utf8) ?? "";
        break;
      } catch (e) {
        print("$e Vui lòng thử lại.");
      }
    }

    while (true) {
      try {
        stdout.write("Nhập số lượng: ");
        soLuong = int.tryParse(stdin.readLineSync() ?? "") ?? -1;
        break;
      } catch (e) {
        print("$e Vui lòng thử lại.");
      }
    }

    while (true) {
      try {
        stdout.write("Nhập giá bán: ");
        giaBan = double.tryParse(stdin.readLineSync() ?? "") ?? -1.0;
        break;
      } catch (e) {
        print("$e Vui lòng thử lại.");
      }
    }
  }

  String toString() {
    String fmt(double n) => n
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    String ma = maKH.padRight(10);
    String ten = tenKH.padRight(25);
    String sl = '$soLuong'.padRight(10);
    String gb = fmt(giaBan).padRight(20);
    String tt = fmt(thanhTien()).padRight(20);
    String tg = fmt(troGia()).padRight(20);
    String ck = fmt(chietKhau()).padRight(20);
    return '$ma$ten$sl$gb$tt$tg$ck';
  }
}

class CaNhan extends HoaDon {
  double _khoangCach = 0;

  CaNhan() : super();

  CaNhan.fullPara(String ma, String ten, int sl, double gb, this._khoangCach)
    : super.fullPara(ma, ten, sl, gb);

  @override
  double chietKhau() {
    double ck = 0;
    if (soLuong >= 3) ck += soLuong * giaBan * 0.05;
    if (_khoangCach < 10) ck += (soLuong * 50000);
    return ck;
  }

  @override
  double troGia() {
    double tg = soLuong * giaBan * 0.02;
    if (soLuong > 2) tg += 100000;
    return tg;
  }

  @override
  void nhap() {
    super.nhap();
    stdout.write("Nhập khoảng cách giao hàng (km): ");
    _khoangCach = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
  }
}

class DaiLy extends HoaDon {
  int _thoiGian = 0;

  DaiLy() : super();

  DaiLy.fullPara(String ma, String ten, int sl, double gb, this._thoiGian)
    : super.fullPara(ma, ten, sl, gb);

  @override
  double chietKhau() {
    double pt = 0.3;
    if (_thoiGian > 5) pt += (_thoiGian - 5) * 0.01;
    if (pt > 0.35) pt = 0.35;
    return soLuong * giaBan * pt;
  }

  @override
  double troGia() => 0;

  @override
  void nhap() {
    super.nhap();
    stdout.write("Nhập số năm hợp tác: ");
    _thoiGian = int.tryParse(stdin.readLineSync() ?? "") ?? 0;
  }
}

class CongTy extends HoaDon {
  int _soNV = 0;

  CongTy() : super();

  CongTy.fullPara(String ma, String ten, int sl, double gb, this._soNV)
    : super.fullPara(ma, ten, sl, gb);

  @override
  double chietKhau() {
    double pt = 0;
    if (_soNV > 5000)
      pt = 0.07;
    else if (_soNV > 1000)
      pt = 0.05;
    return soLuong * giaBan * pt;
  }

  @override
  double troGia() => soLuong * 120000;

  @override
  void nhap() {
    super.nhap();
    stdout.write("Nhập số lượng nhân viên: ");
    _soNV = int.tryParse(stdin.readLineSync() ?? "") ?? 0;
  }
}

class QLHoaDon {
  List<HoaDon> ds = [];

  void nhapDS() {
    while (true) {
      print("\nCHỌN LOẠI KHÁCH HÀNG");
      print("1. Cá nhân.");
      print("2. Đại lý.");
      print("3. Công ty.");
      print("0. Dừng.");
      stdout.write("Lựa chọn: ");
      int loai = int.tryParse(stdin.readLineSync() ?? "") ?? 0;
      if (loai == 0) break;
      HoaDon? hd;
      if (loai == 1)
        hd = CaNhan();
      else if (loai == 2)
        hd = DaiLy();
      else if (loai == 3)
        hd = CongTy();
      if (hd != null) {
        hd.nhap();
        ds.add(hd);
      }
    }
  }

  void xuatDS() {
    print("\nDANH SÁCH HÓA ĐƠN");
    String header =
        "Mã KH".padRight(10) +
        "Tên KH".padRight(25) +
        "Số lượng".padRight(10) +
        "Giá bán".padRight(20) +
        "Thành tiền".padRight(20) +
        "Trợ giá".padRight(20) +
        "Chiết khấu".padRight(20);
    print(header);
    print("-" * header.length);
    ds.forEach(print);
  }

  double tongThanhTien() {
    double tong = 0;
    for (var hd in ds) tong += hd.thanhTien();
    return tong;
  }

  double tongTroGia() {
    double tong = 0;
    for (var hd in ds) tong += hd.troGia();
    return tong;
  }

  void maxSoLuong() {
    if (ds.isEmpty) return;
    int max = ds[0].soLuong;
    for (var hd in ds) {
      if (hd.soLuong > max) max = hd.soLuong;
    }
    print("\nKhách hàng mua nhiều nhất ($max sản phẩm)");
    String header =
        "Mã KH".padRight(10) +
        "Tên KH".padRight(25) +
        "Số lượng".padRight(10) +
        "Giá bán".padRight(20) +
        "Thành tiền".padRight(20) +
        "Trợ giá".padRight(20) +
        "Chiết khấu".padRight(20);
    print(header);
    print("-" * header.length);
    ds.where((e) => e.soLuong == max).forEach(print);
  }

  double tongCKCongTy() {
    double tong = 0;
    for (var kh in ds.whereType<CongTy>()) tong += kh.chietKhau();
    return tong;
  }

  void sapXep() {
    ds.sort((a, b) {
      int c = a.soLuong.compareTo(b.soLuong);
      if (c == 0) return b.thanhTien().compareTo(a.thanhTien());
      return c;
    });
    print("\nDanh sách sắp xếp thành công.");
  }

  void timKiem(String x) {
    var hd = ds.where((e) => e.maKH == x).toList();
    if (hd.isEmpty)
      print("Khách hàng lạ.");
    else {
      String header =
          "Mã KH".padRight(10) +
          "Tên KH".padRight(25) +
          "Số lượng".padRight(10) +
          "Giá bán".padRight(20) +
          "Thành tiền".padRight(20) +
          "Trợ giá".padRight(20) +
          "Chiết khấu".padRight(20);
      print(header);
      print("-" * header.length);
      hd.forEach(print);
    }
  }

  void docFile(String filename) {
    try {
      File file = File(filename);
      if (!file.existsSync()) {
        print("Lỗi: Không tìm thấy file hoadon.txt tại thư mục hiện hành.");
        return;
      }

      List<String> lines = file.readAsLinesSync(encoding: utf8);

      for (String line in lines) {
        List<String> p = line.split('|');
        if (p.length < 6) continue;

        String loai = p[0].trim();
        String ma = p[1].trim();
        String ten = p[2].trim();
        int sl = int.tryParse(p[3].trim()) ?? 0;
        double gb = double.tryParse(p[4].trim()) ?? 0.0;
        double ts = double.tryParse(p[5].trim()) ?? 0.0;

        if (loai == "CN") {
          ds.add(CaNhan.fullPara(ma, ten, sl, gb, ts));
        } else if (loai == "DL") {
          ds.add(DaiLy.fullPara(ma, ten, sl, gb, ts.toInt()));
        } else if (loai == "CT") {
          ds.add(CongTy.fullPara(ma, ten, sl, gb, ts.toInt()));
        }
      }
      print("Đã nạp thành công ${ds.length} hóa đơn từ file hoadon.txt");
    } catch (e) {
      print("Có lỗi xảy ra khi đọc file: $e");
    }
  }
}

void menu() {
  print("\n--- MENU QUẢN LÝ HÓA ĐƠN CÔNG TY ABC ---");
  print("1. Nhập DS hóa đơn");
  print("2. Xuất DS hóa đơn");
  print("3. Tổng thành tiền & Tổng trợ giá");
  print("4. KH mua nhiều nhất");
  print("5. Tổng chiết khấu cho khách Công ty");
  print("6. Sắp xếp DS");
  print("7. Tìm kiếm theo mã KH");
  print("8. Đọc file hoadon.txt");
  print("0. Thoát");
}

void main() {
  String fmt(double n) => n
      .toStringAsFixed(0)
      .replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );
  QLHoaDon ql = QLHoaDon();
  int? chon;
  while (true) {
    menu();
    stdout.write("Lựa chọn: ");
    chon = int.tryParse(stdin.readLineSync() ?? "");
    if (chon == 0) break;

    switch (chon) {
      case 1:
        ql.nhapDS();
        break;
      case 2:
        ql.xuatDS();
        break;
      case 3:
        print("Tổng thành tiền: ${fmt(ql.tongThanhTien())}");
        print("Tổng trợ giá: ${fmt(ql.tongTroGia())}");
        break;
      case 4:
        ql.maxSoLuong();
        break;
      case 5:
        print("Tổng CK Công ty: ${fmt(ql.tongCKCongTy())}");
        break;
      case 6:
        ql.sapXep();
        ql.xuatDS();
        break;
      case 7:
        stdout.write("Nhập mã cần tìm: ");
        String x = stdin.readLineSync() ?? "";
        ql.timKiem(x);
        break;
      case 8:
        ql.docFile("hoadon.txt");
        break;
    }
  }
}
