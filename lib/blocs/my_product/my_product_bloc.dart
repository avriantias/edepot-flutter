// ignore: depend_on_referenced_packages
import 'package:bloc/bloc.dart';
import 'package:edepot/models/product_model.dart';
import 'package:edepot/services/product_service.dart';
import 'package:equatable/equatable.dart';

part 'my_product_event.dart';
part 'my_product_state.dart';

class MyProductBloc extends Bloc<MyProductEvent, MyProductState> {
  final ProductService productService;

  MyProductBloc(this.productService) : super(MyProductInitial()) {
    on<FetchMyProductsEvent>((event, emit) async {
      emit(MyProductLoading());
      try {
        final products = await productService.fetchMyProducts();
        emit(MyProductLoaded(products));
      } catch (e) {
        emit(MyProductError(e.toString()));
      }
    });

    on<AddProductEvent>((event, emit) async {
      try {
        await productService.addProduct(event.name, event.price);
        emit(AddProductSuccess());
        add(FetchMyProductsEvent()); // auto refresh list
      } catch (e) {
        emit(AddProductFailure(e.toString()));
      }
    });

    on<EditProductEvent>((event, emit) async {
      emit(MyProductLoading());
      try {
        await productService.updateProduct(event.id, event.name, event.price);
        add(FetchMyProductsEvent()); // Refresh
        emit(EditProductSuccess());
      } catch (e) {
        emit(EditProductFailure(e.toString()));
      }
    });

    on<DeleteProductEvent>((event, emit) async {
      emit(ProductDeleting());
      try {
        await productService.deleteProduct(event.id);
        emit(ProductDeleted());

        // Refetch data setelah berhasil hapus
        final data = await productService.fetchMyProducts();
        emit(MyProductLoaded(data));
      } catch (e) {
        emit(MyProductError(e.toString()));
      }
    });
  }
}
