enum AddStatus {
  empty,
  notEnoughSymbols,
  success,
}

class AddState {
  final AddStatus? status;
  final String? message;
  final int version;
  final String taskName;

  const AddState({
    this.status,
    this.message,
    this.version = 0,
    this.taskName ='',
  });

  AddState copyWith({
    AddStatus? status,
    String? message,
    int? version,
    String? taskName
  }) {
    return AddState(
      status: status ?? this.status,
      message: message ?? this.message,
      version: version ?? this.version,
      taskName: taskName ?? this.taskName
    );
  }
}