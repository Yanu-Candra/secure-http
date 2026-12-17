// Model data Post untuk memetakan JSON dari endpoint /posts
class Post {
  final int userId;
  final int id;
  final String title;
  final String body;

  // Konstruktor untuk inisialisasi objek Post
  Post({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  // Factory constructor untuk mengubah JSON menjadi objek Post
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      userId: json['userId'] ?? 0,
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      body: json['body'] ?? '',
    );
  }
}
