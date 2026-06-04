import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/chat/data/validators/chat_message_payload_validator.dart';
import 'package:worknow/features/chat/domain/models/chat_message.dart';
import 'package:worknow/features/chat/domain/models/chat_message_type.dart';

void main() {
  group('ChatMessagePayloadValidator', () {
    test('accepts valid text message', () {
      expect(
        () => ChatMessagePayloadValidator.validate(
          ChatMessage(
            id: 'm1',
            conversationId: 'c1',
            senderUid: 'u1',
            type: ChatMessageType.text,
            text: 'hello',
            createdAt: DateTime.now(),
          ),
        ),
        returnsNormally,
      );
    });

    test('rejects empty conversationId', () {
      expect(
        () => ChatMessagePayloadValidator.validate(
          ChatMessage(
            id: 'm1',
            conversationId: '  ',
            senderUid: 'u1',
            type: ChatMessageType.text,
            text: 'hello',
            createdAt: DateTime.now(),
          ),
        ),
        throwsArgumentError,
      );
    });

    test('rejects text message with attachment fields', () {
      expect(
        () => ChatMessagePayloadValidator.validate(
          ChatMessage(
            id: 'm1',
            conversationId: 'c1',
            senderUid: 'u1',
            type: ChatMessageType.text,
            text: 'hello',
            createdAt: DateTime.now(),
            attachmentUrl: 'https://x',
          ),
        ),
        throwsArgumentError,
      );
    });

    test('accepts image attachment with url name and size', () {
      expect(
        () => ChatMessagePayloadValidator.validate(
          ChatMessage(
            id: 'm1',
            conversationId: 'c1',
            senderUid: 'u1',
            type: ChatMessageType.image,
            createdAt: DateTime.now(),
            attachmentUrl: 'https://x',
            attachmentName: 'a.jpg',
            attachmentSizeBytes: 12,
          ),
        ),
        returnsNormally,
      );
    });

    test('rejects attachment without positive size', () {
      expect(
        () => ChatMessagePayloadValidator.validate(
          ChatMessage(
            id: 'm1',
            conversationId: 'c1',
            senderUid: 'u1',
            type: ChatMessageType.document,
            createdAt: DateTime.now(),
            attachmentUrl: 'https://x',
            attachmentName: 'a.pdf',
            attachmentSizeBytes: 0,
          ),
        ),
        throwsArgumentError,
      );
    });
  });
}
