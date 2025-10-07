// ignore: depend_on_referenced_packages
import 'package:bloc/bloc.dart';
import 'package:edepot/models/transaction_depot_model.dart';
import 'package:edepot/services/transaction_depot_service.dart';

part 'transaction_depot_event.dart';
part 'transaction_depot_state.dart';

class TransactionDepotBloc
    extends Bloc<TransactionDepotEvent, TransactionDepotState> {
  final TransactionDepotService service;

  TransactionDepotBloc(this.service) : super(TransactionDepotInitial()) {
    on<FetchTransactionDepotEvent>((event, emit) async {
      emit(TransactionDepotLoading());
      try {
        final transactions = await service.fetchTransactions();
        emit(TransactionDepotLoaded(transactions));
      } catch (e) {
        emit(TransactionDepotError(e.toString()));
      }
    });
  }
}
