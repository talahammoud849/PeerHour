/*
The form to add or edit a slot. After the tutor picks the day and the times, the
dropdown displays only the rooms that are free.
*/
import 'package:flutter/material.dart';
import 'colors.dart';
import 'formats.dart';
import 'slot.dart';
import 'subject.dart';
import 'tutor.dart';
import 'widgets.dart';

class SlotForm extends StatefulWidget {
  final Slot? slot; // null to add a new slot
  const SlotForm({required this.slot, super.key});

  @override
  State<SlotForm> createState() => _SlotFormState();
}

class _SlotFormState extends State<SlotForm> {
  bool _load = false;
  bool _busy = false;
  int _slotId = 0, _subjectId = 0, _roomId = 0; // 0 means not selected
  DateTime? _day;
  TimeOfDay? _from;
  TimeOfDay? _until;
  String _roomText = 'Pick the day and both times to see the free rooms.';
  int _roomsCount = 0; // changing it displays a new rooms dropdown

  // the subjects are loaded first, then the profile of the tutor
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
      });
    }
    else {
      Navigator.of(context).pop();
      showMessage(context, text);
    }
  }

  // called when we have the free rooms
  void updateRooms(bool success, String text) {
    if (!mounted) return;
    setState(() {
      _roomsCount++;
      _roomText = text;
      if (success && freeRooms.isEmpty) {
        _roomText = 'Every room is used at this time. Pick another time.';
      }
      // forget the selected room if it is not free anymore
      bool found = false;
      for (Room room in freeRooms) {
        if (room.id == _roomId) {
          found = true;
        }
      }
      if (!found) {
        _roomId = 0;
      }
    });
  }

  // called when the API answers the save request
  void updateSave(bool success, String text) {
    if (!mounted) return;
    if (success) {
      showMessage(context, 'Slot saved.');
      Navigator.of(context).pop();
    }
    else {
      setState(() {
        _busy = false;
      });
      showMessage(context, text);
    }
  }

  // example: 2026-12-28 10:00
  String getDateTime(TimeOfDay time) {
    return '${apiDate(_day!)} ${timeText(time.hour, time.minute)}';
  }

  void loadRooms() {
    if (_day != null && _from != null && _until != null) {
      getFreeRooms(updateRooms, _slotId, getDateTime(_from!), getDateTime(_until!));
    }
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
      loadRooms();
    }
  }

  void pickFrom() async {
    TimeOfDay? time =
        await showTimePicker(context: context, initialTime: _from ?? const TimeOfDay(hour: 10, minute: 0));
    if (time != null && mounted) {
      setState(() {
        _from = time;
      });
      loadRooms();
    }
  }

  void pickUntil() async {
    TimeOfDay? time =
        await showTimePicker(context: context, initialTime: _until ?? const TimeOfDay(hour: 11, minute: 0));
    if (time != null && mounted) {
      setState(() {
        _until = time;
      });
      loadRooms();
    }
  }

  void save() {
    if (_subjectId == 0 || _roomId == 0 || _day == null || _from == null || _until == null) {
      showMessage(context, 'Please fill all fields');
      return;
    }
    setState(() {
      _busy = true;
    });
    saveSlot(updateSave, _slotId, _subjectId, _roomId, getDateTime(_from!), getDateTime(_until!));
  }

  @override
  void initState() {
    super.initState();
    if (widget.slot != null) { // fill the form with the slot that we are editing
      Slot slot = widget.slot!;
      _slotId = slot.id;
      _subjectId = slot.subjectId;
      _roomId = slot.roomId;
      _day = slot.start;
      _from = TimeOfDay(hour: slot.start.hour, minute: slot.start.minute);
      _until = TimeOfDay(hour: slot.end.hour, minute: slot.end.minute);
    }
    freeRooms.clear();
    loadRooms();
    getSubjectsAndRooms(updateSubjects);
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
        appBar: AppBar(title: Text(_slotId == 0 ? 'Add a slot' : 'Edit slot'), backgroundColor: panelColor),
        body: _load
            ? ListView(padding: const EdgeInsets.all(20), children: [
                DropdownMenu(
                    width: width - 40,
                    menuHeight: 300,
                    label: const Text('Subject'),
                    initialSelection: _subjectId,
                    onSelected: (id) {
                      _subjectId = id as int;
                    },
                    dropdownMenuEntries: [
                      for (Subject subject in subjects)
                        if (mySubjectIds.contains(subject.id)) // only the subjects of the tutor
                          DropdownMenuEntry(value: subject.id, label: subject.toString()),
                    ]),
                const SizedBox(height: 16),
                PickButton(text: _day == null ? 'Pick a day' : dateText(_day!), onPressed: pickDay),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                      child: PickButton(
                          text: _from == null ? 'Start time' : 'From ${timeText(_from!.hour, _from!.minute)}',
                          onPressed: pickFrom)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: PickButton(
                          text: _until == null ? 'End time' : 'Until ${timeText(_until!.hour, _until!.minute)}',
                          onPressed: pickUntil)),
                ]),
                const SizedBox(height: 16),
                if (_roomText != '') Text(_roomText, style: bodyStyle),
                if (freeRooms.isNotEmpty)
                  DropdownMenu(
                      key: ValueKey(_roomsCount),
                      width: width - 40,
                      menuHeight: 300,
                      label: const Text('Room'),
                      initialSelection: _roomId,
                      onSelected: (id) {
                        _roomId = id as int;
                      },
                      dropdownMenuEntries: [
                        for (Room room in freeRooms) DropdownMenuEntry(value: room.id, label: room.toString()),
                      ]),
                const SizedBox(height: 28),
                MyButton(text: 'Save slot', busy: _busy, onPressed: save),
              ])
            : const Loading());
  }
}
