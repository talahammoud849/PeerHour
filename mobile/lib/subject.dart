/*
The Subject and Room classes. They fill the dropdown menus.
*/
import 'api.dart';

class Subject {
  int id;
  String code;
  String name;

  Subject(this.id, this.code, this.name);

  // toString is used to display the subject in a dropdown menu
  @override
  String toString() {
    return '$code $name';
  }
}

class Room {
  int id;
  String name;
  String building;
  int capacity;

  Room(this.id, this.name, this.building, this.capacity);

  @override
  String toString() {
    return '$name, $building ($capacity seats)';
  }
}

List<Subject> subjects = [];
List<Room> rooms = [];
List<Room> freeRooms = []; // rooms that are free at the time chosen by the tutor

// gets all subjects and rooms
void getSubjectsAndRooms(Function(bool success, String text) update) async {
  final answer = await sendRequest('lookups.php', {});
  if (answer['ok']) {
    subjects.clear();
    rooms.clear();
    for (var row in answer['subjects']) {
      subjects.add(Subject(toInt(row['subject_id']), row['code'], row['name']));
    }
    for (var row in answer['rooms']) {
      rooms.add(Room(toInt(row['room_id']), row['name'], row['building'], toInt(row['capacity'])));
    }
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

// gets the rooms that no other slot uses between startsAt and endsAt.
// slotId is the slot that we are editing, or 0 for a new slot
void getFreeRooms(Function(bool success, String text) update, int slotId, String startsAt, String endsAt) async {
  final answer = await sendRequest('free_rooms.php', {
    'slot_id': slotId == 0 ? '' : slotId,
    'starts_at': startsAt,
    'ends_at': endsAt,
  });
  freeRooms.clear();
  if (answer['ok']) {
    for (var row in answer['rooms']) {
      freeRooms.add(Room(toInt(row['room_id']), row['name'], row['building'], toInt(row['capacity'])));
    }
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}
