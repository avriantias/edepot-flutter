// ignore: depend_on_referenced_packages
import 'package:bloc/bloc.dart';
import 'package:edepot/models/cart_model.dart';
import 'package:edepot/services/cart_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartService cartService;
  final _storage = const FlutterSecureStorage();

  int? _currentMerchantId;

  CartBloc(this.cartService) : super(CartInitial()) {
    on<AddToCartEvent>((event, emit) async {
      if (_currentMerchantId != null &&
          _currentMerchantId != event.merchantId) {
        emit(CartFailure(
            'Hanya bisa menambahkan produk dari 1 depot. Hapus cart lama dahulu.'));
        return;
      }

      emit(CartLoading());

      try {
        await cartService.addToCart(
          productId: event.productId,
          quantity: event.quantity,
        );

        _currentMerchantId ??= event.merchantId;

        emit(CartSuccess('Produk berhasil ditambahkan ke keranjang'));
      } catch (e) {
        emit(CartFailure(e.toString()));
      }
    });

    on<GetCartEvent>((event, emit) async {
      emit(CartLoading());
      try {
        final token = await _storage.read(key: 'token');
        if (token == null) {
          emit(CartFailure('Token tidak ditemukan.'));
          return;
        }
        final carts = await cartService.fetchCart(token: token);
        emit(CartLoaded(carts));
      } catch (e) {
        emit(CartFailure(e.toString()));
      }
    });

    on<DeleteCartEvent>((event, emit) async {
      emit(CartLoading());
      try {
        final token = await _storage.read(key: 'token');
        if (token == null) {
          emit(CartFailure('Token tidak ditemukan.'));
          return;
        }
        await cartService.deleteCart(event.id);
        final carts = await cartService.fetchCart(token: token);
        emit(CartLoaded(carts));
      } catch (e) {
        emit(CartFailure('Gagal menghapus item: ${e.toString()}'));
      }
    });
  }
}
