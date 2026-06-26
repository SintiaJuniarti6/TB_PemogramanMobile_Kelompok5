import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final user = FirebaseAuth.instance.currentUser;
  bool isLoadingProfil = false;
  bool isLoadingPassword = false;

  late final namaController = TextEditingController(
    text: user?.displayName ?? '',
  );
  final noTelpController = TextEditingController();

  final passwordLamaController = TextEditingController();
  final passwordBaruController = TextEditingController();
  final konfirmasiPasswordController = TextEditingController();

  bool hidePasswordLama = true;
  bool hidePasswordBaru = true;
  bool hideKonfirmasi = true;

  @override
  void initState() {
    super.initState();
    _loadNoTelp();
  }

  Future<void> _loadNoTelp() async {
    if (user == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .get();
    if (doc.exists) {
      noTelpController.text = doc.data()?['noTelp'] ?? '';
    }
  }

  Future<void> simpanProfil() async {
    if (namaController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nama tidak boleh kosong")),
      );
      return;
    }

    setState(() => isLoadingProfil = true);

    try {
      await user?.updateDisplayName(namaController.text.trim());

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .update({
        'nama': namaController.text.trim(),
        'noTelp': noTelpController.text.trim(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Profil berhasil diupdate"),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal update profil: $e")),
      );
    }

    setState(() => isLoadingProfil = false);
  }

  Future<void> gantiPassword() async {
    if (passwordLamaController.text.isEmpty ||
        passwordBaruController.text.isEmpty ||
        konfirmasiPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field password wajib diisi")),
      );
      return;
    }

    if (passwordBaruController.text != konfirmasiPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password baru tidak sama")),
      );
      return;
    }

    if (passwordBaruController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password minimal 6 karakter")),
      );
      return;
    }

    setState(() => isLoadingPassword = true);

    try {
      // Re-authenticate dulu
      final credential = EmailAuthProvider.credential(
        email: user!.email!,
        password: passwordLamaController.text,
      );
      await user!.reauthenticateWithCredential(credential);

      // Ganti password
      await user!.updatePassword(passwordBaruController.text);

      passwordLamaController.clear();
      passwordBaruController.clear();
      konfirmasiPasswordController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Password berhasil diganti"),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message = "Gagal ganti password";
      if (e.code == 'wrong-password') {
        message = "Password lama salah";
      } else if (e.code == 'weak-password') {
        message = "Password baru terlalu lemah";
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red, content: Text(message)),
      );
    }

    setState(() => isLoadingPassword = false);
  }

  @override
  void dispose() {
    namaController.dispose();
    noTelpController.dispose();
    passwordLamaController.dispose();
    passwordBaruController.dispose();
    konfirmasiPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8ECEC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8ECEC),
        elevation: 0,
        title: const Text(
          "Pengaturan",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── EDIT PROFIL ──
            const Text(
              "Edit Profil",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  _field(namaController, "Nama Lengkap", Icons.person),
                  const SizedBox(height: 15),
                  _field(
                    noTelpController,
                    "No. Telepon",
                    Icons.phone,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoadingProfil ? null : simpanProfil,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF48FB1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: isLoadingProfil
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Simpan Profil",
                              style: TextStyle(color: Colors.white, fontSize: 16),
                            ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // ── GANTI PASSWORD ──
            const Text(
              "Ganti Password",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  _fieldPassword(
                    passwordLamaController,
                    "Password Lama",
                    hidePasswordLama,
                    () => setState(() => hidePasswordLama = !hidePasswordLama),
                  ),
                  const SizedBox(height: 15),
                  _fieldPassword(
                    passwordBaruController,
                    "Password Baru",
                    hidePasswordBaru,
                    () => setState(() => hidePasswordBaru = !hidePasswordBaru),
                  ),
                  const SizedBox(height: 15),
                  _fieldPassword(
                    konfirmasiPasswordController,
                    "Konfirmasi Password Baru",
                    hideKonfirmasi,
                    () => setState(() => hideKonfirmasi = !hideKonfirmasi),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoadingPassword ? null : gantiPassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF48FB1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: isLoadingPassword
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Ganti Password",
                              style: TextStyle(color: Colors.white, fontSize: 16),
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

  Widget _field(
    TextEditingController controller,
    String hint,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.pink),
        filled: true,
        fillColor: const Color(0xFFF8ECEC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _fieldPassword(
    TextEditingController controller,
    String hint,
    bool hide,
    VoidCallback onToggle,
  ) {
    return TextField(
      controller: controller,
      obscureText: hide,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.lock, color: Colors.pink),
        suffixIcon: IconButton(
          icon: Icon(hide ? Icons.visibility_off : Icons.visibility),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: const Color(0xFFF8ECEC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}