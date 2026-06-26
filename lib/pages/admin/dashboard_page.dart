import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/login_page.dart';
import 'kelola_produk_page.dart';
import 'kelola_pesanan_page.dart';
import 'kelola_pelanggan_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  Future<int> _getTotalProduk() async {
    final snap = await FirebaseFirestore.instance.collection('products').get();
    return snap.docs.length;
  }

  Future<int> _getTotalPesananAktif() async {
    final snap = await FirebaseFirestore.instance
        .collection('orders')
        .where('status', isNotEqualTo: 'Selesai')
        .get();
    return snap.docs.length;
  }

  Future<int> _getTotalPelanggan() async {
    final snap = await FirebaseFirestore.instance.collection('users').get();
    return snap.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8ECEC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF48FB1),
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          "Dashboard Admin",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF48FB1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Hi, Admin 👋",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    "Selamat datang di Dashboard Chibit",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Statistik",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B4C3B),
              ),
            ),

            const SizedBox(height: 15),

            // Stat Cards dari Firestore
            FutureBuilder<List<int>>(
              future: Future.wait([
                _getTotalProduk(),
                _getTotalPesananAktif(),
                _getTotalPelanggan(),
              ]),
              builder: (context, snapshot) {
                final produk = snapshot.data?[0] ?? 0;
                final pesanan = snapshot.data?[1] ?? 0;
                final pelanggan = snapshot.data?[2] ?? 0;

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            Icons.inventory_2,
                            "Total Produk",
                            "$produk",
                            const Color(0xFFFAD1E0),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _statCard(
                            Icons.shopping_cart,
                            "Pesanan Aktif",
                            "$pesanan",
                            const Color(0xFFFFF3CD),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    _statCard(
                      Icons.people,
                      "Total Pelanggan",
                      "$pelanggan",
                      const Color(0xFFD4EDDA),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 30),

            const Text(
              "Menu",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B4C3B),
              ),
            ),

            const SizedBox(height: 15),

            _menuCard(
              context,
              Icons.inventory,
              "Kelola Produk",
              "Tambah, edit, hapus produk",
              const Color(0xFFFAD1E0),
              const KelolaProdukPage(),
            ),
            const SizedBox(height: 10),
            _menuCard(
              context,
              Icons.receipt_long,
              "Kelola Pesanan",
              "Lihat dan update status pesanan",
              const Color(0xFFFFF3CD),
              const KelolaPesananPage(),
            ),
            const SizedBox(height: 10),
            _menuCard(
              context,
              Icons.people,
              "Kelola Pelanggan",
              "Lihat data pelanggan terdaftar",
              const Color(0xFFD4EDDA),
              const KelolaPelangganPage(),
            ),

            const SizedBox(height: 10),

            // Logout di bawah sebagai menu card
            GestureDetector(
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text("Logout"),
                    content: const Text("Yakin ingin logout?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Batal"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          "Logout",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                      (route) => false,
                    );
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(blurRadius: 4, color: Colors.black12),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.logout, color: Colors.red),
                    ),
                    const SizedBox(width: 15),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Logout",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.red,
                            ),
                          ),
                          Text(
                            "Keluar dari akun admin",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _statCard(IconData icon, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, size: 30, color: const Color(0xFF6B4C3B)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B4C3B),
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6B4C3B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuCard(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Color color,
    Widget page,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [
            BoxShadow(blurRadius: 4, color: Colors.black12),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF6B4C3B)),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}