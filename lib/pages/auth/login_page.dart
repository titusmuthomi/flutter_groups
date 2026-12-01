import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:tito_groups/pages/auth/register_page.dart';

import 'package:tito_groups/pages/home_page.dart';
import 'package:tito_groups/service/auth_service.dart';

import '../../widgets/widgets.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  String? email;
  String? password;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Padding(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
      child: SingleChildScrollView(
        child: Form(
            key: formKey,
            child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              "Groupie",
              style: TextStyle(fontSize: 40),
            ),
            sizedBox10,
            const Text(
              "Login to see what they are Talking",
              style: TextStyle(fontSize: 15),
            ),
            Image.asset('assets/images/6520.jpg'),
            sizedBox20,
            TextFormField(
              decoration: textInputDecoration.copyWith(
                labelText: "Email",
                prefixIcon: Icon(
                  Icons.email,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              onChanged: (val) {
                setState(() {
                  email = val;
                });
              },
              validator: (val) {
                final v = val?.trim() ?? '';
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)
                    ? null
                    : "Please enter a valid email";
              },
            ),
            sizedBox25,
            TextFormField(
              obscureText: true,
              decoration: textInputDecoration.copyWith(
                labelText: "Password",
                prefixIcon: Icon(
                  Icons.lock,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              validator: (val) {
                if (val == null || val.length < 6) {
                  return "password Must be atleast 6 Characters";
                } else {
                  return null;
                }
              },
              onChanged: (val) {
                setState(() {
                  password = val;
                });
              },
            ),
            sizedBox25,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      elevation: 0,
                      shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(12.0)))),
                  onPressed: _submit,
                  child: const Text('Login')),
            ),
            sizedBox25,
            Text.rich(
                TextSpan(text: 'Don't have an account? ', children: <TextSpan>[
              TextSpan(
                  text: 'Register Here',
                  style: const TextStyle(
                      color: Colors.black,
                      decoration: TextDecoration.underline),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      nextScreen(context, const RegisterPage());
                    })
            ]))
          ],
        )),
      ),
    ));
  }

  bool _loading = false;

  Future<void> _submit() async {
    if (_loading || !formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final error = await AuthService().login(email!.trim(), password!);
    if (!mounted) return;
    if (error == null) {
      nextScreenReplace(context, const HomePage());
    } else {
      setState(() => _loading = false);
      showSnackBar(context, error);
    }
  }
}
