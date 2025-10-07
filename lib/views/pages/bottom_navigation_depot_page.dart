import 'package:edepot/shared/theme.dart';
import 'package:edepot/views/pages/home_depot_page.dart';
import 'package:edepot/views/pages/pesanan_page.dart';
import 'package:edepot/views/pages/produk_page.dart';
import 'package:edepot/views/pages/profil_depot_page.dart';
import 'package:flutter/material.dart';

class BottomNavigationDepotPage extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final initialIndex;
  const BottomNavigationDepotPage({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<BottomNavigationDepotPage> createState() =>
      _BottomNavigationDepotPageState();
}

class _BottomNavigationDepotPageState extends State<BottomNavigationDepotPage> {
  late int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  final screen = [
    const HomeDepotPage(),
    const ProdukDepotPage(),
    const PesananPage(),
    const ProfilDepotPage(),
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
              Icons.add_shopping_cart_rounded,
              color: _selectedIndex == 1 ? blueColor : greyColor,
              size: 25,
            ),
            label: 'Produk',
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
