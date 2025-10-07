import 'package:animated_snack_bar/animated_snack_bar.dart';
import 'package:edepot/blocs/transaction_depot/transaction_depot_bloc.dart';
import 'package:edepot/services/transaction_depot_service.dart';
import 'package:edepot/models/transaction_depot_model.dart';
import 'package:edepot/shared/theme.dart';
import 'package:edepot/views/pages/sales_report_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

class PesananPage extends StatefulWidget {
  const PesananPage({super.key});

  @override
  State<PesananPage> createState() => _PesananPageState();
}

class _PesananPageState extends State<PesananPage>
    with SingleTickerProviderStateMixin {
  bool isExpanded = false;
  Set<int> expandedItems = {};
  late TabController _tabController;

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
  void initState() {
    super.initState();
    initializeDateFormatting("id_ID", null);
    context.read<TransactionDepotBloc>().add(FetchTransactionDepotEvent());
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackgroundColor,
      body: Column(
        children: [
          // Header Tetap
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
              'Detail Pesanan',
              style: whiteTextStyle.copyWith(
                fontSize: 18,
                fontWeight: bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Konten scrollable
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(15),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: whiteColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: blueColor,
                      dividerColor: whiteColor,
                      unselectedLabelColor: blackColor,
                      indicatorColor: blueColor,
                      tabs: [
                        Tab(
                          icon: const Icon(Icons.shopping_bag_outlined),
                          child: Text(
                            'Orderan',
                            style: blackTextStyle.copyWith(
                              fontSize: 12,
                              fontWeight: bold,
                            ),
                          ),
                        ),
                        Tab(
                          icon: const Icon(Icons.format_list_bulleted_outlined),
                          child: Text(
                            'History',
                            style: blackTextStyle.copyWith(
                              fontSize: 12,
                              fontWeight: bold,
                            ),
                          ),
                        ),
                        Tab(
                          icon: const Icon(Icons.assignment_outlined),
                          child: Text(
                            'Laporan',
                            style: blackTextStyle.copyWith(
                              fontSize: 12,
                              fontWeight: bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 5),
                        child:
                            TabBarView(controller: _tabController, children: [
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
                                                    showTrackingDialog(
                                                        context, transaction);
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
                                    final isExpanded =
                                        expandedItems.contains(tx.id);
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

                                          // Expanded content
                                          if (isExpanded) ...[
                                            const SizedBox(height: 10),
                                            Column(
                                              children: [
                                                const Divider(
                                                  height: 10,
                                                ),
                                                Column(
                                                  children: List.generate(
                                                      tx.transactionDetails
                                                          .length,
                                                      (productIndex) {
                                                    final detail =
                                                        tx.transactionDetails[
                                                            productIndex];
                                                    final imagePath =
                                                        getImageByIndex(
                                                            productIndex);
                                                    return Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 2),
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
                                                                fit: BoxFit
                                                                    .cover,
                                                              ),
                                                              const SizedBox(
                                                                  width: 8),
                                                              Text(
                                                                detail.product
                                                                    .name,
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
                                                                style:
                                                                    greyTextStyle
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
                                                  }).toList(),
                                                ),
                                                const Divider(
                                                  height: 10,
                                                ),
                                                _buildRowDetail('Total',
                                                    'Rp ${tx.totalPrice.toString()}',
                                                    isBold: true),
                                                const Divider(
                                                  height: 10,
                                                ),
                                                Column(
                                                  children: [
                                                    _buildRowDetail(
                                                        'Nama', tx.user.name),
                                                    _buildRowDetail('No Hp',
                                                        tx.user.phone!),
                                                    _buildRowDetail('Alamat',
                                                        tx.user.address),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                          ],

                                          // Detail Button
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  setState(() {
                                                    if (isExpanded) {
                                                      expandedItems
                                                          .remove(tx.id);
                                                    } else {
                                                      expandedItems.add(tx.id);
                                                    }
                                                  });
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
                          BlocBuilder<TransactionDepotBloc,
                              TransactionDepotState>(
                            builder: (context, state) {
                              if (state is TransactionDepotLoaded) {
                                return SalesReportTab(
                                    transactions: state.transactions);
                              }
                              if (state is TransactionDepotLoading) {
                                return const Center(
                                    child: CircularProgressIndicator());
                              }
                              return const Center(
                                  child: Text("Tidak ada data transaksi"));
                            },
                          ),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showTrackingDialog(
    BuildContext context, TransactionDepot transaction) async {
  final depotLat = transaction.transactionDetails.first.product.user?.lat;
  final depotLong = transaction.transactionDetails.first.product.user?.long;

  final customerLat = transaction.user.lat;
  final customerLong = transaction.user.long;

  LatLng depotLocation = LatLng(depotLat!, depotLong!);
  LatLng customerLocation = LatLng(customerLat!, customerLong!);
  List<LatLng> routePoints = [depotLocation, customerLocation];
  final List<String> statusOptions = ['processing', 'delivery', 'cancelled'];
  String? selectedStatus;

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
                              'TRX #${transaction.id}',
                              style: blackTextStyle.copyWith(
                                fontSize: 11,
                                fontWeight: bold,
                              ),
                            ),
                            Text(
                              formatDate(transaction.createdAt.toString()),
                              style: greyTextStyle.copyWith(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          transaction.status,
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
                        _buildRowDetail('Nama', transaction.user.name),
                        _buildRowDetail('No Hp', transaction.user.phone!),
                        _buildRowDetail('Alamat', transaction.user.address),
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
                        _buildStep(
                          'Sedang Disiapkan',
                          transaction.status == 'processing',
                        ),
                        _buildStep(
                          'Dalam Pengantaran',
                          transaction.status == 'delivery',
                        ),
                        _buildStep(
                          'Diterima',
                          transaction.status == 'completed',
                        ),
                        _buildStep(
                          'Ditolak',
                          transaction.status == 'cancelled',
                        ),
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
                    ...transaction.transactionDetails.map((detail) {
                      final product = detail.product;
                      final imagePath = getImageByIndex(product.id);

                      return ListTile(
                        leading: Image.asset(
                          imagePath,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                        title: Text(
                          product.name,
                          style: blackTextStyle.copyWith(
                            fontSize: 11,
                            fontWeight: bold,
                          ),
                        ),
                        subtitle: Text(
                          'x${detail.quantity}',
                          style: blackTextStyle.copyWith(
                            fontSize: 11,
                          ),
                        ),
                        trailing: Text(
                          'Rp ${detail.price}',
                          style: blackTextStyle.copyWith(
                            fontSize: 11,
                          ),
                        ),
                      );
                    }),

                    const Divider(),

                    _buildRowDetail('Subtotal',
                        'Rp ${transaction.totalPrice - transaction.shippingFee}'),
                    _buildRowDetail('Ongkir', 'Rp ${transaction.shippingFee}'),
                    _buildRowDetail(
                        'Kode Pembayaran Edupay', transaction.payment.code),
                    _buildRowDetail('Status Pembayaran',
                        transaction.payment.status.toUpperCase()),
                    const Divider(),
                    _buildRowDetail(
                        'Total', 'Rp ${transaction.totalPrice.toString()}',
                        isBold: true),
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
            onPressed: () async {
              if (selectedStatus == null) {
                AnimatedSnackBar.material(
                  'Silakan pilih status terlebih dahulu',
                  type: AnimatedSnackBarType.warning,
                ).show(context);
                return;
              }

              try {
                Navigator.pop(context); // Tutup dialog dulu

                await TransactionDepotService()
                    .updateTransactionStatus(transaction.id, selectedStatus!);

                // Panggil ulang fetch transaksi atau refresh state kalau pakai BLoC
                // ignore: use_build_context_synchronously
                context
                    .read<TransactionDepotBloc>()
                    .add(FetchTransactionDepotEvent());

                AnimatedSnackBar.material(
                  'Status pesanan berhasil diperbarui',
                  type: AnimatedSnackBarType.success,
                  // ignore: use_build_context_synchronously
                ).show(context);
              } catch (e) {
                AnimatedSnackBar.material(
                  'Gagal update status: ${e.toString()}',
                  type: AnimatedSnackBarType.error,
                  // ignore: use_build_context_synchronously
                ).show(context);
              }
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
