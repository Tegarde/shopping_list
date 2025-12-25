import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shopping_list/widgets/buttons/button.dart';

class AuthForm extends StatefulWidget {
  const AuthForm({super.key, required this.isLogin});

  final bool isLogin;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();

  var _isLoading = false;

  String _enteredEmail = '';
  String _enteredPassword = '';

  void _submit() async {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) {
      return;
    }
    _formKey.currentState!.save();

    setState(() {
      _isLoading = true;
    });

    try {
      if (widget.isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _enteredEmail,
          password: _enteredPassword,
        );
      } else {
        final userCredentials = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: _enteredEmail,
              password: _enteredPassword,
            );

        final uid = userCredentials.user!.uid;

        FirebaseFirestore.instance.collection('users').doc(uid).set({
          'email': _enteredEmail,
          'userId': uid,
        });
      }
      Navigator.of(context).pop();
    } on FirebaseAuthException catch (error) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message ?? 'Authentication failed',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
          duration: const Duration(seconds: 2),
        ),
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'assets/logo-nobg.png',
            width: double.infinity,
            height: 400,
          ),
          SizedBox(
            width: 350,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(label: Text('Email')),
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        textCapitalization: TextCapitalization.none,
                        onSaved: (newValue) => _enteredEmail = newValue!,
                        validator: (value) =>
                            (value!.isEmpty || !value.contains('@')
                            ? 'Please enter a valid email'
                            : null),
                      ),
                      TextFormField(
                        decoration: const InputDecoration(
                          label: Text('Password'),
                        ),
                        keyboardType: TextInputType.text,
                        obscureText: true,
                        onSaved: (newValue) => _enteredPassword = newValue!,
                        validator: (value) =>
                            (value!.isEmpty || value.length < 6)
                            ? 'Password must be at least 6 characters'
                            : null,
                      ),
                      SizedBox(height: 20),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          if (_isLoading) const CircularProgressIndicator(),
                          if (!_isLoading)
                            CustomizableIconButton(
                              text: 'Reset',
                              onPressed: () {
                                setState(() {
                                  _formKey.currentState!.reset();
                                });
                              },
                              icon: Icon(Icons.refresh),
                            ),
                          if (!_isLoading)
                            CustomizableIconButton(
                              text: widget.isLogin ? 'Login' : 'Registro',
                              onPressed: _submit,
                              icon: Icon(
                                widget.isLogin
                                    ? Icons.login
                                    : Icons.app_registration_outlined,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
