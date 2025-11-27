import 'package:todo_app/features/home/data/model/product_model.dart';
import 'package:todo_app/general/core/core/type_def.dart';

// class ProductRepo {
//   final _firestore = FirebaseFirestore.instance;
//   Future<Either<Failure, List<ProductModel>>> fetchProduct() async {
//     try {
//       final result = await _firestore
//           .collection(FirebaseCollection.products)
//           .get();
//       final List<ProductModel> products = result.docs.map((doc) {
//         return ProductModel.fromMap(doc.data());
//       }).toList();
//       return right(products);
//     } on FirebaseException catch (e) {
//       return left(ServerFailure(e.message ?? "Firebase error"));
//     } catch (e) {
//       return left(ServerFailure("Unexpected error: $e"));
//     }
//   }
// }

abstract class IProductRepo {
  FutureResult<List<ProductModel>> fetchProduct();
  FutureResult<List<ProductModel>> addProduct(ProductModel productModel);
  FutureResult<List<ProductModel>> editProduct(ProductModel productModel);
  FutureResult<void> deleteProduct(String id);
  FutureResult<num> fetchTotalPrice();
  FutureResult<num> fetchAveragePrice();
  FutureResult<List<ProductModel>> fetchProductFilter({required DateTime startDate, required DateTime endDate});
}
