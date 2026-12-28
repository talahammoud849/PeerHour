/*
The function that sends requests to the PHP API, and the functions that keep
the login token on the phone.
*/
import 'dart:convert' as convert;
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:http/http.dart' as http;

// main URL for the PHP pages. Replace it with yours, without a / at the end
const String baseURL = 'https://peerhour-api.wasmer.app';

// used to store the token in encrypted form
final EncryptedSharedPreferences _encryptedData = EncryptedSharedPreferences();

// becomes true when the API says that the 24 hours are over
bool sessionEnded = false;

/*
sends a JSON object to a PHP page using http post, and returns its JSON answer.
All pages use this function, so we don't repeat the same code in each one.
The answer always contains 'ok'. If it is false, then 'error' contains the reason.
*/
Future<Map<String, dynamic>> sendRequest(String page, Map<String, dynamic> data) async {
  try {
    // the token tells the API who the user is
    data['token'] = await getToken();
    final response = await http.post(
        Uri.parse('$baseURL/$page'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        }, // convert the data to a JSON object
        body: convert.jsonEncode(data)).timeout(const Duration(seconds: 20));
    if (response.statusCode == 401) { // 401 means the token is not valid anymore
      sessionEnded = true;
      await deleteToken();
    }
    final Map<String, dynamic> jsonResponse = convert.jsonDecode(response.body);
    return jsonResponse;
  }
  catch (e) {
    return {'ok': false, 'error': 'Connection error. Check your internet and try again.'};
  }
}

// saves the token, so the user stays logged in when the application is closed
Future<void> saveToken(String token) async {
  await _encryptedData.clear(); // remove the old token
  await _encryptedData.setString('token', token);
  sessionEnded = false;
}

// returns an empty text if there is no saved token
Future<String> getToken() async {
  try {
    String token = await _encryptedData.getString('token');
    return token;
  }
  catch (e) {
    return '';
  }
}

Future<void> deleteToken() async {
  await _encryptedData.clear();
}

// MySQL numbers can arrive as text, so we convert them to int
int toInt(dynamic value) {
  return int.parse(value.toString());
}
