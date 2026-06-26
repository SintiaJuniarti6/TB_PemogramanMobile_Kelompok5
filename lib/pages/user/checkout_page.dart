import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/cart_provider.dart';
import 'order_success_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool isLoading = false;
  String metodePembayaran = 'COD';
  Uint8List? buktiBayarBytes;
  final alamatController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  Future<void> pilihBukti() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
      maxWidth: 500,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() => buktiBayarBytes = bytes);
    }
  }

  Future<void> bayar() async {
    if (alamatController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Alamat pengiriman wajib diisi")),
      );
      return;
    }

    if (metodePembayaran == 'DANA' && buktiBayarBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Upload bukti pembayaran DANA terlebih dahulu")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final cart = context.read<CartProvider>();
      final user = FirebaseAuth.instance.currentUser;
      final buktiBayarBase64 = buktiBayarBytes != null
          ? base64Encode(buktiBayarBytes!)
          : '';

      for (final item in cart.items) {
        await FirebaseFirestore.instance.collection('orders').add({
          'customerName': user?.displayName ?? user?.email ?? 'User',
          'customerEmail': user?.email ?? '',
          'productName': item.nama,
          'productImage': item.gambar,
          'quantity': item.quantity,
          'harga': item.hargaDouble,
          'total': item.hargaDouble * item.quantity,
          'alamat': alamatController.text.trim(),
          'metodePembayaran': metodePembayaran,
          'buktiBayar': buktiBayarBase64,
          'status': metodePembayaran == 'DANA'
              ? 'Menunggu Konfirmasi'
              : 'Menunggu',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      cart.kosongkan();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menyimpan pesanan: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  void dispose() {
    alamatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8ECEC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8ECEC),
        elevation: 0,
        title: const Text(
          "Checkout",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Alamat
            const Text(
              "Alamat Pengiriman",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: alamatController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: "Masukkan alamat lengkap...",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Pesanan
            const Text(
              "Pesanan",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cart.items.length,
              itemBuilder: (context, index) {
                final item = cart.items[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      // ✅ Gambar support base64 dan asset
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: item.isBase64 && item.gambar.isNotEmpty
                            ? Image.memory(
                                base64Decode(item.gambar),
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.image, size: 70),
                              )
                            : Image.asset(
                                item.gambar,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                              ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nama,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 5),
                            Text("Qty : ${item.quantity}"),
                          ],
                        ),
                      ),
                      Text(
                        "Rp ${(item.hargaDouble * item.quantity).toStringAsFixed(0)}",
                        style: const TextStyle(
                          color: Colors.pink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 25),

            // Metode Pembayaran
            const Text(
              "Metode Pembayaran",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // COD
            GestureDetector(
              onTap: () => setState(() => metodePembayaran = 'COD'),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: metodePembayaran == 'COD'
                        ? const Color(0xFFF48FB1)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Radio<String>(
                      value: 'COD',
                      groupValue: metodePembayaran,
                      onChanged: (v) => setState(() => metodePembayaran = v!),
                      activeColor: const Color(0xFFF48FB1),
                    ),
                    const Icon(Icons.account_balance_wallet),
                    const SizedBox(width: 10),
                    const Text("Cash On Delivery (COD)"),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // DANA
            GestureDetector(
              onTap: () => setState(() => metodePembayaran = 'DANA'),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: metodePembayaran == 'DANA'
                        ? const Color(0xFFF48FB1)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Radio<String>(
                      value: 'DANA',
                      groupValue: metodePembayaran,
                      onChanged: (v) => setState(() => metodePembayaran = v!),
                      activeColor: const Color(0xFFF48FB1),
                    ),
                    const Icon(Icons.payment, color: Colors.blue),
                    const SizedBox(width: 10),
                    const Text("DANA"),
                  ],
                ),
              ),
            ),

            // Info & Upload Bukti DANA
            if (metodePembayaran == 'DANA') ...[
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Transfer ke DANA:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 5),
                    Text("No. DANA : 0812-3456-7890"),
                    Text("Atas Nama : Chibit Store"),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Upload Bukti Pembayaran",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: pilihBukti,
                child: Container(
                  width: double.infinity,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.pink.shade100),
                  ),
                  child: buktiBayarBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.memory(
                            buktiBayarBytes!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.upload_file, size: 40, color: Colors.pink),
                            SizedBox(height: 8),
                            Text(
                              "Tap untuk upload bukti",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                ),
              ),
            ],

            const SizedBox(height: 25),

            // Total & Bayar
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Rp ${cart.totalHarga.toStringAsFixed(0)}",
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.pink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : bayar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF48FB1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Bayar Sekarang",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}