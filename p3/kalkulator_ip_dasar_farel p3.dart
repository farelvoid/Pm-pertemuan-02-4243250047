// Tugas Rutin 3: Kalkulator IP (versi 1: skala A-E)
// Nama: ................  NIM: ................
import 'dart:io';

typedef MataKuliah = ({String nama, int sks, String nilai});

const bobotNilai = <String, double>{'A': 4.0, 'B': 3.0, 'C': 2.0, 'D': 1.0, 'E': 0.0};

double bobot(String nilai) => bobotNilai[nilai] ?? 0.0;

String bacaTeks(String label) {
  stdout.write('${label.padRight(8)}: ');
  return (stdin.readLineSync() ?? '').trim();
}

int validasiSks(String teks) {
  final sks = int.tryParse(teks);
  if (sks == null || sks < 1 || sks > 6) {
    throw FormatException('SKS harus 1-6');
  }
  return sks;
}

String validasiNilai(String teks) {
  final nilai = teks.toUpperCase();
  if (!bobotNilai.containsKey(nilai)) {
    throw FormatException('Nilai harus A, B, C, D, atau E');
  }
  return nilai;
}

double hitungIp(List<MataKuliah> daftar) {
  final totalSks = daftar.fold<int>(0, (s, m) => s + m.sks);
  final totalPoin =
      daftar.fold<double>(0.0, (s, m) => s + bobot(m.nilai) * m.sks);
  return totalSks == 0 ? 0.0 : totalPoin / totalSks;
}

String predikat(double ip,
    {double sangatMemuaskan = 3.5, double memuaskan = 3.0, double cukup = 2.0}) {
  if (ip >= sangatMemuaskan) return 'Sangat Memuaskan';
  if (ip >= memuaskan) return 'Memuaskan';
  if (ip >= cukup) return 'Cukup';
  return 'Kurang';
}

/// Fungsi pembanding: nilai tertinggi dulu, lalu nama A-Z.
int bandingkanNilai(MataKuliah a, MataKuliah b) {
  final selisih = bobot(b.nilai).compareTo(bobot(a.nilai));
  return selisih != 0 ? selisih : a.nama.compareTo(b.nama);
}

void tampilkan(List<MataKuliah> daftar, {String judul = 'DAFTAR NILAI'}) {
  print('\n--- $judul ---');
  for (final m in daftar) {
    print('${m.nama.padRight(24)} ${m.sks} SKS   ${m.nilai}');
  }
}

void main() {
  final daftar = <MataKuliah>[];
  print('=== KALKULATOR IP (kosongkan Nama MK untuk selesai) ===');

  while (true) {
    final nama = bacaTeks('Nama MK');
    if (nama.isEmpty) break;
    try {
      final sks = validasiSks(bacaTeks('SKS'));
      final nilai = validasiNilai(bacaTeks('Nilai'));
      daftar.add((nama: nama, sks: sks, nilai: nilai));
    } on FormatException catch (e) {
      print('Data diabaikan: ${e.message}');
    }
  }

  if (daftar.isEmpty) {
    print('Belum ada data yang valid.');
    return;
  }

  daftar.sort(bandingkanNilai);
  tampilkan(daftar);

  final totalSks = daftar.fold<int>(0, (s, m) => s + m.sks);
  final ip = hitungIp(daftar);
  print('\nTotal SKS : $totalSks');
  print('IP        : ${ip.toStringAsFixed(2)} (${predikat(ip)})');

  final perbaikan =
      daftar.where((m) => bobot(m.nilai) < 2.0).map((m) => m.nama).toList();
  print(perbaikan.isEmpty
      ? 'Semua mata kuliah sudah lulus.'
      : 'Perlu diperbaiki: ${perbaikan.join(', ')}');
}
