/*
The Reservation class, with the functions used by students and by the admin.
*/
import 'api.dart';
import 'slot.dart';

class Reservation {
  int id;
  bool cancelled;
  String student; // only filled for the admin
  Slot slot;

  Reservation(this.id, this.cancelled, this.student, this.slot);

  // active, past or cancelled
  String getState() {
    if (cancelled) {
      return 'cancelled';
    }
    if (slot.isOver()) {
      return 'past';
    }
    return 'active';
  }
}

List<Reservation> myReservations = []; // reservations of the student
List<Reservation> allReservations = []; // reservations displayed to the admin

void getMyReservations(Function(bool success, String text) update) async {
  final answer = await sendRequest('my_reservations.php', {});
  myReservations.clear();
  if (answer['ok']) {
    for (var row in answer['reservations']) {
      myReservations.add(Reservation(
          toInt(row['reservation_id']), row['reservation_status'] == 'cancelled', '', createSlot(row)));
    }
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

void cancelReservation(Function(bool success, String text) update, int reservationId) async {
  final answer = await sendRequest('cancel_reservation.php', {'reservation_id': reservationId});
  if (answer['ok']) {
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

// gets the reservation history for the admin. 0 and empty text mean no filter
void getAllReservations(Function(bool success, String text) update, String state, int subjectId, int roomId,
    String dateFrom, String dateTo) async {
  final answer = await sendRequest('admin_reservations.php', {
    'state': state,
    'subject_id': subjectId == 0 ? '' : subjectId,
    'room_id': roomId == 0 ? '' : roomId,
    'date_from': dateFrom,
    'date_to': dateTo,
  });
  allReservations.clear();
  if (answer['ok']) {
    for (var row in answer['reservations']) {
      allReservations.add(Reservation(toInt(row['reservation_id']), row['reservation_status'] == 'cancelled',
          row['student_name'], createSlot(row)));
    }
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}
