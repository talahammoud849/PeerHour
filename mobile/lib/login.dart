import 'package:flutter/material.dart';
import 'captcha.dart';
import 'colors.dart';
import 'register.dart';
import 'user.dart';
import 'widgets.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // used to validate the form
  final TextEditingController _controllerEmail = TextEditingController();
  final TextEditingController _controllerPassword = TextEditingController();
  String _captchaId = '', _captchaText = '';
  int _captchaNumber = 0; // changing it displays a new picture
  bool _busy = false;

  @override
  void dispose() {
    _controllerEmail.dispose();
    _controllerPassword.dispose();
    super.dispose();
  }

  void updateCaptcha(String id, String text) {
    _captchaId = id;
    _captchaText = text;
  }

  // called when the API answers
  void update(bool success, String text) {
    if (!mounted) return;
    if (success) {
      openPanel(context, currentUser!.role);
    }
    else {
      setState(() {
        _busy = false;
        _captchaNumber++; // each picture works one time only
      });
      showMessage(context, text);
    }
  }

  void checkLogin() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _busy = true;
      });
      login(update, _controllerEmail.text.trim(), _controllerPassword.text, _captchaId, _captchaText);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: ListView(padding: EdgeInsets.zero, children: [
      const Header(),
      Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
              key: _formKey,
              child: Column(children: [
                MyTextField(
                    controller: _controllerEmail,
                    label: 'Email',
                    keyboard: TextInputType.emailAddress,
                    validator: (text) {
                      if (text == null || text.trim().isEmpty) {
                        return 'Enter your email';
                      }
                      return null;
                    }),
                const SizedBox(height: 14),
                MyTextField(
                    controller: _controllerPassword,
                    label: 'Password',
                    hidden: true,
                    validator: (text) {
                      if (text == null || text.isEmpty) {
                        return 'Enter your password';
                      }
                      return null;
                    }),
                const SizedBox(height: 18),
                Captcha(key: ValueKey(_captchaNumber), updateCaptcha: updateCaptcha),
                const SizedBox(height: 20),
                MyButton(text: 'Log in', busy: _busy, onPressed: checkLogin),
                TextButton(
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const Register()));
                    },
                    child: const Text('Create an account'))
              ])))
    ]));
  }
}

// the blue area with the name of the application. The bars are the hours of a
// day, with one hour selected
class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
        color: studentColor,
        padding: const EdgeInsets.fromLTRB(24, 70, 24, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('PeerHour', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: Colors.white)),
          const Text('Find an hour with someone who has already passed the course.',
              style: TextStyle(fontSize: 16, color: Colors.white)),
          const SizedBox(height: 24),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (int hour = 8; hour < 20; hour++)
              Expanded(
                  child: Container(
                      height: hour == 14 ? 64 : 20,
                      decoration: BoxDecoration(
                          color: hour == 14 ? amber : studentColor,
                          border: const Border(left: BorderSide(color: Colors.white, width: 2)))))
          ])
        ]));
  }
}
