// Model untuk pesanan
class Order {
  final String id;
  final String productId;
  final String productName;
  final String productImage;
  final double price;
  final int quantity;
  final String customerName;
  final String customerAddress;
  final String customerPhone;
  final DateTime orderDate;
  final String status; // pending, processing, completed, cancelled

  Order({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.price,
    required this.quantity,
    required this.customerName,
    required this.customerAddress,
    required this.customerPhone,
    required this.orderDate,
    required this.status,
  });

  double get totalPrice => price * quantity;

  // Factory constructor untuk parsing dari JSON
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'].toString(),
      productId: json['productId'].toString(),
      productName: json['productName'] ?? '',
      productImage: json['productImage'] ?? '',
      price: (json['totalPrice'] ?? 0).toDouble() / (json['quantity'] ?? 1),
      quantity: json['quantity'] ?? 0,
      customerName: json['customerName'] ?? '',
      customerAddress: json['shippingAddress'] ?? '',
      customerPhone: json['customerPhone'] ?? '',
      orderDate: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      status: json['status'] ?? 'pending',
    );
  }

  // Konversi ke JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'price': price,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'customerName': customerName,
      'shippingAddress': customerAddress,
      'customerPhone': customerPhone,
      'createdAt': orderDate.toIso8601String(),
      'status': status,
    };
  }
}
