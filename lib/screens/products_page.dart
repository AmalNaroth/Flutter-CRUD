import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final ScrollController _scrollController = ScrollController();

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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simple Pagination')),
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          // 1. Show loading spinner on first load
          if (state is ProductLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Show list when data is loaded
          if (state is ProductLoaded) {
            if (state.products.isEmpty) {
              return const Center(child: Text('No products loaded.'));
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
                            context.read<ProductBloc>().add(LoadMoreProducts());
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
                  leading: Image.network(
                    product.thumbnail,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                  title: Text('${product.id}. ${product.title}'),
                  subtitle: Text('\$${product.price}'),
                );
              },
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}
