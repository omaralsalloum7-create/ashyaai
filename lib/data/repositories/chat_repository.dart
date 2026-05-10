import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_model.dart';
import '../../core/utils/error_handler.dart';

class ChatRepository {
  final FirebaseFirestore _firestore;

  ChatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get current user's chats (where user is in participants)
  Stream<List<ChatModel>> getUserChats(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('last_message_time', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => ChatModel.fromFirestore(doc)).toList());
  }

  /// Get or create a chat between two users (for product detail screen)
  Future<ChatModel> getOrCreateChat({
    required String currentUserId,
    required String otherUserId,
    String? otherUserName,
    String? otherUserImage,
  }) async {
    try {
      // First, try to find existing chat
      final existingChats = await _firestore
          .collection('chats')
          .where('participants', arrayContains: currentUserId)
          .get();

      for (final doc in existingChats.docs) {
        final chat = ChatModel.fromFirestore(doc);
        if (chat.participants.contains(otherUserId)) {
          return chat;
        }
      }

      // If no existing chat, create a new one
      final chatDoc = await _firestore.collection('chats').add({
        'participants': [currentUserId, otherUserId],
        'last_message': null,
        'last_message_time': null,
        'other_user_name': otherUserName ?? 'مستخدم',
        'other_user_image': otherUserImage,
        'unread_count': 0,
        'created_at': DateTime.now(),
      });

      return ChatModel(
        id: chatDoc.id,
        participants: [currentUserId, otherUserId],
        otherUserName: otherUserName ?? 'مستخدم',
        otherUserImage: otherUserImage,
      );
    } catch (e, stack) {
      throw ErrorHandler.handle(e, stack);
    }
  }

  /// Get chat by ID
  Future<ChatModel?> getChatById(String chatId) async {
    try {
      final doc = await _firestore.collection('chats').doc(chatId).get();
      if (!doc.exists) return null;
      return ChatModel.fromFirestore(doc);
    } catch (e, stack) {
      throw ErrorHandler.handle(e, stack);
    }
  }

  /// Get messages in a chat (stream for real-time updates)
  Stream<List<MessageModel>> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => MessageModel.fromFirestore(doc)).toList());
  }

  /// Send a new message
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    try {
      final now = DateTime.now();
      final messagesRef =
          _firestore.collection('chats').doc(chatId).collection('messages');

      // Add the message
      final messageDoc = await messagesRef.add({
        'chat_id': chatId,
        'sender_id': senderId,
        'text': text,
        'created_at': now,
        'is_read': false,
      });

      // Update chat with last message info
      await _firestore.collection('chats').doc(chatId).update({
        'last_message': text,
        'last_message_time': now,
      });
    } catch (e, stack) {
      throw ErrorHandler.handle(e, stack);
    }
  }

  /// Mark messages as read
  Future<void> markMessagesAsRead(String chatId, String readerId) async {
    try {
      final messages = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .where('is_read', isEqualTo: false)
          .where('sender_id', isNotEqualTo: readerId)
          .get();

      // Batch update all unread messages from the other user
      final batch = _firestore.batch();
      for (final doc in messages.docs) {
        batch.update(doc.reference, {'is_read': true});
      }
      await batch.commit();

      // Reset unread count
      await _firestore.collection('chats').doc(chatId).update({
        'unread_count': 0,
      });
    } catch (e, stack) {
      throw ErrorHandler.handle(e, stack);
    }
  }

  /// Get unread count for a specific chat
  Future<int> getUnreadCount(String chatId, String userId) async {
    try {
      final snap = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .where('sender_id', isNotEqualTo: userId)
          .where('is_read', isEqualTo: false)
          .count()
          .get();
      return snap.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Delete a chat and all its messages
  Future<void> deleteChat(String chatId) async {
    try {
      // Delete all messages subcollection
      final messages = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .get();

      final batch = _firestore.batch();
      for (final doc in messages.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      // Delete the chat document
      await _firestore.collection('chats').doc(chatId).delete();
    } catch (e, stack) {
      throw ErrorHandler.handle(e, stack);
    }
  }

  /// Generate a new chat ID
  String getNewChatId() => _firestore.collection('chats').doc().id;
}
