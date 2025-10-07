import 'package:edepot/blocs/cart/cart_bloc.dart';
import 'package:edepot/models/product_model.dart';
import 'package:edepot/shared/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductItem extends StatelessWidget {
  final String iconPath;
  final String title;
  final String subTitle;
  final ProductModel product;

  const ProductItem({
    super.key,
    required this.iconPath,
    required this.title,
    required this.subTitle,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      margin: const EdgeInsets.only(right: 17),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  blurRadius: 4,
                  color: Colors.grey.withOpacity(0.1),
                ),
              ],
            ),
            child: Image.asset(
              iconPath,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: blackTextStyle.copyWith(
              fontSize: 11,
              height: 1.2,
              fontWeight: bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            subTitle,
            textAlign: TextAlign.center,
            style: greyTextStyle.copyWith(
              fontSize: 10,
              height: 1.2,
              fontWeight: bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  backgroundColor: lightBackgroundColor,
                  title: Text(
                    'Konfirmasi',
                    style: blackTextStyle.copyWith(
                      fontSize: 16,
                      fontWeight: bold,
                    ),
                  ),
                  content: Text(
                    'Apakah Anda ingin menambahkan produk ke dalam keranjang?',
                    style: blackTextStyle,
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
                        context.read<CartBloc>().add(AddToCartEvent(
                              productId: product.id,
                              quantity: 1,
                              merchantId: product.user.id,
                            ));
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Ya, Tambahkan',
                        style: blueTextStyle.copyWith(fontWeight: bold),
                      ),
                    ),
                  ],
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                border: Border.all(
                  color: blueColor,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Pesan',
                style: blueTextStyle.copyWith(
                  fontSize: 11,
                  fontWeight: bold,
                  color: blueColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
