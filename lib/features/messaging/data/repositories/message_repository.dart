import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/message_model.dart';

abstract class MessageRepository {
  Future<String> sendMessage(MessageModel message);
  Future<List<MessageModel>> getMessages(String conversationId);
  Future<List<ConversationModel>> getConversations(String userId);
  Future<void> markMessageAsRead(String messageId);
  Future<void> markConversationAsRead(String conversationId);
  Future<ConversationModel?> getConversation(
    String volunteerRequestId,
    String donorId,
  );
  Future<void> createConversation(ConversationModel conversation);
  Stream<List<MessageModel>> getMessagesStream(String conversationId);
  Stream<List<ConversationModel>> getConversationsStream(String userId);
}

class MessageRepositoryImpl implements MessageRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<String> sendMessage(MessageModel message) async {
    try {
      final docRef = await _firestore
          .collection('messages')
          .add(message.toMap());

      // Update conversation with last message
      await _updateConversation(message);

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  @override
  Future<List<MessageModel>> getMessages(String conversationId) async {
    try {
      final querySnapshot = await _firestore
          .collection('messages')
          .where('conversationId', isEqualTo: conversationId)
          .orderBy('createdAt', descending: false)
          .get();

      return querySnapshot.docs
          .map((doc) => MessageModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get messages: $e');
    }
  }

  @override
  Future<List<ConversationModel>> getConversations(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('conversations')
          .where('participants', arrayContains: userId)
          .orderBy('lastMessageAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ConversationModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get conversations: $e');
    }
  }

  @override
  Future<void> markMessageAsRead(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).update({
        'isRead': true,
      });
    } catch (e) {
      throw Exception('Failed to mark message as read: $e');
    }
  }

  @override
  Future<void> markConversationAsRead(String conversationId) async {
    try {
      final querySnapshot = await _firestore
          .collection('messages')
          .where('conversationId', isEqualTo: conversationId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (final doc in querySnapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to mark conversation as read: $e');
    }
  }

  @override
  Future<ConversationModel?> getConversation(
    String volunteerRequestId,
    String donorId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection('conversations')
          .where('volunteerRequestId', isEqualTo: volunteerRequestId)
          .where('donorId', isEqualTo: donorId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return null;
      }

      return ConversationModel.fromMap(querySnapshot.docs.first.data());
    } catch (e) {
      throw Exception('Failed to get conversation: $e');
    }
  }

  @override
  Future<void> createConversation(ConversationModel conversation) async {
    try {
      await _firestore
          .collection('conversations')
          .doc(conversation.id)
          .set(conversation.toMap());
    } catch (e) {
      throw Exception('Failed to create conversation: $e');
    }
  }

  @override
  Stream<List<MessageModel>> getMessagesStream(String conversationId) {
    return _firestore
        .collection('messages')
        .where('conversationId', isEqualTo: conversationId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MessageModel.fromMap(doc.data()))
              .toList(),
        );
  }

  @override
  Stream<List<ConversationModel>> getConversationsStream(String userId) {
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ConversationModel.fromMap(doc.data()))
              .toList(),
        );
  }

  Future<void> _updateConversation(MessageModel message) async {
    try {
      final conversationId =
          '${message.volunteerRequestId}_${message.senderId}';

      await _firestore.collection('conversations').doc(conversationId).set({
        'id': conversationId,
        'volunteerRequestId': message.volunteerRequestId,
        'volunteerRequestTitle': message.volunteerRequestTitle,
        'donorId': message.senderId,
        'donorName': message.senderName,
        'recipientId': message.recipientId,
        'recipientName': message.recipientName,
        'participants': [message.senderId, message.recipientId],
        'lastMessage': message.toMap(),
        'lastMessageAt': Timestamp.fromDate(message.createdAt),
        'unreadCount': message.recipientId == message.senderId ? 0 : 1,
        'createdAt': Timestamp.fromDate(DateTime.now()),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update conversation: $e');
    }
  }
}
