import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../services/firebase_service.dart';
import 'scanner_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseService _firebaseService = FirebaseService();
  String searchKey = "";

  // Hàm loại bỏ dấu để tìm kiếm thông minh 
  String _removeDiacritics(String str) {
    var withFormat = "àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ";
    var withoutFormat = "aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd";
    for (int i = 0; i < withFormat.length; i++) {
      str = str.replaceAll(withFormat[i], withoutFormat[i]);
    }
    return str.toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Kho Hàng Thông Minh",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.orange,
        elevation: 2,
      ),
      body: Column(
        children: [
          // --- Ô TÌM KIẾM ---
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Tìm tên hoặc mã vạch...",
                prefixIcon: const Icon(Icons.search, color: Colors.orange),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[200],
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (val) {
                setState(() {
                  searchKey = val.trim().toLowerCase();
                });
              },
            ),
          ),

          // --- DANH SÁCH SẢN PHẨM ---
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firebaseService.getProductsStream(),
              builder: (context, snapshot) {
                // 1. Xử lý lỗi kết nối
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off, size: 50, color: Colors.red),
                        const SizedBox(height: 10),
                        Text("Lỗi kết nối: ${snapshot.error}"),
                      ],
                    ),
                  );
                }

                // 2. Trạng thái đang tải dữ liệu
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.orange));
                }

                // 3. Kiểm tra xem Collection có dữ liệu không
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("Kho hàng hiện đang trống. Hãy quét để thêm!"));
                }

                // 4. Logic lọc dữ liệu (Search)
                final docs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = (data['name'] ?? "").toString().toLowerCase();
                  final barcode = (data['barcode'] ?? "").toString().toLowerCase();

                  if (searchKey.isEmpty) return true;

                  return name.contains(searchKey) ||
                      barcode.contains(searchKey) ||
                      _removeDiacritics(name).contains(_removeDiacritics(searchKey));
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text("Không tìm thấy sản phẩm phù hợp"));
                }

                // 5. Hiển thị danh sách
                return ListView.builder(
                  itemCount: docs.length,
                  padding: const EdgeInsets.only(bottom: 80),
                  itemBuilder: (context, index) {
                    // Chuyển đổi dữ liệu Firestore sang Object Product
                    final product = Product.fromFirestore(docs[index]);

                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.orange[50],
                          child: const Icon(Icons.inventory_2, color: Colors.orange),
                        ),
                        title: Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("Mã: ${product.barcode}"),
                        trailing: SizedBox(
                          width: 150, // Cố định chiều rộng để tránh lỗi Overflow
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, color: Colors.orange),
                                onPressed: () => _firebaseService.updateQuantity(product.id, -1),
                              ),
                              Text(
                                "${product.quantity}",
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                onPressed: () => _firebaseService.updateQuantity(product.id, 1),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => _confirmDelete(context, product.id),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (c) => const ScannerPage()),
        ),
        label: const Text("Quét mã"),
        icon: const Icon(Icons.qr_code_scanner),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
    );
  }

  // Hàm xác nhận xóa sản phẩm
  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Xác nhận xóa?"),
        content: const Text("Dữ liệu sẽ bị xóa vĩnh viễn khỏi kho."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("Hủy")),
          TextButton(
            onPressed: () {
              _firebaseService.deleteProduct(id);
              Navigator.pop(c);
            },
            child: const Text("Xóa ngay", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}