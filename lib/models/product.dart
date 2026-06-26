class Product {
  final String id;
  final String nama;
  final String kategori;
  final String deskripsi;
  final double harga;
  final String imageBase64;

  Product({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.deskripsi,
    required this.harga,
    required this.imageBase64,
  });

  factory Product.fromMap(Map<String, dynamic> data, String documentId) {
    return Product(
      id: documentId,
      nama: data['nama'] ?? '',
      kategori: data['kategori'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      harga: (data['harga'] ?? 0).toDouble(),
      imageBase64: data['imageBase64'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'harga': harga,
      'imageBase64': imageBase64,
    };
  }
}