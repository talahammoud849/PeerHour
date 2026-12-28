import 'package:flutter/material.dart';
import 'colors.dart';
import 'formats.dart';
import 'reminders.dart';
import 'slot.dart';
import 'slot_form.dart';
import 'widgets.dart';

// the upcoming slots of the tutor. A slot can't change after a student reserves it
class MySlots extends StatefulWidget {
  const MySlots({super.key});

  @override
  State<MySlots> createState() => _MySlotsState();
}

class _MySlotsState extends State<MySlots> {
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
    getMySlots(update);
  }

  // opens the form to add a slot, or to edit it if slot is not null
  void openForm(Slot? slot) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (context) => SlotForm(slot: slot)));
    if (mounted) {
      updateReminders();
      loadData();
    }
  }

  // called when the API answers the remove request
  void updateRemove(bool success, String text) {
    if (!mounted) return;
    showMessage(context, success ? 'Slot removed.' : text);
    updateReminders();
    loadData();
  }

  void remove(Slot slot) async {
    bool yes = await askUser(context, 'Remove ${slot.subject} on ${dateText(slot.start)}?', 'Remove slot');
    if (yes) {
      removeSlot(updateRemove, slot.id);
    }
  }

  @override
  void initState() {
    super.initState();
    getMySlots(update);
  }

  @override
  Widget build(BuildContext context) {
    // past slots are displayed in the Booked page
    List<Slot> list = [];
    for (Slot slot in mySlots) {
      if (!slot.isOver()) {
        list.add(slot);
      }
    }
    return Scaffold(
        appBar: AppBar(title: const Text('My slots'), backgroundColor: panelColor, actions: [
          IconButton(onPressed: loadData, icon: const Icon(Icons.refresh), tooltip: 'Refresh'),
          const PanelButtons(panel: 'tutor'),
        ]),
        body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
              padding: const EdgeInsets.all(14),
              child: MyButton(text: 'Add a slot', onPressed: () => openForm(null))),
          if (_load && list.isEmpty)
            const EmptyText(text: 'You have no upcoming slots. Add the times when you can help.'),
          Expanded(
              child: _load
                  ? ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) => SlotCard(
                          slot: list[index],
                          person: '',
                          showDate: index == 0 || apiDate(list[index].start) != apiDate(list[index - 1].start),
                          bottom: list[index].booked > 0 || list[index].hasStarted()
                              ? const Text('Reserved or started, so it cannot change', style: quietStyle)
                              : Row(children: [
                                  TextButton(onPressed: () => openForm(list[index]), child: const Text('Edit')),
                                  TextButton(
                                      onPressed: () => remove(list[index]),
                                      child: const Text('Remove', style: TextStyle(color: danger))),
                                ])))
                  : const Loading()),
        ]));
  }
}
