import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shopping_list/screens/auth.dart';
import 'package:shopping_list/widgets/buttons/button.dart';

class FirstScreen extends StatelessWidget {
  const FirstScreen({super.key});

  void goToAuthScreen(BuildContext context, bool isLogin) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (ctx) => AuthScreen(isLogin: isLogin)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        centerTitle: true,
        title: Text(
          'Lista de Compras',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontFamily: GoogleFonts.roboto().fontFamily,
            color: Theme.of(context).colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      backgroundColor: Theme.of(context).colorScheme.outlineVariant,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset('assets/logo-nobg.png', width: 300, height: 300),
            SizedBox(height: 40),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomizableIconButton(
                      text: 'Login',
                      onPressed: () {
                        goToAuthScreen(context, true);
                      },
                      icon: Icon(Icons.login),
                    ),
                    const SizedBox(height: 20),
                    CustomizableIconButton(
                      text: 'Criar uma conta',
                      icon: Icon(Icons.person_add),
                      onPressed: () {
                        goToAuthScreen(context, false);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
