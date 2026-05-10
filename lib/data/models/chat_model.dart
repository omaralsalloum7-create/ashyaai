import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Message Model - represents a single chat message
class MessageModel extends Equatable {
  final String id;
  final String chatId;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final bool isRead;

  const MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.text,
    required this.createdAt,
    this.isRead = false,
  });

  /// Create copy with updated fields
  MessageModel copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? text,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  /// Create from Firestore document
  factory MessageModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final timestamp = data['created_at'];

    return MessageModel(
      id: doc.id,
      chatId: (data['chat_id'] as String?) ?? '',
      senderId: (data['sender_id'] as String?) ?? '',
      text: (data['text'] as String?) ?? '',
      createdAt: timestamp != null
          ? (timestamp is Timestamp
              ? timestamp.toDate()
              : DateTime.tryParse(timestamp.toString()) ?? DateTime.now())
          : DateTime.now(),
      isRead: data['is_read'] as bool? ?? false,
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'chat_id': chatId,
      'sender_id': senderId,
      'text': text,
      'created_at': Timestamp.fromDate(createdAt),
      'is_read': isRead,
    };
  }

  @override
  List<Object?> get props => [id, chatId, senderId, text, createdAt, isRead];
}

/// Chat Model - represents a conversation between users
class ChatModel extends Equatable {
  final String id;
  final List<String> participants;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final String? otherUserName;
  final String? otherUserImage;
  final int unreadCount;

  const ChatModel({
    required this.id,
    required this.participants,
    this.lastMessage,
    this.lastMessageTime,
    this.otherUserName,
    this.otherUserImage,
    this.unreadCount = 0,
  });

  /// Create copy with updated fields
  ChatModel copyWith({
    String? id,
    List<String>? participants,
    String? lastMessage,
    DateTime? lastMessageTime,
    String? otherUserName,
    String? otherUserImage,
    int? unreadCount,
  }) {
    return ChatModel(
      id: id ?? this.id,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserImage: otherUserImage ?? this.otherUserImage,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  /// Create from Firestore document
  factory ChatModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final timestamp = data['last_message_time'];

    return ChatModel(
      id: doc.id,
      participants: (data['participants'] as List?)?.cast<String>() ?? [],
      lastMessage: data['last_message'] as String?,
      lastMessageTime: timestamp != null
          ? (timestamp is Timestamp
              ? timestamp.toDate()
              : DateTime.tryParse(timestamp.toString()))
          : null,
      otherUserName: data['other_user_name'] as String?,
      otherUserImage: data['other_user_image'] as String?,
      unreadCount: data['unread_count'] as int? ?? 0,
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'participants': participants,
      'last_message': lastMessage,
      'last_message_time':
          lastMessageTime != null ? Timestamp.fromDate(lastMessageTime!) : null,
      'other_user_name': otherUserName,
      'other_user_image': otherUserImage,
      'unread_count': unreadCount,
    };
  }

  @override
  List<Object?> get props => [
        id,
        participants,
        lastMessage,
        lastMessageTime,
        otherUserName,
        otherUserImage,
        unreadCount,
      ];
}
