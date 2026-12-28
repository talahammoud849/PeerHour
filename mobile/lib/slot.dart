/*
The Slot class and the functions that get, reserve, save and remove slots.
*/
import 'api.dart';

// class to represent a row from the slots table, with the names of the
// subject, the room and the tutor
class Slot {
  int id;
  int subjectId;
  String subject;
  int roomId;
  String room; // room name and building
  int capacity;
  int booked; // number of students who reserved
  String tutor;
  DateTime start; // campus time. The phone should use the same time zone
  DateTime end;
  List<String> students = []; // only filled for the tutor of the slot

  Slot(this.id, this.subjectId, this.subject, this.roomId, this.room, this.capacity, this.booked, this.tutor,
      this.start, this.end);

  int getSeatsLeft() {
    return capacity - booked;
  }

  int getMinutes() {
    return end.difference(start).inMinutes;
  }

  bool isOver() {
    return end.isBefore(DateTime.now());
  }

  bool hasStarted() {
    return start.isBefore(DateTime.now());
  }

  // minutes from now until the slot starts
  int minutesToStart() {
    return start.difference(DateTime.now()).inMinutes;
  }
}

// creates a slot object from a JSON row
Slot createSlot(dynamic row) {
  return Slot(
      toInt(row['slot_id']),
      toInt(row['subject_id']),
      row['subject_name'],
      toInt(row['room_id']),
      '${row['room_name']}, ${row['building']}',
      toInt(row['capacity']),
      toInt(row['booked']),
      row['tutor_name'],
      DateTime.parse(row['starts_at']),
      DateTime.parse(row['ends_at']));
}

// information about the tutor, displayed before a student reserves
class TutorInfo {
  String major;
  String bio;
  String subjects;
  int sessions; // sessions given so far

  TutorInfo(this.major, this.bio, this.subjects, this.sessions);
}

List<Slot> foundSlots = []; // result of the student's search
List<Slot> mySlots = []; // slots of the tutor who is logged in
Slot? openSlot; // slot displayed in the details page
TutorInfo? openTutor; // its tutor

// gets the slots that match the subject and the preferred time.
// An empty text means that the student has no preference
void searchSlots(Function(bool success, String text) update, int subjectId, String dateFrom, String dateTo,
    String timeFrom, String timeTo) async {
  final answer = await sendRequest('search_slots.php', {
    'subject_id': subjectId == 0 ? '' : subjectId, // 0 means all subjects
    'date_from': dateFrom,
    'date_to': dateTo,
    'time_from': timeFrom,
    'time_to': timeTo,
  });
  foundSlots.clear(); // clear old slots
  if (answer['ok']) {
    for (var row in answer['slots']) {
      foundSlots.add(createSlot(row));
    }
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

void getSlotDetails(Function(bool success, String text) update, int slotId) async {
  final answer = await sendRequest('slot_details.php', {'slot_id': slotId});
  if (answer['ok']) {
    openSlot = createSlot(answer['slot']);
    final tutor = answer['tutor'];
    openTutor = TutorInfo(tutor['major'], tutor['bio'], tutor['subjects'].join(', '), toInt(tutor['sessions_given']));
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

void reserveSlot(Function(bool success, String text) update, int slotId) async {
  final answer = await sendRequest('reserve.php', {'slot_id': slotId});
  if (answer['ok']) {
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

// gets the slots of the tutor, with the students who reserved them
void getMySlots(Function(bool success, String text) update) async {
  final answer = await sendRequest('my_slots.php', {});
  mySlots.clear();
  if (answer['ok']) {
    for (var row in answer['slots']) {
      Slot slot = createSlot(row);
      for (var student in row['students']) {
        slot.students.add('${student['full_name']}\n${student['email']}');
      }
      mySlots.add(slot);
    }
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

// adds a new slot if slotId is 0, else it updates the slot
void saveSlot(Function(bool success, String text) update, int slotId, int subjectId, int roomId, String startsAt,
    String endsAt) async {
  final answer = await sendRequest('save_slot.php', {
    'slot_id': slotId == 0 ? '' : slotId,
    'subject_id': subjectId,
    'room_id': roomId,
    'starts_at': startsAt,
    'ends_at': endsAt,
  });
  if (answer['ok']) {
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

void removeSlot(Function(bool success, String text) update, int slotId) async {
  final answer = await sendRequest('remove_slot.php', {'slot_id': slotId});
  if (answer['ok']) {
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}
