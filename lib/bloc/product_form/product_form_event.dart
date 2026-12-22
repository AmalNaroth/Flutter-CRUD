abstract class ProductFormEvent {}

// Call to create a new product (POST)
class CreateProduct extends ProductFormEvent {
  final String title;
  final double price;

  CreateProduct({required this.title, required this.price});
}

// Call to edit an existing product (PUT)
class EditProduct extends ProductFormEvent {
  final int id;
  final String title;
  final double price;

  EditProduct({required this.id, required this.title, required this.price});
}
