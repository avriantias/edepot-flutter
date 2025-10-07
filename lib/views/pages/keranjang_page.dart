import 'dart:convert';
import 'dart:math';

import 'package:animated_snack_bar/animated_snack_bar.dart';
import 'package:edepot/blocs/cart/cart_bloc.dart';
import 'package:edepot/blocs/transaction/transaction_bloc.dart';
import 'package:edepot/models/cart_model.dart';
import 'package:edepot/models/product_model.dart';
import 'package:edepot/services/cart_service.dart';
import 'package:edepot/shared/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  String getImageByIndex(int index) {
    switch (index) {
      case 0:
        return 'assets/produk1.png';
      case 1:
        return 'assets/produk2.png';
      case 2:
        return 'assets/produk3.png';
      case 3:
        return 'assets/produk4.png';
      default:
        return 'assets/produk1.png'; // fallback image
    }
  }

  String? selectedDepot;
  String? selectedPaymentMethod;

  List<CartModel> cartItems = [];
  double subtotal = 0;
  double ongkir = 0; // contoh ongkir tetap

  double get total => subtotal + ongkir;

  final _storage = const FlutterSecureStorage();

  Future<void> loadCart() async {
    final token = await _storage.read(key: 'token');
    final items = await CartService().fetchCart(token: token!);
    setState(() {
      cartItems = items;
    });
    hitungSubtotal(); // setelah ambil cart

    await hitungOngkir();
  }

  void hitungSubtotal() {
    double tempSubtotal = 0;
    for (var item in cartItems) {
      final price = double.tryParse(item.price.toString()) ?? 0;
      tempSubtotal += price * item.quantity;
    }
    setState(() {
      subtotal = tempSubtotal;
    });
  }

  void tambahQuantity(int index) async {
    final token = await _storage.read(key: 'token');
    final newQty = cartItems[index].quantity + 1;

    try {
      await CartService().updateCartQuantity(
        cartId: cartItems[index].id,
        quantity: newQty,
        token: token!,
      );

      setState(() {
        cartItems[index].quantity = newQty;
      });

      hitungSubtotal();
    } catch (e) {
      AnimatedSnackBar.material(
        "Gagal update quantity: $e",
        type: AnimatedSnackBarType.error,
        // ignore: use_build_context_synchronously
      ).show(context);
    }
  }

  void kurangQuantity(int index) async {
    if (cartItems[index].quantity > 1) {
      final token = await _storage.read(key: 'token');
      final newQty = cartItems[index].quantity - 1;

      try {
        await CartService().updateCartQuantity(
          cartId: cartItems[index].id,
          quantity: newQty,
          token: token!,
        );

        setState(() {
          cartItems[index].quantity = newQty;
        });

        hitungSubtotal();
      } catch (e) {
        AnimatedSnackBar.material(
          "Gagal update quantity: $e",
          type: AnimatedSnackBarType.error,
          // ignore: use_build_context_synchronously
        ).show(context);
      }
    }
  }

  Future<void> hitungOngkir() async {
    final userData = await _storage.read(key: 'user');
    if (userData != null && cartItems.isNotEmpty) {
      final user = UserModel.fromJson(jsonDecode(userData));
      final depot = cartItems.first.product?.user;

      if (depot != null && user.lat != null && user.long != null) {
        final distance = calculateDistance(
          user.lat!,
          user.long!,
          depot.lat!,
          depot.long!,
        );

        final fee = calculateShippingFee(distance);
        setState(() {
          ongkir = fee.toDouble();
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    context.read<CartBloc>().add(GetCartEvent());
    loadCart();
  }

  @override
  Widget build(BuildContext context) {
    // LatLng center = depotList[0]['latlng'];

    return Scaffold(
      backgroundColor: lightBackgroundColor,
      body: Column(
        children: [
          // Custom AppBar
          Container(
            decoration: BoxDecoration(
              color: blueColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            padding:
                const EdgeInsets.only(top: 40, left: 16, right: 16, bottom: 16),
            width: double.infinity,
            child: Text(
              'Keranjang',
              style: whiteTextStyle.copyWith(
                fontSize: 18,
                fontWeight: bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 15),
                BlocBuilder<CartBloc, CartState>(
                  builder: (context, state) {
                    if (state is CartLoading) {
                      return Center(
                          child: CircularProgressIndicator(
                        color: blueColor,
                      ));
                    } else if (state is CartLoaded) {
                      final Map<int, CartModel> groupedItems = {};

                      for (var item in state.carts) {
                        if (groupedItems.containsKey(item.productId)) {
                          // Tambah quantity dari produk yang sama
                          groupedItems[item.productId] =
                              groupedItems[item.productId]!.copyWith(
                            quantity: groupedItems[item.productId]!.quantity +
                                item.quantity,
                            product: groupedItems[item.productId]!.product,
                          );
                        } else {
                          groupedItems[item.productId] = item;
                        }
                      }

                      final cartItems = groupedItems.values.toList();

                      if (cartItems.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: whiteColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Silahkan tambahkan produk terlebih dahulu!',
                            style: blackTextStyle.copyWith(
                              fontSize: 12,
                              fontWeight: bold,
                            ),
                          ),
                        );
                      }
                      return Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: whiteColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Produk dalam Keranjang:',
                                  style: blackTextStyle.copyWith(
                                    fontSize: 12,
                                    fontWeight: bold,
                                  ),
                                ),
                                ...cartItems.asMap().entries.map((entry) {
                                  int index = entry.key;
                                  var item = entry.value;
                                  final imagePath = getImageByIndex(index);
                                  // ignore: avoid_unnecessary_containers
                                  return Container(
                                    child: ListTile(
                                      leading: Image.asset(
                                        imagePath,
                                        height: 40,
                                        width: 40,
                                        fit: BoxFit.cover,
                                      ),
                                      title: Text(
                                        item.product?.name ??
                                            'Produk tidak tersedia',
                                        style: blackTextStyle.copyWith(
                                          fontSize: 11,
                                          fontWeight: bold,
                                        ),
                                      ),
                                      subtitle: Text(
                                        'Rp ${item.price.toStringAsFixed(0)}',
                                        style: blackTextStyle.copyWith(
                                          fontSize: 10,
                                          fontWeight: bold,
                                        ),
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            height: 30,
                                            decoration: BoxDecoration(
                                              color: oceanBlue,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const SizedBox(width: 3),
                                                GestureDetector(
                                                  onTap: () async {
                                                    kurangQuantity(index);
                                                    context
                                                        .read<CartBloc>()
                                                        .add(GetCartEvent());
                                                  },
                                                  child: Icon(Icons.remove,
                                                      size: 18,
                                                      color: blueColor),
                                                ),
                                                const SizedBox(width: 5),
                                                Text(
                                                  '${cartItems[index].quantity}',
                                                  style:
                                                      blackTextStyle.copyWith(
                                                    fontSize: 11,
                                                    fontWeight: bold,
                                                  ),
                                                ),
                                                const SizedBox(width: 5),
                                                GestureDetector(
                                                  onTap: () async {
                                                    tambahQuantity(
                                                        index); // atau langsung logic update quantity-mu
                                                    context
                                                        .read<CartBloc>()
                                                        .add(GetCartEvent());
                                                  },
                                                  child: Icon(Icons.add,
                                                      size: 18,
                                                      color: blueColor),
                                                ),
                                                const SizedBox(width: 3),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete,
                                                color: Colors.red),
                                            onPressed: () {
                                              context.read<CartBloc>().add(
                                                  DeleteCartEvent(item.id));
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(
                            height: 15,
                          ),
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: whiteColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Rincian Pesanan:',
                                  style: blackTextStyle.copyWith(
                                    fontSize: 12,
                                    fontWeight: bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildRowDetail('Subtotal',
                                    'Rp ${subtotal.toStringAsFixed(0)}'),
                                _buildRowDetail('Ongkir',
                                    'Rp ${ongkir.toStringAsFixed(0)}'),
                                const Divider(),
                                _buildRowDetail(
                                  'Total',
                                  'Rp ${(subtotal + ongkir).toStringAsFixed(0)}',
                                  isBold: true,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 15),
                        ],
                      );
                    } else if (state is CartFailure) {
                      return Text(
                        state.message,
                        style: const TextStyle(color: Colors.red),
                      );
                    }

                    return const SizedBox();
                  },
                ),
                const SizedBox(height: 20),
                BlocConsumer<TransactionBloc, TransactionState>(
                  listener: (context, state) {
                    if (state is TransactionSuccess) {
                      AnimatedSnackBar.material(
                        "Transaksi berhasil dibuat",
                        type: AnimatedSnackBarType.success,
                      ).show(context);
                      Navigator.pop(context);
                      context.read<CartBloc>().add(GetCartEvent());
                    } else if (state is TransactionFailure) {
                      AnimatedSnackBar.material(
                        "Gagal: ${state.error}",
                        type: AnimatedSnackBarType.error,
                      ).show(context);
                    }
                  },
                  builder: (context, state) {
                    if (state is TransactionLoading) {
                      return Container(
                        width: double.infinity,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: blueColor,
                        ),
                        child: const Center(
                          child: SizedBox(
                            width: 30,
                            height: 30,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                      );
                    }
                    return SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: TextButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              backgroundColor: lightBackgroundColor,
                              title: Text(
                                'Konfirmasi',
                                style: blackTextStyle,
                              ),
                              content: Text(
                                'Apakah Anda yakin ingin memesan?',
                                style: blackTextStyle,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(
                                    'Batal',
                                    style: blueTextStyle.copyWith(
                                        fontWeight: bold),
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    context.read<TransactionBloc>().add(
                                          CheckoutTransaction(
                                              shippingFee: ongkir.toInt()),
                                        );
                                  },
                                  child: Text(
                                    'Ya, Pesan',
                                    style: blueTextStyle.copyWith(
                                        fontWeight: bold),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: blueColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Pesan Sekarang',
                          style: whiteTextStyle.copyWith(
                            fontSize: 16,
                            fontWeight: bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371; // km
    double dLat = _degToRad(lat2 - lat1);
    double dLon = _degToRad(lon2 - lon1);
    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _degToRad(double deg) => deg * (pi / 180);

  int calculateShippingFee(double distance) {
    if (distance <= 1) return 1000;
    if (distance <= 2) return 2000;
    if (distance <= 5) return 5000;
    return 10000;
  }

  Widget _buildRowDetail(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: blackTextStyle.copyWith(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: blackTextStyle.copyWith(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
