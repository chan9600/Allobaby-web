

DateTime formatDateTime(String timeString) {

  DateTime naive = DateTime.parse(timeString);


  DateTime utcDateTime = DateTime.utc(
    naive.year,
    naive.month,
    naive.day,
    naive.hour,
    naive.minute,
    naive.second,
    naive.millisecond,
    naive.microsecond,
  );


  return utcDateTime.toLocal();
}

String getWeekDayShortName(DateTime date) {
  List<String> weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return weekDays[date.weekday - 1];
}



  int calculateWeekDifference(DateTime date) {
  DateTime today = DateTime.now();
  DateTime oldDate = date;

  int differenceInDays = today.difference(oldDate).inDays;
  int differenceInWeeks = (differenceInDays / 7).floor();

  return differenceInWeeks % 40;
}



