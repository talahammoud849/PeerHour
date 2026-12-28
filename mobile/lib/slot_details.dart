import 'package:flutter/material.dart';
import 'colors.dart';
import 'formats.dart';
import 'reminders.dart';
import 'slot.dart';
import 'widgets.dart';

// displays the tutor, the room and the free seats before the student reserves
class SlotDetails extends StatefulWidget {
  final int slotId;
  const SlotDetails({required this.slotId, super.key});

  @override
  State<SlotDetails> createState() => _SlotDetailsState();
}

class _SlotDetailsState extends State<SlotDetails> {
  bool _load = false;
  bool _busy = false;

  void update(bool success, String text) {
    if (!mounted) return;
    if (success) {
      setState(() {
        _load = true;
      });
    }
    else {
      Navigator.of(context).pop(); // the slot is not available anymore
      showMessage(context, text);
    }
  }

  // called when the API answers the reservation request
  void updateReserve(bool success, String text) async {
    if (success) {
      bool allowed = await askForNotifications();
      await updateReminders();
      if (!mounted) return;
      if (openSlot!.minutesToStart() < 60) {
        showMessage(context, 'Seat reserved. It starts in less than an hour.');
      }
      else if (allowed) {
        showMessage(context, 'Seat reserved. You will get a reminder 1 hour before.');
      }
      else {
        showMessage(context, 'Seat reserved. Turn on notifications to get a reminder.');
      }
      Navigator.of(context).pop();
    }
    else {
      if (!mounted) return;
      setState(() {
        _busy = false;
      });
      showMessage(context, text);
    }
  }

  void reserve() {
    setState(() {
      _busy = true;
    });
    reserveSlot(updateReserve, widget.slotId);
  }

  @override
  void initState() {
    super.initState();
    getSlotDetails(update, widget.slotId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text('Slot details'), backgroundColor: panelColor),
        body: _load
            ? ListView(padding: const EdgeInsets.all(20), children: [
                Text(openSlot!.subject, style: titleStyle),
                const SizedBox(height: 12),
                Text(
                    '${dateText(openSlot!.start)}, ${timeText(openSlot!.start.hour, openSlot!.start.minute)}'
                    ' to ${timeText(openSlot!.end.hour, openSlot!.end.minute)}',
                    style: headingStyle),
                Text(durationText(openSlot!.getMinutes()), style: bodyStyle),
                const SizedBox(height: 12),
                Text(openSlot!.room, style: headingStyle),
                const SizedBox(height: 6),
                Seats(slot: openSlot!),
                const SizedBox(height: 16),
                const Divider(color: line),
                const SizedBox(height: 16),
                Text(openSlot!.tutor, style: headingStyle),
                Text('Studies ${openTutor!.major}', style: bodyStyle),
                const SizedBox(height: 6),
                if (openTutor!.bio != '') Text(openTutor!.bio, style: bodyStyle),
                const SizedBox(height: 6),
                Text('Helps with: ${openTutor!.subjects}', style: quietStyle),
                Text('Sessions given: ${openTutor!.sessions}', style: quietStyle),
                const SizedBox(height: 28),
                MyButton(text: 'Reserve seat', busy: _busy, onPressed: reserve),
              ])
            : const Loading());
  }
}
