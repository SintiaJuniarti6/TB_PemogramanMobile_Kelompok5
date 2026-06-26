import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';

class DetailProdukPage extends StatefulWidget {
  final String nama;
  final String harga;
  final String gambar;
  final double hargaDouble;
  final bool isBase64;
  final String deskripsi;

  const DetailProdukPage({
    super.key,
    required this.nama,
    required this.harga,
    required this.gambar,
    required this.hargaDouble,
    this.isBase64 = false,
    this.deskripsi = '',
  });

  @override
  State<DetailProdukPage> createState() => _DetailProdukPageState();
}

class _DetailProdukPageState extends State<DetailProdukPage> {
  int quantity = 1;

  Widget _buildGambar() {
    if (widget.gambar.isEmpty) {
      return const Icon(Icons.image, size: 80, color: Colors.grey);
    }
    if (widget.isBase64) {
      try {
        return Image.memory(
          base64Decode(widget.gambar),
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.image, size: 80, color: Colors.grey),
        );
      } catch (e) {
        return const Icon(Icons.image, size: 80, color: Colors.grey);
      }
    }
    return Image.asset(
      widget.gambar,
      width: double.infinity,
      fit: BoxFit.cover,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8ECEC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8ECEC),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "Detail Produk",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar produk
            Container(
              height: 280,
              width: double.infinity,
              color: Colors.white,
              child: _buildGambar(),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama
                  Text(
                    widget.nama,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6B4C3B),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Harga
                  Text(
                    widget.harga,
                    style: const TextStyle(
                      fontSize: 22,
                      color: Colors.pink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Rating
                  Row(
                    children: const [
                      Icon(Icons.star, color: Colors.amber),
                      SizedBox(width: 5),
                      Text("4.9",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(width: 10),
                      Text("(120 Review)"),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Deskripsi dari Firestore
                  const Text(
                    "Deskripsi",
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    widget.deskripsi.isNotEmpty
                        ? widget.deskripsi
                        : "Produk pilihan dari Chibit dengan cita rasa premium yang lezat dan menggugah selera.",
                    style: const TextStyle(
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Jumlah
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Jumlah",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                if (quantity > 1) setState(() => quantity--);
                              },
                              icon: const Icon(Icons.remove),
                            ),
                            Text(
                              quantity.toString(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              onPressed: () => setState(() => quantity++),
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // Tombol tambah ke keranjang
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<CartProvider>().tambah(
                              CartItem(
                                nama: widget.nama,
                                harga: widget.harga,
                                gambar: widget.gambar,
                                hargaDouble: widget.hargaDouble,
                                quantity: quantity,
                                isBase64: widget.isBase64,
                              ),
                            );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                "${widget.nama} ditambahkan ke keranjang"),
                            backgroundColor: Colors.pink,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF48FB1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        "Tambah ke Keranjang",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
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