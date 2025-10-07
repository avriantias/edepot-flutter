import 'dart:convert';

import 'package:animated_snack_bar/animated_snack_bar.dart';
import 'package:edepot/blocs/transaction_depot/transaction_depot_bloc.dart';
import 'package:edepot/models/transaction_depot_model.dart';
import 'package:edepot/services/storage_service.dart';
import 'package:edepot/shared/share_values.dart';
import 'package:edepot/shared/theme.dart';
import 'package:edepot/views/pages/bottom_navigation_depot_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

class HomeDepotPage extends StatefulWidget {
  const HomeDepotPage({super.key});

  @override
  State<HomeDepotPage> createState() => _HomeDepotPageState();
}

class _HomeDepotPageState extends State<HomeDepotPage> {
  Map<String, dynamic>? user;
  bool isExpanded = false;
  bool isOpen = true;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting("id_ID", null);
    _loadUser();
    context.read<TransactionDepotBloc>().add(FetchTransactionDepotEvent());
  }

  Future<void> _loadUser() async {
    final storage = StorageService();
    final userData = await storage.getUser();

    setState(() {
      user = userData;
      isOpen = user?['is_open'] == 1;
    });
  }

  Future<void> _updateIsOpen(bool value) async {
    final token = await StorageService().getToken(); // jika kamu simpan token
    final response = await http.put(
      Uri.parse('$baseUrl/merchant/toggle-open'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'is_open': value}),
    );

    if (response.statusCode == 200) {
      // update di local storage juga (opsional)
      final storage = StorageService();
      final user = await storage.getUser();
      user?['is_open'] = value ? 1 : 0;
      await storage.saveUser(jsonEncode(user));
    } else {
      AnimatedSnackBar.material(
        "Gagal Tutup",
        type: AnimatedSnackBarType.error,
        // ignore: use_build_context_synchronously
      ).show(context);
    }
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
                              height: 5,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  isOpen ? "Depot Buka" : "Depot Tutup",
                                  style: whiteTextStyle.copyWith(
                                    fontSize: 14,
                                    fontWeight: bold,
                                  ),
                                ),
                                Switch(
                                  activeColor: whiteColor,
                                  value: isOpen,
                                  onChanged: (value) {
                                    setState(() {
                                      isOpen = value;
                                    });
                                    _updateIsOpen(value); // panggil API
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        BlocBuilder<TransactionDepotBloc,
                            TransactionDepotState>(
                          builder: (context, state) {
                            return GestureDetector(
                              onTap: () {
                                if (state is TransactionDepotLoaded &&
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
                            'Orderan saat ini',
                            style: blackTextStyle.copyWith(
                              fontSize: 12,
                              fontWeight: bold,
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          BlocBuilder<TransactionDepotBloc,
                              TransactionDepotState>(
                            builder: (context, state) {
                              if (state is TransactionDepotLoading) {
                                return Center(
                                  child: CircularProgressIndicator(
                                    color: blueColor,
                                  ),
                                );
                              }

                              if (state is TransactionDepotLoaded) {
                                final transactions = state.transactions
                                    .where((tx) =>
                                        tx.status.toLowerCase() ==
                                            'processing' ||
                                        tx.status.toLowerCase() == 'delivery')
                                    .toList();

                                return Column(
                                  children: transactions.map((transaction) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8.0),
                                      child: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.grey.shade300),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Column(
                                          children: [
                                            // Header: No Transaksi & Waktu
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'TRX #${transaction.id}',
                                                      style: blackTextStyle
                                                          .copyWith(
                                                        fontSize: 11,
                                                        fontWeight: bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      formatDate(transaction
                                                          .createdAt
                                                          .toString()),
                                                      style: greyTextStyle
                                                          .copyWith(
                                                              fontSize: 11),
                                                    ),
                                                  ],
                                                ),
                                                Text(
                                                  transaction.status,
                                                  style:
                                                      blackTextStyle.copyWith(
                                                    fontSize: 11,
                                                    fontWeight: bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            // Produk
                                            Column(
                                              children: List.generate(
                                                  transaction.transactionDetails
                                                      .length, (productIndex) {
                                                final detail = transaction
                                                        .transactionDetails[
                                                    productIndex];
                                                final imagePath =
                                                    getImageByIndex(
                                                        productIndex);
                                                return Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 2),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Image.asset(
                                                            imagePath,
                                                            width: 40,
                                                            height: 40,
                                                            fit: BoxFit.cover,
                                                          ),
                                                          const SizedBox(
                                                              width: 8),
                                                          Text(
                                                            detail.product.name,
                                                            style:
                                                                blackTextStyle
                                                                    .copyWith(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  semibold,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .end,
                                                        children: [
                                                          Text(
                                                            'Rp ${detail.price}',
                                                            style:
                                                                blackTextStyle
                                                                    .copyWith(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  semibold,
                                                            ),
                                                          ),
                                                          Text(
                                                            'x${detail.quantity}',
                                                            style: greyTextStyle
                                                                .copyWith(
                                                              fontSize: 10,
                                                              fontWeight:
                                                                  semibold,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              }),
                                            ),

                                            const SizedBox(height: 10),
                                            // Tombol Detail
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                GestureDetector(
                                                  onTap: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            const BottomNavigationDepotPage(
                                                                initialIndex:
                                                                    2),
                                                      ),
                                                    );
                                                  },
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8,
                                                        vertical: 2),
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                        color: blueColor,
                                                        width: 1,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                    ),
                                                    child: Text(
                                                      'Detail',
                                                      style: blueTextStyle
                                                          .copyWith(
                                                        fontSize: 11,
                                                        fontWeight: bold,
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                );
                              }

                              if (state is TransactionDepotError) {
                                return Center(
                                    child: Text('Error: ${state.message}'));
                              }

                              return const SizedBox(); // State kosong/default
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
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
                            'Histori Orderan',
                            style: blackTextStyle.copyWith(
                              fontSize: 12,
                              fontWeight: bold,
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          BlocBuilder<TransactionDepotBloc,
                              TransactionDepotState>(
                            builder: (context, state) {
                              if (state is TransactionDepotLoading) {
                                return Center(
                                  child: CircularProgressIndicator(
                                    color: blueColor,
                                  ),
                                );
                              } else if (state is TransactionDepotLoaded) {
                                final sortedTransactions =
                                    List<TransactionDepot>.from(
                                        state.transactions)
                                      ..sort((a, b) =>
                                          b.createdAt.compareTo(a.createdAt));
                                return Column(
                                  children: List.generate(
                                      sortedTransactions.length, (index) {
                                    final tx = sortedTransactions[index];

                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 2),
                                      child: Column(
                                        children: [
                                          // Header Row
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'TRX #${tx.id}',
                                                    style:
                                                        blackTextStyle.copyWith(
                                                      fontSize: 11,
                                                      fontWeight: bold,
                                                    ),
                                                  ),
                                                  Text(
                                                    formatDate(tx.createdAt
                                                        .toString()),
                                                    style:
                                                        greyTextStyle.copyWith(
                                                      fontSize: 11,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Text(
                                                tx.status,
                                                style: blackTextStyle.copyWith(
                                                  fontSize: 11,
                                                  fontWeight: bold,
                                                ),
                                              ),
                                            ],
                                          ),

                                          // Detail Button
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          const BottomNavigationDepotPage(
                                                              initialIndex: 2),
                                                    ),
                                                  );
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8,
                                                      vertical: 2),
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: isExpanded
                                                          ? redColor
                                                          : blueColor,
                                                      width: 1,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: Text(
                                                    isExpanded
                                                        ? 'Tutup'
                                                        : 'Detail',
                                                    style:
                                                        blueTextStyle.copyWith(
                                                      fontSize: 11,
                                                      fontWeight: bold,
                                                      color: isExpanded
                                                          ? redColor
                                                          : blueColor,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                );
                              } else if (state is TransactionDepotError) {
                                return Center(
                                    child: Text('Error: ${state.message}'));
                              }
                              return const SizedBox();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showTrackingDialog(BuildContext context) async {
  LatLng depotLocation = const LatLng(-0.9471, 100.4172);
  LatLng customerLocation = const LatLng(-0.9505, 100.4202);
  List<LatLng> routePoints = [depotLocation, customerLocation];
  String? selectedStatus;
  List<String> statusOptions = [
    'Pesanan Diterima',
    'Sedang Disiapkan',
    'Dalam Pengantaran',
    'Sampai Tujuan',
    'Selesai'
  ];

  showDialog(
    context: context,
    builder: (_) {
      return AlertDialog(
        backgroundColor: lightBackgroundColor,
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: double.maxFinite,
          height: 600,
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: blueColor,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                width: double.infinity,
                child: Text(
                  'Lacak Pesanan',
                  style: whiteTextStyle.copyWith(
                    fontWeight: bold,
                    fontSize: 14,
                  ),
                ),
              ),

              // Isi
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Info Transaksi
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '#9080',
                              style: blackTextStyle.copyWith(
                                fontSize: 11,
                                fontWeight: bold,
                              ),
                            ),
                            Text(
                              '10/10/2024 09:30',
                              style: greyTextStyle.copyWith(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Berlangsung',
                          style: blackTextStyle.copyWith(
                            fontSize: 11,
                            fontWeight: bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Peta
                    SizedBox(
                      height: 150,
                      child: FlutterMap(
                        options: MapOptions(
                          // ignore: deprecated_member_use
                          center: depotLocation,
                          // ignore: deprecated_member_use
                          zoom: 15,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                "https://api.maptiler.com/maps/streets/{z}/{x}/{y}.png?key=03MKdAFok0fLIm3Ereiy",
                            userAgentPackageName: 'com.example.app',
                          ),
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: routePoints,
                                strokeWidth: 4.0,
                                color: Colors.blue,
                              )
                            ],
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: depotLocation,
                                width: 40,
                                height: 40,
                                child: const Icon(Icons.store,
                                    color: Colors.blue, size: 30),
                              ),
                              Marker(
                                point: customerLocation,
                                width: 40,
                                height: 40,
                                child: const Icon(Icons.home,
                                    color: Colors.green, size: 30),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Detail Pelanggan:',
                      style: blackTextStyle.copyWith(
                        fontSize: 12,
                        fontWeight: bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Column(
                      children: [
                        _buildRowDetail('Nama', 'Rahmad  Aulia'),
                        _buildRowDetail('No Hp', '082387444224'),
                        _buildRowDetail('Alamat',
                            'Jln. Dadok Raya No.7, Dadok Tunggul Hitam, Koto Tangah'),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Progress Status
                    Text(
                      'Status Pesanan:',
                      style: blackTextStyle.copyWith(
                        fontSize: 12,
                        fontWeight: bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Column(
                      children: [
                        _buildStep('Pesanan Diterima', true),
                        _buildStep('Sedang Disiapkan', true),
                        _buildStep('Dalam Pengantaran', false),
                      ],
                    ),

                    const SizedBox(height: 12),
                    Text(
                      'Update Status:',
                      style: blackTextStyle.copyWith(
                        fontSize: 12,
                        fontWeight: bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 40,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: greyOpBackgroundColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: greyColor,
                          width: 1,
                        ),
                      ),
                      child: DropdownButtonFormField<String>(
                        value: selectedStatus,
                        hint: Text(
                          "Update Pesanan",
                          style: blackTextStyle.copyWith(
                            fontSize: 11,
                            fontWeight: bold,
                          ),
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.fromLTRB(16, 0, 16, 9),
                        ),
                        dropdownColor: greyOpBackgroundColor,
                        style: blackTextStyle,
                        items: statusOptions.map((status) {
                          return DropdownMenuItem<String>(
                            value: status,
                            child: Text(
                              status,
                              style: blackTextStyle.copyWith(
                                fontSize: 12,
                                fontWeight: bold,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            selectedStatus = value;
                          }
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Produk:',
                      style: blackTextStyle.copyWith(
                        fontSize: 12,
                        fontWeight: bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      leading: Image.asset('assets/produk1.png',
                          width: 40, height: 40, fit: BoxFit.cover),
                      title: Text(
                        'Isi Ulang Galon',
                        style: blackTextStyle.copyWith(
                          fontSize: 11,
                          fontWeight: bold,
                        ),
                      ),
                      subtitle: Text(
                        'x1',
                        style: blackTextStyle.copyWith(
                          fontSize: 11,
                        ),
                      ),
                      trailing: Text(
                        'Rp 6000',
                        style: blackTextStyle.copyWith(
                          fontSize: 11,
                        ),
                      ),
                    ),
                    ListTile(
                      leading: Image.asset('assets/produk2.png',
                          width: 40, height: 40, fit: BoxFit.cover),
                      title: Text(
                        'Galon Baru',
                        style: blackTextStyle.copyWith(
                          fontSize: 11,
                          fontWeight: bold,
                        ),
                      ),
                      subtitle: Text(
                        'x1',
                        style: blackTextStyle.copyWith(
                          fontSize: 11,
                        ),
                      ),
                      trailing: Text(
                        'Rp 12000',
                        style: blackTextStyle.copyWith(
                          fontSize: 11,
                        ),
                      ),
                    ),

                    const Divider(),

                    _buildRowDetail('Subtotal', 'Rp 18000'),
                    _buildRowDetail('Ongkir', 'Rp 5000'),
                    _buildRowDetail('App Fee', 'Rp 2000'),
                    _buildRowDetail('Metode Pembayaran', 'Transfer'),
                    const Divider(),
                    _buildRowDetail('Total', 'Rp 25000', isBold: true),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: blueTextStyle.copyWith(fontWeight: bold),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // submit pesanan
            },
            child: Text(
              'Update',
              style: blueTextStyle.copyWith(fontWeight: bold),
            ),
          ),
        ],
      );
    },
  );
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
        const SizedBox(
          width: 30,
        ),
        Expanded(
          child: Text(
            value,
            style: blackTextStyle.copyWith(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 3,
            softWrap: true,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    ),
  );
}

Widget _buildStep(String title, bool isCompleted) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
        size: 18,
        color: isCompleted ? Colors.green : greyColor,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          title,
          style: blackTextStyle.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isCompleted ? blackColor : greyColor,
          ),
        ),
      ),
    ],
  );
}

void showNotificationDialog(
    BuildContext context, List<TransactionDepot> transactions) {
  final latestNotifications =
      transactions.take(5).toList(); // Ambil 5 notifikasi terbaru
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
                  formatDate(tx.createdAt.toString()),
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
