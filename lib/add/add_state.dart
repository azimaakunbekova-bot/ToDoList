enum AddStatus {
  empty,
  notEnoughSymbols,
  success,
}

class AddState {
  final AddStatus? status;
  final String? message;
  final int version;

  const AddState({
    this.status,
    this.message,
    this.version = 0,
  });

  AddState copyWith({
    AddStatus? status,
    String? message,
    int? version,
  }) {
    return AddState(
      status: status ?? this.status,
      message: message ?? this.message,
      version: version ?? this.version,
    );
  }
}