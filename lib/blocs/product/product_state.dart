part of 'product_bloc.dart';

abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final Map<int, List<ProductModel>> groupedProducts;

  ProductLoaded(this.groupedProducts);
}

class ProductError extends ProductState {
  final String message;

  ProductError(this.message);
}
