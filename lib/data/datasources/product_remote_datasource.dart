import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/firebase_constants.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getApprovedProducts();
  Future<List<ProductModel>> getProductsBySeller(String sellerId);
  Future<List<ProductModel>> getPendingProducts();
  Future<ProductModel> getProductById(String productId);
  Future<String> createProduct(ProductModel product, File coverImage, File bookFile);
  Future<void> updateProductStatus(String productId, String status);
  Future<void> deleteProduct(String productId);
  Stream<List<ProductModel>> getApprovedProductsStream();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  ProductRemoteDataSourceImpl({
    required this.firestore,
    required this.storage,
  });

  @override
  Future<List<ProductModel>> getApprovedProducts() async {
    final snapshot = await firestore
        .collection(FirebaseConstants.productsCollection)
        .where('status', isEqualTo: AppConstants.productStatusApproved)
        .get();

    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<List<ProductModel>> getProductsBySeller(String sellerId) async {
    final snapshot = await firestore
        .collection(FirebaseConstants.productsCollection)
        .where('sellerId', isEqualTo: sellerId)
        .get();

    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<List<ProductModel>> getPendingProducts() async {
    final snapshot = await firestore
        .collection(FirebaseConstants.productsCollection)
        .where('status', isEqualTo: AppConstants.productStatusPending)
        .get();

    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<ProductModel> getProductById(String productId) async {
    final doc = await firestore
        .collection(FirebaseConstants.productsCollection)
        .doc(productId)
        .get();

    if (!doc.exists) {
      throw Exception('Product not found');
    }

    return ProductModel.fromJson(doc.data()!);
  }

  @override
  Future<String> createProduct(
    ProductModel product,
    File coverImage,
    File bookFile,
  ) async {
    final docRef = firestore
        .collection(FirebaseConstants.productsCollection)
        .doc();

    final coverRef = storage.ref().child(
        '${FirebaseConstants.coversStoragePath}/${docRef.id}.jpg');
    final bookRef = storage.ref().child(
        '${FirebaseConstants.booksStoragePath}/${docRef.id}.pdf');

    await coverRef.putFile(coverImage);
    await bookRef.putFile(bookFile);

    final coverUrl = await coverRef.getDownloadURL();
    final bookUrl = await bookRef.getDownloadURL();

    final newProduct = ProductModel(
      id: docRef.id,
      title: product.title,
      synopsis: product.synopsis,
      category: product.category,
      origin: product.origin,
      price: product.price,
      coverImage: coverUrl,
      fileUrl: bookUrl,
      sellerId: product.sellerId,
      sellerName: product.sellerName,
      rating: 0.0,
      totalRatings: 0,
      status: AppConstants.productStatusPending,
      createdAt: DateTime.now(),
    );

    await docRef.set(newProduct.toJson());
    return docRef.id;
  }

  @override
  Future<void> updateProductStatus(String productId, String status) async {
    final Map<String, dynamic> updateData = {'status': status};
    
    if (status == AppConstants.productStatusApproved) {
      updateData['approvedAt'] = Timestamp.now();
    }

    await firestore
        .collection(FirebaseConstants.productsCollection)
        .doc(productId)
        .update(updateData);
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await firestore
        .collection(FirebaseConstants.productsCollection)
        .doc(productId)
        .delete();

    try {
      await storage.ref().child('${FirebaseConstants.coversStoragePath}/$productId.jpg').delete();
      await storage.ref().child('${FirebaseConstants.booksStoragePath}/$productId.pdf').delete();
    } catch (e) {
      // Ignore if files don't exist
    }
  }

  @override
  Stream<List<ProductModel>> getApprovedProductsStream() {
    return firestore
        .collection(FirebaseConstants.productsCollection)
        .where('status', isEqualTo: AppConstants.productStatusApproved)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromJson(doc.data()))
            .toList());
  }
}
