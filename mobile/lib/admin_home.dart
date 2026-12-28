import 'package:flutter/material.dart';
import 'admin_charts.dart';
import 'admin_reservations.dart';
import 'admin_tutors.dart';

// the admin panel
class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = const [AdminTutors(), AdminReservations(), AdminCharts()];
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
              NavigationDestination(icon: Icon(Icons.people), label: 'Tutors'),
              NavigationDestination(icon: Icon(Icons.history), label: 'Reservations'),
              NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Top helpers'),
            ]));
  }
}
