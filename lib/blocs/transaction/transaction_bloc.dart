// ignore: depend_on_referenced_packages
import 'package:bloc/bloc.dart';
import 'package:edepot/models/transaction_model.dart';
import 'package:edepot/services/transaction_service.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionService service;

  TransactionBloc(this.service) : super(TransactionInitial()) {
    on<CheckoutTransaction>((event, emit) async {
      emit(TransactionLoading());
      try {
        final data = await service.checkout(event.shippingFee);
        emit(TransactionSuccess(data));
      } catch (e) {
        emit(TransactionFailure(e.toString()));
      }
    });

    on<FetchTransactions>((event, emit) async {
      emit(TransactionLoading());
      try {
        final transactions = await service.fetchTransactions();
        emit(TransactionLoaded(transactions));
      } catch (e) {
        emit(TransactionError(e.toString()));
      }
    });
  }
}
