import 'dart:async';

import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'teacher.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});
  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: app,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Text('Чаты', style: kTitle),
            const SizedBox(height: 14),
            Segmented(
              items: ['Сообщения', app.requests.isEmpty ? 'Запросы' : 'Запросы · ${app.requests.length}'],
              index: tab,
              onChanged: (i) => setState(() => tab = i),
            ),
            const SizedBox(height: 16),
            if (tab == 0) ..._messages(context) else ..._requests(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _messages(BuildContext context) {
    return [
      for (final c in app.chats) ...[
        Builder(builder: (context) {
          final t = app.teacher(c.teacherId);
          final last = c.messages.isEmpty ? null : c.messages.last;
          return CardBox(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(teacherId: t.id))),
            child: Row(children: [
              Avatar(t.initials, t.color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text)),
                  const SizedBox(height: 2),
                  Text(last == null ? 'Начните диалог' : (last.mine ? 'Вы: ${last.text}' : last.text),
                      style: kSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(last?.time ?? '', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                if (c.unread > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                    child: Text('${c.unread}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
              ]),
            ]),
          );
        }),
        const SizedBox(height: 8),
      ],
    ];
  }

  List<Widget> _requests(BuildContext context) {
    if (app.requests.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 40),
          child: Text('Новых запросов нет', style: kMuted, textAlign: TextAlign.center),
        ),
      ];
    }
    return [
      for (final r in app.requests) ...[
        Builder(builder: (context) {
          final t = app.teacher(r.teacherId);
          return CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TeacherProfileScreen(teacherId: t.id))),
                child: Row(children: [
                  Avatar(t.initials, t.color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text)),
                      Text(r.offer, style: kSmall),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.primary, shape: const StadiumBorder()),
                      onPressed: () {
                        final l = app.acceptRequest(r);
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExchangeConfirmedScreen(lesson: l)));
                      },
                      child: const Text('Принять'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(color: AppColors.border),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () {
                        app.declineRequest(r);
                        toast(context, 'Запрос отклонён');
                      },
                      child: const Text('Отклонить'),
                    ),
                  ),
                ),
              ]),
            ]),
          );
        }),
        const SizedBox(height: 8),
      ],
    ];
  }
}

class ChatScreen extends StatefulWidget {
  final String teacherId;
  const ChatScreen({super.key, required this.teacherId});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  final scroll = ScrollController();
  Timer? _reply;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => app.markRead(widget.teacherId));
  }

  @override
  void dispose() {
    _reply?.cancel();
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void _send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    app.send(widget.teacherId, text);
    input.clear();
    _toBottom();
    _reply?.cancel();
    _reply = Timer(const Duration(milliseconds: 1400), () {
      const answers = ['Отлично, договорились! 👍', 'Супер, до встречи!', 'Хорошо, напишу ближе к уроку 🙂'];
      app.receive(widget.teacherId, answers[DateTime.now().second % answers.length]);
      _toBottom();
    });
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = app.teacher(widget.teacherId);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 20, 8),
              child: Row(children: [
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
                Avatar(t.initials, t.color, size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TeacherProfileScreen(teacherId: t.id))),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.name, style: kH2),
                      const Text('в сети', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                    ]),
                  ),
                ),
              ]),
            ),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: ListenableBuilder(
                listenable: app,
                builder: (context, _) {
                  final msgs = app.chatFor(widget.teacherId).messages;
                  return ListView.builder(
                    controller: scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: msgs.length,
                    itemBuilder: (_, i) {
                      final m = msgs[i];
                      return Align(
                        alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          constraints: const BoxConstraints(maxWidth: 290),
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                          decoration: BoxDecoration(
                            color: m.mine ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Text(m.text, style: TextStyle(fontSize: 15, height: 1.3, color: m.mine ? Colors.white : AppColors.text)),
                            const SizedBox(height: 2),
                            Text(m.time, style: TextStyle(fontSize: 11, color: m.mine ? const Color(0xB3FFFFFF) : AppColors.textSecondary)),
                          ]),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: input,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Сообщение…',
                      filled: true,
                      fillColor: AppColors.bg,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: _send,
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
