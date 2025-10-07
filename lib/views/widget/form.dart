import 'package:edepot/shared/theme.dart';
import 'package:flutter/material.dart';

class CustomFormField extends StatelessWidget {
  final String title;
  final bool obscureText;
  final TextEditingController? controller;

  const CustomFormField({
    super.key,
    required this.title,
    this.obscureText = false,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
        child: Container(
      height: 40,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: greyOpBackgroundColor,
        border: Border.all(color: greyColor, width: 1),
      ),
      child: TextField(
        obscureText: obscureText,
        controller: controller,
        textInputAction: TextInputAction.next,
        autocorrect: false,
        style: blackTextStyle.copyWith(fontSize: 12),
        decoration: InputDecoration(
          border: InputBorder.none, // Menghapus border default TextField
          contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 9),
          hintText: title,
        ),
      ),
    ));
  }
}

class CustomFormFieldNumber extends StatelessWidget {
  final String title;
  final bool obscureText;
  final TextEditingController? controller;

  const CustomFormFieldNumber({
    super.key,
    required this.title,
    this.obscureText = false,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: 40,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: greyOpBackgroundColor,
          border: Border.all(color: greyColor, width: 1),
        ),
        child: TextField(
          keyboardType: TextInputType.number,
          obscureText: obscureText,
          controller: controller,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          style: blackTextStyle.copyWith(fontSize: 12),
          decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 9),
            hintText: title,
          ),
        ),
      ),
    );
  }
}
