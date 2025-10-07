part of 'my_product_bloc.dart';

abstract class MyProductState extends Equatable {
  const MyProductState();

  @override
  List<Object?> get props => [];
}

class MyProductInitial extends MyProductState {}

class MyProductLoading extends MyProductState {}

class MyProductLoaded extends MyProductState {
  final List<ProductModel> products;

  const MyProductLoaded(this.products);

  @override
  List<Object?> get props => [products];
}

class MyProductError extends MyProductState {
  final String message;

  const MyProductError(this.message);

  @override
  List<Object?> get props => [message];
}

class AddProductSuccess extends MyProductState {}

class AddProductFailure extends MyProductState {
  final String message;

  const AddProductFailure(this.message);
}

class EditProductSuccess extends MyProductState {}

class EditProductFailure extends MyProductState {
  final String message;

  const EditProductFailure(this.message);
}

class ProductDeleting extends MyProductState {}

class ProductDeleted extends MyProductState {}
