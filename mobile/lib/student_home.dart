import 'package:flutter/material.dart';
import 'find_slots.dart';
import 'my_sessions.dart';
import 'reminders.dart';

// the student panel. The bar at the bottom changes the displayed page
class StudentHome extends StatefulWidget {
  const StudentHome({super.key});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  int _page = 0;

  @override
  void initState() {
    super.initState();
    updateReminders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: _page == 0 ? const FindSlots() : const MySessions(),
        bottomNavigationBar: NavigationBar(
            selectedIndex: _page,
            onDestinationSelected: (index) {
              setState(() {
                _page = index;
              });
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.search), label: 'Find a slot'),
              NavigationDestination(icon: Icon(Icons.event_available), label: 'My sessions'),
            ]));
  }
}
