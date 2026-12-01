import '../../../logging/domain/record_category.dart';
import '../../../logging/domain/record_time.dart';
import '../entities/activity.dart';

abstract interface class ActivityRepository {
  CustomCategories get categories;

  Future<int> create(ActivityDraft draft, {RecordCategory? copiedCategory});
  Future<Activity> read(int id);
  Future<void> update(int id, ActivityDraft draft);
  Future<void> delete(int id);

  Stream<List<Activity>> watchHistory({int? limit});
  Stream<List<Activity>> watchRange(RecordDateRange range);
}
