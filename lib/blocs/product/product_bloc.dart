// ignore: depend_on_referenced_packages
import 'package:bloc/bloc.dart';
import 'package:edepot/models/product_model.dart';
import 'package:edepot/services/product_service.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductService productService;

  ProductBloc(this.productService) : super(ProductInitial()) {
    on<FetchProducts>((event, emit) async {
      emit(ProductLoading());
      try {
        final grouped = await productService.fetchProductsGroupedByUser();
        emit(ProductLoaded(grouped));
      } catch (e) {
        emit(ProductError(e.toString()));
      }
    });
  }
}
