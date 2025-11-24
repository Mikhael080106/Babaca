import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/product_entity.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<ProductEntity>>> getApprovedProducts();
  Future<Either<Failure, List<ProductEntity>>> getProductsBySeller(String sellerId);
  Future<Either<Failure, List<ProductEntity>>> getPendingProducts();
  Future<Either<Failure, ProductEntity>> getProductById(String productId);
  Future<Either<Failure, String>> createProduct(ProductEntity product, File coverImage, File bookFile);
  Future<Either<Failure, void>> updateProductStatus(String productId, String status);
  Future<Either<Failure, void>> deleteProduct(String productId);
  Stream<List<ProductEntity>> getApprovedProductsStream();
}
