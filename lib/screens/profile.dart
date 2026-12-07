import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'auth.dart';
import 'home.dart';
import 'shell.dart';
import 'teacher.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: app,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            Center(child: Avatar(app.name.isNotEmpty ? app.name.substring(0, 1).toUpperCase() : 'А', const Color(0xFFFFD25E), size: 96)),
            const SizedBox(height: 12),
            Center(child: Text(app.name, style: kTitle)),
            const SizedBox(height: 4),
            Center(child: Text('${app.city} · ${app.email}', style: kMuted)),
            const SizedBox(height: 14),
            Center(
              child: SizedBox(
                height: 40,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () => go(context, const EditProfileScreen()),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Редактировать профиль'),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: _skills('Могу научить', app.canTeach)),
              const SizedBox(width: 8),
              Expanded(child: _skills('Хочу научиться', app.wantLearn)),
            ]),
            const SizedBox(height: 16),
            _row(context, Icons.emoji_events_outlined, 'Мой рейтинг', '${app.myRating.toString().replaceAll('.', ',')} ★', () => go(context, const LeaderboardScreen())),
            _row(context, Icons.calendar_month_outlined, 'Мои свободные дни', '${app.freeDays.length}', () => go(context, const FreeDaysScreen())),
            _row(context, Icons.notifications_none_rounded, 'Уведомления', '${app.notifications.length}', () {
              final shell = MainShell.of(context);
              go(context, NotificationsScreen(onOpen: (tab, sub) => shell?.open(tab, exchanges: sub)));
            }),
            _row(context, Icons.help_outline_rounded, 'Помощь', '', () => go(context, const HelpScreen())),
            const SizedBox(height: 8),
            CardBox(
              onTap: () => showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: Colors.white,
                  title: const Text('Выйти из аккаунта?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
                    TextButton(
                      style: TextButton.styleFrom(foregroundColor: AppColors.error),
                      onPressed: () => goRoot(context, const LoginScreen()),
                      child: const Text('Выйти'),
                    ),
                  ],
                ),
              ),
              child: const Row(children: [
                Icon(Icons.logout_rounded, color: AppColors.error),
                SizedBox(width: 12),
                Text('Выйти', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.error)),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _skills(String title, Set<String> s) {
    return CardBox(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: kSmall),
        const SizedBox(height: 4),
        Text(s.isEmpty ? '—' : s.join(', '), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text)),
      ]),
    );
  }

  Widget _row(BuildContext context, IconData icon, String title, String value, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CardBox(
        onTap: onTap,
        child: Row(children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.text))),
          if (value.isNotEmpty) Text(value, style: kMuted),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        ]),
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final nameC = TextEditingController(text: app.name);
  final cityC = TextEditingController(text: app.city);
  late Set<String> teach = {...app.canTeach};
  late Set<String> learn = {...app.wantLearn};

  Widget _pick(String title, Set<String> set) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: kH2),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final s in allSkills)
          AppChip(s, selected: set.contains(s), onTap: () => setState(() {
                if (set.contains(s)) {
                  set.remove(s);
                } else if (set.length < 3) {
                  set.add(s);
                } else {
                  toast(context, 'Можно выбрать до 3 навыков');
                }
              })),
      ]),
      const SizedBox(height: 20),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return ScreenPad(
      bottom: PrimaryButton('Сохранить', onPressed: () {
        app.saveProfile(newName: nameC.text, newCity: cityC.text);
        app.setSkills(teach: teach, learn: learn);
        Navigator.pop(context);
        toast(context, 'Профиль сохранён');
      }),
      children: [
        const BackRow(),
        const SizedBox(height: 8),
        const Text('Редактировать профиль', style: kTitle),
        const SizedBox(height: 20),
        AppInput(label: 'Имя', controller: nameC),
        const SizedBox(height: 16),
        AppInput(label: 'Город', controller: cityC),
        const SizedBox(height: 24),
        _pick('Могу научить', teach),
        _pick('Хочу научиться', learn),
      ],
    );
  }
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const top = [
      ('Тимур Б.', 'ТБ', 4.98, 31),
      ('Асель С.', 'АС', 4.95, 28),
      ('Лейла М.', 'ЛМ', 4.91, 24),
      ('Данияр К.', 'ДК', 4.88, 22),
      ('Алихан Т.', 'АТ', 4.85, 19),
    ];
    return ScreenPad(
      children: [
        const BackRow(),
        const SizedBox(height: 8),
        const Text('Рейтинг', style: kTitle),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(app.myRating.toString().replaceAll('.', ','), style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800)),
              const Text('Уровень: Наставник', style: TextStyle(color: Color(0xCCFFFFFF))),
            ]),
            const Spacer(),
            const Badge2('12-е место', bg: Colors.white),
          ]),
        ),
        const SizedBox(height: 20),
        const Text('Лучшие наставники месяца', style: kH2),
        const SizedBox(height: 10),
        for (var i = 0; i < top.length; i++) ...[
          CardBox(
            child: Row(children: [
              SizedBox(width: 28, child: Text('${i + 1}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primary))),
              Avatar(top[i].$2, const [Color(0xFFE6DCFF), Color(0xFFFFD25E), Color(0xFFFFD9CC), Color(0xFFBFE3DE), Color(0xFFD7E3FF)][i], size: 40),
              const SizedBox(width: 12),
              Expanded(child: Text(top[i].$1, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.text))),
              Text('${top[i].$4} уроков · ', style: kSmall),
              const Icon(Icons.star_rounded, color: AppColors.star, size: 16),
              Text(top[i].$3.toString().replaceAll('.', ','), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.text)),
            ]),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class FreeDaysScreen extends StatefulWidget {
  const FreeDaysScreen({super.key});
  @override
  State<FreeDaysScreen> createState() => _FreeDaysScreenState();
}

class _FreeDaysScreenState extends State<FreeDaysScreen> {
  late Set<int> days = {...app.freeDays};

  @override
  Widget build(BuildContext context) {
    return ScreenPad(
      bottom: PrimaryButton('Сохранить', onPressed: () {
        app.saveFreeDays(days);
        Navigator.pop(context);
        toast(context, 'Свободные дни сохранены');
      }),
      children: [
        const BackRow(),
        const SizedBox(height: 8),
        const Text('Мои свободные дни', style: kTitle),
        const SizedBox(height: 8),
        const Text('Отметьте дни, когда можете проводить или брать уроки', style: kMuted),
        const SizedBox(height: 16),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Ноябрь 2026', style: kH2),
            const SizedBox(height: 12),
            MonthGrid(
              isEnabled: (_) => true,
              isSelected: days.contains,
              isHighlighted: (_) => false,
              onTap: (d) => setState(() => days.contains(d) ? days.remove(d) : days.add(d)),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Text('Выбрано дней: ${days.length}', style: kSmall),
      ],
    );
  }
}
