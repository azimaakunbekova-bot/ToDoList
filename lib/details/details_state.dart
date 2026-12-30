
class TodoDetailsState {
  final TodoDetailsStatus status;
  final bool isDeleted;
  final String? errorMessage;

  const TodoDetailsState({
    this.status = TodoDetailsStatus.initial,
    this.isDeleted = false,
    this.errorMessage,
  });

  TodoDetailsState copyWith({
    TodoDetailsStatus? status,
    bool? isDeleted,
    String? errorMessage,
  }) {
    return TodoDetailsState(
      status: status ?? this.status,
      isDeleted: isDeleted ?? this.isDeleted,
      errorMessage: errorMessage,
    );
  }
}

enum TodoDetailsStatus {
  initial,
  loading,
  success,
  failure,
}
