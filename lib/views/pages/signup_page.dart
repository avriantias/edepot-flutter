import 'package:animated_snack_bar/animated_snack_bar.dart';
import 'package:edepot/blocs/auth/auth_bloc.dart';
import 'package:edepot/models/signup_form_model.dart';
import 'package:edepot/shared/theme.dart';
import 'package:edepot/views/widget/form.dart';
import 'package:edepot/views/widget/widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController alamatController = TextEditingController();
  final List<String> roles = ['user', 'merchant'];
  String? selectedRole;
  double? latitude;
  double? longitude;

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
                builder: (_) =>
                    const Center(child: CircularProgressIndicator()),
              );
            } else {
              Navigator.pop(context); // close dialog
              if (state is AuthRegisterSuccess) {
                AnimatedSnackBar.material(
                  'Register Berhasil! Silahkan Login!',
                  type: AnimatedSnackBarType.success,
                  duration: const Duration(seconds: 2),
                ).show(context);

                Future.delayed(const Duration(seconds: 1), () {
                  // ignore: use_build_context_synchronously
                  Navigator.pushReplacementNamed(context, '/signin');
                });
              } else if (state is AuthFailure) {
                AnimatedSnackBar.material(
                  state.error,
                  type: AnimatedSnackBarType.error,
                  duration: const Duration(seconds: 2),
                ).show(context);
              }
            }
          },
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(
                right: 20,
                left: 20,
                top: 70,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Text(
                            'Daftar',
                            textAlign: TextAlign.center,
                            style: blackTextStyle.copyWith(
                              fontSize: 28,
                              fontWeight: bold,
                            ),
                          ),
                          Text(
                            'Daftar sekarang dan rasakan\nkemudahan pesan air galon!',
                            textAlign: TextAlign.center,
                            style: greyTextStyle.copyWith(
                              fontSize: 16,
                              fontWeight: regular,
                            ),
                          ),
                          const SizedBox(height: 20),
                          CustomFormField(
                              title: 'Nama', controller: nameController),
                          const SizedBox(height: 20),
                          CustomFormField(
                              title: 'Email', controller: emailController),
                          const SizedBox(height: 20),
                          CustomFormFieldNumber(
                            title: 'Telepone',
                            controller: phoneController,
                          ),
                          const SizedBox(height: 20),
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
                              value: selectedRole,
                              hint: Text(
                                "Pilih Peran",
                                style: blackTextStyle.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                              dropdownColor: greyOpBackgroundColor,
                              style: blackTextStyle,
                              items: roles.map((String role) {
                                return DropdownMenuItem<String>(
                                  value: role,
                                  child: Text(role, style: blackTextStyle),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedRole = value;
                                });
                              },
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                contentPadding:
                                    EdgeInsets.fromLTRB(16, 0, 16, 9),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: CustomFormField(
                                  title: 'Alamat',
                                  controller: alamatController,
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              GestureDetector(
                                onTap: () async {
                                  final lokasi = await showMapDialog(context);
                                  if (lokasi != null) {
                                    setState(() {
                                      latitude = lokasi.latitude;
                                      longitude = lokasi.longitude;
                                    });
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: blueColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        'Pin ',
                                        style: whiteTextStyle.copyWith(
                                          fontWeight: bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Icon(
                                        Icons.location_on_outlined,
                                        color: whiteColor,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          CustomFormField(
                              title: 'Password',
                              controller: passwordController,
                              obscureText: true),
                          const SizedBox(height: 10),
                          Container(
                            alignment: Alignment.centerLeft,
                            child: Text('Password terdiri dari 8 karakter',
                                style: greyTextStyle.copyWith(
                                    fontSize: 12, fontWeight: regular)),
                          ),
                          const SizedBox(height: 20),
                          CustomFormField(
                              title: 'Confirmation Password',
                              controller: confirmPasswordController,
                              obscureText: true),
                          const SizedBox(height: 10),
                          Container(
                            alignment: Alignment.centerLeft,
                            child: Text('Password terdiri dari 8 karakter',
                                style: greyTextStyle.copyWith(
                                    fontSize: 12, fontWeight: regular)),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Dengan mendaftar, Anda menyetujui\nKetentuan Layanan dan Kebijakan Privasi.',
                            textAlign: TextAlign.center,
                            style: greyTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: regular,
                            ),
                          ),
                          const SizedBox(height: 20),
                          CustomFilledButton(
                            title: 'Daftar',
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                if (latitude == null || longitude == null) {
                                  AnimatedSnackBar.material(
                                    'Silakan pin lokasi terlebih dahulu.',
                                    type: AnimatedSnackBarType.warning,
                                  ).show(context);
                                  return;
                                }
                                final request = RegisterRequest(
                                  name: nameController.text,
                                  email: emailController.text,
                                  password: passwordController.text,
                                  passwordConfirmation:
                                      confirmPasswordController.text,
                                  phone: phoneController.text,
                                  address: alamatController.text,
                                  role: selectedRole.toString(),
                                  lat: latitude.toString(),
                                  long: longitude.toString(),
                                );
                                context
                                    .read<AuthBloc>()
                                    .add(RegisterEvent(request));
                              }
                            },
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Sudah punya akun? ',
                                style: greyTextStyle.copyWith(fontSize: 12),
                              ),
                              CustomTextButton(
                                title: 'Masuk',
                                onPressed: () {},
                                width: 50,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )),
    );
  }
}

Future<LatLng?> showMapDialog(BuildContext context) async {
  LatLng selectedLocation =
      const LatLng(-0.8834293399608059, 100.36374781901829); // default

  return await showDialog<LatLng>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(
          'Silahkan Pin Lokasi Anda',
          style: blackTextStyle.copyWith(
            fontSize: 14,
            fontWeight: bold,
          ),
        ),
        content: StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              width: double.maxFinite,
              height: 400,
              child: FlutterMap(
                options: MapOptions(
                  // ignore: deprecated_member_use
                  center: selectedLocation,
                  // ignore: deprecated_member_use
                  zoom: 13.0,
                  onTap: (tapPosition, latlng) {
                    setState(() {
                      selectedLocation = latlng;
                    });
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        "https://api.maptiler.com/maps/streets/{z}/{x}/{y}.png?key=03MKdAFok0fLIm3Ereiy",
                    userAgentPackageName: 'com.example.yourapp',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: selectedLocation,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_pin,
                          color: Colors.red,
                          size: 40,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.pop(context, selectedLocation);
              AnimatedSnackBar.material(
                'Lokasi Disimpan : $selectedLocation',
                type: AnimatedSnackBarType.success,
              ).show(context);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: blueColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Simpan Alamat',
                style: whiteTextStyle.copyWith(
                  fontWeight: bold,
                  fontSize: 12,
                ),
              ),
            ),
          )
        ],
      );
    },
  );
}
