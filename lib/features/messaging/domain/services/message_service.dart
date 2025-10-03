import '../../../../core/models/message_model.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/models/volunteer_request_model.dart';
import '../../data/repositories/message_repository.dart';

class MessageService {
  final MessageRepository _messageRepository;

  MessageService({required MessageRepository messageRepository})
    : _messageRepository = messageRepository;

  Future<String> sendInitialMessage({
    required UserModel sender,
    required UserModel recipient,
    required VolunteerRequestModel volunteerRequest,
    required String content,
    MessageType type = MessageType.initial,
  }) async {
    try {
      // Create conversation if it doesn't exist
      final conversationId = '${volunteerRequest.id}_${sender.id}';
      final existingConversation = await _messageRepository.getConversation(
        volunteerRequest.id,
        sender.id,
      );

      if (existingConversation == null) {
        final conversation = ConversationModel(
          id: conversationId,
          volunteerRequestId: volunteerRequest.id,
          volunteerRequestTitle: volunteerRequest.title,
          donorId: sender.id,
          donorName: sender.name,
          recipientId: recipient.id,
          recipientName: recipient.name,
          lastMessageAt: DateTime.now(),
          createdAt: DateTime.now(),
        );
        await _messageRepository.createConversation(conversation);
      }

      // Create and send message
      final message = MessageModel(
        id: '', // Will be set by Firestore
        senderId: sender.id,
        senderName: sender.name,
        senderEmail: sender.email,
        recipientId: recipient.id,
        recipientName: recipient.name,
        recipientEmail: recipient.email,
        volunteerRequestId: volunteerRequest.id,
        volunteerRequestTitle: volunteerRequest.title,
        content: content,
        type: type,
        createdAt: DateTime.now(),
      );

      return await _messageRepository.sendMessage(message);
    } catch (e) {
      throw Exception('Failed to send initial message: $e');
    }
  }

  Future<String> sendReplyMessage({
    required UserModel sender,
    required UserModel recipient,
    required String volunteerRequestId,
    required String volunteerRequestTitle,
    required String content,
    MessageType type = MessageType.response,
    String? replyToMessageId,
  }) async {
    try {
      final message = MessageModel(
        id: '', // Will be set by Firestore
        senderId: sender.id,
        senderName: sender.name,
        senderEmail: sender.email,
        recipientId: recipient.id,
        recipientName: recipient.name,
        recipientEmail: recipient.email,
        volunteerRequestId: volunteerRequestId,
        volunteerRequestTitle: volunteerRequestTitle,
        content: content,
        type: type,
        createdAt: DateTime.now(),
        replyToMessageId: replyToMessageId,
      );

      return await _messageRepository.sendMessage(message);
    } catch (e) {
      throw Exception('Failed to send reply message: $e');
    }
  }

  Future<List<MessageModel>> getMessages(String conversationId) async {
    try {
      return await _messageRepository.getMessages(conversationId);
    } catch (e) {
      throw Exception('Failed to get messages: $e');
    }
  }

  Future<List<ConversationModel>> getConversations(String userId) async {
    try {
      return await _messageRepository.getConversations(userId);
    } catch (e) {
      throw Exception('Failed to get conversations: $e');
    }
  }

  Future<void> markMessageAsRead(String messageId) async {
    try {
      await _messageRepository.markMessageAsRead(messageId);
    } catch (e) {
      throw Exception('Failed to mark message as read: $e');
    }
  }

  Future<void> markConversationAsRead(String conversationId) async {
    try {
      await _messageRepository.markConversationAsRead(conversationId);
    } catch (e) {
      throw Exception('Failed to mark conversation as read: $e');
    }
  }

  Future<ConversationModel?> getConversation(
    String volunteerRequestId,
    String donorId,
  ) async {
    try {
      return await _messageRepository.getConversation(
        volunteerRequestId,
        donorId,
      );
    } catch (e) {
      throw Exception('Failed to get conversation: $e');
    }
  }

  Stream<List<MessageModel>> getMessagesStream(String conversationId) {
    return _messageRepository.getMessagesStream(conversationId);
  }

  Stream<List<ConversationModel>> getConversationsStream(String userId) {
    return _messageRepository.getConversationsStream(userId);
  }
}
