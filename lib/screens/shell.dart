import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'chats.dart';
import 'exchanges.dart';
import 'home.dart';
import 'profile.dart';

/// Главный экран с таббаром: Поиск · Обмены · Чаты · Профиль.
class MainShell extends StatefulWidget {
  final int initialTab;
  final int exchangesTab;
  const MainShell({super.key, this.initialTab = 0, this.exchangesTab = 0});

  static MainShellState? of(BuildContext context) => context.findAncestorStateOfType<MainShellState>();

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  late int tab = widget.initialTab;
  late int exchangesTab = widget.exchangesTab;

  void open(int t, {int? exchanges}) {
    setState(() {
      tab = t;
      if (exchanges != null) exchangesTab = exchanges;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: [
          const HomeScreen(),
          ExchangesScreen(key: ValueKey('ex$exchangesTab'), initialTab: exchangesTab),
          const ChatsScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final unread = app.chats.fold<int>(0, (s, c) => s + c.unread) + app.requests.length;
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 66,
                child: Row(
                  children: [
                    _item(0, Icons.search_rounded, 'Поиск'),
                    _item(1, Icons.swap_horiz_rounded, 'Обмены'),
                    _item(2, Icons.chat_bubble_outline_rounded, 'Чаты', badge: unread),
                    _item(3, Icons.person_outline_rounded, 'Профиль'),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _item(int i, IconData icon, String label, {int badge = 0}) {
    final active = tab == i;
    final color = active ? AppColors.primary : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => tab = i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: color, size: 25),
                if (badge > 0)
                  Positioned(
                    right: -8,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(8)),
                      child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
