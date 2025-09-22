import 'package:flutter/material.dart';
import '../discover/discover_screen.dart';
import '../chat/chat_list_screen.dart';
import '../profile/profile_screen.dart';
import '../listings/owner_listings_screen.dart';

class OwnerHomeScreen extends StatefulWidget {
  static const String routeName = '/owner/home';
  const OwnerHomeScreen({super.key});

  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  int _index = 0;

  PreferredSizeWidget? _buildAppBar(BuildContext context) {
    final Color primaryRed = Theme.of(context).colorScheme.primary;
    if (_index == 0) {
      return AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Icon(Icons.pets, color: primaryRed),
        ),
        title: const Align(
          alignment: Alignment.centerLeft,
          child: Text('Qodex Pet'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.mail_outline),
            tooltip: 'Mesajlar',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChatListScreen()),
              );
            },
          ),
        ],
      );
    }
    return AppBar(
      title: Text(_index == 1 ? 'İlanlarım' : 'Profil'),
    );
  }

  Widget _buildBody() {
    switch (_index) {
      case 0:
        return const DiscoverScreen();
      case 1:
        return const OwnerListingsScreen();
      case 2:
      default:
        return const ProfileScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Keşfet'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'İlanlarım'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}


