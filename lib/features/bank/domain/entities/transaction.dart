class Transaction {
  final int id;
  final String transactionType;
  final double amount;
  final String formattedAmount;
  final String status;
  final String? notes;

  /// Why the other side confirmed or refused it (the payer's [notes] stay)
  final String? responseNotes;
  final int fromUserId;
  final String? fromUserName;
  final int toUserId;
  final String? toUserName;
  final int? restaurantId;
  final String? restaurantName;

  /// Whether the restaurant is a shop.
  final bool isStore;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final int? confirmedBy;
  final String? confirmedByName;
  final bool senderApproved;
  final bool recipientApproved;
  final DateTime? senderApprovedAt;
  final DateTime? recipientApprovedAt;

  /// Half of a set-off: no cash changed hands (the archive lists the other
  /// side's half only)
  final bool isSetOff;

  /// The days a restaurant's payment paid for, when it names them
  final DateTime? startDate;
  final DateTime? endDate;

  const Transaction({
    required this.id,
    required this.transactionType,
    required this.amount,
    required this.formattedAmount,
    required this.status,
    this.notes,
    this.responseNotes,
    required this.fromUserId,
    this.fromUserName,
    required this.toUserId,
    this.toUserName,
    this.restaurantId,
    this.restaurantName,
    this.isStore = false,
    required this.createdAt,
    this.confirmedAt,
    this.confirmedBy,
    this.confirmedByName,
    required this.senderApproved,
    required this.recipientApproved,
    this.senderApprovedAt,
    this.recipientApprovedAt,
    this.isSetOff = false,
    this.startDate,
    this.endDate,
  });
}
