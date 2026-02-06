class Message {
  final String text;
  final bool isUser;
  final DateTime createdAt;

  Message({required this.text, required this.isUser, required this.createdAt});

  factory Message.fromMap(Map<String, dynamic> json) => Message(
        text: json['text'] ?? '',
        isUser: json['isUser'] ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'text': text,
        'isUser': isUser,
        'createdAt': createdAt.toIso8601String(),
      };
} 