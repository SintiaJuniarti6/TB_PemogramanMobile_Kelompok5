import 'package:flutter/material.dart';

class CartItem {
  final String nama;
  final String harga;
  final String gambar;
  final double hargaDouble;
  final bool isBase64;
  int quantity;

  CartItem({
    required this.nama,
    required this.harga,
    required this.gambar,
    required this.hargaDouble,
    this.isBase64 = false,
    this.quantity = 1,
  });
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalHarga =>
      _items.fold(0, (sum, item) => sum + (item.hargaDouble * item.quantity));

  void tambah(CartItem item) {
    final index = _items.indexWhere((e) => e.nama == item.nama);
    if (index >= 0) {
      _items[index].quantity += item.quantity;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void kurang(String nama) {
    final index = _items.indexWhere((e) => e.nama == nama);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void hapus(String nama) {
    _items.removeWhere((e) => e.nama == nama);
    notifyListeners();
  }

  void kosongkan() {
    _items.clear();
    notifyListeners();
  }
}