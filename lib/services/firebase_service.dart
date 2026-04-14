import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final CollectionReference _products = FirebaseFirestore.instance.collection('products');

  Stream<QuerySnapshot> getProductsStream() {
    return _products.snapshots().handleError((error) {
      print("Lỗi Firestore Service: $error");
    });
  }

  Future<void> addProduct(Map<String, dynamic> productData) {
    return _products.add({
      ...productData,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateQuantity(String docId, int change) async {
    try {
      await _products.doc(docId).update({
        'quantity': FieldValue.increment(change)
      });
    } catch (e) {
      print("Lỗi cập nhật: $e");
    }
  }

  Future<void> deleteProduct(String docId) {
    return _products.doc(docId).delete();
  }
}