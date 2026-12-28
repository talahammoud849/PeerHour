/*
Functions for the tutor's profile, and the classes that the admin pages use to
display the tutors and the charts.
*/
import 'api.dart';
import 'slot.dart';
import 'user.dart';

// the profile of the tutor who is logged in
String myMajor = '';
String myBio = '';
List<int> mySubjectIds = [];

void getTutorProfile(Function(bool success, String text) update) async {
  final answer = await sendRequest('tutor_profile.php', {});
  if (answer['ok']) {
    final profile = answer['profile'];
    myMajor = profile['major'];
    myBio = profile['bio'];
    mySubjectIds.clear();
    for (var id in profile['subject_ids']) {
      mySubjectIds.add(toInt(id));
    }
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

// registers the student as a tutor, or updates the profile
void saveTutorProfile(
    Function(bool success, String text) update, String major, String bio, List<int> subjectIds) async {
  final answer = await sendRequest('save_tutor_profile.php', {
    'major': major,
    'bio': bio,
    'subject_ids': subjectIds,
  });
  if (answer['ok']) {
    setUser(answer['user']); // the user is now a tutor
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

// a tutor displayed to the admin
class Tutor {
  String name;
  String email;
  String major;
  String bio;
  String subjects;
  List<Slot> slots = []; // available time slots

  Tutor(this.name, this.email, this.major, this.bio, this.subjects);
}

List<Tutor> tutors = [];

void getTutors(Function(bool success, String text) update) async {
  final answer = await sendRequest('admin_tutors.php', {});
  tutors.clear();
  if (answer['ok']) {
    for (var row in answer['tutors']) {
      Tutor tutor = Tutor(row['full_name'], row['email'], row['major'], row['bio'], row['subjects'].join(', '));
      for (var slotRow in row['slots']) {
        tutor.slots.add(createSlot(slotRow));
      }
      tutors.add(tutor);
    }
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}

// how much a tutor has helped. Displayed in the charts
class Helper {
  String name;
  int sessions;
  int seats;
  int minutes;

  Helper(this.name, this.sessions, this.seats, this.minutes);
}

List<Helper> helpers = [];
List<String> subjectNames = []; // for the second chart
List<int> subjectSeats = [];

void getStats(Function(bool success, String text) update) async {
  final answer = await sendRequest('admin_stats.php', {});
  helpers.clear();
  subjectNames.clear();
  subjectSeats.clear();
  if (answer['ok']) {
    for (var row in answer['helpers']) {
      helpers.add(Helper(row['full_name'], toInt(row['sessions']), toInt(row['seats']), toInt(row['minutes'])));
    }
    for (var row in answer['subjects']) {
      subjectNames.add('${row['code']} ${row['name']}');
      subjectSeats.add(toInt(row['seats']));
    }
    update(true, '');
  }
  else {
    update(false, answer['error']);
  }
}
