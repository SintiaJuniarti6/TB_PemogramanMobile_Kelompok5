# Chibit - Dessert Store Mobile Application

## Deskripsi

Chibit merupakan aplikasi mobile berbasis Flutter yang dirancang untuk memudahkan pengguna dalam melihat, memilih, dan memesan berbagai produk dessert seperti mochi, cookies, dan donat. Aplikasi ini juga dilengkapi dengan halaman admin yang memungkinkan pengelolaan data produk secara langsung menggunakan Firebase Cloud Firestore.

Project ini dikembangkan sebagai tugas akhir mata kuliah **Pemrograman Mobile**.


## itur Utama

### User

* Splash Screen
* Login
* Register
* Lupa Password
* Home
* Detail Produk
* Keranjang
* Checkout
* Riwayat Pesanan
* Profile

### Admin

* Login Admin
* Dashboard Admin
* Kelola Produk
* Tambah Produk
* Edit Produk
* Hapus Produk
* Kelola Pesanan
* Kelola Pelanggan

---

## 🛠️ Teknologi yang Digunakan

* Flutter
* Dart
* Firebase Authentication
* Cloud Firestore
* Firebase Storage
* Git & GitHub

---

## 📂 Struktur Project

```
lib
│
├── models
├── pages
│   ├── admin
│   ├── auth
│   └── user
│
├── services
│
├── firebase_options.dart
└── main.dart
```

---

## Database

Aplikasi menggunakan **Firebase Cloud Firestore** sebagai database utama.

Collection yang digunakan antara lain:

* users
* products
* orders

---

## Fitur CRUD

Admin dapat melakukan operasi CRUD (Create, Read, Update, Delete) terhadap data produk.

* Create Produk
* Read Produk
* Update Produk
* Delete Produk

Seluruh data tersimpan secara realtime menggunakan Firebase Cloud Firestore.

---

##  Tampilan Aplikasi

### User

* Splash Screen
* Login
* Register
* Home
* Detail Produk
* Keranjang
* Checkout
* Riwayat Pesanan
* Profile

### Admin

* Login Admin
* Dashboard
* Kelola Produk
* Kelola Pesanan
* Kelola Pelanggan

---

## Cara Menjalankan Project

1. Clone repository

```
git clone https://github.com/USERNAME/REPOSITORY.git
```

2. Masuk ke folder project

```
cd REPOSITORY
```

3. Install dependency

```
flutter pub get
```

4. Jalankan aplikasi

```
flutter run
```

---

## Build APKA

Untuk membuat file APK:

```
flutter build apk
```

File APK akan berada pada folder:

```
build/app/outputs/flutter-apk/
```

---

## Tim Pengembang

Kelompok 5

* Sintia Juniarti
* Rosdiana Putri Purwani
* Gina Qurota Aeni

## 📄 Lisensi

Project ini dibuat untuk keperluan pembelajaran dan tugas mata kuliah Pemrograman Mobile.

