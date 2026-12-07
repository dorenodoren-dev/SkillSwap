import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'onboarding.dart';
import 'shell.dart';
import 'teacher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final searchC = TextEditingController(text: app.query);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final results = app.results;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Text('Привет, ${app.name}', style: kMuted),
              const SizedBox(height: 6),
              const Text('Чему научимся\nсегодня?', style: kTitle),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: TextField(
                        controller: searchC,
                        onChanged: app.setQuery,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Найти навык…',
                          hintStyle: const TextStyle(color: AppColors.textSecondary),
                          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                          suffixIcon: app.query.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 20),
                                  onPressed: () {
                                    searchC.clear();
                                    app.setQuery('');
                                  }),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.zero,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _SquareIcon(
                    icon: Icons.notifications_none_rounded,
                    dot: app.notifications.isNotEmpty,
                    onTap: () {
                      final shell = MainShell.of(context);
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => NotificationsScreen(onOpen: (tab, sub) => shell?.open(tab, exchanges: sub)),
                      ));
                    },
                  ),
                  const SizedBox(width: 10),
                  _SquareIcon(
                    icon: Icons.tune_rounded,
                    dot: app.filtersChanged,
                    dotColor: AppColors.primary,
                    onTap: () => showFiltersSheet(context),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Segmented(
                items: const ['Хочу научиться', 'Могу научить'],
                index: app.learnMode ? 0 : 1,
                onChanged: (i) {
                  final learn = i == 0;
                  if (learn == app.learnMode) return;
                  Navigator.of(context).push(PageRouteBuilder(
                    transitionDuration: const Duration(milliseconds: 200),
                    pageBuilder: (_, __, ___) => LoadingScreen(learnMode: learn),
                    transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
                  ));
                },
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(app.learnMode ? 'Подходят вам' : 'Хотят научиться у вас', style: kH2),
                  const Spacer(),
                  Text('${results.length}', style: kSmall),
                ],
              ),
              const SizedBox(height: 10),
              if (results.isEmpty) _empty(context) else
                for (final t in results) ...[
                  _TeacherCard(t),
                  const SizedBox(height: 8),
                ],
            ],
          );
        },
      ),
    );
  }

  Widget _empty(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(color: AppColors.tealLight, shape: BoxShape.circle),
            child: const Icon(Icons.search_off_rounded, color: AppColors.primary, size: 40),
          ),
          const SizedBox(height: 16),
          const Text('Никого не нашли', style: kH2),
          const SizedBox(height: 6),
          const Text('Попробуйте другой навык или измените фильтры', style: kMuted, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          PrimaryButton('Сбросить фильтры', onPressed: () {
            searchC.clear();
            app.resetSearch();
          }),
          const SizedBox(height: 10),
          OutlineButtonX('Добавить навык в «Хочу научиться»', onPressed: () {
            final q = app.query.trim();
            if (q.isNotEmpty) app.setSkills(learn: {...app.wantLearn, q});
            toast(context, q.isEmpty ? 'Введите навык в поиск' : 'Добавили «$q» — сообщим, когда найдётся учитель');
          }),
        ],
      ),
    );
  }
}

class _SquareIcon extends StatelessWidget {
  final IconData icon;
  final bool dot;
  final Color dotColor;
  final VoidCallback onTap;
  const _SquareIcon({required this.icon, required this.onTap, this.dot = false, this.dotColor = AppColors.error});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            children: [
              Center(child: Icon(icon, color: AppColors.text, size: 23)),
              if (dot)
                Positioned(
                  right: 11,
                  top: 10,
                  child: Container(width: 9, height: 9, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeacherCard extends StatelessWidget {
  final Teacher t;
  const _TeacherCard(this.t);

  @override
  Widget build(BuildContext context) {
    final sub = app.learnMode
        ? 'Учит: ${t.teaches.join(', ')} · Хочет: ${t.wants.join(', ')}'
        : 'Хочет: ${t.wants.join(', ')} · Учит: ${t.teaches.join(', ')}';
    return CardBox(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TeacherProfileScreen(teacherId: t.id))),
      child: Row(
        children: [
          Avatar(t.initials, t.color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Flexible(child: Text(t.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text))),
                  const SizedBox(width: 6),
                  const Icon(Icons.star_rounded, size: 16, color: AppColors.star),
                  Text(t.rating.toStringAsFixed(1).replaceAll('.', ','), style: kSmall),
                ]),
                const SizedBox(height: 3),
                Text(sub, style: kSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                Text('${t.city} · ${[if (t.online) 'онлайн', if (t.offline) 'офлайн'].join(', ')}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Badge2('${t.match}%'),
        ],
      ),
    );
  }
}

/// Шторка фильтров. Главный экран остаётся на фоне под затемнением.
Future<void> showFiltersSheet(BuildContext context) {
  var c = app.filterCity, f = app.filterFormat, r = app.filterRating;
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    barrierColor: const Color(0x8C10201F),
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        Widget group(String title, List<String> opts, String value, ValueChanged<String> onPick) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final o in opts) AppChip(o, selected: o == value, onTap: () => setS(() => onPick(o))),
              ]),
              const SizedBox(height: 18),
            ],
          );
        }

        final count = app.teachers.where((t) {
          final saved = [app.filterCity, app.filterFormat, app.filterRating];
          app.filterCity = c;
          app.filterFormat = f;
          app.filterRating = r;
          final ok = app.matchesFilters(t);
          app.filterCity = saved[0];
          app.filterFormat = saved[1];
          app.filterRating = saved[2];
          return ok;
        }).length;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Фильтры', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.text)),
                const SizedBox(height: 16),
                group('Город', cityOptions, c, (v) => c = v),
                group('Формат', formatOptions, f, (v) => f = v),
                group('Рейтинг', ratingOptions, r, (v) => r = v),
                PrimaryButton(count == 0 ? 'Никого не найдено' : 'Показать результаты ($count)', onPressed: () {
                  app.applyFilters(c, f, r);
                  Navigator.pop(ctx);
                }),
                Center(
                  child: TextLink('Сбросить', color: AppColors.textSecondary, onTap: () => setS(() {
                    c = 'Алматы';
                    f = 'Любой';
                    r = 'От 4,5';
                  })),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class NotificationsScreen extends StatelessWidget {
  final void Function(int tab, int? sub)? onOpen;
  const NotificationsScreen({super.key, this.onOpen});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.swap_horiz_rounded, 'Тимур Б. предлагает обмен', 'Английский ⇄ шахматы · 2 мин назад'),
      (Icons.event_available_rounded, 'Урок гитары сегодня в 19:00', 'С Асель С. · через 3 часа'),
      (Icons.check_circle_outline_rounded, 'Асель С. подтвердила обмен', 'Гитара ⇄ английский · вчера'),
    ];
    return ScreenPad(
      children: [
        const BackRow(),
        const SizedBox(height: 8),
        const Text('Уведомления', style: kTitle),
        const SizedBox(height: 16),
        for (var i = 0; i < items.length; i++) ...[
          CardBox(
            onTap: () {
              Navigator.pop(context);
              if (i == 0) {
                onOpen?.call(2, null);
              } else if (i == 1) {
                onOpen?.call(1, 0);
              } else {
                onOpen?.call(1, 1);
              }
            },
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(color: AppColors.tealLight, shape: BoxShape.circle),
                child: Icon(items[i].$1, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(items[i].$2, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text)),
                  const SizedBox(height: 2),
                  Text(items[i].$3, style: kSmall),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
