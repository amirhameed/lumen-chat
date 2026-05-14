import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_chat/features/chat/domain/entities/message.dart';

void main() {
  group('Message entity', () {
    test('appendDelta accumulates text and keeps streaming flag true', () {
      final m = Message(
        id: '1',
        content: 'Hello',
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
        isStreaming: true,
      );
      final updated = m.appendDelta(', world');
      expect(updated.content, 'Hello, world');
      expect(updated.isStreaming, true);
    });

    test('complete flips streaming flag off', () {
      final m = Message(
        id: '1',
        content: 'Done',
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
        isStreaming: true,
      );
      expect(m.complete().isStreaming, false);
    });

    test('fail sets error and stops streaming', () {
      final m = Message(
        id: '1',
        content: 'partial',
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
        isStreaming: true,
      );
      final failed = m.fail('network down');
      expect(failed.error, 'network down');
      expect(failed.isStreaming, false);
      expect(failed.hasError, true);
    });

    test('equality is identity-by-id', () {
      final t = DateTime.now();
      final a = Message(
        id: 'x',
        content: 'foo',
        role: MessageRole.user,
        timestamp: t,
      );
      final b = Message(
        id: 'x',
        content: 'bar',
        role: MessageRole.user,
        timestamp: t,
      );
      expect(a, equals(b)); // same id ⇒ equal regardless of content
    });
  });
}
