import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
// import 'package:todo_app/features/add_product/presentation/provider/add_Provider1.dart';
import 'package:todo_app/features/add_product/presentation/view/add_product.dart';
import 'package:todo_app/features/home/data/model/product_model.dart';
import 'package:todo_app/features/home/presentation/provider/fetch_product.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<DateTime> selectedDates = [];
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initData();
      _scroll();
    });
  }

  void _scroll() {
    scrollController.addListener(() {
      final provider = context.read<ProductProvider>();
      if (scrollController.position.pixels != 0 &&
          scrollController.position.atEdge &&
          !provider.isLoading) {
        provider.fetchProducts();
        log("fetching more...");
      }
    });
  }

  void initData() {
    final provider = context.read<ProductProvider>();
    provider
      ..clearData()
      ..fetchProducts()
      ..fetchTotalSum()
      ..fetchAverageSum();
  }

  void _showMultiDatePicker() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text("Select Multiple Dates"),
          content: Container(
            width: 300,
            height: 350,
            child: SfDateRangePicker(
              selectionMode: DateRangePickerSelectionMode.multiple,
              onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
                setState(() {
                  selectedDates = args.value; // <-- list of DateTime
                });
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Done"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.shopping_bag),
            SizedBox(width: 8),
            Text("Prodo App"),
          ],
        ),

        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final provider = context.read<ProductProvider>();

          await provider.fetchProducts();
          await provider.fetchTotalSum();

          log("Screen refreshed");
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Consumer<ProductProvider>(
            builder: (context, product, child) {
              if (product.isLoading && product.products.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              return ListView.builder(
                controller: scrollController,
                itemCount: product.products.length + 1,
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  // BOTTOM LOADER
                  if (index == product.products.length) {
                    return (product.products.isNotEmpty && product.isLoading)
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : const SizedBox.shrink();
                  }

                  final item = product.products[index];

                  return ListTile(
                    leading: SizedBox(
                      height: 70,
                      width: 70,
                      child: Image.network(item.imageUrl ?? ""),
                    ),
                    title: Text(item.title ?? ""),
                    subtitle: Text("Price: ${item.price ?? ""}"),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.green),
                          onPressed: () {
                            showEditProductDialog(context, item);
                          },
                        ),

                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            final provider = context.read<ProductProvider>();

                            provider.deleteProduct(
                              item.id.toString(),
                              success: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Product deleted")),
                                );
                              },
                              failure: (msg) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Failed: $msg")),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: () async {
              final provider = context.read<ProductProvider>();
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );

              if (picked != null) {}
               provider
                ..clearData()
                ..fetchFilteredProducts(picked!.start, picked.end);
            },
            child: Icon(Icons.file_copy),
          ),
          SizedBox(width: 10),
          FloatingActionButton.extended(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => AddProductScreen()),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text("Add Product"),
          ),
        ],
      ),
      bottomNavigationBar: SizedBox(
        height: 130,
        child: Consumer<ProductProvider>(
          builder: (context, provider, child) {
            return Center(
              child: Column(
                children: [
                  Text(
                    "Total Price: ₹${provider.totalPrice.toStringAsFixed(2)}",

                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "Average Price: ₹${provider.totalAvg.toStringAsFixed(2)}",

                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void showEditProductDialog(BuildContext context, ProductModel products) {
    final nameCtrl = TextEditingController(text: products.title);
    final priceCtrl = TextEditingController(text: products.price.toString());
    final descCtrl = TextEditingController(text: products.description);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Product"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: "Product Name"),
                ),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Price"),
                ),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: "Description"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {
                final updatedProduct = products.copyWith(
                  title: nameCtrl.text,
                  price: double.tryParse(priceCtrl.text) ?? products.price,
                  description: descCtrl.text,
                );

                await context.read<ProductProvider>().editProduct(
                  updatedProduct,
                );

                Navigator.pop(context); // close dialog
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }
}
