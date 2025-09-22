import 'package:flutter/material.dart';
import '../../main.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryRed = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Hesap Ayarları'),
            trailing: const Icon(Icons.chevron_right),
            leading: Icon(Icons.person, color: primaryRed),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Gizlilik'),
            trailing: const Icon(Icons.chevron_right),
            leading: Icon(Icons.lock, color: primaryRed),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Ödeme Yöntemleri'),
            trailing: const Icon(Icons.chevron_right),
            leading: Icon(Icons.credit_card, color: primaryRed),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const _PaymentMethodsScreen()),
              );
            },
          ),
          SwitchListTile(
            title: const Text('Karanlık Mod'),
            value: QodexPetApp.themeController.mode == ThemeMode.dark,
            onChanged: (v) => QodexPetApp.themeController.toggleDark(v),
            secondary: Icon(Icons.dark_mode, color: primaryRed),
          ),
          ListTile(
            leading: Icon(Icons.info_outline, color: primaryRed),
            title: const Text('Hakkında'),
            onTap: () {},
          )
        ],
      ),
    );
  }
}


class _PaymentMethodsScreen extends StatefulWidget {
  const _PaymentMethodsScreen();

  @override
  State<_PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<_PaymentMethodsScreen> {
  final List<Map<String, String>> _cards = [];

  final TextEditingController _holder = TextEditingController();
  final TextEditingController _number = TextEditingController();
  final TextEditingController _expiry = TextEditingController();

  @override
  void dispose() {
    _holder.dispose();
    _number.dispose();
    _expiry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Ödeme Yöntemleri')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) {
              return Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                  top: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: _holder, decoration: const InputDecoration(labelText: 'Kart Sahibi')),
                    const SizedBox(height: 8),
                    TextField(controller: _number, decoration: const InputDecoration(labelText: 'Kart Numarası')),
                    const SizedBox(height: 8),
                    TextField(controller: _expiry, decoration: const InputDecoration(labelText: 'SKT (AA/YY)')),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _cards.add({
                              'holder': _holder.text,
                              'number': _number.text,
                              'expiry': _expiry.text,
                            });
                          });
                          Navigator.pop(context);
                        },
                        child: const Text('Ekle'),
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
        itemCount: _cards.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final c = _cards[i];
          return ListTile(
            leading: Icon(Icons.credit_card, color: primary),
            title: Text(c['holder'] ?? ''),
            subtitle: Text('${c['number'] ?? ''}  •  ${c['expiry'] ?? ''}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => setState(() => _cards.removeAt(i)),
            ),
          );
        },
      ),
    );
  }
}


