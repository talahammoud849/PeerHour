import 'package:flutter/material.dart';
import 'colors.dart';
import 'formats.dart';
import 'tutor.dart';
import 'widgets.dart';

// charts that display who helped the most, and which subjects needed help
class AdminCharts extends StatefulWidget {
  const AdminCharts({super.key});

  @override
  State<AdminCharts> createState() => _AdminChartsState();
}

class _AdminChartsState extends State<AdminCharts> {
  bool _load = false;
  String _selected = 'Sessions'; // what the first chart measures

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
    getStats(update);
  }

  // the length of the bar of a helper
  int getValue(Helper helper) {
    if (_selected == 'Sessions') {
      return helper.sessions;
    }
    if (_selected == 'Seats') {
      return helper.seats;
    }
    return helper.minutes;
  }

  @override
  void initState() {
    super.initState();
    getStats(update);
  }

  @override
  Widget build(BuildContext context) {
    // the student who helped the most is displayed first
    helpers.sort((a, b) => getValue(b).compareTo(getValue(a)));

    int highest = 1; // the longest bar of the first chart
    for (Helper helper in helpers) {
      if (getValue(helper) > highest) {
        highest = getValue(helper);
      }
    }
    int highestSeats = 1; // the longest bar of the second chart
    for (int seats in subjectSeats) {
      if (seats > highestSeats) {
        highestSeats = seats;
      }
    }

    return Scaffold(
        appBar: AppBar(title: const Text('Top helpers'), backgroundColor: panelColor, actions: [
          IconButton(onPressed: loadData, icon: const Icon(Icons.refresh), tooltip: 'Refresh'),
          const PanelButtons(panel: 'admin'),
        ]),
        body: !_load
            ? const Loading()
            : helpers.isEmpty
                ? const EmptyText(text: 'The charts appear after the first reserved session is over.')
                : ListView(padding: const EdgeInsets.all(20), children: [
                    const Text('Who has helped the most', style: titleStyle),
                    const Text('Finished sessions that students had reserved', style: quietStyle),
                    RadioGroupWidget(
                        options: const ['Sessions', 'Seats', 'Hours'],
                        selected: _selected,
                        updateSelected: (option) {
                          setState(() {
                            _selected = option;
                          });
                        }),
                    const SizedBox(height: 10),
                    for (Helper helper in helpers)
                      ChartBar(
                          name: helper.name,
                          text: _selected == 'Hours' ? durationText(helper.minutes) : '${getValue(helper)}',
                          part: getValue(helper) / highest),
                    const SizedBox(height: 24),
                    const Text('Where help was needed', style: titleStyle),
                    const Text('Reserved seats in finished sessions', style: quietStyle),
                    const SizedBox(height: 16),
                    for (int i = 0; i < subjectNames.length; i++)
                      ChartBar(
                          name: subjectNames[i], text: '${subjectSeats[i]}', part: subjectSeats[i] / highestSeats),
                  ]));
  }
}

// one bar of a chart. It is a Container, and its width depends on the value
class ChartBar extends StatelessWidget {
  final String name;
  final String text; // the value displayed next to the bar
  final double part; // 1 for the longest bar, 0.5 for half of it
  const ChartBar({required this.name, required this.text, required this.part, super.key});

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: bodyStyle),
          const SizedBox(height: 4),
          Row(children: [
            Container(width: width * 0.55 * part, height: 22, color: panelColor),
            const SizedBox(width: 8),
            Text(text, style: headingStyle),
          ])
        ]));
  }
}
