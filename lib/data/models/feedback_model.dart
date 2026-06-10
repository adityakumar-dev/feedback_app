class FeedbackModel {
  final int? id;
  final String name;
  final String email;
  final String phone;
  final String bugDescription;
  final String mediaPath; // stored as comma-separated or JSON list if multiple, or single path.
  final DateTime createdAt;

  FeedbackModel({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.bugDescription,
    required this.mediaPath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'bugDescription': bugDescription,
      'mediaPath': mediaPath,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FeedbackModel.fromMap(Map<String, dynamic> map) {
    return FeedbackModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      bugDescription: map['bugDescription'] as String,
      mediaPath: map['mediaPath'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
