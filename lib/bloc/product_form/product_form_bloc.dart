import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import '../../models/product.dart';
import 'product_form_event.dart';
import 'product_form_state.dart';

class ProductFormBloc extends Bloc<ProductFormEvent, ProductFormState> {
  ProductFormBloc() : super(ProductFormInitial()) {
    on<CreateProduct>(_createProduct);
    on<EditProduct>(_editProduct);
  }

  // CREATE -> POST https://dummyjson.com/products/add
  Future<void> _createProduct(
    CreateProduct event,
    Emitter<ProductFormState> emit,
  ) async {
    emit(ProductFormLoading());

    try {
      final url = Uri.parse('https://dummyjson.com/products/add');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': event.title,
          'price': event.price,
          'thumbnail': 'https://via.placeholder.com/100',
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        emit(ProductFormSuccess(Product.fromJson(data)));
      } else {
        emit(ProductFormError('Failed to create product'));
      }
    } catch (e) {
      emit(ProductFormError('Error: $e'));
    }
  }

  // EDIT -> PUT https://dummyjson.com/products/{id}
  Future<void> _editProduct(
    EditProduct event,
    Emitter<ProductFormState> emit,
  ) async {
    emit(ProductFormLoading());

    try {
      final url = Uri.parse('https://dummyjson.com/products/${event.id}');
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': event.title,
          'price': event.price,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        emit(ProductFormSuccess(Product.fromJson(data)));
      } else {
        emit(ProductFormError('Failed to update product'));
      }
    } catch (e) {
      emit(ProductFormError('Error: $e'));
    }
  }
}
