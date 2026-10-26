// Tugas Rutin 4: Sistem Parkir (versi 1: Parkir Kampus)
// Nama: ................  NIM: ................
import 'dart:async';

// ---------- Hierarki kendaraan ----------
abstract class Kendaraan {
  final String plat;
  Kendaraan(this.plat);

  String get jenis;
  int get tarifPerJam;

  /// Biaya = tarif x jam (minimal 1 jam).
  int biaya(int jam) => tarifPerJam * (jam < 1 ? 1 : jam);
}

class Motor extends Kendaraan {
  Motor(super.plat);
  @override
  String get jenis => 'Motor';
  @override
  int get tarifPerJam => 2000;
}

class Mobil extends Kendaraan {
  Mobil(super.plat);
  @override
  String get jenis => 'Mobil';
  @override
  int get tarifPerJam => 5000;
}

class Bus extends Kendaraan {
  Bus(super.plat);
  @override
  String get jenis => 'Bus';
  @override
  int get tarifPerJam => 10000;
}

/// Mixin: memotong biaya sebesar persenDiskon.
mixin DiskonMember on Kendaraan {
  int get persenDiskon => 50;

  @override
  int biaya(int jam) => super.biaya(jam) * (100 - persenDiskon) ~/ 100;
}

class MobilMember extends Mobil with DiskonMember {
  MobilMember(super.plat);
  @override
  String get jenis => 'Mobil (member)';
}

// ---------- Exception ----------
class ParkirPenuh implements Exception {
  final String pesan;
  ParkirPenuh([this.pesan = 'Parkiran penuh']);
  @override
  String toString() => pesan;
}

class KendaraanTidakAda implements Exception {
  final String plat;
  KendaraanTidakAda(this.plat);
  @override
  String toString() => 'Kendaraan $plat tidak ditemukan';
}

class PlatSudahAda implements Exception {
  final String plat;
  PlatSudahAda(this.plat);
  @override
  String toString() => 'Plat $plat sudah terparkir';
}

// ---------- Pengelola parkir (enkapsulasi) ----------
class Parkiran {
  final int kapasitas;
  final _aktif = <String, Kendaraan>{}; // privat
  int _pendapatan = 0; // privat
  final _log = StreamController<String>.broadcast();

  Parkiran(this.kapasitas);

  int get sisa => kapasitas - _aktif.length;
  int get pendapatan => _pendapatan;
  Stream<String> get layarPos => _log.stream;

  Future<void> masuk(Kendaraan k) async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (_aktif.containsKey(k.plat)) throw PlatSudahAda(k.plat);
    if (sisa == 0) throw ParkirPenuh();
    _aktif[k.plat] = k;
    _log.add('MASUK  ${k.jenis} ${k.plat} (sisa $sisa)');
  }

  Future<int> keluar(String plat, {required int jam}) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final k = _aktif.remove(plat);
    if (k == null) throw KendaraanTidakAda(plat);
    final bayar = k.biaya(jam);
    _pendapatan += bayar;
    _log.add('KELUAR ${k.jenis} ${k.plat} bayar Rp$bayar');
    return bayar;
  }

  Future<void> tutup() => _log.close();
}

// ---------- Program utama ----------
Future<void> main() async {
  final parkir = Parkiran(3);
  parkir.layarPos.listen(print); // layar pos jaga

  Future<void> coba(Future<void> Function() aksi) async {
    try {
      await aksi();
    } on ParkirPenuh catch (e) {
      print('Ditolak: $e');
    } on Exception catch (e) {
      print('Gagal: $e');
    }
  }

  await coba(() => parkir.masuk(Motor('BK 1234 AB')));
  await coba(() => parkir.masuk(Mobil('BK 88 UN')));
  await coba(() => parkir.masuk(MobilMember('BK 7 MIPA')));
  await coba(() => parkir.masuk(Mobil('BK 99 XY'))); // penuh
  await coba(() => parkir.keluar('BK 1234 AB', jam: 3));
  await coba(() => parkir.keluar('BK 88 UN', jam: 3));
  await coba(() => parkir.keluar('BK 7 MIPA', jam: 3));
  await coba(() => parkir.masuk(Bus('BK 1 UNIMED')));
  await coba(() => parkir.keluar('BK 1 UNIMED', jam: 2));

  await parkir.tutup();
  print('Pendapatan: Rp${parkir.pendapatan}');
  print('Slot kosong: ${parkir.sisa} dari ${parkir.kapasitas}');
}
