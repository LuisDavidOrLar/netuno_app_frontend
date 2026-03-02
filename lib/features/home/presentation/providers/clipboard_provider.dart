import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/clipboard_state.dart';

class ClipboardNotifier extends Notifier<ClipboardState> {
  @override
  ClipboardState build() {
    return ClipboardState();
  }

  void setCopy(List<String> keys) {
    state = ClipboardState(
      keys: List.from(keys),
      action: ClipboardAction.copy,
      isActive: true,
    );
  }

  void setMove(List<String> keys) {
    state = ClipboardState(
      keys: List.from(keys),
      action: ClipboardAction.move,
      isActive: true,
    );
  }

  void clear() {
    state = ClipboardState();
  }
}

final clipboardProvider = NotifierProvider<ClipboardNotifier, ClipboardState>(() {
  return ClipboardNotifier();
});
