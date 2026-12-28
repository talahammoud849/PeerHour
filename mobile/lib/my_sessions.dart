import 'package:flutter/material.dart';
import 'colors.dart';
import 'formats.dart';
import 'reminders.dart';
import 'reservation.dart';
import 'slot.dart';
import 'widgets.dart';

// the reservations of the student: upcoming, past or cancelled
class MySessions extends StatefulWidget {
  const MySessions({super.key});

  @override
  State<MySessions> createState() => _MySessionsState();
}

class _MySessionsState extends State<MySessions> {
  bool _load = false;
  String _selected = 'Upcoming'; // selected radio button

  void update(bool success, String text) {
    if (!mounted) return;
    setState(() {
      _load = true;
    });
    if (!success) {
      showMessage(context, text);
    }
  }

  void loadData() {
    setState(() {
      _load = false;
    });
    getMyReservations(update);
  }

  // called when the API answers the cancel request
  void updateCancel(bool success, String text) {
    if (!mounted) return;
    showMessage(context, success ? 'Reservation cancelled.' : text);
    updateReminders(); // remove the reminder from the phone
    loadData();
  }

  void cancel(Reservation reservation) async {
    bool yes = await askUser(
        context, 'Cancel ${reservation.slot.subject} on ${dateText(reservation.slot.start)}?', 'Cancel reservation');
    if (yes) {
      cancelReservation(updateCancel, reservation.id);
    }
  }

  // returns the reservations that match the selected radio button
  List<Reservation> getSelected() {
    List<Reservation> result = [];
    for (Reservation r in myReservations) {
      if (_selected == 'Upcoming' && r.getState() == 'active') {
        result.add(r);
      }
      if (_selected == 'Past' && r.getState() == 'past') {
        result.add(r);
      }
      if (_selected == 'Cancelled' && r.getState() == 'cancelled') {
        result.add(r);
      }
    }
    return result;
  }

  @override
  void initState() {
    super.initState();
    getMyReservations(update);
  }

  @override
  Widget build(BuildContext context) {
    List<Reservation> list = getSelected();
    return Scaffold(
        appBar: AppBar(title: const Text('My sessions'), backgroundColor: panelColor, actions: [
          IconButton(onPressed: loadData, icon: const Icon(Icons.refresh), tooltip: 'Refresh'),
          const PanelButtons(panel: 'student'),
        ]),
        body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          RadioGroupWidget(
              options: const ['Upcoming', 'Past', 'Cancelled'],
              selected: _selected,
              updateSelected: (option) {
                setState(() {
                  _selected = option;
                });
              }),
          if (_load && list.isEmpty) const EmptyText(text: 'Nothing to show here yet.'),
          Expanded(
              child: _load
                  ? ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) => SlotCard(
                          slot: list[index].slot,
                          person: 'with ${list[index].slot.tutor}',
                          showDate: index == 0 ||
                              apiDate(list[index].slot.start) != apiDate(list[index - 1].slot.start),
                          bottom: _selected == 'Upcoming'
                              ? UpcomingInfo(slot: list[index].slot, cancel: () => cancel(list[index]))
                              : null))
                  : const Loading()),
        ]));
  }
}

// the time of the reminder and the cancel button
class UpcomingInfo extends StatelessWidget {
  final Slot slot;
  final VoidCallback cancel;
  const UpcomingInfo({required this.slot, required this.cancel, super.key});

  String getText() {
    if (slot.hasStarted()) {
      return 'In progress';
    }
    if (slot.minutesToStart() < 60) {
      return 'Starts in ${slot.minutesToStart() + 1} minutes';
    }
    DateTime reminder = slot.start.subtract(const Duration(hours: 1));
    return 'Reminder at ${timeText(reminder.hour, reminder.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 6),
      Text(getText(), style: const TextStyle(color: ink, fontWeight: FontWeight.w600)),
      if (!slot.hasStarted())
        TextButton(
            onPressed: cancel, child: const Text('Cancel reservation', style: TextStyle(color: danger))),
    ]);
  }
}
