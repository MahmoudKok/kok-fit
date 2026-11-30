import '../domain/record_time.dart';

class LoggingRequest {
  const LoggingRequest({this.date, this.id});

  final DateTime? date;
  final int? id;

  RecordTime initialTime() {
    final now = DateTime.now();
    final selected = date;
    return RecordTime.local(selected == null
        ? now
        : DateTime(selected.year, selected.month, selected.day, now.hour, now.minute));
  }
}
