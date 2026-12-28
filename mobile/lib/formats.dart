// functions that convert dates and numbers to text

const List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

// adds a zero to the left of numbers below 10
String twoDigits(int number) {
  if (number < 10) {
    return '0$number';
  }
  return '$number';
}

// example: 2026-12-28, the format used by MySQL
String apiDate(DateTime d) {
  return '${d.year}-${twoDigits(d.month)}-${twoDigits(d.day)}';
}

// example: 09:30
String timeText(int hour, int minute) {
  return '${twoDigits(hour)}:${twoDigits(minute)}';
}

// example: Mon 28 Dec
String dateText(DateTime d) {
  return '${_days[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';
}

// example: 45 min, 1 h or 1 h 30 min
String durationText(int minutes) {
  int hours = minutes ~/ 60; // ~/ divides without a fraction
  int rest = minutes % 60;
  if (hours == 0) {
    return '$rest min';
  }
  if (rest == 0) {
    return '$hours h';
  }
  return '$hours h $rest min';
}
