import 'user.dart';

class Message {
  final String id;
  final String jobId;
  final String senderId;
  final User? sender;
  final String? content;
  final List<MessageAttachment> attachments;
  final DateTime createdAt;

  Message({
    required this.id,
    required this.jobId,
    required this.senderId,
    this.sender,
    this.content,
    required this.attachments,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['_id'] ?? json['id'],
      jobId: json['jobId'],
      senderId: json['senderId'],
      sender: json['senderId'] != null ? User.fromJson(json['senderId']) : null,
      content: json['content'],
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((attachment) => MessageAttachment.fromJson(attachment))
          .toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] ?? json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'jobId': jobId,
      'senderId': senderId,
      'sender': sender?.toJson(),
      'content': content,
      'attachments': attachments.map((attachment) => attachment.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  bool get isFromCurrentUser => false; // This will be set by the provider
}

class MessageAttachment {
  final String url;
  final String? publicId;
  final String type; // 'image' or 'file'

  MessageAttachment({
    required this.url,
    this.publicId,
    required this.type,
  });

  factory MessageAttachment.fromJson(Map<String, dynamic> json) {
    return MessageAttachment(
      url: json['url'],
      publicId: json['publicId'],
      type: json['type'] ?? 'file',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'publicId': publicId,
      'type': type,
    };
  }
}