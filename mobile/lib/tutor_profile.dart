/*
The page where a student registers as a peer tutor. Tutors use the same page to
edit their profile.
*/
import 'package:flutter/material.dart';
import 'colors.dart';
import 'subject.dart';
import 'tutor.dart';
import 'user.dart';
import 'widgets.dart';

class TutorProfile extends StatefulWidget {
  const TutorProfile({super.key});

  @override
  State<TutorProfile> createState() => _TutorProfileState();
}

class _TutorProfileState extends State<TutorProfile> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controllerMajor = TextEditingController();
  final TextEditingController _controllerBio = TextEditingController();
  bool _load = false;
  bool _busy = false;
  bool _isNew = true; // true if the student is not a tutor yet

  @override
  void dispose() {
    _controllerMajor.dispose();
    _controllerBio.dispose();
    super.dispose();
  }

  // the subjects are loaded first, then the profile
  void updateSubjects(bool success, String text) {
    if (success) {
      getTutorProfile(update);
    }
    else {
      update(false, text);
    }
  }

  void update(bool success, String text) {
    if (!mounted) return;
    if (success) {
      setState(() {
        _load = true;
        _controllerMajor.text = myMajor;
        _controllerBio.text = myBio;
      });
    }
    else {
      showMessage(context, text);
    }
  }

  // called when the API answers the save request
  void updateSave(bool success, String text) {
    if (!mounted) return;
    setState(() {
      _busy = false;
    });
    if (!success) {
      showMessage(context, text);
    }
    else if (_isNew) {
      showMessage(context, 'You are now a peer tutor.');
      openPanel(context, 'tutor');
    }
    else {
      showMessage(context, 'Profile saved.');
    }
  }

  void save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (mySubjectIds.isEmpty) {
      showMessage(context, 'Select at least one subject');
      return;
    }
    setState(() {
      _busy = true;
    });
    saveTutorProfile(updateSave, _controllerMajor.text.trim(), _controllerBio.text.trim(), mySubjectIds);
  }

  @override
  void initState() {
    super.initState();
    if (currentUser != null) {
      _isNew = !currentUser!.isTutor;
    }
    getSubjectsAndRooms(updateSubjects);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            title: Text(_isNew ? 'Become a tutor' : 'My profile'),
            backgroundColor: panelColor,
            actions: [if (!_isNew) const PanelButtons(panel: 'tutor')]),
        body: _load
            ? Form(
                key: _formKey,
                child: ListView(padding: const EdgeInsets.all(20), children: [
                  MyTextField(
                      controller: _controllerMajor,
                      label: 'Your major',
                      validator: (text) {
                        if (text == null || text.trim().length < 2) {
                          return 'Enter your major';
                        }
                        return null;
                      }),
                  const SizedBox(height: 14),
                  MyTextField(
                      controller: _controllerBio,
                      label: 'Introduction (optional)',
                      keyboard: TextInputType.multiline,
                      lines: 3,
                      validator: (text) {
                        if (text != null && text.length > 400) {
                          return 'Use 400 characters or less';
                        }
                        return null;
                      }),
                  const SizedBox(height: 14),
                  const Text('Subjects you can help with', style: headingStyle),
                  for (Subject subject in subjects)
                    Row(children: [
                      Checkbox(
                          value: mySubjectIds.contains(subject.id),
                          activeColor: panelColor,
                          onChanged: (bool? value) {
                            setState(() {
                              if (value as bool) {
                                mySubjectIds.add(subject.id);
                              }
                              else {
                                mySubjectIds.remove(subject.id);
                              }
                            });
                          }),
                      Expanded(child: Text(subject.toString(), style: bodyStyle)),
                    ]),
                  const SizedBox(height: 20),
                  MyButton(text: _isNew ? 'Register as a tutor' : 'Save profile', busy: _busy, onPressed: save),
                ]))
            : const Loading());
  }
}
