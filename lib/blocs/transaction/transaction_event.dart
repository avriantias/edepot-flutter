part of 'transaction_bloc.dart';

abstract class TransactionEvent {}

class CheckoutTransaction extends TransactionEvent {
  final int shippingFee;
  CheckoutTransaction({required this.shippingFee});
}

class FetchTransactions extends TransactionEvent {}
