part of 'cart_bloc.dart';

abstract class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartSuccess extends CartState {
  final String message;
  CartSuccess(this.message);
}

class CartFailure extends CartState {
  final String message;
  CartFailure(this.message);
}

class CartLoaded extends CartState {
  final List<CartModel> carts;

  CartLoaded(this.carts);
}
