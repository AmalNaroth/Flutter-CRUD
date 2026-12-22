import '../../models/product.dart';

abstract class ProductFormState {}

class ProductFormInitial extends ProductFormState {}

class ProductFormLoading extends ProductFormState {}

class ProductFormSuccess extends ProductFormState {
  final Product product;

  ProductFormSuccess(this.product);
}

class ProductFormError extends ProductFormState {
  final String message;

  ProductFormError(this.message);
}
