class Order {
  final String id;
  final String customerName;
  final String customerEmail;
  final String productName;
  final int total;
  final String status;
  final DateTime? createdAt;

  Order({
    required this.id,
    required this.customerName,
    required this.customerEmail,
    required this.productName,
    required this.total,
    required this.status,
    this.createdAt,
  });

  factory Order.fromMap(Map<String, dynamic> data, String documentId) {
    return Order(
      id: documentId,
      customerName: data['customerName'] ?? '',
      customerEmail: data['customerEmail'] ?? '',
      productName: data['productName'] ?? '',
      total: (data['total'] ?? 0).toInt(),
      status: data['status'] ?? 'Menunggu',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as dynamic).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerName': customerName,
      'customerEmail': customerEmail,
      'productName': productName,
      'total': total,
      'status': status,
    };
  }
}