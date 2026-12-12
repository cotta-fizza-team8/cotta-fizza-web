import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/pizza_menu.dart';
import '../utils/thermal_receipt_helper.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onOrderNow;
  final VoidCallback onSeeAllMenu;
  final Function(PizzaMenu) onSelectPizza;

  const DashboardScreen({
    super.key,
    required this.onOrderNow,
    required this.onSeeAllMenu,
    required this.onSelectPizza,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<PizzaMenu>> _menuFuture;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  // MEMUAT MENU DARI DATABASE
  void _loadMenu() {
    _menuFuture = DbHelper.instance.getAllMenu();
  }

  // REFRESH MENU
  Future<void> _refreshMenu() async {
    setState(() {
      _loadMenu();
    });

    try {
      await _menuFuture;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    final crossAxisCount = screenWidth >= 1200
        ? 4
        : screenWidth >= 800
            ? 3
            : 2;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // =====================================
          // HEADER
          // =====================================

          const Text(
            'Selamat Datang!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            'Nikmati pizza lezat dengan kualitas terbaik 🍕',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 20),

          // =====================================
          // BANNER PROMO
          // =====================================

          Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF4A250C),
                  Color(0xFF8C3B0B),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [

                Positioned(
                  right: -20,
                  top: -10,
                  bottom: -10,
                  child: ThermalReceiptHelper.buildProductImage(
                    'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=700',
                    width: 340,
                    fit: BoxFit.cover,
                  ),
                ),

                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF2B1406)
                            .withValues(alpha: 0.95),
                        const Color(0xFF2B1406)
                            .withValues(alpha: 0.65),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      const Text(
                        'Pizza Pilihan\nuntuk Semua',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Rasa autentik, bahan berkualitas,\ndan selalu hangat untuk Anda.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 16),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF8C24),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),

                        onPressed: widget.onOrderNow,

                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Pesan Sekarang',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // =====================================
          // STATISTIK
          // =====================================

          Row(
            children: [
              _buildStatCard(
                Icons.shopping_cart,
                'Total Pesanan',
                '120+',
                const Color(0xFFFF8C24),
              ),

              const SizedBox(width: 16),

              _buildStatCard(
                Icons.groups,
                'Pelanggan',
                '850+',
                const Color(0xFFFF8C24),
              ),

              const SizedBox(width: 16),

              _buildStatCard(
                Icons.star,
                'Rating',
                '4.8 ★',
                Colors.amber,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // =====================================
          // JUDUL MENU POPULER
          // =====================================

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              const Text(
                'Menu Populer',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              TextButton(
                onPressed: widget.onSeeAllMenu,
                child: const Text(
                  'Lihat Semua →',
                  style: TextStyle(
                    color: Color(0xFFFF8C24),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // =====================================
          // DATA MENU DATABASE
          // =====================================

          FutureBuilder<List<PizzaMenu>>(
            future: _menuFuture,

            builder: (context, snapshot) {

              // LOADING
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: Column(
                      children: [
                        CircularProgressIndicator(
                          color: Color(0xFFFF8C24),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Memuat menu pizza...',
                          style: TextStyle(
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // ERROR DATABASE
              if (snapshot.hasError) {
                return _buildErrorWidget(
                  snapshot.error.toString(),
                );
              }

              // DATA KOSONG
              final semuaMenu = snapshot.data ?? [];

              if (semuaMenu.isEmpty) {
                return _buildEmptyWidget();
              }

              // AMBIL MENU POPULER
              final populer = semuaMenu
                  .where((pizza) => pizza.isPopuler)
                  .toList();

              // JIKA TIDAK ADA MENU POPULER,
              // TAMPILKAN SEMUA MENU
              final daftarMenu = populer.isNotEmpty
                  ? populer
                  : semuaMenu;

              // GRID MENU
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),

                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.95,
                ),

                itemCount: daftarMenu.length,

                itemBuilder: (context, index) {
                  final pizza = daftarMenu[index];

                  return _buildPizzaCard(pizza);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  // ==========================================
  // KARTU PIZZA
  // ==========================================

  Widget _buildPizzaCard(PizzaMenu pizza) {
    return InkWell(
      onTap: () => widget.onSelectPizza(pizza),
      borderRadius: BorderRadius.circular(16),

      child: Container(
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: const Color(0xFF1F232B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white10,
          ),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),

                child: ThermalReceiptHelper.buildProductImage(
                  pizza.gambarUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              pizza.nama,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 4),

            const Text(
              'Lihat Detail',
              style: TextStyle(
                color: Color(0xFFFF8C24),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // ERROR DATABASE
  // ==========================================

  Widget _buildErrorWidget(String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: const Color(0xFF1F232B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.redAccent.withValues(alpha: 0.3),
        ),
      ),

      child: Column(
        children: [

          const Icon(
            Icons.error_outline,
            color: Colors.redAccent,
            size: 42,
          ),

          const SizedBox(height: 12),

          const Text(
            'Gagal Memuat Menu Pizza',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 16),

          ElevatedButton.icon(
            onPressed: _refreshMenu,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),

            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF8C24),
              foregroundColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DATABASE KOSONG
  // ==========================================

  Widget _buildEmptyWidget() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),

      decoration: BoxDecoration(
        color: const Color(0xFF1F232B),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: [

          const Icon(
            Icons.local_pizza,
            color: Color(0xFFFF8C24),
            size: 50,
          ),

          const SizedBox(height: 12),

          const Text(
            'Belum Ada Menu Pizza',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Silakan tambahkan menu pizza terlebih dahulu.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white60,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 16),

          ElevatedButton.icon(
            onPressed: _refreshMenu,
            icon: const Icon(Icons.refresh),
            label: const Text('Muat Ulang'),

            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF8C24),
              foregroundColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // KARTU STATISTIK
  // ==========================================

  Widget _buildStatCard(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),

        decoration: BoxDecoration(
          color: const Color(0xFF1F232B),
          borderRadius: BorderRadius.circular(14),
        ),

        child: Row(
          children: [

            Icon(
              icon,
              color: color,
              size: 28,
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}