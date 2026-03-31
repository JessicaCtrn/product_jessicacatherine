import 'package:flutter/material.dart';
import 'package:product_jessicacatherine/models/product_model.dart';
import 'package:product_jessicacatherine/services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Product>> futureProducts;
  List<Product> allProducts = [];
  String selectedCategory = 'All'; // Default: show all

  @override
  void initState() {
    super.initState();
    futureProducts = ApiService().getAllProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FakeStore'),
        actions: [
          DropdownButton<String>(
            value: selectedCategory,
            items: const [
              DropdownMenuItem(value: 'All', child: Text('All')),
              DropdownMenuItem(
                value: 'electronics',
                child: Text('Electronics'),
              ),
              DropdownMenuItem(
                value: 'men\'s clothing',
                child: Text('Men\'s Clothing'),
              ),
              DropdownMenuItem(value: 'jewelry', child: Text('Jewelry')),
              // Tambah kategori lain jika perlu
            ],
            onChanged: (value) {
              setState(() {
                selectedCategory = value!;
              });
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: futureProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No products found.'));
          } else {
            if (allProducts.isEmpty) {
              allProducts = snapshot.data!;
            }

            final displayedProducts = selectedCategory == 'All'
                ? allProducts
                : allProducts
                      .where(
                        (p) =>
                            p.category.toLowerCase() ==
                            selectedCategory.toLowerCase(),
                      )
                      .toList();

            if (displayedProducts.isEmpty) {
              return const Center(
                child: Text('No products found for selected category.'),
              );
            }

            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 kolom
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.75, // Rasio tinggi/lebar untuk card
              ),
              itemCount: displayedProducts.length,
              itemBuilder: (context, index) {
                final product = displayedProducts[index];
                return Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Center(
                            child: Image.network(
                              product.image,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.error),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.category.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          product.getShortTitle(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: product.isExpensive
                                ? Colors.red
                                : Colors.black,
                            fontWeight: product.isExpensive
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Rating: ${product.rating.toStringAsFixed(1)} | Count: ${product.count}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}

// 1. Jelaskan alur data dari ApiService hingga tampil di ListView.
// 2. Mengapa kita perlu memisahkan list data asli dan list data yang ditampilkan saat melakukan filter?

// JAWABAN : 
// 1. Alur data dari ApiService sampai tampil di ListView itu sebenarnya dimulai dari saat aplikasi memanggil ApiService untuk mengambil data dari API. Setelah data berhasil diambil (biasanya dalam bentuk JSON), data tersebut diubah dulu menjadi objek atau model yang bisa dipakai di dalam aplikasi. Setelah itu, data disimpan ke dalam sebuah list di bagian controller atau state. Nah, dari list inilah data kemudian dikirim ke ListView, sehingga ListView bisa menampilkan data satu per satu sesuai isi list tersebut di layar.
// 2. Kita perlu memisahkan antara list data asli dan list data yang ditampilkan saat filter supaya data awal tetap aman dan tidak berubah. Jadi, kalau pengguna melakukan pencarian atau filter, yang diubah hanya list tampilan saja, bukan data aslinya. Dengan cara ini, kalau filter dihapus atau di-reset, kita masih punya data lengkap yang bisa ditampilkan kembali tanpa harus mengambil ulang dari API.