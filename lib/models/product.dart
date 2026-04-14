import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String barcode;
  final int quantity;

  Product({required this.id, required this.name, required this.barcode, required this.quantity});

  factory Product.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>? ?? {};
    return Product(
      id: doc.id,
      name: (data['name'] ?? '').toString(),
      barcode: (data['barcode'] ?? '').toString(),
      quantity: (data['quantity'] is int) 
          ? data['quantity'] 
          : int.tryParse(data['quantity'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'barcode': barcode,
      'quantity': quantity,
    };
  }
}