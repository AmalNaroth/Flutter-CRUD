import 'package:flutter_test/flutter_test.dart';
import 'package:test_1/bloc/product/product_bloc.dart';
import 'package:test_1/bloc/product/product_state.dart';

void main() {
  test('ProductBloc starts in ProductLoading state', () {
    final bloc = ProductBloc();
    expect(bloc.state, isA<ProductLoading>());
    bloc.close();
  });
}
