import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  Color getStatusColor(String status) {
    switch (status) {
      case "Selesai":
        return Colors.green;
      case "Dikirim":
        return Colors.blue;
      case "Diproses":
        return Colors.orange;
      case "Menunggu Konfirmasi":
        return Colors.purple;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8ECEC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8ECEC),
        elevation: 0,
        title: const Text(
          "Riwayat Pesanan",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('customerEmail', isEqualTo: user?.email ?? '')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Belum ada pesanan"));
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index].data() as Map<String, dynamic>;
              final orderId = orders[index].id;
              final status = order['status'] ?? 'Menunggu';

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailOrderUserPage(
                        orderId: orderId,
                        order: order,
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: order['productImage'] != null &&
                                !(order['productImage'] as String).startsWith('assets')
                            ? Image.memory(
                                base64Decode(order['productImage']),
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.image, size: 70),
                              )
                            : Image.asset(
                                order['productImage'] ?? 'assets/Donat Tiramisu.jpeg',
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
                              order['productName'] ?? '-',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "Qty: ${order['quantity'] ?? 1}",
                              style: const TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: getStatusColor(status),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                status,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "Rp ${order['total'] ?? 0}",
                        style: const TextStyle(
                            color: Colors.pink, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class DetailOrderUserPage extends StatelessWidget {
  final String orderId;
  final Map<String, dynamic> order;

  const DetailOrderUserPage({
    super.key,
    required this.orderId,
    required this.order,
  });

  Color getStatusColor(String status) {
    switch (status) {
      case "Selesai":
        return Colors.green;
      case "Dikirim":
        return Colors.blue;
      case "Diproses":
        return Colors.orange;
      case "Menunggu Konfirmasi":
        return Colors.purple;
      default:
        return Colors.red;
    }
  }

  String _statusDesc(String status) {
    switch (status) {
      case "Menunggu":
        return "Pesanan kamu sedang menunggu konfirmasi admin";
      case "Menunggu Konfirmasi":
        return "Bukti pembayaran sedang dicek oleh admin";
      case "Diproses":
        return "Pesanan kamu sedang diproses";
      case "Dikirim":
        return "Pesanan kamu sedang dalam perjalanan";
      case "Selesai":
        return "Pesanan kamu telah selesai";
      default:
        return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = order['status'] ?? 'Menunggu';

    return Scaffold(
      backgroundColor: const Color(0xFFF8ECEC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8ECEC),
        elevation: 0,
        title: const Text(
          "Detail Pesanan",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Status
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Icon(
                    status == "Selesai"
                        ? Icons.check_circle
                        : status == "Dikirim"
                            ? Icons.local_shipping
                            : status == "Diproses"
                                ? Icons.autorenew
                                : Icons.access_time,
                    size: 60,
                    color: getStatusColor(status),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: getStatusColor(status),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _statusDesc(status),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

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
                  const Text(
                    "Info Pesanan",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  _row("ID Pesanan", "#${orderId.substring(0, 6).toUpperCase()}"),
                  _row("Produk", order['productName'] ?? '-'),
                  _row("Jumlah", "${order['quantity'] ?? 1}"),
                  _row("Total", "Rp ${order['total'] ?? 0}"),
                  _row("Alamat", order['alamat'] ?? '-'),
                  _row("Metode Bayar", order['metodePembayaran'] ?? '-'),
                ],
              ),
            ),

            // Bukti Bayar DANA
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
                      "Bukti Pembayaran",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        base64Decode(order['buktiBayar']),
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
            width: 100,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}