import 'dart:async';

class AppEventBus {
  final StreamController<AppEvent> _controller =
      StreamController<AppEvent>.broadcast();

  Stream<AppEvent> get stream => _controller.stream;

  void emit(AppEvent event) {
    if (!_controller.isClosed) {
      _controller.add(event);
    }
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}

abstract class AppEvent {
  const AppEvent();
}

class TransactionsChanged extends AppEvent {
  const TransactionsChanged();
}
