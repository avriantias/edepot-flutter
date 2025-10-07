import 'package:animated_snack_bar/animated_snack_bar.dart';
import 'package:edepot/blocs/auth/auth_bloc.dart';
import 'package:edepot/models/signin_form_model.dart';
import 'package:edepot/shared/theme.dart';
import 'package:edepot/views/widget/form.dart';
import 'package:edepot/views/widget/widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SigninPage extends StatefulWidget {
  const SigninPage({super.key});

  @override
  State<SigninPage> createState() => _SigninPageState();
}

class _SigninPageState extends State<SigninPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whiteColor,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthLoading) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => const Center(child: CircularProgressIndicator()),
            );
          } else {
            Navigator.pop(context); // Tutup dialog

            if (state is AuthSuccess) {
              AnimatedSnackBar.material(
                'Login berhasil sebagai ${state.role}',
                type: AnimatedSnackBarType.success,
              ).show(context);

              Future.delayed(const Duration(seconds: 2), () {
                if (state.role == 'user') {
                  // ignore: use_build_context_synchronously
                  Navigator.pushReplacementNamed(context, '/bottomnavigation');
                } else if (state.role == 'merchant') {
                  Navigator.pushReplacementNamed(
                      // ignore: use_build_context_synchronously
                      context,
                      '/bottomnavigationdepot');
                } else {
                  AnimatedSnackBar.material(
                    'Role Tidak Ditemukan!',
                    type: AnimatedSnackBarType.error,
                    // ignore: use_build_context_synchronously
                  ).show(context); // fallback
                }
              });
            }

            if (state is AuthFailure) {
              AnimatedSnackBar.material(
                state.error,
                type: AnimatedSnackBarType.error,
              ).show(context);
            }
          }
        },
        child: Padding(
          padding: const EdgeInsets.only(
            right: 20,
            left: 20,
            top: 100,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      Text(
                        'Masuk',
                        textAlign: TextAlign.center,
                        style: blackTextStyle.copyWith(
                          fontSize: 28,
                          fontWeight: bold,
                        ),
                      ),
                      Text(
                        'Selamat datang kembali!\nNikmati kemudahan pesan air',
                        textAlign: TextAlign.center,
                        style: greyTextStyle.copyWith(
                          fontSize: 16,
                          fontWeight: regular,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 60),
                CustomFormField(
                  title: 'Email',
                  controller: emailController,
                ),
                const SizedBox(height: 20),
                CustomFormField(
                  title: 'Password',
                  controller: passwordController,
                  obscureText: true,
                ),
                const SizedBox(height: 10),
                Container(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      // Aksi untuk lupa password (jika diperlukan)
                    },
                    child: Text(
                      'Lupa Password?',
                      style: skyBlueTextStyle.copyWith(
                        fontSize: 12,
                        fontWeight: medium,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                CustomFilledButton(
                  title: 'Masuk',
                  onPressed: () {
                    final request = LoginRequest(
                      email: emailController.text,
                      password: passwordController.text,
                    );
                    context.read<AuthBloc>().add(LoginEvent(request));
                  },
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Belum punya akun? ',
                      style: greyTextStyle.copyWith(
                        fontSize: 12,
                      ),
                    ),
                    CustomTextButton(
                      title: 'Daftar',
                      onPressed: () {
                        Navigator.pushNamed(context, '/signup');
                      },
                      width: 50,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
