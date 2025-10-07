import 'package:edepot/services/storage_service.dart';
import 'package:edepot/shared/theme.dart';
import 'package:edepot/views/widget/profile_menu.dart';
import 'package:flutter/material.dart';

class ProfilDepotPage extends StatefulWidget {
  const ProfilDepotPage({super.key});

  @override
  State<ProfilDepotPage> createState() => _ProfilDepotPageState();
}

class _ProfilDepotPageState extends State<ProfilDepotPage> {
  Map<String, dynamic>? user;
  Future<void> _loadUser() async {
    final storage = StorageService();
    final userData = await storage.getUser();

    setState(() {
      user = userData;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackgroundColor,
      appBar: AppBar(
        backgroundColor: lightBackgroundColor,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          'My Profile',
          style: blackTextStyle.copyWith(
            fontSize: 22,
            fontWeight: semibold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            decoration: BoxDecoration(
              color: whiteColor,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 1,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                const SizedBox(height: 16),
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage('assets/profile_picture.png'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${user?['name'] ?? '-'}',
                  style: blackTextStyle.copyWith(
                    fontSize: 20,
                    fontWeight: medium,
                  ),
                ),
                Text(
                  '${user?['email'] ?? '-'}',
                  style: blueTextStyle.copyWith(
                    fontSize: 14,
                    fontWeight: semibold,
                  ),
                ),
                const SizedBox(height: 40),
                ProfileMenu(
                  iconUrl: 'assets/ic_detail_profile.png',
                  title: 'Profile Settings',
                  onTap: () {},
                ),
                ProfileMenu(
                  iconUrl: 'assets/ic_keluar.png',
                  title: 'Keluar',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: lightBackgroundColor,
                        title: Text(
                          'Keluar',
                          style: blackTextStyle.copyWith(
                            fontSize: 16,
                            fontWeight: bold,
                          ),
                        ),
                        content: Text(
                          'Yakin ingin keluar?',
                          style: blackTextStyle,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Batal',
                              style: blackTextStyle,
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final storage = StorageService();
                              await storage.logout();
                              Navigator.pushNamedAndRemoveUntil(
                                  // ignore: use_build_context_synchronously
                                  context,
                                  '/signin',
                                  (route) => false);
                            },
                            child: Text(
                              'Logout',
                              style: blackTextStyle,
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
        ],
      ),
    );
  }
}
