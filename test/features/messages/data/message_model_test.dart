import 'package:delivery_manager/features/messages/data/models/message_model.dart';
import 'package:delivery_manager/features/messages/domain/entities/message.dart';
import 'package:flutter_test/flutter_test.dart';

import '../messages_json.dart';

/// The messages as the server writes them, the same in the six apps.
void main() {
  test('a message is at the hour of this phone: the server writes UTC', () {
    final message = messageFromJson(messageJson(id: 7, mine: true));

    expect(
      message,
      Message(
        id: 7,
        body: 'We are closed on Friday',
        mine: true,
        createdAt: DateTime.utc(2027, 1, 1, 13, 5).toLocal(),
      ),
    );
    expect(message.createdAt.isUtc, isFalse);
  });

  test('a page says whether older ones exist', () {
    MessagesPage page({required bool hasMore}) => messagesPageFromJson(
      messagesJson([messageJson(id: 2), messageJson()], hasMore: hasMore)['data']
          as Map<String, dynamic>,
    );

    expect(page(hasMore: true).messages.map((message) => message.id), [2, 1]);
    expect(page(hasMore: true).hasMore, isTrue);
    expect(page(hasMore: false).hasMore, isFalse);
  });
}
