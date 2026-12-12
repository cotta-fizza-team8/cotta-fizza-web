class PizzaMenu {
  final int? id;
  final String nama;
  final String kategori;
  final double harga;
  final String gambarUrl;
  final bool isPopuler;

  PizzaMenu({
    this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.gambarUrl,
    this.isPopuler = false,
  });

  factory PizzaMenu.fromMap(Map<String, dynamic> map) {
    return PizzaMenu(
      id: map['id'] as int?,
      nama: map['nama']?.toString() ?? '',
      kategori: map['kategori']?.toString() ?? '',
      harga: (map['harga'] as num?)?.toDouble() ?? 0.0,
      gambarUrl: map['gambar_url']?.toString() ?? '',
      isPopuler: map['is_populer'] == 1 ||
          map['is_populer'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'kategori': kategori,
      'harga': harga,
      'gambar_url': gambarUrl,
      'is_populer': isPopuler ? 1 : 0,
    };
  }
}

class CartItem {
  final PizzaMenu pizza;
  final String ukuran;
  final String crust;
  int qty;

  CartItem({
    required this.pizza,
    this.ukuran = 'Medium',
    this.crust = 'Classic',
    this.qty = 1,
  });

  double get subtotal => pizza.harga * qty;
}