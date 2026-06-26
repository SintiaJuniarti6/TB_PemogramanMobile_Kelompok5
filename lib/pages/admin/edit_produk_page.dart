import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/firestore_service.dart';
import '../../models/product.dart';

class EditProdukPage extends StatefulWidget {
  final Product product;
  const EditProdukPage({super.key, required this.product});

  @override
  State<EditProdukPage> createState() => _EditProdukPageState();
}

class _EditProdukPageState extends State<EditProdukPage> {
  final FirestoreService _service = FirestoreService();
  final ImagePicker _picker = ImagePicker();

  late final namaController = TextEditingController(text: widget.product.nama);
  late final kategoriController = TextEditingController(text: widget.product.kategori);
  late final deskripsiController = TextEditingController(text: widget.product.deskripsi);
  late final hargaController = TextEditingController(text: widget.product.harga.toStringAsFixed(0));

  Uint8List? _imageBytes;
  bool isLoading = false;

  Future<void> pilihGambar() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
      maxWidth: 500,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _imageBytes = bytes;
      });
    }
  }

  Future<void> simpan() async {
    setState(() => isLoading = true);

    try {
      String imageBase64 = widget.product.imageBase64;

      if (_imageBytes != null) {
        imageBase64 = base64Encode(_imageBytes!);
      }

      await _service.editProduk(
        widget.product.id,
        nama: namaController.text.trim(),
        kategori: kategoriController.text.trim(),
        deskripsi: deskripsiController.text.trim(),
        harga: double.tryParse(hargaController.text) ?? 0,
        imageBase64: imageBase64,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Produk berhasil diupdate")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal update: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  Widget _buildImagePreview() {
    if (_imageBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.memory(_imageBytes!, fit: BoxFit.cover),
      );
    }
    if (widget.product.imageBase64.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.memory(
          base64Decode(widget.product.imageBase64),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.image, size: 60, color: Colors.grey),
        ),
      );
    }
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_a_photo, size: 40, color: Colors.pink),
        SizedBox(height: 8),
        Text("Tap untuk ganti gambar", style: TextStyle(color: Colors.grey)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8ECEC),
      appBar: AppBar(
        title: const Text("Edit Produk"),
        backgroundColor: const Color(0xFFF48FB1),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: pilihGambar,
              child: Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.pink.shade100),
                ),
                child: _buildImagePreview(),
              ),
            ),
            const SizedBox(height: 15),
            _field(namaController, "Nama Produk"),
            const SizedBox(height: 15),
            _field(kategoriController, "Kategori"),
            const SizedBox(height: 15),
            _field(deskripsiController, "Deskripsi", maxLines: 3),
            const SizedBox(height: 15),
            _field(hargaController, "Harga", keyboardType: TextInputType.number),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF48FB1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Update",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}