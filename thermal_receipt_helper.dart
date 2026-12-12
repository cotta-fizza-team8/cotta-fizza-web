import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/transaksi.dart';

class ThermalReceiptHelper {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static Widget buildProductImage(
    String gambarUrl, {
    double? height,
    double? width,
    BoxFit fit = BoxFit.cover,
  }) {
    final fallbackBox = Container(
      height: height,
      width: width,
      color: const Color(0xFF262930),
      alignment: Alignment.center,
      child: const Icon(
        Icons.local_pizza,
        size: 36,
        color: Color(0xFFFF8C24),
      ),
    );

    if (gambarUrl.trim().isEmpty) return fallbackBox;

    if (gambarUrl.startsWith('data:image')) {
      try {
        final commaIdx = gambarUrl.indexOf(',');
        final b64Payload =
            commaIdx != -1 ? gambarUrl.substring(commaIdx + 1) : gambarUrl;
        final Uint8List bytes = base64Decode(b64Payload);
        return Image.memory(
          bytes,
          height: height,
          width: width,
          fit: fit,
          errorBuilder: (_, __, ___) => fallbackBox,
        );
      } catch (_) {
        return fallbackBox;
      }
    }

    return Image.network(
      gambarUrl,
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (_, __, ___) => fallbackBox,
    );
  }

  static Future<Map<String, String>> loadProfilToko() async {
  
    final prefs = await SharedPreferences.getInstance();
    return {
      'nama_toko': prefs.getString('nama_toko') ?? 'COTTA PIZZA',
      'alamat_toko':
          prefs.getString('alamat_toko') ?? 'Jl. Brigjend H. Hasan Basry, Banjarmasin',
      'no_wa': prefs.getString('no_wa') ?? '081234567890',
      'footer_struk': prefs.getString('footer_struk') ??
          'Terima Kasih Telah Memesan Cotta Pizza!',
    };
  }

  static String _center32(String text) {
    final clean = text.trim();
    if (clean.length >= 32) return clean.substring(0, 32);
    final padLeft = ((32 - clean.length) ~/ 2) + clean.length;
    return clean.padLeft(padLeft).padRight(32);
  }

  static String _leftRight32(String left, String right) {
    final maxLeft = 32 - right.length - 1;
    final safeLeft =
        left.length > maxLeft && maxLeft > 0 ? left.substring(0, maxLeft) : left;
    final spaces = 32 - safeLeft.length - right.length;
    return '$safeLeft${' ' * (spaces > 0 ? spaces : 1)}$right';
  }

  static String generateThermalText58mm({
    required Transaksi transaksi,
    required List<DetailTransaksi> details,
    required Map<String, String> profilToko,
  }) {
    final sb = StringBuffer();
    final namaToko = profilToko['nama_toko'] ?? 'COTTA PIZZA';
    final alamatToko = profilToko['alamat_toko'] ?? 'Banjarmasin';
    final noWa = profilToko['no_wa'] ?? '081234567890';
    final footerStruk = profilToko['footer_struk'] ?? 'Terima Kasih!';

    String tglFormatted = transaksi.tanggalTransaksi;
    try {
      final dt = DateTime.parse(transaksi.tanggalTransaksi);
      tglFormatted = DateFormat('dd/MM/yyyy HH:mm').format(dt);
    } catch (_) {}

    sb.writeln('================================');
    sb.writeln(_center32(namaToko.toUpperCase()));
    sb.writeln(_center32(alamatToko));
    sb.writeln(_center32('WA: $noWa'));
    sb.writeln('================================');
    sb.writeln(_leftRight32('No Order:', transaksi.nomorFaktur));
    sb.writeln(_leftRight32('Tanggal:', tglFormatted));
    sb.writeln(_leftRight32('Kasir:', transaksi.namaKaryawan ?? 'Admin'));
    sb.writeln(_leftRight32('Pelanggan:', transaksi.namaPelanggan ?? 'Umum'));
    sb.writeln(_leftRight32('Metode:', transaksi.metodePembayaran));
    sb.writeln('--------------------------------');

    for (final item in details) {
      sb.writeln(item.namaProduk);
      if (item.varian.isNotEmpty) {
        sb.writeln('  (${item.varian})');
      }
      final qtyHarga = '${item.jumlahQty} x ${_currency.format(item.hargaSatuan)}';
      final subStr = _currency.format(item.subtotal);
      sb.writeln(_leftRight32(qtyHarga, subStr));
    }

    sb.writeln('--------------------------------');
    sb.writeln(_leftRight32('Total Item:', '${transaksi.totalItem} Pizza'));
    sb.writeln(_leftRight32('TOTAL HARGA:', _currency.format(transaksi.totalBelanja)));
    sb.writeln(_leftRight32('BAYAR:', _currency.format(transaksi.nominalBayar)));
    sb.writeln(_leftRight32('KEMBALIAN:', _currency.format(transaksi.nominalKembali)));
    sb.writeln('================================');
    sb.writeln(_center32(footerStruk));
    sb.writeln(_center32('*** LUNAS & SAH ***'));
    return sb.toString();
  }

  static String generateCsvReport(List<Transaksi> listTransaksi) {
    final sb = StringBuffer();
    sb.writeln(
      'Nomor Order,Tanggal,Status,Kasir,Pelanggan,Metode,Total Item,Total Harga (Rp)',
    );
    for (final t in listTransaksi) {
      sb.writeln(
        '${t.nomorFaktur},${t.tanggalTransaksi},${t.status},${t.namaKaryawan ?? "Admin"},${t.namaPelanggan ?? "Umum"},${t.metodePembayaran},${t.totalItem},${t.totalBelanja.toInt()}',
      );
    }
    return sb.toString();
  }

  static Future<void> showThermalPreviewDialog(
    BuildContext context, {
    required Transaksi transaksi,
    required List<DetailTransaksi> details,
  }) async {
    final profilToko = await loadProfilToko();
    final teksStruk = generateThermalText58mm(
      transaksi: transaksi,
      details: details,
      profilToko: profilToko,
    );

    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1F26),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.receipt_long, color: Color(0xFFFF8C24)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Struk Thermal 58mm',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                teksStruk,
                style: const TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 11.5,
                  height: 1.35,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          actions: [
            TextButton.icon(
              icon: const Icon(Icons.copy, size: 16, color: Colors.white70),
              label: const Text('Salin', style: TextStyle(color: Colors.white70)),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: teksStruk));
                if (!ctx.mounted) return;
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Struk disalin ke Clipboard!')),
                );
              },
            ),
            TextButton.icon(
              icon: const Icon(Icons.chat, size: 16, color: Colors.greenAccent),
              label: const Text('Kirim WA', style: TextStyle(color: Colors.greenAccent)),
              onPressed: () async {
                final encoded = Uri.encodeComponent('```\n$teksStruk\n```');
                await launchUrl(
                  Uri.parse('https://wa.me/?text=$encoded'),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8C24),
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Selesai', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
