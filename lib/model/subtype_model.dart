class Subtype {
  final int id;
  final String title;
  final String description;
  final String imagePath;

  Subtype({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
  });

  factory Subtype.fromJson(Map<String, dynamic> json) {
    return Subtype(
      id: json['id'],
      title: json['name_ar'] ?? '',  
      description: json['code'] ?? '', 
      imagePath: json['image_url'] ?? '', 
    );
  }
}



class Modification {
  
  final String phaseId;  
  final String content;  
  final DateTime date;

  Modification({
    required this.phaseId,
    required this.content,
    required this.date,
  });
}
class PhaseData {
  int id; // 🔹 مهم للـ API
  String title;
  String tip;
  String note;
  List<String> attachments;
  String status;

  PhaseData({
    required this.id,
    required this.title,
    required this.tip,
    required this.note,
    required this.attachments,
    required this.status,
  });
}


class NotificationModel {
  final int id;
  final String title;
  final String body;
  final bool isRead;
  final String? createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      isRead: json['isRead'] ?? false,
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'isRead': isRead,
        'created_at': createdAt,
      };

  // أضف copyWith هنا
  NotificationModel copyWith({
    int? id,
    String? title,
    String? body,
    bool? isRead,
    String? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
