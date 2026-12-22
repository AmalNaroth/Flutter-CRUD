import '../../models/product.dart';

abstract class ProductEvent {}

// Call once at the start to load page 1
class LoadProducts extends ProductEvent {}

// Call when user scrolls to the bottom to load the next page
class LoadMoreProducts extends ProductEvent {}

// Call when user searches for products
class SearchProducts extends ProductEvent {
  final String query;
  SearchProducts(this.query);
}

// Add a newly created product to the list on screen
class AddLocalProduct extends ProductEvent {
  final Product product;
  AddLocalProduct(this.product);
}

// Update an edited product in the list on screen
class UpdateLocalProduct extends ProductEvent {
  final Product product;
  UpdateLocalProduct(this.product);
}
