import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todo_app/features/home/data/model/product_model.dart';

import 'package:todo_app/features/home/presentation/provider/fetch_product.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController imageUrlController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text("Add Product")),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Product Title",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Price",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: imageUrlController,

                decoration: const InputDecoration(
                  labelText: "Image Url",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => _submit(context),
                child: const Text("Save Product"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) async {
    final title = titleController.text.trim();
    final desc = descController.text.trim();
    final priceText = priceController.text.trim();
    final imageUrl = imageUrlController.text.trim();
    final price = double.tryParse(priceText) ?? 0;

    if (title.isEmpty || desc.isEmpty || price == 0) {
      _showError(context, "Please fill all fields correctly");
      return;
    }

    final newProduct = ProductModel(
      title: title,
      description: desc,
      price: price,
      imageUrl: "https://m.media-amazon.com/images/I/71ZDY57yTQL._SX679_.jpg",
    );

    final addProvider = Provider.of<ProductProvider>(context, listen: false);

    addProvider.addProduct(
      productModel: newProduct,
      success: () {
        log("Product added successfully");
        Navigator.of(context).pop();
      },
      failure: (msg) {
        log("Add Failed: $msg");
        _showError(context, msg);
      },
    );
  }

  void _showError(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }
}
