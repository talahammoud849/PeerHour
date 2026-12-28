import 'package:flutter/material.dart';
import 'colors.dart';
import 'formats.dart';
import 'tutor.dart';
import 'widgets.dart';

// all the students who registered to help others
class AdminTutors extends StatefulWidget {
  const AdminTutors({super.key});

  @override
  State<AdminTutors> createState() => _AdminTutorsState();
}

class _AdminTutorsState extends State<AdminTutors> {
  bool _load = false;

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
    getTutors(update);
  }

  @override
  void initState() {
    super.initState();
    getTutors(update);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text('Tutors'), backgroundColor: panelColor, actions: [
          IconButton(onPressed: loadData, icon: const Icon(Icons.refresh), tooltip: 'Refresh'),
          const PanelButtons(panel: 'admin'),
        ]),
        body: _load ? const ShowTutors() : const Loading());
  }
}

// shows the tutors list as a ListView
class ShowTutors extends StatelessWidget {
  const ShowTutors({super.key});

  @override
  Widget build(BuildContext context) {
    if (tutors.isEmpty) {
      return const EmptyText(text: 'No student has registered as a tutor yet.');
    }
    return ListView.builder(
        itemCount: tutors.length,
        itemBuilder: (context, index) => InkWell(
            onTap: () {
              // we send the tutor to the next page using its constructor
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (context) => TutorSlots(tutor: tutors[index])));
            },
            child: Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: line))),
                child: Row(children: [
                  Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tutors[index].name, style: headingStyle),
                    Text(tutors[index].major, style: bodyStyle),
                    Text(tutors[index].subjects, style: quietStyle),
                    Text('Upcoming slots: ${tutors[index].slots.length}', style: quietStyle),
                  ])),
                  const Icon(Icons.navigate_next, color: quiet),
                ]))));
  }
}

// the page of one tutor, with the available time slots
class TutorSlots extends StatelessWidget {
  final Tutor tutor;
  const TutorSlots({required this.tutor, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: Text(tutor.name), backgroundColor: panelColor),
        body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tutor.email, style: bodyStyle),
                if (tutor.bio != '') Text(tutor.bio, style: quietStyle),
              ])),
          if (tutor.slots.isEmpty) const EmptyText(text: 'This tutor has no upcoming slots.'),
          Expanded(
              child: ListView.builder(
                  itemCount: tutor.slots.length,
                  itemBuilder: (context, index) => SlotCard(
                      slot: tutor.slots[index],
                      person: '',
                      showDate:
                          index == 0 || apiDate(tutor.slots[index].start) != apiDate(tutor.slots[index - 1].start)))),
        ]));
  }
}
