import 'package:flutter/material.dart';
import 'booked_sessions.dart';
import 'my_slots.dart';
import 'reminders.dart';
import 'tutor_profile.dart';

// the peer tutor panel
class TutorHome extends StatefulWidget {
  const TutorHome({super.key});

  @override
  State<TutorHome> createState() => _TutorHomeState();
}

class _TutorHomeState extends State<TutorHome> {
  int _page = 0;

  // tutors get reminders too
  void prepareReminders() async {
    await askForNotifications();
    await updateReminders();
  }

  @override
  void initState() {
    super.initState();
    prepareReminders();
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = const [MySlots(), BookedSessions(), TutorProfile()];
    return Scaffold(
        body: pages[_page],
        bottomNavigationBar: NavigationBar(
            selectedIndex: _page,
            onDestinationSelected: (index) {
              setState(() {
                _page = index;
              });
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.calendar_today), label: 'My slots'),
              NavigationDestination(icon: Icon(Icons.groups), label: 'Booked'),
              NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
            ]));
  }
}
