/*
Creates an account in 3 steps:
1. the user enters an email and the CAPTCHA, then the API sends a code to the email
2. the user enters the code. This proves that the email exists
3. the user enters a name and a password
*/
import 'package:flutter/material.dart';
import 'captcha.dart';
import 'colors.dart';
import 'tutor_profile.dart';
import 'user.dart';
import 'widgets.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controllerEmail = TextEditingController();
  final TextEditingController _controllerCode = TextEditingController();
  final TextEditingController _controllerName = TextEditingController();
  final TextEditingController _controllerPassword = TextEditingController();
  final TextEditingController _controllerPassword2 = TextEditingController();
  int _step = 1;
  String _captchaId = '', _captchaText = '';
  int _captchaNumber = 0;
  String _ticket = ''; // returned by the API when the code is correct
  bool _wantsToTutor = false;
  bool _busy = false;

  @override
  void dispose() {
    _controllerEmail.dispose();
    _controllerCode.dispose();
    _controllerName.dispose();
    _controllerPassword.dispose();
    _controllerPassword2.dispose();
    super.dispose();
  }

  void updateCaptcha(String id, String text) {
    _captchaId = id;
    _captchaText = text;
  }

  // called when the API answers. It opens the next step
  void update(bool success, String text) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!success) {
        _captchaNumber++;
      }
      else if (_step < 3) {
        if (_step == 2) {
          _ticket = text;
        }
        _step++;
      }
      else {
        _step = 4; // finished
      }
    });
    if (!success) {
      showMessage(context, text);
    }
    else if (_step == 4) {
      openPanel(context, 'student');
      if (_wantsToTutor) {
        Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TutorProfile()));
      }
    }
  }

  void submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _busy = true;
    });
    String email = _controllerEmail.text.trim();
    if (_step == 1) {
      sendCode(update, email, _captchaId, _captchaText);
    }
    else if (_step == 2) {
      verifyCode(update, email, _controllerCode.text.trim());
    }
    else {
      register(update, email, _ticket, _controllerName.text.trim(), _controllerPassword.text);
    }
  }

  void changeEmail() {
    setState(() {
      _step = 1;
      _controllerCode.clear();
    });
  }

  // the text fields of the current step
  List<Widget> getFields() {
    if (_step == 1) {
      return [
        const Text('What is your email?', style: titleStyle),
        const Text('We send a code to it, to check that it exists.', style: bodyStyle),
        const SizedBox(height: 20),
        MyTextField(
            controller: _controllerEmail,
            label: 'Email',
            keyboard: TextInputType.emailAddress,
            validator: (text) {
              if (text == null || !text.contains('@') || !text.contains('.')) {
                return 'Enter a valid email, such as name@example.com';
              }
              return null;
            }),
        const SizedBox(height: 18),
        Captcha(key: ValueKey(_captchaNumber), updateCaptcha: updateCaptcha),
      ];
    }
    if (_step == 2) {
      return [
        const Text('Check your inbox', style: titleStyle),
        Text('Enter the 6 digits sent to ${_controllerEmail.text.trim()}. Check the spam folder too.',
            style: bodyStyle),
        const SizedBox(height: 20),
        MyTextField(
            controller: _controllerCode,
            label: 'Code',
            keyboard: TextInputType.number,
            validator: (text) {
              if (text == null || text.trim().length != 6) {
                return 'The code has 6 digits';
              }
              return null;
            }),
      ];
    }
    return [
      const Text('Finish your account', style: titleStyle),
      const SizedBox(height: 20),
      MyTextField(
          controller: _controllerName,
          label: 'Full name',
          keyboard: TextInputType.name,
          validator: (text) {
            if (text == null || text.trim().length < 2) {
              return 'Enter your full name';
            }
            return null;
          }),
      const SizedBox(height: 14),
      MyTextField(
          controller: _controllerPassword,
          label: 'Password (8 characters or more)',
          hidden: true,
          validator: (text) {
            if (text == null || text.length < 8) {
              return 'Use at least 8 characters';
            }
            return null;
          }),
      const SizedBox(height: 14),
      MyTextField(
          controller: _controllerPassword2,
          label: 'Password again',
          hidden: true,
          validator: (text) {
            if (text != _controllerPassword.text) {
              return 'The two passwords are different';
            }
            return null;
          }),
      Row(children: [
        Checkbox(
            value: _wantsToTutor,
            onChanged: (bool? value) {
              setState(() {
                _wantsToTutor = value as bool;
              });
            }),
        const Expanded(child: Text('I also want to tutor other students', style: bodyStyle)),
      ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    String buttonText = 'Create account';
    if (_step == 1) {
      buttonText = 'Send code';
    }
    else if (_step == 2) {
      buttonText = 'Verify code';
    }
    return Scaffold(
        appBar: AppBar(title: const Text('Create an account'), backgroundColor: panelColor),
        body: Form(
            key: _formKey,
            child: ListView(padding: const EdgeInsets.all(24), children: [
              // the key gives each step new fields instead of reusing the old ones
              Column(
                  key: ValueKey(_step), crossAxisAlignment: CrossAxisAlignment.start, children: getFields()),
              const SizedBox(height: 24),
              MyButton(text: buttonText, busy: _busy, onPressed: submit),
              if (_step == 2)
                TextButton(onPressed: changeEmail, child: const Text('Change email or send a new code')),
            ])));
  }
}
