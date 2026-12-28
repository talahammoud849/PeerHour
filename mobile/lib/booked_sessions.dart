import 'package:flutter/material.dart';
import 'colors.dart';
import 'formats.dart';
import 'slot.dart';
import 'widgets.dart';

// the sessions that students reserved, with the names of the students
class BookedSessions extends StatefulWidget {
  const BookedSessions({super.key});

  @override
  State<BookedSessions> createState() => _BookedSessionsState();
}

class _BookedSessionsState extends State<BookedSessions> {
  bool _load = false;
  String _selected = 'Upcoming';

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
    getMySlots(update);
  }

  @override
  void initState() {
    super.initState();
    getMySlots(update);
  }

  @override
  Widget build(BuildContext context) {
    List<Slot> list = [];
    for (Slot slot in mySlots) {
      if (slot.booked > 0 && slot.isOver() == (_selected == 'Past')) {
        list.add(slot);
      }
    }
    return Scaffold(
        appBar: AppBar(title: const Text('Booked'), backgroundColor: panelColor, actions: [
          IconButton(onPressed: loadData, icon: const Icon(Icons.refresh), tooltip: 'Refresh'),
          const PanelButtons(panel: 'tutor'),
        ]),
        body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          RadioGroupWidget(
              options: const ['Upcoming', 'Past'],
              selected: _selected,
              updateSelected: (option) {
                setState(() {
                  _selected = option;
                });
              }),
          if (_load && list.isEmpty) const EmptyText(text: 'No reserved sessions to show.'),
          Expanded(
              child: _load
                  ? ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) => SlotCard(
                          slot: list[index],
                          person: '',
                          showDate: index == 0 || apiDate(list[index].start) != apiDate(list[index - 1].start),
                          bottom: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            for (String student in list[index].students)
                              Padding(
                                  padding: const EdgeInsets.only(top: 8), child: Text(student, style: bodyStyle)),
                          ])))
                  : const Loading()),
        ]));
  }
}
