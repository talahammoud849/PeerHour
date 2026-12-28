/*
Custom widgets and functions that we use in many pages.
*/
import 'package:flutter/material.dart';
import 'admin_home.dart';
import 'api.dart';
import 'colors.dart';
import 'formats.dart';
import 'login.dart';
import 'reminders.dart';
import 'slot.dart';
import 'student_home.dart';
import 'tutor_home.dart';
import 'tutor_profile.dart';
import 'user.dart';

// opens a page and removes all the pages below it, so the user can't go back
void openFirstPage(BuildContext context, Widget page) {
  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => page), (route) => false);
}

// opens the student, tutor or admin panel
void openPanel(BuildContext context, String panel) {
  if (panel == 'admin') {
    panelColor = adminColor;
    openFirstPage(context, const AdminHome());
  }
  else if (panel == 'tutor') {
    panelColor = tutorColor;
    openFirstPage(context, const TutorHome());
  }
  else {
    panelColor = studentColor;
    openFirstPage(context, const StudentHome());
  }
}

// displays a message at the bottom of the screen.
// If the 24 hours are over, it also opens the login page
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  if (sessionEnded) {
    sessionEnded = false;
    currentUser = null;
    panelColor = studentColor;
    clearReminders();
    openFirstPage(context, const Login());
  }
}

// asks the user to confirm. Returns true if the user pressed yes
Future<bool> askUser(BuildContext context, String question, String yes) async {
  bool? answer = await showDialog(
      context: context,
      builder: (context) => AlertDialog(content: Text(question, style: bodyStyle), actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Go back')),
            TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(yes, style: const TextStyle(color: danger))),
          ]));
  return answer == true;
}

// a text field for forms
class MyTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? Function(String?) validator; // returns null if the text is valid
  final bool hidden; // true for passwords
  final TextInputType keyboard;
  final int lines;

  const MyTextField(
      {required this.controller,
      required this.label,
      required this.validator,
      this.hidden = false,
      this.keyboard = TextInputType.text,
      this.lines = 1,
      super.key});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: hidden,
      enableSuggestions: !hidden,
      autocorrect: false,
      keyboardType: keyboard,
      maxLines: lines,
      style: bodyStyle,
      decoration: InputDecoration(
          border: const OutlineInputBorder(), labelText: label, filled: true, fillColor: Colors.white),
      validator: validator,
    );
  }
}

// a wide button. It displays a progress circle while we wait for the API
class MyButton extends StatelessWidget {
  final String text;
  final bool busy;
  final VoidCallback onPressed;

  const MyButton({required this.text, required this.onPressed, this.busy = false, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: panelColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
            onPressed: busy ? null : onPressed, // null disables the button
            child: busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator())
                : Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))));
  }
}

// a white button that displays the date or time that the user picked
class PickButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const PickButton({required this.text, required this.onPressed, super.key});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
        style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: ink,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
        onPressed: onPressed,
        child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis));
  }
}

// a group of radio buttons. It returns the chosen option using a callback
class RadioGroupWidget extends StatelessWidget {
  final List<String> options;
  final String selected;
  final Function(String) updateSelected;

  const RadioGroupWidget({required this.options, required this.selected, required this.updateSelected, super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(children: [
      for (String option in options)
        Row(mainAxisSize: MainAxisSize.min, children: [
          Radio(
              value: option,
              groupValue: selected, // all radio buttons in the group share this value
              activeColor: panelColor,
              onChanged: (value) {
                updateSelected(value as String);
              }),
          Text(option, style: bodyStyle),
          const SizedBox(width: 8),
        ])
    ]);
  }
}

// displayed while we wait for data
class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: SizedBox(width: 60, height: 60, child: CircularProgressIndicator(color: panelColor)));
  }
}

// displayed when a list is empty
class EmptyText extends StatelessWidget {
  final String text;
  const EmptyText({required this.text, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.all(24), child: Text(text, style: bodyStyle));
  }
}

// the buttons in the app bar to change panel and to log out
class PanelButtons extends StatelessWidget {
  final String panel;
  const PanelButtons({required this.panel, super.key});

  void changePanel(BuildContext context) {
    if (panel == 'tutor') {
      openPanel(context, 'student');
    }
    else if (currentUser!.isTutor) {
      openPanel(context, 'tutor');
    }
    else { // not a tutor yet, so open the registration page
      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TutorProfile()));
    }
  }

  String getText() {
    if (panel == 'tutor') {
      return 'Student panel';
    }
    if (currentUser != null && currentUser!.isTutor) {
      return 'Tutor panel';
    }
    return 'Become a tutor';
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      if (panel != 'admin')
        TextButton(
            onPressed: () => changePanel(context),
            child: Text(getText(), style: const TextStyle(color: Colors.white))),
      IconButton(
          onPressed: () {
            logout(() {
              if (!context.mounted) return;
              panelColor = studentColor;
              openFirstPage(context, const Login());
            });
          },
          icon: const Icon(Icons.logout),
          tooltip: 'Log out')
    ]);
  }
}

// a slot drawn like a timetable: the times are on the left, joined by a bar.
// The bar is longer when the session is longer
class SlotCard extends StatelessWidget {
  final Slot slot;
  final String person; // example: with Maya Haddad
  final bool showDate; // displays the date above the card
  final Widget? bottom; // buttons or text below the information
  final VoidCallback? onTap;

  const SlotCard(
      {required this.slot, required this.person, required this.showDate, this.bottom, this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    double barHeight = 20 + slot.getMinutes() * 0.4;
    if (barHeight > 90) {
      barHeight = 90;
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (showDate)
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 8), child: Text(dateText(slot.start), style: headingStyle)),
      InkWell(
          onTap: onTap,
          child: Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: line))),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Column(children: [
                  Text(timeText(slot.start.hour, slot.start.minute),
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: panelColor)),
                  Container(
                      width: 5, height: barHeight, margin: const EdgeInsets.symmetric(vertical: 4), color: panelColor),
                  Text(timeText(slot.end.hour, slot.end.minute), style: quietStyle),
                ]),
                const SizedBox(width: 16),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(slot.subject, style: headingStyle),
                  if (person != '') Text(person, style: bodyStyle),
                  Text(slot.room, style: quietStyle),
                  const SizedBox(height: 6),
                  Seats(slot: slot),
                  if (bottom != null) bottom!,
                ])),
                if (onTap != null) const Icon(Icons.navigate_next, color: quiet),
              ])))
    ]);
  }
}

// one small square for each seat: yellow if it is taken, white if it is free
class Seats extends StatelessWidget {
  final Slot slot;
  const Seats({required this.slot, super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 4, runSpacing: 4, children: [
      for (int i = 0; i < slot.capacity; i++)
        Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
                color: i < slot.booked ? amber : Colors.white, border: Border.all(color: quiet))),
      Text(' ${slot.getSeatsLeft()} of ${slot.capacity} seats free', style: quietStyle),
    ]);
  }
}
