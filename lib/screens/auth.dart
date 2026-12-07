import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'onboarding.dart';

bool _validEmail(String s) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s.trim());

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(text: 'aigerim@mail.kz');
  final pass = TextEditingController();
  bool hide = true;
  String? error;

  void _login() {
    if (!_validEmail(email.text) || pass.text.length < 4) {
      setState(() => error = 'Неверный email или пароль');
      return;
    }
    app.email = email.text.trim();
    goRoot(context, const LoadingScreen());
  }

  @override
  Widget build(BuildContext context) {
    return ScreenPad(
      children: [
        const SizedBox(height: 40),
        const Text('С возвращением', style: kTitle),
        const SizedBox(height: 8),
        const Text('Войдите, чтобы продолжить обмен навыками', style: kMuted),
        const SizedBox(height: 28),
        AppInput(label: 'Email', controller: email, keyboard: TextInputType.emailAddress, error: error != null ? '' : null),
        const SizedBox(height: 16),
        AppInput(
          label: 'Пароль',
          controller: pass,
          hint: 'Минимум 4 символа',
          obscure: hide,
          error: error,
          suffix: IconButton(
            icon: Icon(hide ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textSecondary),
            onPressed: () => setState(() => hide = !hide),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextLink('Забыли пароль?', onTap: () => go(context, const ForgotPasswordScreen())),
        ),
        const SizedBox(height: 12),
        PrimaryButton('Войти', onPressed: _login),
        const SizedBox(height: 16),
        Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Нет аккаунта? ', style: kMuted),
              TextLink('Зарегистрироваться', onTap: () => go(context, const SignUpScreen())),
            ],
          ),
        ),
      ],
    );
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passC = TextEditingController();
  bool hide = true;
  String? eName, eEmail, ePass;

  void _submit() {
    setState(() {
      eName = nameC.text.trim().isEmpty ? 'Введите имя' : null;
      eEmail = _validEmail(emailC.text) ? null : 'Проверьте email — например, name@mail.kz';
      ePass = passC.text.length < 6 ? 'Пароль должен быть не короче 6 символов' : null;
    });
    if (eName != null || eEmail != null || ePass != null) return;
    app.name = nameC.text.trim();
    app.email = emailC.text.trim();
    goRoot(context, const OnboardingProfileScreen());
  }

  @override
  Widget build(BuildContext context) {
    return ScreenPad(
      bottom: PrimaryButton('Создать аккаунт', onPressed: _submit),
      children: [
        const BackRow(),
        const SizedBox(height: 16),
        const Text('Создайте аккаунт', style: kTitle),
        const SizedBox(height: 8),
        const Text('Это займёт минуту', style: kMuted),
        const SizedBox(height: 24),
        AppInput(label: 'Имя', controller: nameC, hint: 'Айгерим', error: eName),
        const SizedBox(height: 16),
        AppInput(label: 'Email', controller: emailC, hint: 'aigerim@mail.kz', keyboard: TextInputType.emailAddress, error: eEmail),
        const SizedBox(height: 16),
        AppInput(
          label: 'Пароль',
          controller: passC,
          obscure: hide,
          error: ePass,
          hint: 'Не короче 6 символов',
          suffix: IconButton(
            icon: Icon(hide ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textSecondary),
            onPressed: () => setState(() => hide = !hide),
          ),
        ),
      ],
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailC = TextEditingController(text: app.email);
  String? err;

  @override
  Widget build(BuildContext context) {
    return ScreenPad(
      children: [
        const BackRow(),
        const SizedBox(height: 16),
        const Text('Восстановление пароля', style: kTitle),
        const SizedBox(height: 8),
        const Text('Укажите email, мы отправим ссылку для сброса пароля', style: kMuted),
        const SizedBox(height: 24),
        AppInput(label: 'Email', controller: emailC, keyboard: TextInputType.emailAddress, error: err),
        const SizedBox(height: 24),
        PrimaryButton('Отправить ссылку', onPressed: () {
          if (!_validEmail(emailC.text)) {
            setState(() => err = 'Проверьте email');
            return;
          }
          goReplace(context, CheckEmailScreen(email: emailC.text.trim()));
        }),
        const SizedBox(height: 8),
        Center(child: TextLink('Вспомнили пароль? Войти', onTap: () => Navigator.pop(context))),
      ],
    );
  }
}

class CheckEmailScreen extends StatelessWidget {
  final String email;
  const CheckEmailScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return ScreenPad(
      children: [
        const BackRow(),
        const SizedBox(height: 60),
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(color: AppColors.tealLight, shape: BoxShape.circle),
            child: const Icon(Icons.mark_email_read_outlined, size: 44, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 24),
        const Text('Проверьте почту', style: kTitle, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('Мы отправили ссылку на $email', style: kMuted, textAlign: TextAlign.center),
        const SizedBox(height: 32),
        PrimaryButton('Открыть почту', onPressed: () => goReplace(context, const NewPasswordScreen())),
        const SizedBox(height: 8),
        Center(child: TextLink('Не пришло письмо? Отправить ещё раз', onTap: () => toast(context, 'Письмо отправлено повторно'))),
      ],
    );
  }
}

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});
  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final p1 = TextEditingController();
  final p2 = TextEditingController();
  bool h1 = true, h2 = true;
  String? e1, e2;

  @override
  Widget build(BuildContext context) {
    return ScreenPad(
      bottom: PrimaryButton('Сохранить пароль', onPressed: () {
        setState(() {
          e1 = p1.text.length < 6 ? 'Не короче 6 символов' : null;
          e2 = p2.text != p1.text ? 'Пароли не совпадают' : null;
        });
        if (e1 == null && e2 == null) goRoot(context, const PasswordChangedScreen());
      }),
      children: [
        const BackRow(),
        const SizedBox(height: 16),
        const Text('Новый пароль', style: kTitle),
        const SizedBox(height: 8),
        const Text('Придумайте пароль, который вы не используете на других сайтах', style: kMuted),
        const SizedBox(height: 24),
        AppInput(
          label: 'Новый пароль',
          controller: p1,
          obscure: h1,
          error: e1,
          suffix: IconButton(
            icon: Icon(h1 ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textSecondary),
            onPressed: () => setState(() => h1 = !h1),
          ),
        ),
        const SizedBox(height: 16),
        AppInput(
          label: 'Повторите пароль',
          controller: p2,
          obscure: h2,
          error: e2,
          suffix: IconButton(
            icon: Icon(h2 ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textSecondary),
            onPressed: () => setState(() => h2 = !h2),
          ),
        ),
      ],
    );
  }
}

class PasswordChangedScreen extends StatelessWidget {
  const PasswordChangedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenPad(
      bottom: PrimaryButton('Войти', onPressed: () => goRoot(context, const LoginScreen())),
      children: [
        const SizedBox(height: 120),
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(color: AppColors.tealLight, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, size: 52, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 24),
        const Text('Пароль изменён', style: kTitle, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        const Text('Теперь вы можете войти с новым паролем', style: kMuted, textAlign: TextAlign.center),
      ],
    );
  }
}
