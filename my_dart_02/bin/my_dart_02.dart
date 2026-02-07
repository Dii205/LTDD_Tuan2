import 'dart:io';
import 'dart:convert';

abstract class MonHoc {
  late String _maMon;
  late String _tenMon;
  late int _soTin;

  MonHoc() {
    _maMon = 'MH000';
    _tenMon = '';
    _soTin = 0;
  }

  MonHoc.fullPara(String mamon, String tenmon, int sotin) {
    _maMon = mamon;
    _tenMon = tenmon;
    _soTin = sotin;
  }

  String get maMon => _maMon;
  String get tenMon => _tenMon;
  int get soTin => _soTin;
  set soTin(int tin) {
    _soTin = 0;
    if (tin > 0) _soTin = tin;
  }

  double DTB();

  String toString() {
    String ma = _maMon.padRight(10);
    String ten = _tenMon.padRight(20);
    String tin = '${_soTin.toStringAsFixed(0)}'.padRight(10);
    String dtb = DTB().toStringAsFixed(2).padRight(10);
    return '$ma$ten$tin$dtb';
  }
}

class LyThuyet extends MonHoc {
  late double _dTieuLuan;
  late double _diemCuoiKy;

  LyThuyet.fullPara(
    String mamon,
    String tenmon,
    int sotin,
    double tl,
    double ck,
  ) : super.fullPara(mamon, tenmon, sotin) {
    _dTieuLuan = tl;
    _diemCuoiKy = ck;
  }

  @override
  double DTB() {
    return _dTieuLuan * 0.3 + _diemCuoiKy * 0.7;
  }
}

class ThucHanh extends MonHoc {
  late double _kt1, _kt2, _kt3;

  ThucHanh.fullPara(
    String mamon,
    String tenmon,
    int sotin,
    double kt1,
    double kt2,
    double kt3,
  ) : super.fullPara(mamon, tenmon, sotin) {
    _kt1 = kt1;
    _kt2 = kt2;
    _kt3 = kt3;
  }

  @override
  double DTB() {
    return (_kt1 + _kt2 + _kt3) / 3;
  }
}

class DoAn extends MonHoc {
  late double _gvhd, _gvpb;

  DoAn.fullPara(
    String mamon,
    String tenmon,
    int sotin,
    double gvhd,
    double gvpb,
  ) : super.fullPara(mamon, tenmon, sotin) {
    _gvhd = gvhd;
    _gvpb = gvpb;
  }

  @override
  double DTB() {
    return (_gvhd + _gvpb) / 2;
  }
}

List<MonHoc> nhapDanhSach(List<MonHoc> ds) {
  while (true) {
    print("\n--- CHỌN LOẠI MÔN HỌC ---");
    print("1. Lý thuyết.");
    print("2. Thực hành.");
    print("3. Đồ án.");
    print("0. Dừng nhập.");
    stdout.write("Lựa chọn của bạn: ");
    String? input = stdin.readLineSync()?.trim();
    int? chon = int.tryParse(input ?? '') ?? -1;
    if (chon == 0) break;

    stdout.write("Nhập mã môn: ");
    String ma = stdin.readLineSync() ?? "";
    stdout.write("Nhập tên môn: ");
    String ten = stdin.readLineSync(encoding: utf8) ?? "";
    stdout.write("Nhập số tín chỉ: ");
    int tin = int.tryParse(stdin.readLineSync() ?? "") ?? 0;

    switch (chon) {
      case 1:
        stdout.write("Nhập điểm tiểu luận: ");
        double tl = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        stdout.write("Nhập điểm cuối kỳ: ");
        double ck = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        ds.add(LyThuyet.fullPara(ma, ten, tin, tl, ck));
        break;
      case 2:
        stdout.write("Nhập điểm KT1: ");
        double k1 = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        stdout.write("Nhập điểm KT2: ");
        double k2 = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        stdout.write("Nhập điểm KT3: ");
        double k3 = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        ds.add(ThucHanh.fullPara(ma, ten, tin, k1, k2, k3));
        break;
      case 3:
        stdout.write("Nhập điểm GV hướng dẫn: ");
        double hd = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        stdout.write("Nhập điểm GV phản biện: ");
        double pb = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        ds.add(DoAn.fullPara(ma, ten, tin, hd, pb));
        break;
      default:
        print("Lựa chọn không hợp lệ.");
        break;
    }
  }
  return ds;
}

void xuatDanhSach(List<MonHoc> ds) {
  print("\nDANH SÁCH MÔN HỌC");
  String header =
      "Mã môn".padRight(10) +
      "Tên môn".padRight(20) +
      "Số tín".padRight(10) +
      "DTB".padRight(10);
  print(header);
  print("-" * header.length);
  ds.forEach(print);
}

bool sapXepTen(List<MonHoc> ds) {
  if (ds.length <= 1) return true;
  for (int i = 0; i < ds.length - 1; i++) {
    if (ds[i].tenMon.compareTo(ds[i + 1].tenMon) > 0) return false;
  }
  return true;
}

void sapXepTC(List<MonHoc> ds) {
  if (ds.isEmpty) return;
  ds.sort((a, b) => a.soTin.compareTo(b.soTin));
  print("\nĐã sắp xếp danh sách tăng dần theo số tín chỉ.");
  xuatDanhSach(ds);
}

void MHMaxTC(List<MonHoc> ds) {
  if (ds.isEmpty) {
    print("\nDanh sách rỗng.");
    return;
  }

  int maxTC = ds[0].soTin;
  for (var mh in ds) {
    if (mh.soTin > maxTC) maxTC = mh.soTin;
  }

  print("\nCÁC MÔN HỌC CÓ SỐ TÍN CHỈ CAO NHẤT ($maxTC tín)");
  String header =
      "Mã môn".padRight(10) +
      "Tên môn".padRight(20) +
      "Số tín".padRight(10) +
      "DTB".padRight(10);
  print(header);
  print("-" * header.length);

  for (var mh in ds) {
    if (mh.soTin == maxTC) {
      print(mh);
    }
  }
}

void timKiemMH(List<MonHoc> ds) {
  stdout.write("\nNhập tên môn học cần tìm: ");
  String ten = stdin.readLineSync(encoding: utf8) ?? "";

  MonHoc? mh;
  try {
    mh = ds.firstWhere((mh) => mh.tenMon.toLowerCase() == ten.toLowerCase());
  } catch (e) {
    mh = null;
  }

  if (mh != null) {
    print("\nTìm thấy môn học trong danh sách:");
    print(
      "Mã môn".padRight(10) +
          "Tên môn".padRight(20) +
          "Số tín".padRight(10) +
          "DTB".padRight(10),
    );
    print("-" * 45);
    print(mh);
  } else {
    print(
      "\nKhông tìm thấy môn '$ten'. Tiến hành thêm mới vào cuối danh sách.",
    );

    print("--- NHẬP THÔNG TIN MÔN MỚI ---");
    print("1. Lý thuyết | 2. Thực hành | 3. Đồ án");
    stdout.write("Chọn loại môn: ");
    int chon = int.tryParse(stdin.readLineSync() ?? "") ?? 1;

    stdout.write("Nhập mã môn: ");
    String ma = stdin.readLineSync() ?? "";
    stdout.write("Nhập số tín chỉ: ");
    int tin = int.tryParse(stdin.readLineSync() ?? "") ?? 0;

    switch (chon) {
      case 1:
        stdout.write("Nhập điểm tiểu luận: ");
        double tl = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        stdout.write("Nhập điểm cuối kỳ: ");
        double ck = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        ds.add(LyThuyet.fullPara(ma, ten, tin, tl, ck));
        break;
      case 2:
        stdout.write("Nhập điểm KT1, KT2, KT3 (cách nhau bằng phím Enter): ");
        double k1 = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        double k2 = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        double k3 = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        ds.add(ThucHanh.fullPara(ma, ten, tin, k1, k2, k3));
        break;
      case 3:
        stdout.write("Nhập điểm GVHD: ");
        double hd = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        stdout.write("Nhập điểm GVPB: ");
        double pb = double.tryParse(stdin.readLineSync() ?? "") ?? 0;
        ds.add(DoAn.fullPara(ma, ten, tin, hd, pb));
        break;
    }
    print("Đã thêm môn học mới thành công.");
  }
}

void docFileMonHoc(List<MonHoc> ds, String fileName) {
  try {
    File file = File(fileName);

    if (!file.existsSync()) {
      print("Không tìm thấy file $fileName");
      return;
    }

    List<String> lines = file.readAsLinesSync();

    for (String line in lines) {
      List<String> parts = line.split(',');
      int loai = int.parse(parts[0]);
      String ma = parts[1];
      String ten = parts[2];
      int tin = int.parse(parts[3]);
      switch (loai) {
        case 1:
          double tl = double.parse(parts[4]);
          double ck = double.parse(parts[5]);
          ds.add(LyThuyet.fullPara(ma, ten, tin, tl, ck));
          break;
        case 2:
          double k1 = double.parse(parts[4]);
          double k2 = double.parse(parts[5]);
          double k3 = double.parse(parts[6]);
          ds.add(ThucHanh.fullPara(ma, ten, tin, k1, k2, k3));
          break;
        case 3:
          double hd = double.parse(parts[4]);
          double pb = double.parse(parts[5]);
          ds.add(DoAn.fullPara(ma, ten, tin, hd, pb));
          break;
      }
    }
    print("Đã tải dữ liệu từ file thành công!");
  } catch (e) {
    print("Lỗi khi đọc file: $e");
  }
}

void tinChiTrungBinh(List<MonHoc> ds) {
  if (ds.isEmpty) {
    print("\nDanh sách rỗng không thể tính!!!");
    return;
  }

  int tong = 0;
  for (var mh in ds) {
    tong += mh.soTin;
  }
  double tb = tong / ds.length;
  print("Số tín chỉ trung bình mỗi môn: ${tb.toStringAsFixed(2)} tín chỉ");
}

void menu() {
  print(
    "\n--------------------------------MENU----------------------------------------",
  );
  print("1. Nhập vào một danh sách các môn học từ bàn phím.");
  print("2. Xuất danh sách các môn học vừa nhập ra màn hình.");
  print(
    "3. Hãy cho biết danh sách môn học có được sắp xếp tăng dần theo tên môn học hay không?",
  );
  print("4. Sắp xếp danh sách môn học tăng dần theo số tín chỉ.");
  print("5. Cho biết các môn học có số tín chỉ cao nhất.");
  print(
    "6. Nhập vào tên môn học bất kỳ, cho biết môn học đó có trong danh sách hay không?",
  );
  print("7. Đọc file monhoc.txt.");
  print("8. Tính số tín chỉ trung bình của các môn học có trong danh sách.");
  print("0. Thoát.");
}

void main() {
  stdin.echoMode = true;
  stdin.lineMode = true;

  List<MonHoc> ds = [];
  late int chon;
  while (true) {
    menu();
    stdout.write("Lựa chọn của bạn: ");
    chon = int.tryParse(stdin.readLineSync() ?? "") ?? 0;
    switch (chon) {
      case 0:
        return;
      case 1:
        nhapDanhSach(ds);
        break;
      case 2:
        xuatDanhSach(ds);
        break;
      case 3:
        if (sapXepTen(ds)) {
          print("\nDanh sách đã sắp xếp tăng dần theo tên.");
        } else {
          print("\nDanh sách chưa sắp xếp tăng dần theo tên.");
        }
        break;
      case 4:
        sapXepTC(ds);
        break;
      case 5:
        MHMaxTC(ds);
        break;
      case 6:
        timKiemMH(ds);
        break;
      case 7:
        docFileMonHoc(ds, "monhoc.txt");
        break;
      case 8:
        tinChiTrungBinh(ds);
        break;
      default:
        print("Lựa chọn không hợp lệ!!! Vui lòng chọn lại.");
        break;
    }
  }
}
