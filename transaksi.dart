class Transaksi {
  final int? id;
  final String nomorFaktur;
  final String tanggalTransaksi;
  final String status;
  final String? namaKaryawan;
  final String? namaPelanggan;
  final String metodePembayaran;
  final int totalItem;
  final double totalBelanja;
  final double nominalBayar;
  final double nominalKembali;

  Transaksi({
    this.id,
    required this.nomorFaktur,
    required this.tanggalTransaksi,
    this.status = 'Selesai',
    this.namaKaryawan = 'Admin',
    this.namaPelanggan = 'Pelanggan Umum',
    this.metodePembayaran = 'Tunai',
    required this.totalItem,
    required this.totalBelanja,
    required this.nominalBayar,
    required this.nominalKembali,
  });

  factory Transaksi.fromMap(Map<String, dynamic> map) {
    return Transaksi(
      id: map['id'],
      nomorFaktur: map['nomor_faktur'],
      tanggalTransaksi: map['tanggal_transaksi'],
      status: map['status'] ?? 'Selesai',
      namaKaryawan: map['nama_karyawan'],
      namaPelanggan: map['nama_pelanggan'],
      metodePembayaran: map['metode_pembayaran'],
      totalItem: map['total_item'],
      totalBelanja: (map['total_belanja'] as num).toDouble(),
      nominalBayar: (map['nominal_bayar'] as num).toDouble(),
      nominalKembali: (map['nominal_kembali'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nomor_faktur': nomorFaktur,
      'tanggal_transaksi': tanggalTransaksi,
      'status': status,
      'nama_karyawan': namaKaryawan,
      'nama_pelanggan': namaPelanggan,
      'metode_pembayaran': metodePembayaran,
      'total_item': totalItem,
      'total_belanja': totalBelanja,
      'nominal_bayar': nominalBayar,
      'nominal_kembali': nominalKembali,
    };
  }
}

class DetailTransaksi {
  final int? id;
  final int transaksiId;
  final String namaProduk;
  final String varian;
  final int jumlahQty;
  final double hargaSatuan;
  final double subtotal;

  DetailTransaksi({
    this.id,
    required this.transaksiId,
    required this.namaProduk,
    this.varian = 'Medium | Classic',
    required this.jumlahQty,
    required this.hargaSatuan,
    required this.subtotal,
  });

  factory DetailTransaksi.fromMap(Map<String, dynamic> map) {
    return DetailTransaksi(
      id: map['id'],
      transaksiId: map['transaksi_id'],
      namaProduk: map['nama_produk'],
      varian: map['varian'] ?? '',
      jumlahQty: map['jumlah_qty'],
      hargaSatuan: (map['harga_satuan'] as num).toDouble(),
      subtotal: (map['subtotal'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transaksi_id': transaksiId,
      'nama_produk': namaProduk,
      'varian': varian,
      'jumlah_qty': jumlahQty,
      'harga_satuan': hargaSatuan,
      'subtotal': subtotal,
    };
  }
}