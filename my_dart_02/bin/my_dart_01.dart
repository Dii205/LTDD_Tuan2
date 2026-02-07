import 'dart:io';

abstract class PhongTro {
  String _maSo = '';
  int _soNguoi = 0;
  int _soDien = 0;
  int _soNuoc = 0;

  PhongTro() {
    _maSo = "P00";
    _soNguoi = 0;
    _soDien = 0;
    _soNuoc = 0;
  }

  PhongTro.fullPara(String maso, int songuoi, int sodien, int sonuoc) {
    _maSo = maso;
    _soNguoi = songuoi;
    _soDien = sodien;
    _soNuoc = sonuoc;
  }

  String get maSo => _maSo;
  int get soNguoi => _soNguoi;
  int get soDien => _soDien;
  int get soNuoc => _soNuoc;

  int tinhTien();

  @override
  String toString() {
    return 'Mã: $_maSo | Người: $_soNguoi | Điện: $_soDien | Nước: $_soNuoc';
  }
}

class PhongA extends PhongTro {
  int _soNguoiThan = 0;

  PhongA.fullPara(
    String maso,
    int songuoi,
    int sodien,
    int sonuoc,
    int songuoithan,
  ) : super.fullPara(maso, songuoi, sodien, sonuoc) {
    _soNguoiThan = songuoithan;
  }

  @override
  int tinhTien() {
    return 1400 + 2 * soDien + 8 * soNuoc + 50 * _soNguoiThan;
  }

  @override
  String toString() =>
      '${super.toString()} | Loại: A | Khách đêm: $_soNguoiThan | Tiền: ${tinhTien()}';
}

class PhongB extends PhongTro {
  int _giatUi = 0;
  int _soMay = 0;

  PhongB(
    String maso,
    int songuoi,
    int sodien,
    int sonuoc,
    int giatui,
    int somay,
  ) : super.fullPara(maso, songuoi, sodien, sonuoc) {
    _giatUi = giatui;
    _soMay = somay;
  }

  @override
  int tinhTien() {
    return 2000 + 2 * soDien + 8 * soNuoc + _giatUi * 5 + _soMay * 100;
  }

  @override
  String toString() =>
      '${super.toString()} | Loại: B | Giặt: ${_giatUi}kg | Máy tính: $_soMay | Tiền: ${tinhTien()}';
}

Future<List<PhongTro>> docFile(String name) async {
  {
    List<PhongTro> arr = [];
    try {
      List<String> lines = await File(name).readAsLines();
      for (String line in lines) {
        List<String> parts = line.split('#');
        if (parts.length >= 4) {
          String maso = parts[0].trim();
          int songuoi = int.parse(parts[1].trim());
          int sodien = int.parse(parts[2].trim());
          int sonuoc = int.parse(parts[3].trim());

          if (maso.startsWith('A')) {
            int songuoithan = int.parse(parts[4].trim());
            arr.add(
              PhongA.fullPara(maso, songuoi, sodien, sonuoc, songuoithan),
            );
          } else if (maso.startsWith('B')) {
            int giatui = int.parse(parts[4].trim());
            int somay = int.parse(parts[5].trim());
            arr.add(PhongB(maso, songuoi, sodien, sonuoc, giatui, somay));
          }
        }
      }
    } catch (e) {
      print("Lỗi khi đọc file: $e");
    }
    return arr;
  }
}

void main() async {
  List<PhongTro> ds = await docFile('phongthue.txt');

  print("Thông tin các phòng thuê trong danh sách.");
  ds.forEach(print);

  print("\nCác phòng có số người thuê > 2.");
  ds.where((p) => p.soNguoi > 2).forEach((p) => print(p));

  int tongTien = ds.fold(0, (sum, p) => sum + p.tinhTien());
  print("\nTổng tiền phòng thu được: $tongTien.");

  print("\nDanh sách phòng thuê theo thứ tự giảm dần của số điện tiêu thụ.");
  ds.sort((a, b) => b.soDien.compareTo(a.soDien));
  ds.forEach((p) => print(p));

  print("\nDanh sách các phòng loại A.");
  ds.whereType<PhongA>().forEach((p) => print(p));
}
