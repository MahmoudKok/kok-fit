import '../../activity/domain/entities/activity.dart';
import '../../nutrition/domain/entities/meal.dart';
import '../domain/record_time.dart';

class LoggingRequest {
  const LoggingRequest({this.date, this.id, this.mealSeed, this.activitySeed});

  final DateTime? date;
  final int? id;
  final MealDetails? mealSeed;
  final ActivityDraft? activitySeed;

  RecordTime initialTime({DateTime? now}) {
    final current = (now ?? DateTime.now()).toLocal();
    final selected = date;
    return RecordTime.local(selected == null
        ? current
        : DateTime(selected.year, selected.month, selected.day, current.hour, current.minute,
            current.second, current.millisecond, current.microsecond));
  }
}
