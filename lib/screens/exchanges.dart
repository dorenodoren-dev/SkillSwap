import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'chats.dart';
import 'shell.dart';

class ExchangesScreen extends StatefulWidget {
  final int initialTab;
  const ExchangesScreen({super.key, this.initialTab = 0});
  @override
  State<ExchangesScreen> createState() => _ExchangesScreenState();
}

class _ExchangesScreenState extends State<ExchangesScreen> {
  late int tab = widget.initialTab;
  int? dayFilter;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: app,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Text('Обмены', style: kTitle),
            const SizedBox(height: 14),
            Segmented(items: const ['Расписание', 'Баланс'], index: tab, onChanged: (i) => setState(() => tab = i)),
            const SizedBox(height: 18),
            if (tab == 0) ..._schedule(context) else ..._balance(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _schedule(BuildContext context) {
    final days = {for (final l in app.lessons) l.day}.toList()..sort();
    final shown = app.lessons.where((l) => dayFilter == null || l.day == dayFilter).toList();
    return [
      SizedBox(
        height: 39,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            AppChip('Все', selected: dayFilter == null, onTap: () => setState(() => dayFilter = null)),
            for (final d in days) ...[
              const SizedBox(width: 8),
              AppChip(dayLabel(d), selected: dayFilter == d, onTap: () => setState(() => dayFilter = d)),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (shown.isEmpty)
        const Padding(
          padding: EdgeInsets.only(top: 40),
          child: Text('Уроков пока нет.\nНайдите партнёра на вкладке «Поиск».', style: kMuted, textAlign: TextAlign.center),
        ),
      for (final l in shown) ...[
        _LessonCard(lesson: l),
        const SizedBox(height: 10),
      ],
    ];
  }

  List<Widget> _balance(BuildContext context) {
    return [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(22)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Доступно для учёбы', style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 14)),
            const SizedBox(height: 6),
            Text('${app.balance} ${_plural(app.balance)}', style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('Проводите уроки — получайте сеансы', style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 13)),
          ],
        ),
      ),
      const SizedBox(height: 18),
      const Text('История', style: kH2),
      const SizedBox(height: 10),
      for (final h in app.history) ...[
        CardBox(
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: h.delta > 0 ? AppColors.tealLight : (h.delta < 0 ? AppColors.orangeLight : AppColors.bg),
                shape: BoxShape.circle,
              ),
              child: Icon(h.delta > 0 ? Icons.add_rounded : (h.delta < 0 ? Icons.remove_rounded : Icons.star_rounded),
                  color: h.delta > 0 ? AppColors.primary : AppColors.star),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(h.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text)),
                Text(h.subtitle, style: kSmall),
              ]),
            ),
            if (h.delta != 0)
              Text(h.delta > 0 ? '+${h.delta}' : '${h.delta}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: h.delta > 0 ? AppColors.primary : AppColors.textSecondary)),
          ]),
        ),
        const SizedBox(height: 8),
      ],
    ];
  }

  String _plural(int n) {
    final m10 = n % 10, m100 = n % 100;
    if (m10 == 1 && m100 != 11) return 'сеанс';
    if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'сеанса';
    return 'сеансов';
  }
}

class _LessonCard extends StatelessWidget {
  final Lesson lesson;
  const _LessonCard({required this.lesson});

  @override
  Widget build(BuildContext context) {
    final t = app.teacher(lesson.teacherId);
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Avatar(t.initials, t.color, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${lesson.skill} · ${t.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text)),
                Text('${dayLabel(lesson.day)} ноября, ${lesson.time}', style: kSmall),
              ]),
            ),
            Badge2(lesson.reviewed ? 'Оценён' : 'Подтверждён',
                bg: lesson.reviewed ? AppColors.bg : AppColors.tealLight, fg: lesson.reviewed ? AppColors.textSecondary : AppColors.primary),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: SizedBox(
                height: 40,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.primary, shape: const StadiumBorder()),
                  onPressed: lesson.reviewed
                      ? null
                      : () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReviewScreen(lesson: lesson))),
                  child: Text(lesson.reviewed ? 'Спасибо за оценку' : 'Урок прошёл — оценить'),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.outlined(
              tooltip: 'Написать',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(teacherId: t.id))),
              icon: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primary, size: 20),
            ),
            if (!lesson.reviewed)
              IconButton.outlined(
                tooltip: 'Отменить',
                onPressed: () => _confirmCancel(context),
                icon: const Icon(Icons.close_rounded, color: AppColors.error, size: 20),
              ),
          ]),
        ],
      ),
    );
  }

  void _confirmCancel(BuildContext context) {
    final t = app.teacher(lesson.teacherId);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Отменить урок?'),
        content: Text('${lesson.skill} с ${t.name}, ${dayLabel(lesson.day)}. Сеанс вернётся на баланс.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Оставить обмен')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(ctx);
              app.cancelLesson(lesson);
              toast(context, 'Урок отменён, сеанс вернулся');
            },
            child: const Text('Да, отменить'),
          ),
        ],
      ),
    );
  }
}

/// Оценка урока: звёзды → варианты → зелёная кнопка «Отправить оценку».
class ReviewScreen extends StatefulWidget {
  final Lesson lesson;
  const ReviewScreen({super.key, required this.lesson});
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int stars = 0;
  final tags = <String>{};

  List<String> get options => stars == 1 ? negativeTags : positiveTags;

  void _setStars(int s) {
    setState(() {
      final wasNegative = stars == 1, isNegative = s == 1;
      if (wasNegative != isNegative) tags.clear();
      stars = s;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = app.teacher(widget.lesson.teacherId);
    final canSend = stars > 0 && tags.isNotEmpty;
    return ScreenPad(
      bottom: PrimaryButton('Отправить оценку', onPressed: canSend
          ? () {
              app.submitReview(widget.lesson, stars, tags);
              goRoot(context, const MainShell(initialTab: 1, exchangesTab: 1));
              toast(context, 'Спасибо! Оценка $stars★ отправлена');
            }
          : null),
      children: [
        const BackRow(),
        const SizedBox(height: 12),
        Text('Как прошёл урок с\n${t.firstName == 'Асель' ? 'Асель' : t.firstName}?', style: kTitle, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('${widget.lesson.skill} · ${dayLabel(widget.lesson.day).split(' ').first} ${widget.lesson.time}', style: kMuted, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 1; i <= 5; i++)
              GestureDetector(
                onTap: () => _setStars(i),
                child: AnimatedScale(
                  scale: i <= stars ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 150),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(Icons.star_rounded, size: 44, color: i <= stars ? AppColors.star : AppColors.starEmpty),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          stars == 0 ? 'Нажмите на звезду' : const ['', 'Плохо', 'Так себе', 'Нормально', 'Хорошо', 'Отлично!'][stars],
          style: kSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        AnimatedOpacity(
          opacity: stars == 0 ? 0.45 : 1,
          duration: const Duration(milliseconds: 200),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in options)
                AppChip(o, selected: tags.contains(o), onTap: stars == 0
                    ? () => toast(context, 'Сначала поставьте оценку звёздами')
                    : () => setState(() => tags.contains(o) ? tags.remove(o) : tags.add(o))),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(18)),
          child: const Text(
            '5 звёзд = +1 бонусный сеанс учителю. При оценке 1–2 звезды баланс не начисляется, урок проверит модератор.',
            style: TextStyle(fontSize: 14, color: AppColors.text, height: 1.35),
          ),
        ),
        if (stars > 0 && tags.isEmpty) ...[
          const SizedBox(height: 12),
          const Text('Выберите хотя бы один вариант, чтобы отправить оценку', style: kSmall, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}
