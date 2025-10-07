part of 'my_product_bloc.dart';

abstract class MyProductEvent extends Equatable {
  const MyProductEvent();

  @override
  List<Object> get props => [];
}

class FetchMyProductsEvent extends MyProductEvent {}

class AddProductEvent extends MyProductEvent {
  final String name;
  final int price;

  const AddProductEvent({required this.name, required this.price});
}

class EditProductEvent extends MyProductEvent {
  final int id;
  final String name;
  final int price;

  const EditProductEvent(
      {required this.id, required this.name, required this.price});
}

class DeleteProductEvent extends MyProductEvent {
  final int id;
  const DeleteProductEvent(this.id);
}
