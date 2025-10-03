import '../../../../core/models/message_model.dart';

abstract class MessageState {}

class MessageInitial extends MessageState {}

class MessageLoading extends MessageState {}

class MessageSent extends MessageState {
  final String messageId;

  MessageSent({required this.messageId});
}

class MessagesLoaded extends MessageState {
  final List<MessageModel> messages;

  MessagesLoaded({required this.messages});
}

class ConversationsLoaded extends MessageState {
  final List<ConversationModel> conversations;

  ConversationsLoaded({required this.conversations});
}

class ConversationFound extends MessageState {
  final ConversationModel conversation;

  ConversationFound({required this.conversation});
}

class ConversationNotFound extends MessageState {}

class MessageMarkedAsRead extends MessageState {}

class ConversationMarkedAsRead extends MessageState {}

class MessageFailure extends MessageState {
  final String message;

  MessageFailure({required this.message});
}
