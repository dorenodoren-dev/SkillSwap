import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'shell.dart';

class StepHeader extends StatelessWidget {
  final int step;
  const StepHeader(this.step, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Шаг $step из 3', style: kSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 1; i <= 3; i++) ...[
              if (i > 1) const SizedBox(width: 6),
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= step ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class OnboardingProfileScreen extends StatefulWidget {
  const OnboardingProfileScreen({super.key});
  @override
  State<OnboardingProfileScreen> createState() => _OnboardingProfileScreenState();
}

class _OnboardingProfileScreenState extends State<OnboardingProfileScreen> {
  final nameC = TextEditingController(text: app.name);
  final cityC = TextEditingController(text: app.city);
  bool photo = false;

  void _next() {
    app.saveProfile(newName: nameC.text, newCity: cityC.text);
    go(context, const SkillsStepScreen(step: 2));
  }

  @override
  Widget build(BuildContext context) {
    return ScreenPad(
      bottom: Column(
        children: [
          PrimaryButton('Далее', onPressed: _next),
          TextLink('Пропустить', color: AppColors.textSecondary, onTap: () => go(context, const SkillsStepScreen(step: 2))),
        ],
      ),
      children: [
        const StepHeader(1),
        const SizedBox(height: 20),
        const Text('Расскажите о себе', style: kTitle),
        const SizedBox(height: 8),
        const Text('Так вас узнают партнёры по обмену', style: kMuted),
        const SizedBox(height: 24),
        Center(
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => setState(() => photo = !photo),
            child: Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                color: photo ? const Color(0xFFFFD25E) : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
              alignment: Alignment.center,
              child: photo
                  ? Text(nameC.text.isNotEmpty ? nameC.text.substring(0, 1).toUpperCase() : 'А',
                      style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.text))
                  : const Icon(Icons.add_a_photo_outlined, color: AppColors.primary, size: 32),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(child: Text(photo ? 'Фото добавлено' : 'Добавить фото', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600))),
        const SizedBox(height: 24),
        AppInput(label: 'Имя', controller: nameC),
        const SizedBox(height: 16),
        AppInput(label: 'Город', controller: cityC),
      ],
    );
  }
}

class SkillsStepScreen extends StatefulWidget {
  final int step; // 2 — могу научить, 3 — хочу научиться
  const SkillsStepScreen({super.key, required this.step});
  @override
  State<SkillsStepScreen> createState() => _SkillsStepScreenState();
}

class _SkillsStepScreenState extends State<SkillsStepScreen> {
  late Set<String> selected = widget.step == 2 ? {...app.canTeach} : {...app.wantLearn};

  void _toggle(String s) {
    setState(() {
      if (selected.contains(s)) {
        selected.remove(s);
      } else if (selected.length < 3) {
        selected.add(s);
      } else {
        toast(context, 'Можно выбрать до 3 навыков');
      }
    });
  }

  void _next({bool skip = false}) {
    if (!skip) {
      if (widget.step == 2) {
        app.setSkills(teach: selected);
      } else {
        app.setSkills(learn: selected);
      }
    }
    if (widget.step == 2) {
      go(context, const SkillsStepScreen(step: 3));
    } else {
      goRoot(context, const LoadingScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final teach = widget.step == 2;
    return ScreenPad(
      bottom: Column(
        children: [
          PrimaryButton(teach ? 'Далее' : 'Начать', onPressed: selected.isEmpty ? null : () => _next()),
          TextLink('Пропустить', color: AppColors.textSecondary, onTap: () => _next(skip: true)),
        ],
      ),
      children: [
        const BackRow(),
        StepHeader(widget.step),
        const SizedBox(height: 20),
        Text(teach ? 'Чему вы можете\nнаучить' : 'Чему хотите научиться?', style: kTitle),
        const SizedBox(height: 8),
        Text(teach ? 'Выберите до 3 навыков. Их увидят другие студенты.' : 'Выберите до 3 навыков, мы подберём партнёров.', style: kMuted),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: [
            for (final s in allSkills) AppChip(s, selected: selected.contains(s), onTap: () => _toggle(s)),
          ],
        ),
        const SizedBox(height: 16),
        Text('Выбрано: ${selected.length} из 3', style: kSmall),
      ],
    );
  }
}

class LoadingScreen extends StatefulWidget {
  final int tab;
  final bool learnMode;
  const LoadingScreen({super.key, this.tab = 0, this.learnMode = true});
  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  @override
  void initState() {
    super.initState();
    app.learnMode = widget.learnMode;
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) goRoot(context, MainShell(initialTab: widget.tab));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 56,
                height: 56,
                child: CircularProgressIndicator(strokeWidth: 5, color: AppColors.primary, backgroundColor: AppColors.tealLight),
              ),
              const SizedBox(height: 24),
              Text(widget.learnMode ? 'Подбираем учителей…' : 'Ищем учеников…', style: kH2),
              const SizedBox(height: 8),
              const Text('Учитываем ваши навыки и город', style: kMuted),
            ],
          ),
        ),
      ),
    );
  }
}
