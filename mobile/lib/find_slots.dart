/*
The student selects a subject and a preferred time, then presses Search.
The API returns only slots that the student can reserve.
*/
import 'package:flutter/material.dart';
import 'colors.dart';
import 'formats.dart';
import 'slot.dart';
import 'slot_details.dart';
import 'subject.dart';
import 'widgets.dart';

class FindSlots extends StatefulWidget {
  const FindSlots({super.key});

  @override
  State<FindSlots> createState() => _FindSlotsState();
}

class _FindSlotsState extends State<FindSlots> {
  bool _load = false; // used to show the slots or the progress circle
  bool _loadSubjects = false;
  int _subjectId = 0; // 0 means all subjects
  DateTime? _day; // null means any day
  TimeOfDay? _from; // null means any time
  TimeOfDay? _until;
  int _clearCount = 0; // changing it resets the dropdown

  void updateSubjects(bool success, String text) {
    if (!mounted) return;
    setState(() {
      _loadSubjects = success;
    });
    if (!success) {
      showMessage(context, text);
    }
  }

  void update(bool success, String text) {
    if (!mounted) return;
    setState(() {
      _load = true;
    });
    if (!success) {
      showMessage(context, text);
    }
  }

  // called by the Search button
  void search() {
    setState(() {
      _load = false; // show the progress circle
    });
    startSearch();
  }

  void startSearch() {
    if (!_loadSubjects) {
      getSubjectsAndRooms(updateSubjects);
    }
    // if no day is selected, we search the next 21 days
    DateTime firstDay = DateTime.now();
    DateTime lastDay = firstDay.add(const Duration(days: 20));
    if (_day != null) {
      firstDay = _day!;
      lastDay = _day!;
    }
    String timeFrom = _from == null ? '' : timeText(_from!.hour, _from!.minute);
    String timeTo = _until == null ? '' : timeText(_until!.hour, _until!.minute);
    searchSlots(update, _subjectId, apiDate(firstDay), apiDate(lastDay), timeFrom, timeTo);
  }

  void clear() {
    _subjectId = 0;
    _day = null;
    _from = null;
    _until = null;
    _clearCount++;
    search();
  }

  void pickDay() async {
    DateTime? day = await showDatePicker(
        context: context,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 180)),
        initialDate: _day);
    if (day != null && mounted) {
      setState(() {
        _day = day;
      });
    }
  }

  void pickFrom() async {
    TimeOfDay? time =
        await showTimePicker(context: context, initialTime: _from ?? const TimeOfDay(hour: 9, minute: 0));
    if (time != null && mounted) {
      setState(() {
        _from = time;
      });
    }
  }

  void pickUntil() async {
    TimeOfDay? time =
        await showTimePicker(context: context, initialTime: _until ?? const TimeOfDay(hour: 17, minute: 0));
    if (time != null && mounted) {
      setState(() {
        _until = time;
      });
    }
  }

  // opens the details page, then searches again because the seats may change
  void openDetails(Slot slot) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (context) => SlotDetails(slotId: slot.id)));
    if (mounted) {
      search();
    }
  }

  @override
  void initState() {
    super.initState();
    startSearch();
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
        appBar: AppBar(
            title: const Text('Find a slot'),
            backgroundColor: panelColor,
            actions: const [PanelButtons(panel: 'student')]),
        body: Column(children: [
          Container(
              color: Colors.white,
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                DropdownMenu(
                    key: ValueKey('$_loadSubjects $_clearCount'),
                    width: width - 24,
                    menuHeight: 300,
                    label: const Text('Subject'),
                    initialSelection: _subjectId,
                    onSelected: (id) {
                      _subjectId = id as int;
                    },
                    dropdownMenuEntries: [
                      const DropdownMenuEntry(value: 0, label: 'All subjects'),
                      for (Subject subject in subjects)
                        DropdownMenuEntry(value: subject.id, label: subject.toString()),
                    ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: PickButton(text: _day == null ? 'Any day' : dateText(_day!), onPressed: pickDay)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: PickButton(
                          text: _from == null ? 'From' : 'From ${timeText(_from!.hour, _from!.minute)}',
                          onPressed: pickFrom)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: PickButton(
                          text: _until == null ? 'Until' : 'Until ${timeText(_until!.hour, _until!.minute)}',
                          onPressed: pickUntil)),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: MyButton(text: 'Search', busy: !_load, onPressed: search)),
                  TextButton(onPressed: clear, child: const Text('Clear')),
                ])
              ])),
          Expanded(child: _load ? ShowFoundSlots(openDetails: openDetails) : const Loading()),
        ]));
  }
}

// shows the slots stored in the foundSlots list as a ListView
class ShowFoundSlots extends StatelessWidget {
  final Function(Slot) openDetails;
  const ShowFoundSlots({required this.openDetails, super.key});

  @override
  Widget build(BuildContext context) {
    if (foundSlots.isEmpty) {
      return const EmptyText(text: 'No free slot matches. Try another day or a wider time.');
    }
    return ListView.builder(
        itemCount: foundSlots.length,
        itemBuilder: (context, index) => SlotCard(
            slot: foundSlots[index],
            person: 'with ${foundSlots[index].tutor}',
            // show the date only above the first slot of each day
            showDate: index == 0 || apiDate(foundSlots[index].start) != apiDate(foundSlots[index - 1].start),
            onTap: () => openDetails(foundSlots[index])));
  }
}
