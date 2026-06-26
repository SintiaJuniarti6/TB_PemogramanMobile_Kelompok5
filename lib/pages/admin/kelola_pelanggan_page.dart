import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class KelolaPelangganPage extends StatefulWidget {
  const KelolaPelangganPage({super.key});

  @override
  State<KelolaPelangganPage> createState() => _KelolaPelangganPageState();
}

class _KelolaPelangganPageState extends State<KelolaPelangganPage> {
  final searchController = TextEditingController();
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8ECEC),
      appBar: AppBar(
        title: const Text("Kelola Pelanggan"),
        backgroundColor: const Color(0xFFF48FB1),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              onChanged: (val) => setState(() => searchQuery = val.toLowerCase()),
              decoration: InputDecoration(
                hintText: "Cari Pelanggan",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('users').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("Belum ada pelanggan"));
                  }

                  final allUsers = snapshot.data!.docs;
                  final filteredUsers = allUsers.where((doc) {
                    final user = doc.data() as Map<String, dynamic>;
                    final nama = (user['nama'] ?? '').toString().toLowerCase();
                    final email = (user['email'] ?? '').toString().toLowerCase();
                    return nama.contains(searchQuery) || email.contains(searchQuery);
                  }).toList();

                  if (filteredUsers.isEmpty) {
                    return const Center(child: Text("Pelanggan tidak ditemukan"));
                  }

                  return ListView.builder(
                    itemCount: filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index].data() as Map<String, dynamic>;
                      final userId = filteredUsers[index].id;

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailPelangganPage(
                                userId: userId,
                                user: user,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                radius: 25,
                                backgroundColor: Color(0xFFF0E0FF),
                                child: Icon(Icons.person, color: Colors.purple),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user['nama'] ?? '-',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      user['email'] ?? '-',
                                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                                    ),
                                    Text(
                                      user['noTelp'] ?? '-',
                                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailPelangganPage extends StatelessWidget {
  final String userId;
  final Map<String, dynamic> user;

  const DetailPelangganPage({
    super.key,
    required this.userId,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8ECEC),
      appBar: AppBar(
        title: const Text("Detail Pelanggan"),
        backgroundColor: const Color(0xFFF48FB1),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar
            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFFF0E0FF),
              child: Icon(Icons.person, size: 55, color: Colors.purple),
            ),

            const SizedBox(height: 10),

            Text(
              user['nama'] ?? '-',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B4C3B),
              ),
            ),

            Text(
              user['email'] ?? '-',
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

            // Info Pelanggan
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  _infoTile(Icons.person, "Nama", user['nama'] ?? '-'),
                  _infoTile(Icons.email, "Email", user['email'] ?? '-'),
                  _infoTile(Icons.phone, "No. Telp", user['noTelp']?.isNotEmpty == true ? user['noTelp'] : '-'),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // Total Pesanan & Belanja
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .where('customerEmail', isEqualTo: user['email'] ?? '')
                  .snapshots(),
              builder: (context, snapshot) {
                final totalPesanan = snapshot.data?.docs.length ?? 0;
                final totalBelanja = snapshot.data?.docs.fold<double>(
                      0,
                      (sum, doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return sum + ((data['total'] ?? 0) as num).toDouble();
                      },
                    ) ?? 0;

                return Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      _infoTile(
                        Icons.shopping_bag,
                        "Total Pesanan",
                        "$totalPesanan Kali",
                      ),
                      _infoTile(
                        Icons.payments,
                        "Total Belanja",
                        "Rp ${totalBelanja.toStringAsFixed(0)}",
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0))),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFF48FB1), size: 22),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}