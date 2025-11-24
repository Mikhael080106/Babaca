import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.title,
    required super.synopsis,
    required super.category,
    required super.origin,
    required super.price,
    required super.coverImage,
    required super.fileUrl,
    required super.sellerId,
    required super.sellerName,
    required super.rating,
    required super.totalRatings,
    required super.status,
    required super.createdAt,
    super.approvedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      title: json['title'] as String,
      synopsis: json['synopsis'] as String,
      category: json['category'] as String,
      origin: json['origin'] as String,
      price: (json['price'] as num).toDouble(),
      coverImage: json['coverImage'] as String,
      fileUrl: json['fileUrl'] as String,
      sellerId: json['sellerId'] as String,
      sellerName: json['sellerName'] as String,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: json['totalRatings'] as int? ?? 0,
      status: json['status'] as String,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      approvedAt: json['approvedAt'] != null 
          ? (json['approvedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'synopsis': synopsis,
      'category': category,
      'origin': origin,
      'price': price,
      'coverImage': coverImage,
      'fileUrl': fileUrl,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'rating': rating,
      'totalRatings': totalRatings,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
    };
  }

  factory ProductModel.fromEntity(ProductEntity entity) {
    return ProductModel(
      id: entity.id,
      title: entity.title,
      synopsis: entity.synopsis,
      category: entity.category,
      origin: entity.origin,
      price: entity.price,
      coverImage: entity.coverImage,
      fileUrl: entity.fileUrl,
      sellerId: entity.sellerId,
      sellerName: entity.sellerName,
      rating: entity.rating,
      totalRatings: entity.totalRatings,
      status: entity.status,
      createdAt: entity.createdAt,
      approvedAt: entity.approvedAt,
    );
  }
}
