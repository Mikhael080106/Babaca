import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String id;
  final String title;
  final String synopsis;
  final String category;
  final String origin;
  final double price;
  final String coverImage;
  final String fileUrl;
  final String sellerId;
  final String sellerName;
  final double rating;
  final int totalRatings;
  final String status;
  final DateTime createdAt;
  final DateTime? approvedAt;

  const ProductEntity({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.category,
    required this.origin,
    required this.price,
    required this.coverImage,
    required this.fileUrl,
    required this.sellerId,
    required this.sellerName,
    required this.rating,
    required this.totalRatings,
    required this.status,
    required this.createdAt,
    this.approvedAt,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        synopsis,
        category,
        origin,
        price,
        coverImage,
        fileUrl,
        sellerId,
        sellerName,
        rating,
        totalRatings,
        status,
        createdAt,
        approvedAt,
      ];
}
