import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // ── CONVERT GAMBAR KE BASE64 ──
  String imageToBase64(Uint8List imageBytes) {
    return base64Encode(imageBytes);
  }

  // ── PRODUCTS ──
  CollectionReference get products => firestore.collection('products');

  Future<void> tambahProduk({
    required String nama,
    required String kategori,
    required String deskripsi,
    required double harga,
    required String imageBase64,
  }) async {
    await products.add({
      'nama': nama,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'harga': harga,
      'imageBase64': imageBase64,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> editProduk(
    String productId, {
    required String nama,
    required String kategori,
    required String deskripsi,
    required double harga,
    required String imageBase64,
  }) async {
    await products.doc(productId).update({
      'nama': nama,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'harga': harga,
      'imageBase64': imageBase64,
    });
  }

  Stream<QuerySnapshot> getProducts() {
    return products.snapshots();
  }

  Future<void> hapusProduk(String productId) async {
    await products.doc(productId).delete();
  }

  // ── ORDERS ──
  CollectionReference get orders => firestore.collection('orders');

  Stream<QuerySnapshot> getOrders() {
    return orders.orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> updateStatusPesanan(String orderId, String status) async {
    await orders.doc(orderId).update({'status': status});
  }

  // ── USERS ──
  CollectionReference get users => firestore.collection('users');

  Stream<QuerySnapshot> getPelanggan() {
    return users.snapshots();
  }
}