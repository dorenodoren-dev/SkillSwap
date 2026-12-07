import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'chats.dart';
import 'shell.dart';

class TeacherProfileScreen extends StatelessWidget {
  final String teacherId;
  const TeacherProfileScreen({super.key, required this.teacherId});

  @override
  Widget build(BuildContext context) {
    final t = app.teacher(teacherId);
    return ScreenPad(
      bottom: Column(children: [
        PrimaryButton('Предложить обмен', onPressed: () {
          if (app.balance <= 0) {
            go(context, const NotEnoughSessionsScreen());
          } else {
            go(context, ExchangeChatScreen(teacherId: t.id));
          }
        }),
        TextLink('Написать сообщение', onTap: () => go(context, ChatScreen(teacherId: t.id))),
      ]),
      children: [
        const BackRow(),
        const SizedBox(height: 12),
        Center(child: Avatar(t.initials, t.color, size: 96)),
        const SizedBox(height: 14),
        Center(child: Text(t.name, style: kTitle)),
        const SizedBox(height: 6),
        Center(child: Text('${t.city} · на связи ${[if (t.online) 'онлайн', if (t.offline) 'офлайн'].join(' и ')}', style: kMuted)),
        const SizedBox(height: 16),
        Row(
          children: [
            _stat(t.rating.toStringAsFixed(1).replaceAll('.', ','), 'рейтинг', Icons.star_rounded, AppColors.star),
            const SizedBox(width: 8),
            _stat('${t.match}%', 'совпадение', Icons.bolt_rounded, AppColors.primary),
            const SizedBox(width: 8),
            _stat('${12 + t.match % 9}', 'уроков', Icons.school_outlined, AppColors.primary),
          ],
        ),
        const SizedBox(height: 20),
        const Text('Может научить', style: kH2),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final s in t.teaches) AppChip(s, selected: true)]),
        const SizedBox(height: 18),
        const Text('Хочет научиться', style: kH2),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in t.wants) AppChip(s, selected: app.canTeach.contains(s)),
        ]),
        if (t.wants.any(app.canTeach.contains)) ...[
          const SizedBox(height: 8),
          const Text('Зелёным отмечено то, чему можете научить вы', style: kSmall),
        ],
        const SizedBox(height: 18),
        const Text('О себе', style: kH2),
        const SizedBox(height: 8),
        Text(t.about, style: kBody),
      ],
    );
  }

  Widget _stat(String v, String l, IconData icon, Color c) {
    return Expanded(
      child: CardBox(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: c, size: 18),
            const SizedBox(width: 4),
            Text(v, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.text)),
          ]),
          const SizedBox(height: 2),
          Text(l, style: kSmall),
        ]),
      ),
    );
  }
}

/// Чат-предложение обмена с выбором дня в календаре.
class ExchangeChatScreen extends StatefulWidget {
  final String teacherId;
  const ExchangeChatScreen({super.key, required this.teacherId});
  @override
  State<ExchangeChatScreen> createState() => _ExchangeChatScreenState();
}

class _ExchangeChatScreenState extends State<ExchangeChatScreen> {
  static const available = {13, 17, 19, 24};
  int? day;

  @override
  Widget build(BuildContext context) {
    final t = app.teacher(widget.teacherId);
    final mySkill = app.canTeach.isNotEmpty ? app.canTeach.first.toLowerCase() : 'ваш навык';
    return ScreenPad(
      bottom: PrimaryButton(day == null ? 'Выберите день' : 'Подтвердить обмен · ${dayLabel(day!)}', onPressed: day == null
          ? null
          : () {
              final l = app.bookLesson(t.id, day!);
              Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ExchangeConfirmedScreen(lesson: l)));
            }),
      children: [
        const BackRow(),
        const SizedBox(height: 8),
        Row(children: [
          Avatar(t.initials, t.color, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.name, style: kH2),
              Text('Обмен: $mySkill ⇄ ${t.teaches.first.toLowerCase()}', style: kSmall),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        _bubble('Привет! Давай по часу: я тебе ${t.teaches.first.toLowerCase()}, ты мне $mySkill. Выбери удобный день 🙂', false),
        if (day != null) _bubble('Давай ${dayLabel(day!)} в 19:00!', true),
        const SizedBox(height: 12),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ноябрь 2026', style: kH2),
              const SizedBox(height: 4),
              const Text('Зелёной рамкой — свободные дни партнёра', style: kSmall),
              const SizedBox(height: 12),
              MonthGrid(
                isEnabled: available.contains,
                isSelected: (d) => d == day,
                isHighlighted: available.contains,
                onTap: (d) => setState(() => day = d),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bubble(String text, bool mine) {
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: const BoxConstraints(maxWidth: 290),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(text, style: TextStyle(fontSize: 15, color: mine ? Colors.white : AppColors.text, height: 1.3)),
      ),
    );
  }
}

/// Календарь ноября 2026 (1 ноября — воскресенье).
class MonthGrid extends StatelessWidget {
  final bool Function(int) isEnabled;
  final bool Function(int) isSelected;
  final bool Function(int) isHighlighted;
  final ValueChanged<int> onTap;
  const MonthGrid({super.key, required this.isEnabled, required this.isSelected, required this.isHighlighted, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const offset = 6; // пустые клетки до 1 числа (Пн..Сб)
    const days = 30;
    final cells = <Widget>[
      for (final w in weekDaysShort) Center(child: Text(w, style: kSmall)),
      for (var i = 0; i < offset; i++) const SizedBox(),
      for (var d = 1; d <= days; d++) _cell(d),
    ];
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      children: cells,
    );
  }

  Widget _cell(int d) {
    final en = isEnabled(d), sel = isSelected(d), hi = isHighlighted(d);
    return Material(
      color: sel ? AppColors.primary : Colors.transparent,
      shape: CircleBorder(side: BorderSide(color: sel || hi ? AppColors.primary : Colors.transparent, width: 1.5)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: en ? () => onTap(d) : null,
        child: Center(
          child: Text('$d',
              style: TextStyle(
                fontSize: 15,
                fontWeight: sel || hi ? FontWeight.w700 : FontWeight.w400,
                color: sel ? Colors.white : (en ? AppColors.text : AppColors.starEmpty),
              )),
        ),
      ),
    );
  }
}

class ExchangeConfirmedScreen extends StatelessWidget {
  final Lesson lesson;
  const ExchangeConfirmedScreen({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final t = app.teacher(lesson.teacherId);
    return ScreenPad(
      bottom: Column(children: [
        PrimaryButton('Открыть расписание', onPressed: () => goRoot(context, const MainShell(initialTab: 1))),
        const SizedBox(height: 10),
        OutlineButtonX('Написать ${t.firstName == 'Асель' ? 'Асели' : t.firstName}', onPressed: () {
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ChatScreen(teacherId: t.id)));
        }),
      ]),
      children: [
        const SizedBox(height: 100),
        Center(
          child: Container(
            width: 104,
            height: 104,
            decoration: const BoxDecoration(color: AppColors.tealLight, shape: BoxShape.circle),
            child: const Icon(Icons.handshake_outlined, size: 52, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 24),
        const Text('Обмен подтверждён', style: kTitle, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('Урок: ${lesson.skill.toLowerCase()} с ${t.name}\n${dayLabel(lesson.day)}, ${lesson.time}', style: kMuted, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Center(child: Badge2('Списан 1 сеанс · осталось ${app.balance}')),
      ],
    );
  }
}

class NotEnoughSessionsScreen extends StatelessWidget {
  const NotEnoughSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenPad(
      bottom: Column(children: [
        PrimaryButton('Предложить свои навыки', onPressed: () {
          app.setLearnMode(false);
          goRoot(context, const MainShell());
        }),
        TextLink('Как работает баланс', onTap: () => go(context, const HelpScreen())),
      ]),
      children: [
        const BackRow(),
        const SizedBox(height: 80),
        Center(
          child: Container(
            width: 104,
            height: 104,
            decoration: const BoxDecoration(color: AppColors.orangeLight, shape: BoxShape.circle),
            child: const Icon(Icons.hourglass_empty_rounded, size: 50, color: AppColors.star),
          ),
        ),
        const SizedBox(height: 24),
        const Text('Недостаточно сеансов', style: kTitle, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        const Text('Баланс: 0. Проведите урок для другого студента, чтобы получить сеанс.', style: kMuted, textAlign: TextAlign.center),
      ],
    );
  }
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const faq = [
      ('Как работает баланс сеансов?', 'Каждый урок, который вы проводите, даёт +1 сеанс. Каждый урок, который вы берёте, списывает 1 сеанс.'),
      ('Что даёт оценка 5 звёзд?', 'Учитель получает +1 бонусный сеанс. При оценке 1–2 звезды урок проверит модератор.'),
      ('Можно ли отменить урок?', 'Да, в разделе «Обмены → Расписание». Сеанс вернётся на баланс.'),
      ('Как найти партнёра?', 'На главной выберите «Хочу научиться» или «Могу научить» и настройте фильтры.'),
    ];
    return ScreenPad(
      bottom: PrimaryButton('Написать в поддержку', onPressed: () => toast(context, 'Сообщение отправлено в поддержку')),
      children: [
        const BackRow(),
        const SizedBox(height: 8),
        const Text('Помощь', style: kTitle),
        const SizedBox(height: 16),
        for (final q in faq) ...[
          CardBox(
            padding: EdgeInsets.zero,
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                title: Text(q.$1, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text)),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [Text(q.$2, style: kMuted)],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
