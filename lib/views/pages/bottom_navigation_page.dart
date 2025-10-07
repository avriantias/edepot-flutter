import 'package:edepot/shared/theme.dart';
import 'package:edepot/views/pages/home_page.dart';
import 'package:edepot/views/pages/keranjang_page.dart';
import 'package:edepot/views/pages/pesanan_user_page.dart';
import 'package:edepot/views/pages/profil_page.dart';
import 'package:flutter/material.dart';

class BottomNavigationPage extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final initialIndex;
  const BottomNavigationPage({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<BottomNavigationPage> createState() => _BottomNavigationPageState();
}

class _BottomNavigationPageState extends State<BottomNavigationPage> {
  late int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  final screen = [
    const HomePage(),
    const CartPage(),
    const PesananUserPage(),
    const ProfilPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void updateIndex(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: screen.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        elevation: 0,
        backgroundColor: whiteColor,
        selectedItemColor: blueColor,
        unselectedItemColor: greyColor,
        selectedLabelStyle: greyTextStyle.copyWith(
          fontSize: 12,
          fontWeight: regular,
        ),
        unselectedLabelStyle: greyTextStyle.copyWith(
          fontSize: 12,
          fontWeight: regular,
        ),
        landscapeLayout: BottomNavigationBarLandscapeLayout.spread,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: Icon(
              Icons.home_rounded,
              color: _selectedIndex == 0 ? blueColor : greyColor,
              size: 25,
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.shopping_cart,
              color: _selectedIndex == 1 ? blueColor : greyColor,
              size: 25,
            ),
            label: 'Keranjang',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.text_snippet_outlined,
              color: _selectedIndex == 2 ? blueColor : greyColor,
              size: 25,
            ),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.person,
              color: _selectedIndex == 3 ? blueColor : greyColor,
              size: 25,
            ),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
