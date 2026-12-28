import 'package:flutter/material.dart';
import 'colors.dart';
import 'formats.dart';
import 'reservation.dart';
import 'subject.dart';
import 'widgets.dart';

// the reservation history. The admin can filter it by state, subject, room and date
class AdminReservations extends StatefulWidget {
  const AdminReservations({super.key});

  @override
  State<AdminReservations> createState() => _AdminReservationsState();
}

class _AdminReservationsState extends State<AdminReservations> {
  bool _load = false;
  bool _loadSubjects = false;
  String _state = 'All'; // selected radio button
  int _subjectId = 0, _roomId = 0; // 0 means all
  DateTime? _firstDay;
  DateTime? _lastDay;
  int _clearCount = 0; // changing it resets the dropdowns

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
    getAllReservations(
        update,
        _state.toLowerCase(),
        _subjectId,
        _roomId,
        _firstDay == null ? '' : apiDate(_firstDay!),
        _lastDay == null ? '' : apiDate(_lastDay!));
  }

  void clear() {
    _state = 'All';
    _subjectId = 0;
    _roomId = 0;
    _firstDay = null;
    _lastDay = null;
    _clearCount++;
    search();
  }

  void pickFirstDay() async {
    DateTime? day = await showDatePicker(
        context: context,
        firstDate: DateTime(2025),
        lastDate: DateTime.now().add(const Duration(days: 180)),
        initialDate: _firstDay);
    if (day != null && mounted) {
      setState(() {
        _firstDay = day;
      });
    }
  }

  void pickLastDay() async {
    DateTime? day = await showDatePicker(
        context: context,
        firstDate: DateTime(2025),
        lastDate: DateTime.now().add(const Duration(days: 180)),
        initialDate: _lastDay);
    if (day != null && mounted) {
      setState(() {
        _lastDay = day;
      });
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
            title: const Text('Reservations'),
            backgroundColor: panelColor,
            actions: const [PanelButtons(panel: 'admin')]),
        // the filters and the reservations scroll together
        body: ListView(children: [
          Container(
              color: Colors.white,
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                RadioGroupWidget(
                    options: const ['All', 'Active', 'Past', 'Cancelled'],
                    selected: _state,
                    updateSelected: (option) {
                      setState(() {
                        _state = option;
                      });
                    }),
                const SizedBox(height: 8),
                DropdownMenu(
                    key: ValueKey('subject $_loadSubjects $_clearCount'),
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
                DropdownMenu(
                    key: ValueKey('room $_loadSubjects $_clearCount'),
                    width: width - 24,
                    menuHeight: 300,
                    label: const Text('Room'),
                    initialSelection: _roomId,
                    onSelected: (id) {
                      _roomId = id as int;
                    },
                    dropdownMenuEntries: [
                      const DropdownMenuEntry(value: 0, label: 'All rooms'),
                      for (Room room in rooms) DropdownMenuEntry(value: room.id, label: room.toString()),
                    ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                      child: PickButton(
                          text: _firstDay == null ? 'First day' : 'From ${dateText(_firstDay!)}',
                          onPressed: pickFirstDay)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: PickButton(
                          text: _lastDay == null ? 'Last day' : 'To ${dateText(_lastDay!)}',
                          onPressed: pickLastDay)),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: MyButton(text: 'Search', busy: !_load, onPressed: search)),
                  TextButton(onPressed: clear, child: const Text('Clear')),
                ])
              ])),
          if (!_load) const Padding(padding: EdgeInsets.all(40), child: Loading()),
          if (_load && allReservations.isEmpty) const EmptyText(text: 'No reservation matches.'),
          if (_load)
            for (int i = 0; i < allReservations.length; i++)
              SlotCard(
                  slot: allReservations[i].slot,
                  person: '${allReservations[i].student} with ${allReservations[i].slot.tutor}',
                  showDate: i == 0 ||
                      apiDate(allReservations[i].slot.start) != apiDate(allReservations[i - 1].slot.start),
                  bottom: Text('State: ${allReservations[i].getState()}',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: allReservations[i].cancelled ? danger : ink))),
        ]));
  }
}
