import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:todo_app/features/home/data/model/product_model.dart';
import 'package:todo_app/features/home/repo/product_repo.dart';

@injectable
class ProductProvider extends ChangeNotifier {
  final IProductRepo _repo;

  ProductProvider(this._repo);

  List<ProductModel> products = [];

  bool isLoading = true;
  bool isPriceLoading = true;
  num totalPrice = 0;
  num totalAvg = 0;

  void clearData() {
    isLoading = true;
    products = [];

    notifyListeners();
  }

  Future<void> fetchProducts() async {
    isLoading = true;
    notifyListeners();
    final response = await _repo.fetchProduct();
    response.fold(
      (fail) {
        log("Error: ${fail.errMsg}");
      },
      (result) {
        products.addAll(result);
        log("${result.length}");
      },
    );
    isLoading = false;
    notifyListeners();
  }

  Future<void> addProduct({
    required ProductModel productModel,
    required void Function() success,
    required void Function(String msg) failure,
  }) async {
    log("⏳ AddProvider → addProduct() triggered");

    final result = await _repo.addProduct(productModel);

    result.fold(
      (fail) {
        log("❌ Add Product Failed: ${fail.errMsg}", level: 1000);
        failure(fail.errMsg);
      },
      (productList) {
        final addedProduct = productList.first;

        log("✅ Product Added: ${addedProduct.title}");
        products.insert(0, addedProduct);
        notifyListeners();

        success();
      },
    );
  }

  Future<void> editProduct(ProductModel updatedProduct) async {
    log("AddProvider → editProduct() called");

    final result = await _repo.editProduct(updatedProduct);

    result.fold(
      (fail) {
        log("Edit Product Failed: ${fail.errMsg}", level: 1000);
      },
      (productList) {
        // Find index of product and replace
        final index = products.indexWhere((p) => p.id == updatedProduct.id);

        if (index != -1) {
          products[index] = updatedProduct;
          log("Product Updated Successfully → ${updatedProduct.title}");
        }

        notifyListeners();
      },
    );
  }

  Future<void> deleteProduct(
    String id, {
    required void Function() success,
    required void Function(String msg) failure,
  }) async {
    final res = await _repo.deleteProduct(id);

    res.fold(
      (fail) {
        log("Delete Failed: ${fail.errMsg}");
        failure(fail.errMsg);
      },
      (_) {
        products.removeWhere((p) => p.id == id);
        notifyListeners();
        success();
      },
    );
  }

  Future<void> fetchTotalSum() async {
    isPriceLoading = true;
    notifyListeners();
    final total = await _repo.fetchTotalPrice();
    total.fold(
      (fail) {
        log("Sum is not loading: ${fail.errMsg}");
      },
      (totalSum) {
        totalPrice = totalSum;
        notifyListeners();
      },
    );
  }

  Future<void> fetchAverageSum() async {
    isPriceLoading = true;
    notifyListeners();
    final avg = await _repo.fetchAveragePrice();
    avg.fold(
      (fail) {
        log("Sum is not loading: ${fail.errMsg}");
      },
      (avg) {
        totalAvg = avg;
        log("total avg: ${totalAvg}");
        notifyListeners();
      },
    );
  }

  Future<void> fetchFilteredProducts(DateTime start, DateTime end) async {
    isLoading = true;
    notifyListeners();

    final response = await _repo.fetchProductFilter(
      startDate: start,
      endDate: end,
    );

    response.fold(
      (fail) {
        print("Error: ${fail.errMsg}");
        products.clear();
      },
      (result) {
        products
          ..clear()
          ..addAll(result);
      },
    );

    isLoading = false;
    notifyListeners();
  }
}
