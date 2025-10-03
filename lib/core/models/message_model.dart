import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String senderEmail;
  final String recipientId;
  final String recipientName;
  final String recipientEmail;
  final String volunteerRequestId;
  final String volunteerRequestTitle;
  final String content;
  final MessageType type;
  final DateTime createdAt;
  final bool isRead;
  final String? replyToMessageId;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderEmail,
    required this.recipientId,
    required this.recipientName,
    required this.recipientEmail,
    required this.volunteerRequestId,
    required this.volunteerRequestTitle,
    required this.content,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.replyToMessageId,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      senderEmail: map['senderEmail'] ?? '',
      recipientId: map['recipientId'] ?? '',
      recipientName: map['recipientName'] ?? '',
      recipientEmail: map['recipientEmail'] ?? '',
      volunteerRequestId: map['volunteerRequestId'] ?? '',
      volunteerRequestTitle: map['volunteerRequestTitle'] ?? '',
      content: map['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => MessageType.initial,
      ),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      isRead: map['isRead'] ?? false,
      replyToMessageId: map['replyToMessageId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'senderEmail': senderEmail,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'recipientEmail': recipientEmail,
      'volunteerRequestId': volunteerRequestId,
      'volunteerRequestTitle': volunteerRequestTitle,
      'content': content,
      'type': type.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
      'replyToMessageId': replyToMessageId,
    };
  }

  MessageModel copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? senderEmail,
    String? recipientId,
    String? recipientName,
    String? recipientEmail,
    String? volunteerRequestId,
    String? volunteerRequestTitle,
    String? content,
    MessageType? type,
    DateTime? createdAt,
    bool? isRead,
    String? replyToMessageId,
  }) {
    return MessageModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderEmail: senderEmail ?? this.senderEmail,
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      recipientEmail: recipientEmail ?? this.recipientEmail,
      volunteerRequestId: volunteerRequestId ?? this.volunteerRequestId,
      volunteerRequestTitle:
          volunteerRequestTitle ?? this.volunteerRequestTitle,
      content: content ?? this.content,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
    );
  }
}

enum MessageType {
  initial('Initial Contact'),
  inquiry('Inquiry'),
  response('Response'),
  followUp('Follow Up'),
  confirmation('Confirmation'),
  other('Other');

  const MessageType(this.displayName);

  final String displayName;

  static MessageType fromString(String value) {
    return MessageType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => MessageType.other,
    );
  }
}

class ConversationModel {
  final String id;
  final String volunteerRequestId;
  final String volunteerRequestTitle;
  final String donorId;
  final String donorName;
  final String recipientId;
  final String recipientName;
  final MessageModel? lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;
  final DateTime createdAt;

  ConversationModel({
    required this.id,
    required this.volunteerRequestId,
    required this.volunteerRequestTitle,
    required this.donorId,
    required this.donorName,
    required this.recipientId,
    required this.recipientName,
    this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
    required this.createdAt,
  });

  factory ConversationModel.fromMap(Map<String, dynamic> map) {
    return ConversationModel(
      id: map['id'] ?? '',
      volunteerRequestId: map['volunteerRequestId'] ?? '',
      volunteerRequestTitle: map['volunteerRequestTitle'] ?? '',
      donorId: map['donorId'] ?? '',
      donorName: map['donorName'] ?? '',
      recipientId: map['recipientId'] ?? '',
      recipientName: map['recipientName'] ?? '',
      lastMessage: map['lastMessage'] != null
          ? MessageModel.fromMap(map['lastMessage'])
          : null,
      lastMessageAt: (map['lastMessageAt'] as Timestamp).toDate(),
      unreadCount: map['unreadCount'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'volunteerRequestId': volunteerRequestId,
      'volunteerRequestTitle': volunteerRequestTitle,
      'donorId': donorId,
      'donorName': donorName,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'lastMessage': lastMessage?.toMap(),
      'lastMessageAt': Timestamp.fromDate(lastMessageAt),
      'unreadCount': unreadCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
