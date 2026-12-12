import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/pizza_menu.dart';
import '../models/transaksi.dart';
import '../utils/thermal_receipt_helper.dart';
import 'dashboard_screen.dart';
import 'menu_pizza_screen.dart';
import 'keranjang_screen.dart';
import 'riwayat_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  final List<CartItem> _cart = [
    CartItem(
      pizza: PizzaMenu(
        id: 1,
        nama: 'Margherita',
        kategori: 'Classic',
        harga: 45000,
        gambarUrl: 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=500',
      ),
      ukuran: 'Medium',
      crust: 'Classic',
      qty: 1,
    ),
    CartItem(
      pizza: PizzaMenu(
        id: 2,
        nama: 'Pepperoni',
        kategori: 'Spicy',
        harga: 55000,
        gambarUrl: 'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=500',
      ),
      ukuran: 'Large',
      crust: 'Crispy',
      qty: 1,
    ),
  ];

  void _addToCart(PizzaMenu pizza) {
    setState(() {
      final index = _cart.indexWhere((item) => item.pizza.nama == pizza.nama);
      if (index != -1) {
        _cart[index].qty++;
      } else {
        _cart.add(CartItem(pizza: pizza));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${pizza.nama} ditambahkan ke keranjang!'),
        backgroundColor: const Color(0xFFFF8C24),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _updateQty(int index, int delta) {
    setState(() {
      _cart[index].qty += delta;
      if (_cart[index].qty <= 0) {
        _cart.removeAt(index);
      }
    });
  }

  void _removeCartItem(int index) {
    setState(() {
      _cart.removeAt(index);
    });
  }

  Future<void> _checkout() async {
    if (_cart.isEmpty) return;

    final totalBelanja = _cart.fold<double>(0, (sum, item) => sum + item.subtotal);
    final totalItem = _cart.fold<int>(0, (sum, item) => sum + item.qty);
    final now = DateTime.now();
    final noFaktur = '#TRX${now.millisecondsSinceEpoch.toString().substring(9)}';

    final transaksi = Transaksi(
      nomorFaktur: noFaktur,
      tanggalTransaksi: DateFormat('yyyy-MM-dd HH:mm:ss').format(now),
      status: 'Selesai',
      namaKaryawan: 'Admin',
      namaPelanggan: 'Pelanggan Walk-In',
      metodePembayaran: 'Tunai / QRIS',
      totalItem: totalItem,
      totalBelanja: totalBelanja,
      nominalBayar: totalBelanja,
      nominalKembali: 0,
    );

    final details = _cart
        .map(
          (c) => DetailTransaksi(
            transaksiId: 0,
            namaProduk: c.pizza.nama,
            varian: '${c.ukuran} | ${c.crust}',
            jumlahQty: c.qty,
            hargaSatuan: c.pizza.harga,
            subtotal: c.subtotal,
          ),
        )
        .toList();

    await DbHelper.instance.insertTransaksi(transaksi, details);

    setState(() {
      _cart.clear();
      _selectedIndex = 3;
    });

    if (!mounted) return;
    await ThermalReceiptHelper.showThermalPreviewDialog(
      context,
      transaksi: transaksi,
      details: details,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        onOrderNow: () => setState(() => _selectedIndex = 1),
        onSeeAllMenu: () => setState(() => _selectedIndex = 1),
        onSelectPizza: _addToCart,
      ),
      MenuPizzaScreen(onAddToCart: _addToCart),
      KeranjangScreen(
        cart: _cart,
        onUpdateQty: _updateQty,
        onRemove: _removeCartItem,
        onCheckout: _checkout,
      ),
      const RiwayatScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF14161B),
      body: Row(
        children: [
          Container(
            width: 220,
            color: const Color(0xFF191C22),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF8C24).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_pizza,
                        color: Color(0xFFFF8C24),
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'COTTA',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          'PIZZA',
                          style: TextStyle(
                            color: Color(0xFFFF8C24),
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                _buildNavItem(0, Icons.home_outlined, 'Dashboard'),
                const SizedBox(height: 8),
                _buildNavItem(1, Icons.local_pizza_outlined, 'Menu Pizza'),
                const SizedBox(height: 8),
                _buildNavItem(
                  2,
                  Icons.shopping_cart_outlined,
                  'Keranjang',
                  badgeCount: _cart.fold<int>(0, (s, i) => s + i.qty),
                ),
                const SizedBox(height: 8),
                _buildNavItem(3, Icons.access_time, 'Riwayat'),
                const Spacer(),
                InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sesi Admin aktif')),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.white70, size: 20),
                        SizedBox(width: 12),
                        Text(
                          'Keluar',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F232B),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.white70,
                              child: Icon(Icons.person, size: 16, color: Colors.black),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Admin',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.keyboard_arrow_down,
                              color: Colors.white70,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: pages[_selectedIndex]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String title, {int badgeCount = 0}) {
    final isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF8C24) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white70,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            if (badgeCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.black26 : const Color(0xFFFF8C24),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}