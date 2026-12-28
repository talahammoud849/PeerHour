import 'package:flutter_test/flutter_test.dart';
import 'package:peerhour/formats.dart';
import 'package:peerhour/slot.dart';

void main() {
  test('dates and durations are displayed correctly', () {
    expect(apiDate(DateTime(2027, 1, 4)), '2027-01-04');
    expect(dateText(DateTime(2027, 1, 4)), 'Mon 4 Jan');
    expect(timeText(9, 5), '09:05');
    expect(durationText(45), '45 min');
    expect(durationText(60), '1 h');
    expect(durationText(90), '1 h 30 min');
  });

  test('a slot is created from a JSON row', () {
    Slot slot = createSlot({
      'slot_id': '7', 'subject_id': 1, 'subject_name': 'Mobile Applications', 'room_id': 2, 'room_name': 'Room 112',
      'building': 'Library', 'capacity': 4, 'booked': 3, 'tutor_name': 'Lea Khoury',
      'starts_at': '2026-12-28 10:00:00', 'ends_at': '2026-12-28 11:30:00',
    });
    expect(slot.id, 7);
    expect(slot.getMinutes(), 90);
    expect(slot.getSeatsLeft(), 1);
    expect(slot.room, 'Room 112, Library');
  });
}
