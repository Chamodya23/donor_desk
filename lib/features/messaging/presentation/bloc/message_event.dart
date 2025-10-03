import '../../../../core/models/message_model.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/models/volunteer_request_model.dart';

abstract class MessageEvent {}

class SendInitialMessageRequested extends MessageEvent {
  final UserModel sender;
  final UserModel recipient;
  final VolunteerRequestModel volunteerRequest;
  final String content;
  final MessageType type;

  SendInitialMessageRequested({
    required this.sender,
    required this.recipient,
    required this.volunteerRequest,
    required this.content,
    this.type = MessageType.initial,
  });
}

class SendReplyMessageRequested extends MessageEvent {
  final UserModel sender;
  final UserModel recipient;
  final String volunteerRequestId;
  final String volunteerRequestTitle;
  final String content;
  final MessageType type;
  final String? replyToMessageId;

  SendReplyMessageRequested({
    required this.sender,
    required this.recipient,
    required this.volunteerRequestId,
    required this.volunteerRequestTitle,
    required this.content,
    this.type = MessageType.response,
    this.replyToMessageId,
  });
}

class LoadMessagesRequested extends MessageEvent {
  final String conversationId;

  LoadMessagesRequested({required this.conversationId});
}

class LoadConversationsRequested extends MessageEvent {
  final String userId;

  LoadConversationsRequested({required this.userId});
}

class MarkMessageAsReadRequested extends MessageEvent {
  final String messageId;

  MarkMessageAsReadRequested({required this.messageId});
}

class MarkConversationAsReadRequested extends MessageEvent {
  final String conversationId;

  MarkConversationAsReadRequested({required this.conversationId});
}

class GetConversationRequested extends MessageEvent {
  final String volunteerRequestId;
  final String donorId;

  GetConversationRequested({
    required this.volunteerRequestId,
    required this.donorId,
  });
}
