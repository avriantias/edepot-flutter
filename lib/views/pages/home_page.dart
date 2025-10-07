import 'dart:math';

import 'package:animated_snack_bar/animated_snack_bar.dart';
import 'package:edepot/blocs/cart/cart_bloc.dart';
import 'package:edepot/blocs/product/product_bloc.dart';
import 'package:edepot/blocs/transaction/transaction_bloc.dart';
import 'package:edepot/models/transaction_model.dart';
import 'package:edepot/services/storage_service.dart';
import 'package:edepot/shared/theme.dart';
import 'package:edepot/views/widget/product_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? user;
  bool isExpanded = false;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting("id_ID", null);
    _loadUser();
    context.read<ProductBloc>().add(FetchProducts());
    context.read<TransactionBloc>().add(FetchTransactions());
  }

  Future<void> _loadUser() async {
    final storage = StorageService();
    final userData = await storage.getUser();

    setState(() {
      user = userData;
    });
  }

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

  String formatDate(String createdAt) {
    final date = DateTime.parse(createdAt);
    return DateFormat("EEEE, dd MMMM yyyy", "id_ID").format(date);
  }

  Set<int> expandedItems = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 160,
              child: Stack(
                children: [
                  Container(
                    height: 130,
                    decoration: BoxDecoration(
                      color: blueColor,
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      right: 20,
                      left: 20,
                      top: 20,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hi, ${user?['name'] ?? '-'}',
                              style: whiteTextStyle.copyWith(
                                fontSize: 16,
                                fontWeight: bold,
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: whiteColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Pelanggan',
                                style: blueTextStyle.copyWith(
                                  fontWeight: bold,
                                  fontSize: 12,
                                ),
                              ),
                            )
                          ],
                        ),
                        BlocBuilder<TransactionBloc, TransactionState>(
                          builder: (context, state) {
                            return GestureDetector(
                              onTap: () {
                                if (state is TransactionLoaded &&
                                    state.transactions.isNotEmpty) {
                                  showNotificationDialog(
                                      context, state.transactions);
                                } else {
                                  showDialog(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('Notifikasi'),
                                      content:
                                          const Text('Belum ada notifikasi'),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          child: const Text('Tutup'),
                                        )
                                      ],
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: whiteColor,
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Icon(
                                  Icons.notifications,
                                  color: blueColor,
                                  size: 30,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      right: 20,
                      left: 20,
                      top: 105,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      height: 50,
                      decoration: BoxDecoration(
                        color: whiteColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: blueColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${user?['address'] ?? '-'}',
                              style: blackTextStyle.copyWith(
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
            Expanded(
                child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                right: 20,
                left: 20,
                top: 10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: whiteColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Produk',
                          style: blackTextStyle.copyWith(
                            fontSize: 14,
                            fontWeight: bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        BlocListener<CartBloc, CartState>(
                          listener: (context, state) {
                            if (state is CartFailure) {
                              AnimatedSnackBar.material(
                                state.message,
                                type: AnimatedSnackBarType.warning,
                              ).show(context);
                            }

                            if (state is CartSuccess) {
                              AnimatedSnackBar.material(
                                state.message,
                                type: AnimatedSnackBarType.success,
                              ).show(context);
                            }
                          },
                          child: BlocBuilder<ProductBloc, ProductState>(
                            builder: (context, state) {
                              if (state is ProductLoading) {
                                return Center(
                                  child: CircularProgressIndicator(
                                      color: blueColor),
                                );
                              }

                              if (state is ProductLoaded) {
                                final grouped = state.groupedProducts;

                                // Ambil lat/long user dari Map user
                                final userLat = double.tryParse(
                                        user?['lat'].toString() ?? '') ??
                                    0.0;
                                final userLong = double.tryParse(
                                        user?['long'].toString() ?? '') ??
                                    0.0;

                                // Urutkan entry berdasarkan jarak terdekat
                                final sortedEntries = grouped.entries.toList()
                                  ..sort((a, b) {
                                    final depotA = a.value.first.user;
                                    final depotB = b.value.first.user;

                                    final latA = depotA.lat ?? 0.0;
                                    final longA = depotA.long ?? 0.0;
                                    final latB = depotB.lat ?? 0.0;
                                    final longB = depotB.long ?? 0.0;

                                    final distanceA = _calculateDistance(
                                        userLat, userLong, latA, longA);
                                    final distanceB = _calculateDistance(
                                        userLat, userLong, latB, longB);

                                    return distanceA.compareTo(distanceB);
                                  });

                                return Column(
                                  children: sortedEntries.map((entry) {
                                    final depotUser = entry.value.first.user;
                                    final products = entry.value;

                                    // Hitung jarak depot
                                    final depotDistance = _calculateDistance(
                                      userLat,
                                      userLong,
                                      depotUser.lat ?? 0.0,
                                      depotUser.long ?? 0.0,
                                    );
                                    final formattedDistance =
                                        depotDistance.toStringAsFixed(1); // km

                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${depotUser.name} ($formattedDistance km dari tempat anda)',
                                          style: blackTextStyle.copyWith(
                                            fontSize: 12,
                                            fontWeight: bold,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          depotUser.address ??
                                              'Alamat tidak tersedia',
                                          style: blackTextStyle.copyWith(
                                              fontSize: 12),
                                        ),
                                        const SizedBox(height: 12),
                                        SizedBox(
                                          height: 140,
                                          child: ListView.builder(
                                            scrollDirection: Axis.horizontal,
                                            itemCount: products.length,
                                            itemBuilder: (context, index) {
                                              final product = products[index];
                                              final imagePath =
                                                  getImageByIndex(index);
                                              return ProductItem(
                                                product: product,
                                                iconPath: imagePath,
                                                title: product.name,
                                                subTitle:
                                                    'Rp. ${double.parse(product.price).toStringAsFixed(0)}',
                                              );
                                            },
                                          ),
                                        ),
                                        const SizedBox(
                                            height: 24), // jarak antar merchant
                                      ],
                                    );
                                  }).toList(),
                                );
                              }

                              return const SizedBox.shrink(); // Default kosong
                            },
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 30,
                  ),
                ],
              ),
            ))
          ],
        ),
      ),
    );
  }
}

void showNotificationDialog(
    BuildContext context, List<Transaction> transactions) {
  final latestNotifications = transactions.take(5).toList();

  String formatDate(String createdAt) {
    final date = DateTime.parse(createdAt);
    return DateFormat("EEEE, dd MMMM yyyy", "id_ID").format(date);
  }

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: lightBackgroundColor,
      title: Text(
        'Notifikasi Terbaru',
        style: blackTextStyle.copyWith(
          fontWeight: bold,
          fontSize: 14,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: latestNotifications.length,
          itemBuilder: (context, index) {
            final tx = latestNotifications[index];
            return Card(
              color: whiteColor,
              child: ListTile(
                leading: Icon(
                  Icons.notifications,
                  color: blueColor,
                ),
                title: Text(
                  'TRX #${tx.id} - ${tx.status}',
                  style: blackTextStyle.copyWith(
                    fontSize: 13,
                    fontWeight: bold,
                  ),
                ),
                subtitle: Text(
                  formatDate(tx.createdAt),
                  style: greyTextStyle.copyWith(
                    fontSize: 11,
                    fontWeight: bold,
                  ),
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Tutup',
            style: blueTextStyle.copyWith(fontWeight: bold),
          ),
        )
      ],
    ),
  );
}

double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  const earthRadius = 6371; // km
  final dLat = _degToRad(lat2 - lat1);
  final dLon = _degToRad(lon2 - lon1);

  final a = (sin(dLat / 2) * sin(dLat / 2)) +
      cos(_degToRad(lat1)) *
          cos(_degToRad(lat2)) *
          sin(dLon / 2) *
          sin(dLon / 2);

  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return earthRadius * c;
}

double _degToRad(double deg) => deg * (pi / 180);
