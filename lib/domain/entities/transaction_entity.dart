import 'package:equatable/equatable.dart';

class TransactionEntity extends Equatable {
  final String id;
  final String buyerId;
  final String sellerId;
  final String productId;
  final double amount;
  final String status;
  final DateTime createdAt;

  const TransactionEntity({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.productId,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  @override
  List<Object> get props => [
        id,
        buyerId,
        sellerId,
        productId,
        amount,
        status,
        createdAt,
      ];
}
