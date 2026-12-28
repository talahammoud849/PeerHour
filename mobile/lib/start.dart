import 'package:flutter/material.dart';
import 'login.dart';
import 'user.dart';
import 'widgets.dart';

// the first page. It opens the login page, or the panel if the user is still
// logged in
class Start extends StatefulWidget {
  const Start({super.key});

  @override
  State<Start> createState() => _StartState();
}

class _StartState extends State<Start> {
  String _error = '';

  void update(String result) {
    if (!mounted) return;
    if (result == 'home') {
      openPanel(context, currentUser!.role);
    }
    else if (result == 'login') {
      openFirstPage(context, const Login());
    }
    else {
      setState(() {
        _error = result;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    checkSavedSession(update);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: _error == ''
            ? const Loading()
            : Center(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                EmptyText(text: _error),
                ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _error = '';
                      });
                      checkSavedSession(update);
                    },
                    child: const Text('Try again'))
              ])));
  }
}
