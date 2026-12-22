import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import '../../models/product.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final int limit = 20; // How many items per page
  int skip = 0; // How many items to skip
  String query = ''; // Current search text
  List<Product> products = []; // All loaded products
  bool hasMore = true; // Are there more pages?
  bool isLoading = false; // Stop duplicate API calls

  ProductBloc() : super(ProductLoading()) {
    on<LoadProducts>(_loadProducts);
    on<LoadMoreProducts>(_loadMoreProducts);
    on<SearchProducts>(_searchProducts);
    on<AddLocalProduct>(_addLocalProduct);
    on<UpdateLocalProduct>(_updateLocalProduct);
  }

  // Insert newly created product at top of list
  void _addLocalProduct(AddLocalProduct event, Emitter<ProductState> emit) {
    products.insert(0, event.product);
    emit(ProductLoaded(products: List.from(products), hasMore: hasMore));
  }

  // Replace edited product in list
  void _updateLocalProduct(
    UpdateLocalProduct event,
    Emitter<ProductState> emit,
  ) {
    final index = products.indexWhere((p) => p.id == event.product.id);
    if (index != -1) {
      products[index] = event.product;
      emit(ProductLoaded(products: List.from(products), hasMore: hasMore));
    }
  }

  // Load first page (skip = 0)
  Future<void> _loadProducts(
    LoadProducts event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());

    query = '';
    skip = 0;
    products = [];
    hasMore = true;

    await _fetchPage();
    emit(ProductLoaded(products: List.from(products), hasMore: hasMore));
  }

  // Search products (resets pagination back to skip = 0)
  Future<void> _searchProducts(
    SearchProducts event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());

    query = event.query.trim();
    skip = 0;
    products = [];
    hasMore = true;

    await _fetchPage();
    emit(ProductLoaded(products: List.from(products), hasMore: hasMore));
  }

  // Load next page (uses updated skip)
  Future<void> _loadMoreProducts(
    LoadMoreProducts event,
    Emitter<ProductState> emit,
  ) async {
    if (isLoading || !hasMore) return;

    // Show bottom spinner while fetching next page
    emit(
      ProductLoaded(
        products: List.from(products),
        hasMore: hasMore,
        isLoadingMore: true,
      ),
    );

    await _fetchPage();

    // Hide bottom spinner after fetch finishes
    emit(
      ProductLoaded(
        products: List.from(products),
        hasMore: hasMore,
        isLoadingMore: false,
      ),
    );
  }

  // Common function to call DummyJSON API
  Future<void> _fetchPage() async {
    isLoading = true;

    try {
      final url =
          query.isEmpty
              ? Uri.parse(
                'https://dummyjson.com/products?limit=$limit&skip=$skip',
              )
              : Uri.parse(
                'https://dummyjson.com/products/search?q=${Uri.encodeQueryComponent(query)}&limit=$limit&skip=$skip',
              );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List list = data['products'];
        final int total = data['total'];

        // Convert JSON list to Product list and add to our list
        final newProducts = list.map((e) => Product.fromJson(e)).toList();
        products.addAll(newProducts);

        // Update skip for the next page
        skip = products.length;

        // Check if more products are left
        hasMore = newProducts.isNotEmpty && products.length < total;
      } else {
        hasMore = false;
      }
    } catch (e) {
      debugPrint('API Error: $e');
      hasMore = false;
    } finally {
      isLoading = false;
    }
  }
}
