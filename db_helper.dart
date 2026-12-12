import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/pizza_menu.dart';
import '../models/transaksi.dart';

class DbHelper {
  static final DbHelper instance = DbHelper._init();

  static Database? _database;
  static Future<Database>? _databaseFuture;

  DbHelper._init();

  // ==========================================
  // DATABASE CONNECTION
  // ==========================================

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    // Mencegah database dibuat berulang kali.
    _databaseFuture ??= _initDB('cotta_pizza.db');

    try {
      _database = await _databaseFuture!;
      return _database!;
    } catch (e) {
      _databaseFuture = null;
      debugPrint('DATABASE ERROR: $e');
      rethrow;
    }
  }

  Future<Database> _initDB(String fileName) async {
    try {
      debugPrint('Memulai inisialisasi database...');

      if (kIsWeb) {
        debugPrint('Platform: Flutter Web');

        databaseFactory = databaseFactoryFfiWeb;

        final db = await openDatabase(
          fileName,
          version: 2,
          onCreate: _createDB,
          onUpgrade: _upgradeDB,
        );

        debugPrint('Database Web berhasil dibuka.');

        return db;
      }

      debugPrint('Platform: Android / iOS / Desktop');

      final dbPath = await getDatabasesPath();
      final fullPath = join(dbPath, fileName);

      final db = await openDatabase(
        fullPath,
        version: 2,
        onCreate: _createDB,
        onUpgrade: _upgradeDB,
      );

      debugPrint('Database berhasil dibuka: $fullPath');

      return db;
    } catch (e, stackTrace) {
      debugPrint('GAGAL MEMBUKA DATABASE: $e');
      debugPrint('$stackTrace');
      rethrow;
    }
  }

  // ==========================================
  // CREATE TABLE
  // ==========================================

  Future<void> _createDB(Database db, int version) async {
    debugPrint('Membuat tabel database...');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS menu_pizza (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        harga REAL NOT NULL,
        gambar_url TEXT,
        is_populer INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nomor_faktur TEXT NOT NULL,
        tanggal_transaksi TEXT NOT NULL,
        status TEXT NOT NULL,
        nama_karyawan TEXT,
        nama_pelanggan TEXT,
        metode_pembayaran TEXT NOT NULL,
        total_item INTEGER NOT NULL,
        total_belanja REAL NOT NULL,
        nominal_bayar REAL NOT NULL,
        nominal_kembali REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS detail_transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaksi_id INTEGER NOT NULL,
        nama_produk TEXT NOT NULL,
        varian TEXT,
        jumlah_qty INTEGER NOT NULL,
        harga_satuan REAL NOT NULL,
        subtotal REAL NOT NULL
      )
    ''');

    await _seedInitialData(db);

    debugPrint('Semua tabel berhasil dibuat.');
  }

  // ==========================================
  // DATABASE UPGRADE
  // ==========================================

  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    debugPrint('Upgrade database: $oldVersion -> $newVersion');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS menu_pizza (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        harga REAL NOT NULL,
        gambar_url TEXT,
        is_populer INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nomor_faktur TEXT NOT NULL,
        tanggal_transaksi TEXT NOT NULL,
        status TEXT NOT NULL,
        nama_karyawan TEXT,
        nama_pelanggan TEXT,
        metode_pembayaran TEXT NOT NULL,
        total_item INTEGER NOT NULL,
        total_belanja REAL NOT NULL,
        nominal_bayar REAL NOT NULL,
        nominal_kembali REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS detail_transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaksi_id INTEGER NOT NULL,
        nama_produk TEXT NOT NULL,
        varian TEXT,
        jumlah_qty INTEGER NOT NULL,
        harga_satuan REAL NOT NULL,
        subtotal REAL NOT NULL
      )
    ''');

    await _seedInitialData(db);
  }

  // ==========================================
  // DATA AWAL PIZZA
  // ==========================================

  Future<void> _seedInitialData(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM menu_pizza',
      ),
    ) ?? 0;

    if (count > 0) {
      debugPrint('Menu sudah tersedia: $count data.');
      return;
    }

    debugPrint('Memasukkan data awal pizza...');

    final initialMenus = [
      PizzaMenu(
        nama: 'Margherita',
        kategori: 'Classic',
        harga: 45000,
        gambarUrl:
            'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=500',
        isPopuler: true,
      ),
      PizzaMenu(
        nama: 'Pepperoni',
        kategori: 'Spicy',
        harga: 55000,
        gambarUrl:
            'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=500',
        isPopuler: true,
      ),
      PizzaMenu(
        nama: 'Meat Lovers',
        kategori: 'Premium',
        harga: 65000,
        gambarUrl:
            'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500',
        isPopuler: true,
      ),
      PizzaMenu(
        nama: 'Vegetarian',
        kategori: 'Vegetarian',
        harga: 50000,
        gambarUrl:
            'https://images.unsplash.com/photo-1571407970349-bc81e7e96d47?w=500',
        isPopuler: true,
      ),
      PizzaMenu(
        nama: 'Hawaiian',
        kategori: 'Classic',
        harga: 60000,
        gambarUrl:
            'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=500',
        isPopuler: false,
      ),
      PizzaMenu(
        nama: 'Supreme',
        kategori: 'Premium',
        harga: 70000,
        gambarUrl:
            'https://images.unsplash.com/photo-1590947132387-155cc02f3212?w=500',
        isPopuler: false,
      ),
    ];

    for (final menu in initialMenus) {
      await db.insert(
        'menu_pizza',
        menu.toMap(),
      );
    }

    debugPrint('${initialMenus.length} menu pizza berhasil ditambahkan.');

    // DATA TRANSAKSI CONTOH
    final sampleTrx = [
      Transaksi(
        nomorFaktur: '#TRX0012',
        tanggalTransaksi: '2024-12-12 15:30:00',
        status: 'Selesai',
        totalItem: 2,
        totalBelanja: 110000,
        nominalBayar: 110000,
        nominalKembali: 0,
      ),
      Transaksi(
        nomorFaktur: '#TRX0011',
        tanggalTransaksi: '2024-12-10 12:15:00',
        status: 'Selesai',
        totalItem: 2,
        totalBelanja: 85000,
        nominalBayar: 100000,
        nominalKembali: 15000,
      ),
      Transaksi(
        nomorFaktur: '#TRX0010',
        tanggalTransaksi: '2024-12-08 18:45:00',
        status: 'Diproses',
        totalItem: 2,
        totalBelanja: 120000,
        nominalBayar: 120000,
        nominalKembali: 0,
      ),
      Transaksi(
        nomorFaktur: '#TRX0009',
        tanggalTransaksi: '2024-12-05 11:20:00',
        status: 'Dibatalkan',
        totalItem: 1,
        totalBelanja: 70000,
        nominalBayar: 70000,
        nominalKembali: 0,
      ),
    ];

    for (final trx in sampleTrx) {
      final id = await db.insert(
        'transaksi',
        trx.toMap(),
      );

      await db.insert(
        'detail_transaksi',
        DetailTransaksi(
          transaksiId: id,
          namaProduk: 'Pepperoni Pizza',
          varian: 'Large | Crispy',
          jumlahQty: trx.totalItem,
          hargaSatuan: trx.totalBelanja / trx.totalItem,
          subtotal: trx.totalBelanja,
        ).toMap(),
      );
    }

    debugPrint('Data transaksi contoh berhasil ditambahkan.');
  }

  // ==========================================
  // AMBIL SEMUA MENU PIZZA
  // ==========================================

  Future<List<PizzaMenu>> getAllMenu({
    String kategori = 'Semua',
  }) async {
    try {
      debugPrint('Mengambil data menu pizza...');

      final db = await instance.database;

      final List<Map<String, dynamic>> result;

      if (kategori == 'Semua') {
        result = await db.query(
          'menu_pizza',
          orderBy: 'id DESC',
        );
      } else {
        result = await db.query(
          'menu_pizza',
          where: 'kategori = ?',
          whereArgs: [kategori],
          orderBy: 'id DESC',
        );
      }

      final menus = result
          .map((e) => PizzaMenu.fromMap(e))
          .toList();

      debugPrint('Berhasil mengambil ${menus.length} menu.');

      return menus;
    } catch (e, stackTrace) {
      debugPrint('ERROR GET MENU: $e');
      debugPrint('$stackTrace');
      rethrow;
    }
  }

  // ==========================================
  // TAMBAH TRANSAKSI
  // ==========================================

  Future<int> insertTransaksi(
    Transaksi transaksi,
    List<DetailTransaksi> details,
  ) async {
    final db = await instance.database;

    return await db.transaction((txn) async {
      final trxId = await txn.insert(
        'transaksi',
        transaksi.toMap(),
      );

      for (final d in details) {
        await txn.insert(
          'detail_transaksi',
          DetailTransaksi(
            transaksiId: trxId,
            namaProduk: d.namaProduk,
            varian: d.varian,
            jumlahQty: d.jumlahQty,
            hargaSatuan: d.hargaSatuan,
            subtotal: d.subtotal,
          ).toMap(),
        );
      }

      return trxId;
    });
  }

  // ==========================================
  // AMBIL TRANSAKSI
  // ==========================================

  Future<List<Transaksi>> getAllTransaksi() async {
    final db = await instance.database;

    final result = await db.query(
      'transaksi',
      orderBy: 'id DESC',
    );

    return result
        .map((e) => Transaksi.fromMap(e))
        .toList();
  }

  // ==========================================
  // DETAIL TRANSAKSI
  // ==========================================

  Future<List<DetailTransaksi>> getDetailsByTransaksiId(
    int id,
  ) async {
    final db = await instance.database;

    final result = await db.query(
      'detail_transaksi',
      where: 'transaksi_id = ?',
      whereArgs: [id],
    );

    return result
        .map((e) => DetailTransaksi.fromMap(e))
        .toList();
  }

  // ==========================================
  // CEK JUMLAH MENU
  // ==========================================

  Future<int> getTotalMenu() async {
    final db = await instance.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM menu_pizza',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ==========================================
  // TUTUP DATABASE
  // ==========================================

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      _databaseFuture = null;

      debugPrint('Database berhasil ditutup.');
    }
  }
}