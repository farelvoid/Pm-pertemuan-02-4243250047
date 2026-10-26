// Tugas Rutin 2: Kasir Console (Toko ATK Kampus)
// Nama: ................  NIM: ................
import 'dart:io';

typedef Produk = ({String nama, String kategori, int harga});
typedef Baris = ({Produk produk, int jumlah});

const batasDiskon = 100000;
const persenDiskon = 10;

const katalog = <String, Produk>{
  'A01': (nama: 'Buku Tulis Sidu', kategori: 'Kertas', harga: 8000),
  'A02': (nama: 'Pulpen Gel', kategori: 'Alat Tulis', harga: 5000),
  'A03': (nama: 'Kertas HVS A4 (rim)', kategori: 'Kertas', harga: 55000),
  'A04': (nama: 'Stabilo', kategori: 'Alat Tulis', harga: 12000),
  'A05': (nama: 'Flashdisk 32 GB', kategori: 'Elektronik', harga: 75000),
  'A06': (nama: 'Kalkulator Ilmiah', kategori: 'Elektronik', harga: 150000),
};

String rp(int n) =>
    'Rp${n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}';

void main() {
  print('=== TOKO ATK KAMPUS ===');
  katalog.forEach((kode, p) {
    print('$kode  ${p.nama.padRight(22)} ${p.kategori.padRight(11)} ${rp(p.harga).padLeft(10)}');
  });

  stdout.write('\nPesanan dipisah spasi (contoh: A03=1 A05=1 A02=3): ');
  final input = (stdin.readLineSync() ?? '').trim();

  // Kode yang sama diakumulasi: A03=1 A03=1 menjadi A03=2.
  final jumlahPerKode = <String, int>{};
  final diabaikan = <String>[];

  for (final token in input.split(RegExp(r'\s+')).where((t) => t.isNotEmpty)) {
    final bagian = token.split('=');
    final kode = bagian.first.toUpperCase();
    final n = bagian.length == 2 ? int.tryParse(bagian[1]) : null;

    if (!katalog.containsKey(kode) || n == null || n <= 0) {
      diabaikan.add(token);
      continue;
    }
    jumlahPerKode[kode] = (jumlahPerKode[kode] ?? 0) + n;
  }

  // Tanpa tanda ! : produk dicek null dulu sebelum dipakai.
  final baris = <Baris>[];
  jumlahPerKode.forEach((kode, n) {
    final p = katalog[kode];
    if (p != null) baris.add((produk: p, jumlah: n));
  });

  print('\n--- STRUK ---');
  if (baris.isEmpty) {
    print('Tidak ada pesanan yang valid.');
  } else {
    for (final b in baris) {
      print('${b.produk.nama.padRight(22)} ${b.jumlah} x ${rp(b.produk.harga * b.jumlah).padLeft(10)}');
    }
    final total = baris
        .map((b) => b.produk.harga * b.jumlah)
        .fold<int>(0, (s, n) => s + n);
    final diskon = total >= batasDiskon ? total * persenDiskon ~/ 100 : 0;
    final kategori = baris.map((b) => b.produk.kategori).toSet();

    print('=' * 40);
    print('Total   : ${rp(total)}');
    print('Diskon $persenDiskon%: ${rp(diskon)}');
    print('BAYAR   : ${rp(total - diskon)}');
    print('Kategori: ${kategori.join(', ')} (${kategori.length} jenis)');
  }
  if (diabaikan.isNotEmpty) print('Diabaikan: ${diabaikan.join(' ')}');
}
