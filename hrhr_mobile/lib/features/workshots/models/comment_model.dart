/// A single comment on a WorkShot post.
class CommentModel {
  const CommentModel({
    required this.id,
    required this.fullName,
    this.avatarUrl,
    required this.text,
    required this.timeAgo,
    this.likes = 0,
  });

  final String id;
  final String fullName;
  final String? avatarUrl;
  final String text;
  final String timeAgo;
  final int likes;
}
