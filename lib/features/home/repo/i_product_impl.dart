import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:todo_app/features/home/data/model/product_model.dart';
import 'package:todo_app/features/home/repo/product_repo.dart';
import 'package:todo_app/general/core/core/failures/main_failure.dart';
import 'package:todo_app/general/core/core/type_def.dart';
import 'package:todo_app/general/utils/firebase_collections.dart';

@LazySingleton(as: IProductRepo)
class IProductImpl implements IProductRepo {
  final FirebaseFirestore _firestore;

  IProductImpl(this._firestore);

  DocumentSnapshot? lastDocument;
  bool noMoreData = false;

  /// RESET PAGINATION (Provider should call this when refreshing first page)
  void clear() {
    lastDocument = null;
    noMoreData = false;
  }

  @override
  FutureResult<List<ProductModel>> fetchProduct() async {
    if (noMoreData) return right([]); // No more data → return empty

    const limit = 12;

    try {
      Query query = _firestore
          .collection(FirebaseCollection.products)
          .orderBy("createdAt", descending: true) // newer first
          .limit(limit);

      // If loading next page
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument!);
      }

      final snapshot = await query.get();

      // Handle pagination end
      if (snapshot.docs.length >= limit) {
        lastDocument = snapshot.docs.last;
      } else {
        noMoreData = true;
      }

      final List<ProductModel> products = snapshot.docs.map((doc) {
        return ProductModel.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();

      return right(products);
    } on FirebaseException catch (e) {
      return left(
        MainFailure.serverFailure(errMsg: e.message ?? "Firebase error"),
      );
    } catch (e) {
      return left(MainFailure.serverFailure(errMsg: "Unexpected error: $e"));
    }
  }

  @override
  FutureResult<void> deleteProduct(String id) async {
    try {
      await _firestore.collection(FirebaseCollection.products).doc(id).delete();
      return right(null);
    } on FirebaseException catch (e) {
      return left(
        MainFailure.serverFailure(errMsg: e.message ?? "Firebase error"),
      );
    } catch (e) {
      return left(MainFailure.serverFailure(errMsg: "Unexpected error: $e"));
    }
  }

  @override
  FutureResult<List<ProductModel>> addProduct(ProductModel product) async {
    try {
      final docRef = _firestore.collection(FirebaseCollection.products).doc();

      final model = product.copyWith(
        id: docRef.id,
        createdAt: Timestamp.now(), // Timestamp for ordering
      );

      await docRef.set(model.toMap());

      return right([model]);
    } on FirebaseException catch (e) {
      return left(MainFailure.serverFailure(errMsg: e.toString()));
    } catch (e) {
      return left(MainFailure.serverFailure(errMsg: "Unexpected error: $e"));
    }
  }

  @override
  FutureResult<List<ProductModel>> editProduct(
    ProductModel productModel,
  ) async {
    try {
      await _firestore
          .collection(FirebaseCollection.products)
          .doc(productModel.id)
          .update(productModel.toMap());

      return right([productModel]);
    } on FirebaseException catch (e) {
      return left(MainFailure.serverFailure(errMsg: e.toString()));
    } catch (e) {
      return left(MainFailure.serverFailure(errMsg: "Unexpected error: $e"));
    }
  }

  @override
  FutureResult<num> fetchTotalPrice() async {
    try {
      final collectionRef = _firestore.collection(FirebaseCollection.products);
      final aggregateSum = collectionRef.aggregate(sum("price"));
      final result = await aggregateSum.get();

      final total = result.getSum("price") ?? 0;
      return right(total);
    } on FirebaseException catch (e) {
      return left(MainFailure.serverFailure(errMsg: e.toString()));
    } catch (e) {
      return left(MainFailure.serverFailure(errMsg: "Unexpected error: $e"));
    }
  }

  @override
  FutureResult<num> fetchAveragePrice() async {
    try {
      final collectionAvg = _firestore.collection(FirebaseCollection.products);
      final aggregateAvg = collectionAvg.aggregate(average("price"));
      final avgresult = await aggregateAvg.get();

      final totalAvg = avgresult.getAverage("price") ?? 0;
      return right(totalAvg);
    } on FirebaseException catch (e) {
      return left(MainFailure.serverFailure(errMsg: e.toString()));
    } catch (e) {
      return left(MainFailure.serverFailure(errMsg: "Unexpected error: $e"));
    }
  }

  @override
  FutureResult<List<ProductModel>> fetchProductFilter({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final collection = _firestore.collection(FirebaseCollection.products);
      Query query = collection;

      // If dates provided → apply filters
      if (startDate != null) {
        query = query.where(
          "createdAt",
          isGreaterThanOrEqualTo: Timestamp.fromDate(
            DateTime(startDate.year, startDate.month, startDate.day, 0, 0, 0),
          ),
        );
      }

      if (endDate != null) {
        query = query.where(
          "createdAt",
          isLessThanOrEqualTo: Timestamp.fromDate(
            DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59),
          ),
        );
      }

      // Only order by if filtering by date
      query = query.orderBy("createdAt", descending: true);

      final result = await query.get();

      final products = result.docs
          .map(
            (doc) => ProductModel.fromMap(doc.data() as Map<String, dynamic>),
          )
          .toList();

      return right(products);
    } on FirebaseException catch (e) {
      return left(
        MainFailure.serverFailure(errMsg: e.message ?? "Firebase error"),
      );
    } catch (e) {
      return left(MainFailure.serverFailure(errMsg: "Unexpected error: $e"));
    }
  }
}
