import 'package:animated_snack_bar/animated_snack_bar.dart';
import 'package:edepot/blocs/my_product/my_product_bloc.dart';
import 'package:edepot/models/product_model.dart';
import 'package:edepot/shared/theme.dart';
import 'package:edepot/views/widget/form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProdukDepotPage extends StatefulWidget {
  const ProdukDepotPage({super.key});

  @override
  State<ProdukDepotPage> createState() => _ProdukDepotPageState();
}

class _ProdukDepotPageState extends State<ProdukDepotPage> {
  @override
  void initState() {
    super.initState();
    context.read<MyProductBloc>().add(FetchMyProductsEvent());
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

  List<Map<String, dynamic>> products = [];

  @override
  Widget build(BuildContext context) {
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
              'Informasi Produk',
              style: whiteTextStyle.copyWith(
                fontSize: 18,
                fontWeight: bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          BlocListener<MyProductBloc, MyProductState>(
            listener: (context, state) {
              if (state is AddProductFailure) {
                AnimatedSnackBar.material(
                  state.message,
                  type: AnimatedSnackBarType.error,
                ).show(context);
              } else if (state is AddProductSuccess) {
                AnimatedSnackBar.material(
                  'Produk Berhasil Ditambahkan!',
                  type: AnimatedSnackBarType.success,
                ).show(context);
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => showAddProductDialog(context),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: blueColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '+ Tambah Produk',
                      style: whiteTextStyle.copyWith(
                        fontWeight: bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          BlocListener<MyProductBloc, MyProductState>(
            listener: (context, state) {
              if (state is EditProductFailure) {
                AnimatedSnackBar.material(
                  state.message,
                  type: AnimatedSnackBarType.error,
                ).show(context);
              } else if (state is EditProductSuccess) {
                AnimatedSnackBar.material(
                  'Produk Berhasil Perbarui!',
                  type: AnimatedSnackBarType.success,
                ).show(context);
              } else if (state is ProductDeleted) {
                AnimatedSnackBar.material(
                  'Produk Berhasil Dihapus!',
                  type: AnimatedSnackBarType.success,
                ).show(context);
              }
            },
            child: BlocBuilder<MyProductBloc, MyProductState>(
              builder: (context, state) {
                if (state is MyProductLoading) {
                  return Center(
                      child: CircularProgressIndicator(
                    color: blueColor,
                  ));
                }

                if (state is MyProductLoaded) {
                  final produkList = state.products;

                  return Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: produkList.length,
                      itemBuilder: (context, index) {
                        final ProductModel item = produkList[index];
                        final imagePath = getImageByIndex(index);
                        return Card(
                          color: Colors.white,
                          child: ListTile(
                            leading: Image.asset(
                              imagePath, // pakai asset, fallback ke default
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            ),
                            title: Text(
                              item.name,
                              style: blackTextStyle.copyWith(
                                fontSize: 13,
                                fontWeight: bold,
                              ),
                            ),
                            subtitle: Text(
                              'Rp ${double.parse(item.price).toStringAsFixed(0)}',
                              style: blackTextStyle.copyWith(
                                fontSize: 12,
                              ),
                            ),
                            trailing: Wrap(
                              spacing: 8,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.orange),
                                  onPressed: () =>
                                      showEditProductDialog(context, item),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        backgroundColor: lightBackgroundColor,
                                        title: Text(
                                          'Konfirmasi',
                                          style: blackTextStyle.copyWith(
                                            fontSize: 16,
                                            fontWeight: bold,
                                          ),
                                        ),
                                        content: Text(
                                          'Apakah kamu yakin ingin menghapus produk ini?',
                                          style: blackTextStyle,
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(),
                                            child: Text(
                                              'Batal',
                                              style: blueTextStyle.copyWith(
                                                  fontWeight: bold),
                                            ),
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor: redColor),
                                            onPressed: () {
                                              Navigator.of(context)
                                                  .pop(); // tutup dialog
                                              context.read<MyProductBloc>().add(
                                                  DeleteProductEvent(item.id));
                                              context
                                                  .read<MyProductBloc>()
                                                  .add(FetchMyProductsEvent());
                                            },
                                            child: Text(
                                              'Hapus',
                                              style: whiteTextStyle.copyWith(
                                                fontWeight: bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }

                if (state is MyProductError) {
                  return Center(child: Text('Error: ${state.message}'));
                }

                return const SizedBox(); // state awal
              },
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showAddProductDialog(BuildContext context) async {
  final nameController = TextEditingController();
  final priceController = TextEditingController();

  await showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: lightBackgroundColor,
      contentPadding: EdgeInsets.zero,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: blueColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            width: double.infinity,
            child: Text(
              'Tambah Produk',
              style: whiteTextStyle.copyWith(
                fontWeight: bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                CustomFormField(
                  title: 'Nama Produk',
                  controller: nameController,
                ),
                const SizedBox(height: 12),
                CustomFormFieldNumber(
                  title: 'Harga Produk',
                  controller: priceController,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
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
            final name = nameController.text;
            final price = int.tryParse(priceController.text) ?? 0;

            if (name.isNotEmpty && price > 0) {
              context
                  .read<MyProductBloc>()
                  .add(AddProductEvent(name: name, price: price));
            }

            Navigator.pop(context);
            context.read<MyProductBloc>().add(FetchMyProductsEvent());
          },
          child: Text(
            'Simpan',
            style: blueTextStyle.copyWith(fontWeight: bold),
          ),
        ),
      ],
    ),
  );
}

Future<void> showEditProductDialog(
  BuildContext context,
  ProductModel product,
) async {
  final nameController = TextEditingController(text: product.name);
  final priceController = TextEditingController(
      text: double.parse(product.price).toStringAsFixed(0));

  await showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: lightBackgroundColor,
      contentPadding: EdgeInsets.zero,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: blueColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            width: double.infinity,
            child: Text(
              'Edit Produk',
              style: whiteTextStyle.copyWith(
                fontWeight: bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                CustomFormField(
                  title: 'Nama Produk',
                  controller: nameController,
                ),
                const SizedBox(height: 12),
                CustomFormFieldNumber(
                  title: 'Harga Produk',
                  controller: priceController,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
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
            final name = nameController.text;
            final price = int.tryParse(priceController.text) ?? 0;

            if (name.isNotEmpty && price > 0) {
              context.read<MyProductBloc>().add(EditProductEvent(
                    id: product.id,
                    name: name,
                    price: price,
                  ));
              Navigator.pop(context);
              context.read<MyProductBloc>().add(FetchMyProductsEvent());
            }
          },
          child: Text(
            'Simpan',
            style: blueTextStyle.copyWith(fontWeight: bold),
          ),
        ),
      ],
    ),
  );
}
