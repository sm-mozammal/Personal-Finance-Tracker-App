import 'package:flutter_test/flutter_test.dart';

import 'package:spendarc/core/streams/app_event_bus.dart';

void main() {
  test('AppEventBus emits events', () async {
    final bus = AppEventBus();
    final events = <AppEvent>[];

    final sub = bus.stream.listen(events.add);
    bus.emit(const TransactionsChanged());

    await Future<void>.delayed(const Duration(milliseconds: 10));
    await sub.cancel();
    await bus.dispose();

    expect(events.length, 1);
    expect(events.first, isA<TransactionsChanged>());
  });
}
