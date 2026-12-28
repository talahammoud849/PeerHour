/*
The User class and the functions for login, registration and logout.
Every function takes a callback called update, to inform the page when the API
has answered.
*/
import 'api.dart';
import 'reminders.dart';

class User {
  int id;
  String name;
  String email;
  String role; // student or admin
  bool isTutor; // true if the student also registered to help others

  User(this.id, this.name, this.email, this.role, this.isTutor);
}

User? currentUser; // the user who is logged in, null if there is none

// creates a user object from a JSON object
void setUser(dynamic row) {
  currentUser = User(toInt(row['user_id']), row['full_name'], row['email'], row['role'], row['is_tutor']);
}

void login(Function(bool success, String text) update, String email, String password, String captchaId,
    String captchaText) async {
  final answer = await sendRequest('login.php', {
    'email': email,
    'password': password,
    'captcha_id': captchaId,
    'captcha_text': captchaText,
  });
  if (answer['ok']) {
    await saveToken(answer['token']);
    setUser(answer['user']);
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

// called when the application starts, to continue the session of the last 24 hours.
// result is home, login or the text of an error
void checkSavedSession(Function(String result) update) async {
  String token = await getToken();
  if (token.isEmpty) {
    update('login');
    return;
  }
  final answer = await sendRequest('me.php', {});
  if (answer['ok']) {
    setUser(answer['user']);
    update('home');
  }
  else if (sessionEnded) {
    sessionEnded = false; // the login page is opened now
    await clearReminders();
    update('login');
  }
  else {
    update(answer['error']);
  }
}

// registration step 1: the API sends a code to the email
void sendCode(Function(bool success, String text) update, String email, String captchaId, String captchaText) async {
  final answer = await sendRequest('send_code.php', {
    'email': email,
    'captcha_id': captchaId,
    'captcha_text': captchaText,
  });
  if (answer['ok']) {
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

// registration step 2: if the code is correct, text is a ticket that proves it
void verifyCode(Function(bool success, String text) update, String email, String code) async {
  final answer = await sendRequest('verify_code.php', {'email': email, 'code': code});
  if (answer['ok']) {
    update(true, answer['ticket']);
  }
  else {
    update(false, answer['error']);
  }
}

// registration step 3: creates the account and logs in
void register(Function(bool success, String text) update, String email, String ticket, String name,
    String password) async {
  final answer = await sendRequest('register.php', {
    'email': email,
    'ticket': ticket,
    'full_name': name,
    'password': password,
  });
  if (answer['ok']) {
    await saveToken(answer['token']);
    setUser(answer['user']);
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

void logout(Function() update) async {
  await sendRequest('logout.php', {});
  await deleteToken();
  await clearReminders();
  currentUser = null;
  update();
}
