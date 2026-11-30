import 'package:equatable/equatable.dart';

class QuickAddState extends Equatable {
  const QuickAddState({this.isOpen = false});

  final bool isOpen;

  QuickAddState copyWith({bool? isOpen}) =>
      QuickAddState(isOpen: isOpen ?? this.isOpen);

  @override
  List<Object> get props => [isOpen];
}
