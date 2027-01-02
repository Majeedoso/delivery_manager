/// A message, and a page of them, as the server writes them in the six apps
/// (Message::shownTo, MessageController, ManagerMessagesController).
library;

Map<String, dynamic> messageJson({
  int id = 1,
  String body = 'We are closed on Friday',
  bool mine = false,
  String createdAt = '2027-01-01T13:05:00.000000Z',
}) => {'id': id, 'body': body, 'mine': mine, 'created_at': createdAt};

Map<String, dynamic> messagesJson(
  List<Map<String, dynamic>> messages, {
  bool hasMore = false,
}) => {
  'success': true,
  'message': 'Messages retrieved successfully',
  'data': {
    'messages': messages,
    'pagination': {
      'current_page': 1,
      'last_page': hasMore ? 2 : 1,
      'per_page': 10,
      'total': messages.length,
      'has_more_pages': hasMore,
    },
  },
};
