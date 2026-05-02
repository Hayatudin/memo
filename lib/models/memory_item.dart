class MemoryItem {
  final String? id;
  final String title;
  final String? imageUrl;
  final String? url;
  final String extractedText;
  final String category;
  final DateTime createdAt;

  MemoryItem({
    this.id,
    required this.title,
    this.imageUrl,
    this.url,
    required this.extractedText,
    required this.category,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'imageUrl': imageUrl,
      'url': url,
      'extractedText': extractedText,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  MemoryItem copyWith({
    String? id,
    String? title,
    String? imageUrl,
    String? url,
    String? extractedText,
    String? category,
    DateTime? createdAt,
  }) {
    return MemoryItem(
      id: id ?? this.id,
      title: title ?? this.title,
      imageUrl: imageUrl ?? this.imageUrl,
      url: url ?? this.url,
      extractedText: extractedText ?? this.extractedText,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory MemoryItem.fromMap(Map<String, dynamic> map) {
    return MemoryItem(
      id: map['id'],
      title: map['title'],
      imageUrl: map['imageUrl'],
      url: map['url'],
      extractedText: map['extractedText'],
      category: map['category'],
      createdAt: DateTime.parse(map['createdAt']).toLocal(),
    );
  }
}
