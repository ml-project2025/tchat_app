class News {
  final String id;
  final String title;
  final String content;
  final String date;
  final String? imageUrl;
  final String category;

  News({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    this.imageUrl,
    required this.category,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      date: json['date'] as String,
      imageUrl: json['imageUrl'] as String?,
      category: json['category'] as String? ?? 'political', 
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date': date,
      'imageUrl': imageUrl,
      'category': category,
    };
  }
}