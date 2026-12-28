/*
The CAPTCHA picture and its text field. The picture is made by the API, and the
answer is checked by the API.
*/
import 'dart:convert' as convert;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'api.dart';
import 'colors.dart';
import 'widgets.dart';

// gets a new picture. The picture arrives as base64 text inside the JSON object
void getCaptcha(Function(bool success, String id, Uint8List? image) update) async {
  final answer = await sendRequest('captcha.php', {});
  if (answer['ok']) {
    update(true, answer['captcha_id'], convert.base64Decode(answer['image']));
  }
  else {
    update(false, '', null);
  }
}

class Captcha extends StatefulWidget {
  // callback function to return the picture id and the typed text to the page
  final Function(String id, String text) updateCaptcha;
  const Captcha({required this.updateCaptcha, super.key});

  @override
  State<Captcha> createState() => _CaptchaState();
}

class _CaptchaState extends State<Captcha> {
  final TextEditingController _controller = TextEditingController();
  String _id = '';
  Uint8List? _image; // null while loading
  bool _failed = false;

  void update(bool success, String id, Uint8List? image) {
    if (!mounted) return;
    setState(() {
      _id = id;
      _image = image;
      _failed = !success;
    });
    widget.updateCaptcha(_id, _controller.text.trim());
  }

  void loadPicture() {
    setState(() {
      _controller.clear();
      _image = null;
      _failed = false;
    });
    getCaptcha(update);
  }

  @override
  void initState() {
    super.initState();
    getCaptcha(update);
    // send the text to the page each time it changes
    _controller.addListener(() => widget.updateCaptcha(_id, _controller.text.trim()));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        SizedBox(
            width: 220,
            height: 76,
            child: _image != null
                ? Image.memory(_image!)
                : _failed
                    ? const Center(child: Text('Picture did not load', style: quietStyle))
                    : const Loading()),
        IconButton(onPressed: loadPicture, icon: const Icon(Icons.refresh), tooltip: 'New picture'),
      ]),
      const SizedBox(height: 10),
      MyTextField(
          controller: _controller,
          label: 'Characters in the picture',
          validator: (text) {
            if (text == null || text.trim().length != 5) {
              return 'Type the 5 characters shown in the picture';
            }
            return null;
          }),
    ]);
  }
}
