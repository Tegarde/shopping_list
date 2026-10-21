import 'package:flutter/material.dart';
import 'package:shopping_list/screens/auth.dart';

class FirstScreen extends StatelessWidget {
  const FirstScreen({super.key});
  void goToAuthScreen(BuildContext context, bool isLogin) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => AuthScreen(isLogin: isLogin)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/logo-nobg.png',
                    height: 200,
                    semanticLabel: 'Lista de compras',
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Tudo pronto para\nas próximas compras.',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Acompanha o que tens em casa e leva só o que faz falta.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 36),
                  FilledButton.icon(
                    onPressed: () => goToAuthScreen(context, true),
                    icon: const Icon(Icons.login),
                    label: const Text('Entrar'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => goToAuthScreen(context, false),
                    icon: const Icon(Icons.person_add_outlined),
                    label: const Text('Criar conta'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
