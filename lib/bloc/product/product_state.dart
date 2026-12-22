import '../../models/product.dart';

abstract class ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<Product> products;
  final bool hasMore;
  final bool isLoadingMore;

  ProductLoaded({
    required this.products,
    required this.hasMore,
    this.isLoadingMore = false,
  });
}
