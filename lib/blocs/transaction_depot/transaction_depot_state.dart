part of 'transaction_depot_bloc.dart';

abstract class TransactionDepotState {}

class TransactionDepotInitial extends TransactionDepotState {}

class TransactionDepotLoading extends TransactionDepotState {}

class TransactionDepotLoaded extends TransactionDepotState {
  final List<TransactionDepot> transactions;

  TransactionDepotLoaded(this.transactions);
}

class TransactionDepotError extends TransactionDepotState {
  final String message;

  TransactionDepotError(this.message);
}
