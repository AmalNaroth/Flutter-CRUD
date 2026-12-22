import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/product/product_bloc.dart';
import '../bloc/product/product_event.dart';
import '../bloc/product/product_state.dart';
import '../models/product.dart';
import 'product_form_page.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    // Watch scrolling: when user is near the bottom, load more products
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100) {
        context.read<ProductBloc>().add(LoadMoreProducts());
      }
    });
  }

  // Wait 500ms after user stops typing before calling the API
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<ProductBloc>().add(SearchProducts(value));
    });
  }

  // Open form page for Create (product == null) or Edit (product != null)
  Future<void> _openForm({Product? product}) async {
    final result = await Navigator.push<Product>(
      context,
      MaterialPageRoute(builder: (_) => ProductFormPage(product: product)),
    );

    if (result == null || !mounted) return;

    if (product == null) {
      context.read<ProductBloc>().add(AddLocalProduct(result));
    } else {
      context.read<ProductBloc>().add(UpdateLocalProduct(result));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simple Pagination')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Search products...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) {
                // 1. Show loading spinner on first load / new search
                if (state is ProductLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                // 2. Show list when data is loaded
                if (state is ProductLoaded) {
                  if (state.products.isEmpty) {
                    return const Center(child: Text('No products found.'));
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    // +1 extra item at the bottom for spinner / button / done text
                    itemCount: state.products.length + 1,
                    itemBuilder: (context, index) {
                      // Bottom footer widget
                      if (index == state.products.length) {
                        if (state.isLoadingMore) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (state.hasMore) {
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: ElevatedButton(
                                onPressed: () {
                                  context.read<ProductBloc>().add(
                                    LoadMoreProducts(),
                                  );
                                },
                                child: const Text('Load More'),
                              ),
                            ),
                          );
                        }

                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: Text('All products loaded')),
                        );
                      }

                      // Product item
                      final product = state.products[index];
                      return ListTile(
                        leading: product.thumbnail.isNotEmpty
                            ? Image.network(
                                product.thumbnail,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    const Icon(Icons.image, size: 50),
                              )
                            : const Icon(Icons.image, size: 50),
                        title: Text('${product.id}. ${product.title}'),
                        subtitle: Text('\$${product.price}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _openForm(product: product),
                        ),
                      );
                    },
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}
