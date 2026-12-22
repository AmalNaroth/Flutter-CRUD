import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/product_form/product_form_bloc.dart';
import '../bloc/product_form/product_form_event.dart';
import '../bloc/product_form/product_form_state.dart';
import '../models/product.dart';

class ProductFormPage extends StatefulWidget {
  // If product is null -> Create mode
  // If product is given -> Edit mode
  final Product? product;

  const ProductFormPage({super.key, this.product});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();

  bool get isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    // Pre-fill fields when editing
    if (isEdit) {
      _titleController.text = widget.product!.title;
      _priceController.text = widget.product!.price.toString();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _save(BuildContext context) {
    final title = _titleController.text.trim();
    final price = double.tryParse(_priceController.text.trim()) ?? 0;

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    if (isEdit) {
      context.read<ProductFormBloc>().add(
        EditProduct(id: widget.product!.id, title: title, price: price),
      );
    } else {
      context.read<ProductFormBloc>().add(
        CreateProduct(title: title, price: price),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductFormBloc(),
      child: Scaffold(
        appBar: AppBar(title: Text(isEdit ? 'Edit Product' : 'Add Product')),
        body: BlocConsumer<ProductFormBloc, ProductFormState>(
          listener: (context, state) {
            if (state is ProductFormSuccess) {
              // Return the created/updated product back to ProductsPage
              Navigator.pop(context, state.product);
            }
            if (state is ProductFormError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is ProductFormLoading;

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Price',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : () => _save(context),
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(isEdit ? 'Update' : 'Create'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
