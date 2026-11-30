import 'package:equatable/equatable.dart';

import 'record_time.dart';

class RecordCategory extends Equatable {
  RecordCategory(this.id, String label) : label = requiredRecordText(label) {
    if (id.isEmpty) throw const RecordFailure(RecordIssue.invalid);
  }

  static String customId(int id) => 'custom:$id';

  final String id;
  final String label;

  int? get customKey => id.startsWith('custom:') ? int.tryParse(id.substring(7)) : null;

  @override
  List<Object?> get props => [id, label];
}

abstract interface class CustomCategories {
  Stream<List<RecordCategory>> watch();
  Future<RecordCategory> create(String label);
  Future<void> rename(String id, String label);
}

String requiredRecordText(String value) =>
    optionalRecordText(value) ?? (throw const RecordFailure(RecordIssue.invalid));

String? optionalRecordText(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}

void validateOptionalAmount(int? value, {int minimum = 0, int maximum = 1000000000000}) {
  if (value != null && (value < minimum || value > maximum)) {
    throw const RecordFailure(RecordIssue.invalid);
  }
}
