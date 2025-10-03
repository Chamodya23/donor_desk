import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/services/message_service.dart';
import 'message_event.dart';
import 'message_state.dart';

class MessageBloc extends Bloc<MessageEvent, MessageState> {
  final MessageService _messageService;

  MessageBloc({required MessageService messageService})
    : _messageService = messageService,
      super(MessageInitial()) {
    on<SendInitialMessageRequested>(_onSendInitialMessageRequested);
    on<SendReplyMessageRequested>(_onSendReplyMessageRequested);
    on<LoadMessagesRequested>(_onLoadMessagesRequested);
    on<LoadConversationsRequested>(_onLoadConversationsRequested);
    on<MarkMessageAsReadRequested>(_onMarkMessageAsReadRequested);
    on<MarkConversationAsReadRequested>(_onMarkConversationAsReadRequested);
    on<GetConversationRequested>(_onGetConversationRequested);
  }

  Future<void> _onSendInitialMessageRequested(
    SendInitialMessageRequested event,
    Emitter<MessageState> emit,
  ) async {
    try {
      emit(MessageLoading());
      final messageId = await _messageService.sendInitialMessage(
        sender: event.sender,
        recipient: event.recipient,
        volunteerRequest: event.volunteerRequest,
        content: event.content,
        type: event.type,
      );
      emit(MessageSent(messageId: messageId));
    } catch (e) {
      emit(MessageFailure(message: e.toString()));
    }
  }

  Future<void> _onSendReplyMessageRequested(
    SendReplyMessageRequested event,
    Emitter<MessageState> emit,
  ) async {
    try {
      emit(MessageLoading());
      final messageId = await _messageService.sendReplyMessage(
        sender: event.sender,
        recipient: event.recipient,
        volunteerRequestId: event.volunteerRequestId,
        volunteerRequestTitle: event.volunteerRequestTitle,
        content: event.content,
        type: event.type,
        replyToMessageId: event.replyToMessageId,
      );
      emit(MessageSent(messageId: messageId));
    } catch (e) {
      emit(MessageFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadMessagesRequested(
    LoadMessagesRequested event,
    Emitter<MessageState> emit,
  ) async {
    try {
      emit(MessageLoading());
      final messages = await _messageService.getMessages(event.conversationId);
      emit(MessagesLoaded(messages: messages));
    } catch (e) {
      emit(MessageFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadConversationsRequested(
    LoadConversationsRequested event,
    Emitter<MessageState> emit,
  ) async {
    try {
      emit(MessageLoading());
      final conversations = await _messageService.getConversations(
        event.userId,
      );
      emit(ConversationsLoaded(conversations: conversations));
    } catch (e) {
      emit(MessageFailure(message: e.toString()));
    }
  }

  Future<void> _onMarkMessageAsReadRequested(
    MarkMessageAsReadRequested event,
    Emitter<MessageState> emit,
  ) async {
    try {
      await _messageService.markMessageAsRead(event.messageId);
      emit(MessageMarkedAsRead());
    } catch (e) {
      emit(MessageFailure(message: e.toString()));
    }
  }

  Future<void> _onMarkConversationAsReadRequested(
    MarkConversationAsReadRequested event,
    Emitter<MessageState> emit,
  ) async {
    try {
      await _messageService.markConversationAsRead(event.conversationId);
      emit(ConversationMarkedAsRead());
    } catch (e) {
      emit(MessageFailure(message: e.toString()));
    }
  }

  Future<void> _onGetConversationRequested(
    GetConversationRequested event,
    Emitter<MessageState> emit,
  ) async {
    try {
      emit(MessageLoading());
      final conversation = await _messageService.getConversation(
        event.volunteerRequestId,
        event.donorId,
      );
      if (conversation != null) {
        emit(ConversationFound(conversation: conversation));
      } else {
        emit(ConversationNotFound());
      }
    } catch (e) {
      emit(MessageFailure(message: e.toString()));
    }
  }
}
