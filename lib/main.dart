import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/product/product_bloc.dart';
import 'bloc/product/product_event.dart';
import 'screens/products_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: BlocProvider(
        create: (_) => ProductBloc()..add(LoadProducts()),
        child: const ProductsPage(),
      ),
    );
  }
}
