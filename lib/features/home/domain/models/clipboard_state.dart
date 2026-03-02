enum ClipboardAction { copy, move }

class ClipboardState {
  final List<String> keys;
  final ClipboardAction? action;
  final bool isActive;

  ClipboardState({
    this.keys = const [],
    this.action,
    this.isActive = false,
  });

  ClipboardState copyWith({
    List<String>? keys,
    ClipboardAction? action,
    bool? isActive,
  }) {
    return ClipboardState(
      keys: keys ?? this.keys,
      action: action ?? this.action,
      isActive: isActive ?? this.isActive,
    );
  }

  ClipboardState clear() {
    return ClipboardState();
  }
}
