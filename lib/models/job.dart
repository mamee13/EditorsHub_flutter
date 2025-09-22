import 'user.dart';

class Job {
  final String id;
  final String title;
  final String description;
  final List<String> initialFiles;
  final String status; // 'open', 'assigned', 'in_progress', 'completed', 'cancelled', 'delivered'
  final String clientId;
  final User? client;
  final String? editorId;
  final User? editor;
  final double budget;
  final DateTime deadline;
  final String deliverySpeed; // 'standard', 'express', 'rush'
  final String category;
  final List<JobFile> finalFiles;
  final String paymentStatus; // 'pending', 'paid', 'refunded'
  final String? paymentIntentId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Job({
    required this.id,
    required this.title,
    required this.description,
    required this.initialFiles,
    required this.status,
    required this.clientId,
    this.client,
    this.editorId,
    this.editor,
    required this.budget,
    required this.deadline,
    required this.deliverySpeed,
    required this.category,
    required this.finalFiles,
    required this.paymentStatus,
    this.paymentIntentId,
    this.createdAt,
    this.updatedAt,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    String clientId;
    User? client;
    if (json['clientId'] is String) {
      clientId = json['clientId'];
      client = null;
    } else if (json['clientId'] is Map<String, dynamic>) {
      clientId = json['clientId']['_id'] ?? json['clientId']['id'];
      try {
        client = User.fromJson(json['clientId']);
      } catch (e) {
        client = null;
      }
    } else {
      clientId = '';
      client = null;
    }

    String? editorId;
    User? editor;
    if (json['editorId'] is String) {
      editorId = json['editorId'];
      editor = null;
    } else if (json['editorId'] is Map<String, dynamic>) {
      editorId = json['editorId']['_id'] ?? json['editorId']['id'];
      try {
        editor = User.fromJson(json['editorId']);
      } catch (e) {
        editor = null;
      }
    } else {
      editorId = null;
      editor = null;
    }

    return Job(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? 'Untitled Job',
      description: json['description'] ?? 'No description provided',
      initialFiles: List<String>.from(json['initialFiles'] ?? []),
      status: json['status'] ?? 'open',
      clientId: clientId,
      client: client,
      editorId: editorId,
      editor: editor,
      budget: (json['budget'] ?? 0).toDouble(),
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline']) : DateTime.now().add(const Duration(days: 7)),
      deliverySpeed: json['deliverySpeed'] ?? 'standard',
      category: json['category'] ?? 'General',
      finalFiles: (json['finalFiles'] as List<dynamic>?)
          ?.map((file) => JobFile.fromJson(file))
          .toList() ?? [],
      paymentStatus: json['paymentStatus'] ?? 'pending',
      paymentIntentId: json['paymentIntentId'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'initialFiles': initialFiles,
      'status': status,
      'clientId': clientId,
      'client': client?.toJson(),
      'editorId': editorId,
      'editor': editor?.toJson(),
      'budget': budget,
      'deadline': deadline.toIso8601String(),
      'deliverySpeed': deliverySpeed,
      'category': category,
      'finalFiles': finalFiles.map((file) => file.toJson()).toList(),
      'paymentStatus': paymentStatus,
      'paymentIntentId': paymentIntentId,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

class JobFile {
  final String url;
  final String? publicId;
  final String? name;

  JobFile({
    required this.url,
    this.publicId,
    this.name,
  });

  factory JobFile.fromJson(Map<String, dynamic> json) {
    return JobFile(
      url: json['url'],
      publicId: json['publicId'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'publicId': publicId,
      'name': name,
    };
  }
}

class JobApplication {
  final String id;
  final String jobId;
  final String editorId;
  final User? editor;
  final String message;
  final String status; // 'pending', 'accepted', 'rejected'
  final DateTime? createdAt;
  final DateTime? updatedAt;

  JobApplication({
    required this.id,
    required this.jobId,
    required this.editorId,
    this.editor,
    required this.message,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    String editorId;
    User? editor;
    if (json['editorId'] is String) {
      editorId = json['editorId'];
      editor = null;
    } else if (json['editorId'] is Map<String, dynamic>) {
      editorId = json['editorId']['_id'] ?? json['editorId']['id'] ?? '';
      try {
        editor = User.fromJson(json['editorId']);
      } catch (e) {
        editor = null;
      }
    } else {
      editorId = '';
      editor = null;
    }

    return JobApplication(
      id: json['_id'] ?? json['id'] ?? '',
      jobId: json['jobId'] ?? '',
      editorId: editorId,
      editor: editor,
      message: json['message'] ?? 'No message provided',
      status: json['status'] ?? 'pending',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'jobId': jobId,
      'editorId': editorId,
      'editor': editor?.toJson(),
      'message': message,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}