part of 'cart_bloc.dart';

abstract class CartEvent {}

class AddToCartEvent extends CartEvent {
  final int productId;
  final int quantity;
  final int merchantId;

  AddToCartEvent({
    required this.productId,
    required this.quantity,
    required this.merchantId,
  });
}

class GetCartEvent extends CartEvent {}

class DeleteCartEvent extends CartEvent {
  final int id;
  DeleteCartEvent(this.id);
}
