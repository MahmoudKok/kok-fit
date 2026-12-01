import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/reminder.dart';
import '../domain/reminder_notifications.dart';
import '../domain/reminder_repository.dart';

sealed class RemindersEvent {
  const RemindersEvent();
}

final class RemindersRefresh extends RemindersEvent {
  const RemindersRefresh({this.copy, this.requestPermission = false});

  final ReminderNotificationCopy? copy;
  final bool requestPermission;
}

final class ReminderSaved extends RemindersEvent {
  const ReminderSaved(this.reminder, {this.requestPermission = false});

  final Reminder reminder;
  final bool requestPermission;
}

final class ReminderDeleted extends RemindersEvent {
  const ReminderDeleted(this.id);

  final int id;
}

final class ReminderSettingsOpened extends RemindersEvent {
  const ReminderSettingsOpened();
}

class RemindersState extends Equatable {
  const RemindersState({
    this.reminders = const [],
    this.delivery,
    this.ready = false,
    this.busy = false,
    this.storageFailed = false,
  });

  final List<Reminder> reminders;
  final ReminderDelivery? delivery;
  final bool ready;
  final bool busy;
  final bool storageFailed;

  RemindersState copyWith({
    List<Reminder>? reminders,
    ReminderDelivery? delivery,
    bool? ready,
    bool? busy,
    bool? storageFailed,
  }) => RemindersState(
    reminders: reminders ?? this.reminders,
    delivery: delivery ?? this.delivery,
    ready: ready ?? this.ready,
    busy: busy ?? this.busy,
    storageFailed: storageFailed ?? this.storageFailed,
  );

  @override
  List<Object?> get props => [reminders, delivery, ready, busy, storageFailed];
}

class RemindersBloc extends Bloc<RemindersEvent, RemindersState> {
  RemindersBloc(this._repository, this._notifications) : super(const RemindersState()) {
    on<RemindersEvent>(_handle, transformer: (events, mapper) => events.asyncExpand(mapper));
  }

  final ReminderRepository _repository;
  final ReminderNotifications _notifications;
  ReminderNotificationCopy? _copy;

  Future<void> _handle(RemindersEvent event, Emitter<RemindersState> emit) async {
    emit(state.copyWith(busy: true, storageFailed: false));
    if (event is ReminderSettingsOpened) {
      try {
        await _notifications.openSettings();
      } catch (_) {
        emit(state.copyWith(delivery: ReminderDelivery.failed));
      }
      emit(state.copyWith(busy: false));
      return;
    }

    var requestPermission = false;
    try {
      switch (event) {
        case RemindersRefresh(:final copy, requestPermission: final request):
          _copy = copy ?? _copy;
          requestPermission = request;
        case ReminderSaved(:final reminder, requestPermission: final request):
          await _repository.save(reminder);
          requestPermission = request;
        case ReminderDeleted(:final id):
          await _repository.delete(id);
        case ReminderSettingsOpened():
          break;
      }
      emit(state.copyWith(reminders: await _repository.readAll(), ready: true));
    } catch (_) {
      emit(state.copyWith(busy: false, storageFailed: true));
      return;
    }

    final copy = _copy;
    if (copy == null) {
      emit(state.copyWith(busy: false));
      return;
    }
    ReminderDelivery delivery;
    try {
      delivery = await _notifications.reconcile(
        state.reminders, copy, requestPermission: requestPermission,
      );
    } catch (_) {
      delivery = ReminderDelivery.failed;
    }
    emit(state.copyWith(delivery: delivery, busy: false));
  }
}
