import 'package:flutter/material.dart';

class Teacher {
  final String id;
  final String name;
  final String initials;
  final String city;
  final Color color;
  final List<String> teaches;
  final List<String> wants;
  final double rating;
  final int match;
  final bool online;
  final bool offline;
  final String about;
  const Teacher({
    required this.id,
    required this.name,
    required this.initials,
    required this.city,
    required this.color,
    required this.teaches,
    required this.wants,
    required this.rating,
    required this.match,
    required this.online,
    required this.offline,
    required this.about,
  });

  String get firstName => name.split(' ').first;
}

class Lesson {
  final String id;
  final String teacherId;
  final String skill;
  final int day; // число месяца (ноябрь 2026)
  final String time;
  bool reviewed;
  Lesson({required this.id, required this.teacherId, required this.skill, required this.day, required this.time, this.reviewed = false});
}

class ChatMsg {
  final String text;
  final bool mine;
  final String time;
  const ChatMsg(this.text, this.mine, this.time);
}

class Chat {
  final String teacherId;
  final List<ChatMsg> messages;
  int unread;
  Chat(this.teacherId, this.messages, {this.unread = 0});
}

class ExchangeRequest {
  final String id;
  final String teacherId;
  final String offer;
  const ExchangeRequest(this.id, this.teacherId, this.offer);
}

class HistoryItem {
  final String title;
  final String subtitle;
  final int delta;
  const HistoryItem(this.title, this.subtitle, this.delta);
}

const allSkills = ['Дизайн', 'Фотография', 'Английский', 'Python', 'Excel', 'Гитара', 'Шахматы', 'Рисунок'];
const cityOptions = ['Алматы', 'Астана', 'Любой'];
const formatOptions = ['Онлайн', 'Офлайн', 'Любой'];
const ratingOptions = ['От 4,5', 'От 4,0', 'Любой'];
const positiveTags = ['Объясняет понятно', 'Много практики', 'Пунктуальность', 'Урок не состоялся'];
const negativeTags = ['Объясняет не понятно', 'Мало практики', 'Не обучил(а)', 'Урок не состоялся'];
const weekDaysShort = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

/// 1 ноября 2026 — воскресенье.
String dayLabel(int day) {
  final wd = (day - 2) % 7; // 2 ноября — понедельник
  final idx = wd < 0 ? wd + 7 : wd;
  return '${weekDaysShort[idx]} $day';
}

class AppState extends ChangeNotifier {
  // Профиль
  String name = 'Айгерим';
  String email = 'aigerim@mail.kz';
  String city = 'Алматы';
  Set<String> canTeach = {'Дизайн', 'Английский'};
  Set<String> wantLearn = {'Гитара'};
  Set<int> freeDays = {10, 12, 17, 19, 24};
  int balance = 1;
  double myRating = 4.8;

  // Главная
  bool learnMode = true;
  String query = '';
  String filterCity = 'Алматы';
  String filterFormat = 'Любой';
  String filterRating = 'От 4,5';

  bool get filtersChanged => filterCity != 'Алматы' || filterFormat != 'Любой' || filterRating != 'От 4,5';

  final List<Teacher> teachers = const [
    Teacher(id: 'asel', name: 'Асель С.', initials: 'АС', city: 'Алматы', color: Color(0xFFFFD25E), teaches: ['Гитара', 'Английский'], wants: ['Дизайн'], rating: 4.9, match: 92, online: true, offline: true, about: 'Играю на гитаре 8 лет, преподаю английский. Люблю практику с первого урока.'),
    Teacher(id: 'daniyar', name: 'Данияр К.', initials: 'ДК', city: 'Алматы', color: Color(0xFFBFE3DE), teaches: ['Фотография'], wants: ['Python', 'Английский'], rating: 4.6, match: 85, online: false, offline: true, about: 'Фотограф-любитель, снимаю портреты и стрит. Покажу, как работать со светом.'),
    Teacher(id: 'leila', name: 'Лейла М.', initials: 'ЛМ', city: 'Алматы', color: Color(0xFFFFD9CC), teaches: ['Excel'], wants: ['Гитара'], rating: 4.7, match: 78, online: true, offline: false, about: 'Финансист. Сводные таблицы, формулы и графики — объясню простыми словами.'),
    Teacher(id: 'alikhan', name: 'Алихан Т.', initials: 'АТ', city: 'Астана', color: Color(0xFFD7E3FF), teaches: ['Python', 'Шахматы'], wants: ['Английский'], rating: 4.3, match: 74, online: true, offline: false, about: 'Студент-программист, помогу начать с Python с нуля.'),
    Teacher(id: 'timur', name: 'Тимур Б.', initials: 'ТБ', city: 'Астана', color: Color(0xFFE6DCFF), teaches: ['Шахматы'], wants: ['Английский', 'Дизайн'], rating: 4.8, match: 70, online: true, offline: true, about: 'КМС по шахматам. Дебюты, тактика, разбор партий.'),
    Teacher(id: 'madina', name: 'Мадина Р.', initials: 'МР', city: 'Алматы', color: Color(0xFFFFE3EF), teaches: ['Рисунок', 'Дизайн'], wants: ['Excel'], rating: 4.2, match: 66, online: false, offline: true, about: 'Иллюстратор. Скетчинг, композиция, работа с цветом.'),
  ];

  Teacher teacher(String id) => teachers.firstWhere((t) => t.id == id);

  late List<Lesson> lessons = [
    Lesson(id: 'l1', teacherId: 'asel', skill: 'Гитара', day: 10, time: '19:00'),
    Lesson(id: 'l2', teacherId: 'daniyar', skill: 'Фотография', day: 12, time: '16:30'),
  ];

  late List<Chat> chats = [
    Chat('asel', [
      const ChatMsg('Привет! Давай по часу: я тебе гитару, ты мне английский?', false, '18:02'),
      const ChatMsg('Давай! Когда удобно?', true, '18:05'),
    ], unread: 1),
    Chat('daniyar', [const ChatMsg('Спасибо за урок, было полезно 🙌', false, 'вчера')]),
    Chat('leila', [const ChatMsg('Скинула файл с примерами формул', false, 'пн')]),
  ];

  late List<ExchangeRequest> requests = [
    const ExchangeRequest('r1', 'timur', 'Шахматы ⇄ английский'),
    const ExchangeRequest('r2', 'alikhan', 'Python ⇄ английский'),
  ];

  late List<HistoryItem> history = [
    const HistoryItem('Вы провели урок', 'Английский · Тимур Б.', 1),
    const HistoryItem('Вы взяли урок', 'Гитара · Асель С.', -1),
    const HistoryItem('Бонус за 5 звёзд', 'от Данияр К.', 1),
  ];

  late List<String> notifications = [
    'Тимур Б. предлагает обмен',
    'Урок гитары сегодня в 19:00',
    'Асель С. подтвердила обмен',
  ];

  bool matchesFilters(Teacher t) {
    if (filterCity != 'Любой' && t.city != filterCity) return false;
    if (filterFormat == 'Онлайн' && !t.online) return false;
    if (filterFormat == 'Офлайн' && !t.offline) return false;
    if (filterRating == 'От 4,5' && t.rating < 4.5) return false;
    if (filterRating == 'От 4,0' && t.rating < 4.0) return false;
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final hay = [t.name, ...t.teaches, ...t.wants].join(' ').toLowerCase();
      if (!hay.contains(q)) return false;
    }
    return true;
  }

  List<Teacher> get results {
    final list = teachers.where(matchesFilters).toList();
    if (learnMode) {
      list.sort((a, b) => b.match.compareTo(a.match));
    } else {
      int score(Teacher t) => t.wants.where(canTeach.contains).length;
      list.sort((a, b) => score(b).compareTo(score(a)));
    }
    return list;
  }

  void setLearnMode(bool v) {
    learnMode = v;
    notifyListeners();
  }

  void setQuery(String v) {
    query = v;
    notifyListeners();
  }

  void applyFilters(String c, String f, String r) {
    filterCity = c;
    filterFormat = f;
    filterRating = r;
    notifyListeners();
  }

  void resetSearch() {
    query = '';
    filterCity = 'Любой';
    filterFormat = 'Любой';
    filterRating = 'Любой';
    notifyListeners();
  }

  // Обмены
  Lesson bookLesson(String teacherId, int day) {
    final t = teacher(teacherId);
    final l = Lesson(id: 'l${DateTime.now().millisecondsSinceEpoch}', teacherId: teacherId, skill: t.teaches.first, day: day, time: '19:00');
    lessons.add(l);
    lessons.sort((a, b) => a.day.compareTo(b.day));
    balance -= 1;
    history.insert(0, HistoryItem('Вы взяли урок', '${l.skill} · ${t.name}', -1));
    final chat = chatFor(teacherId);
    chat.messages.add(ChatMsg('Обмен подтверждён: ${dayLabel(day)}, 19:00 ✅', true, 'сейчас'));
    notifyListeners();
    return l;
  }

  void cancelLesson(Lesson l) {
    lessons.remove(l);
    balance += 1;
    history.insert(0, HistoryItem('Урок отменён', '${l.skill} · ${teacher(l.teacherId).name}', 1));
    notifyListeners();
  }

  void submitReview(Lesson l, int stars, Set<String> tags) {
    l.reviewed = true;
    history.insert(0, HistoryItem('Оценка $stars★ отправлена', '${l.skill} · ${teacher(l.teacherId).name}', 0));
    notifyListeners();
  }

  // Чаты
  Chat chatFor(String teacherId) {
    for (final c in chats) {
      if (c.teacherId == teacherId) return c;
    }
    final c = Chat(teacherId, []);
    chats.insert(0, c);
    return c;
  }

  void send(String teacherId, String text) {
    final c = chatFor(teacherId);
    c.messages.add(ChatMsg(text, true, 'сейчас'));
    chats
      ..remove(c)
      ..insert(0, c);
    notifyListeners();
  }

  void receive(String teacherId, String text) {
    chatFor(teacherId).messages.add(ChatMsg(text, false, 'сейчас'));
    notifyListeners();
  }

  void markRead(String teacherId) {
    chatFor(teacherId).unread = 0;
    notifyListeners();
  }

  Lesson acceptRequest(ExchangeRequest r) {
    requests.remove(r);
    balance += 1; // за проведённый урок партнёр «платит» сеансом
    final l = Lesson(id: 'l${DateTime.now().millisecondsSinceEpoch}', teacherId: r.teacherId, skill: teacher(r.teacherId).teaches.first, day: 17, time: '18:00');
    lessons.add(l);
    lessons.sort((a, b) => a.day.compareTo(b.day));
    chatFor(r.teacherId).messages.add(const ChatMsg('Принимаю обмен! До встречи 👋', true, 'сейчас'));
    notifyListeners();
    return l;
  }

  void declineRequest(ExchangeRequest r) {
    requests.remove(r);
    notifyListeners();
  }

  // Профиль
  void saveProfile({String? newName, String? newCity}) {
    if (newName != null && newName.trim().isNotEmpty) name = newName.trim();
    if (newCity != null && newCity.trim().isNotEmpty) city = newCity.trim();
    notifyListeners();
  }

  void saveFreeDays(Set<int> days) {
    freeDays = {...days};
    notifyListeners();
  }

  void setSkills({Set<String>? teach, Set<String>? learn}) {
    if (teach != null) canTeach = {...teach};
    if (learn != null) wantLearn = {...learn};
    notifyListeners();
  }
}

final app = AppState();
