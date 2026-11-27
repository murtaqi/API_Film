enum NotificationKind { reminder, recommendation, info }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.kind,
    this.isRead = false,
    this.movieId,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final NotificationKind kind;
  final bool isRead;
  final String? movieId;

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    title: title,
    body: body,
    createdAt: createdAt,
    kind: kind,
    isRead: isRead ?? this.isRead,
    movieId: movieId,
  );
}
