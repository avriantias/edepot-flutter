import 'package:edepot/blocs/auth/auth_bloc.dart';
import 'package:edepot/blocs/cart/cart_bloc.dart';
import 'package:edepot/blocs/my_product/my_product_bloc.dart';
import 'package:edepot/blocs/product/product_bloc.dart';
import 'package:edepot/blocs/transaction/transaction_bloc.dart';
import 'package:edepot/blocs/transaction_depot/transaction_depot_bloc.dart';
import 'package:edepot/services/auth_service.dart';
import 'package:edepot/services/cart_service.dart';
import 'package:edepot/services/product_service.dart';
import 'package:edepot/services/transaction_depot_service.dart';
import 'package:edepot/services/transaction_service.dart';
import 'package:edepot/views/pages/bottom_navigation_depot_page.dart';
import 'package:edepot/views/pages/bottom_navigation_page.dart';
import 'package:edepot/views/pages/onboarding_page.dart';
import 'package:edepot/views/pages/signin_page.dart';
import 'package:edepot/views/pages/signup_page.dart';
import 'package:edepot/views/pages/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(AuthService())),
        BlocProvider<ProductBloc>(
            create: (context) => ProductBloc(ProductService())),
        BlocProvider(create: (_) => CartBloc(CartService())),
        BlocProvider(create: (_) => TransactionBloc(TransactionService())),
        BlocProvider<MyProductBloc>(
            create: (context) => MyProductBloc(ProductService())),
        BlocProvider(
            create: (_) => TransactionDepotBloc(TransactionDepotService())),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      routes: {
        '/': (context) => const SplashPage(),
        '/onboarding': (context) => const OnboardingPage(),
        '/signin': (context) => const SigninPage(),
        '/signup': (context) => const SignupPage(),
        '/bottomnavigation': (context) => const BottomNavigationPage(),
        '/bottomnavigationdepot': (context) =>
            const BottomNavigationDepotPage(),
        '/home': (_) =>
            const Scaffold(body: Center(child: Text("Fallback home")))
      },
    );
  }
}
