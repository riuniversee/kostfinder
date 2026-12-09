/// Memformat angka nominal menjadi format Rupiah bertitik, mis. `Rp750.000`.
String formatRupiah(int nominal) {
  final negatif = nominal < 0;
  final angka = nominal.abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < angka.length; i++) {
    final posisiDariBelakang = angka.length - i;
    if (i > 0 && posisiDariBelakang % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(angka[i]);
  }

  return '${negatif ? '-' : ''}Rp$buffer';
}
