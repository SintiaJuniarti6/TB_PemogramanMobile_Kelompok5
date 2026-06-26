import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firestore_service.dart';

class DetailPesananPage extends StatefulWidget {
  final String orderId;
  final Map<String, dynamic> order;

  const DetailPesananPage({
    super.key,
    required this.orderId,
    required this.order,
  });

  @override
  State<DetailPesananPage> createState() => _DetailPesananPageState();
}

class _DetailPesananPageState extends State<DetailPesananPage> {
  final FirestoreService _service = FirestoreService();
  late String selectedStatus;

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.order['status'] ?? 'Menunggu';
  }

  Future<void> updateStatus(String status) async {
    await _service.updateStatusPesanan(widget.orderId, status);
    setState(() => selectedStatus = status);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Status diupdate ke $status")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final orderId = widget.orderId;

    return Scaffold(
      backgroundColor: const Color(0xFFF8ECEC),
      appBar: AppBar(
        title: const Text("Detail Pesanan"),
        backgroundColor: const Color(0xFFF48FB1),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Info Pesanan
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "#${orderId.substring(0, 6).toUpperCase()}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 15),
                  _row("Tanggal", order['createdAt'] != null
                      ? _formatDate((order['createdAt'] as Timestamp).toDate())
                      : '-'),
                  _row("Nama Customer", order['customerName'] ?? '-'),
                  _row("Alamat", order['alamat'] ?? '-'),
                  _row("Metode Bayar", order['metodePembayaran'] ?? '-'),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // Info Produk
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Produk",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "${order['productName'] ?? '-'} x ${order['quantity'] ?? 1}",
                        ),
                      ),
                      Text(
                        "Rp ${order['total'] ?? 0}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        "Rp ${order['total'] ?? 0}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.pink,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ✅ Bukti Bayar DANA (kalau ada)
            if (order['metodePembayaran'] == 'DANA' &&
                order['buktiBayar'] != null &&
                order['buktiBayar'].toString().isNotEmpty) ...[
              const SizedBox(height: 15),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Bukti Pembayaran DANA",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        base64Decode(order['buktiBayar']),
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.image_not_supported, size: 60),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 15),

            // Update Status
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Status Pesanan",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF8ECEC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: [
                      "Menunggu",
                      "Menunggu Konfirmasi",
                      "Diproses",
                      "Dikirim",
                      "Selesai",
                    ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (value) {
                      if (value != null) updateStatus(value);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day} ${_bulan(date.month)} ${date.year} | ${date.hour.toString().padLeft(2, '0')}.${date.minute.toString().padLeft(2, '0')}";
  }

  String _bulan(int month) {
    const bulan = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return bulan[month];
  }
}