import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/movie.dart';

class ScheduledReminder {
  const ScheduledReminder({
    required this.movieId,
    required this.movieTitle,
    required this.scheduledFor,
  });

  final String movieId;
  final String movieTitle;
  final DateTime scheduledFor;
}

class NotificationService extends ChangeNotifier {
  final List<AppNotification> _items = [];
  final Map<String, Timer> _timers = {};
  final Map<String, ScheduledReminder> _reminders = {};
  final StreamController<AppNotification> _liveAlerts =
      StreamController<AppNotification>.broadcast();

  bool _recommendationsEnabled = true;
  bool _hasSentInitialRecommendation = false;
  int _counter = 0;

  List<AppNotification> get items => List.unmodifiable(_items);
  List<ScheduledReminder> get reminders =>
      List.unmodifiable(_reminders.values.toList());
  Stream<AppNotification> get liveAlerts => _liveAlerts.stream;
  bool get recommendationsEnabled => _recommendationsEnabled;
  int get unreadCount => _items.where((item) => !item.isRead).length;

  bool hasReminderFor(String movieId) => _reminders.containsKey(movieId);

  ScheduledReminder? reminderFor(String movieId) => _reminders[movieId];

  void setRecommendationsEnabled(bool enabled) {
    if (_recommendationsEnabled == enabled) return;
    _recommendationsEnabled = enabled;
    notifyListeners();
  }

  void addNotification({
    required String title,
    required String body,
    NotificationKind kind = NotificationKind.info,
    String? movieId,
    bool emitLiveAlert = true,
  }) {
    _counter++;
    final notification = AppNotification(
      id: 'notif-$_counter-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      body: body,
      createdAt: DateTime.now(),
      kind: kind,
      movieId: movieId,
    );
    _items.insert(0, notification);
    if (emitLiveAlert) {
      _liveAlerts.add(notification);
    }
    notifyListeners();
  }

  void scheduleWatchReminder(Movie movie, Duration delay) {
    _timers[movie.id]?.cancel();
    final targetTime = DateTime.now().add(delay);
    _reminders[movie.id] = ScheduledReminder(
      movieId: movie.id,
      movieTitle: movie.title,
      scheduledFor: targetTime,
    );
    _timers[movie.id] = Timer(delay, () {
      _timers.remove(movie.id);
      _reminders.remove(movie.id);
      addNotification(
        title: 'Pengingat Nonton: ${movie.title}',
        body:
            'Sudah waktunya menonton ${movie.title} (${movie.minutes} menit, skor ${movie.score}%).',
        kind: NotificationKind.reminder,
        movieId: movie.id,
      );
    });
    notifyListeners();
  }

  void cancelReminder(String movieId) {
    _timers.remove(movieId)?.cancel();
    if (_reminders.remove(movieId) != null) {
      notifyListeners();
    }
  }

  void maybeSendInitialRecommendation(List<Movie> movies) {
    if (!_recommendationsEnabled ||
        _hasSentInitialRecommendation ||
        movies.isEmpty) {
      return;
    }
    _hasSentInitialRecommendation = true;
    sendRecommendation(movies);
  }

  void sendRecommendation(List<Movie> movies) {
    if (movies.isEmpty) return;
    final topMovies = [...movies]..sort((a, b) => b.score.compareTo(a.score));
    final pool = topMovies.take(min(5, topMovies.length)).toList();
    final pick = pool[Random().nextInt(pool.length)];
    addNotification(
      title: 'Rekomendasi Layar Ghibli',
      body:
          'Coba tonton "${pick.title}" (${pick.year}) karya ${pick.director} dengan skor ${pick.score}%.',
      kind: NotificationKind.recommendation,
      movieId: pick.id,
    );
  }

  void markAsRead(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1 || _items[index].isRead) return;
    _items[index] = _items[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllAsRead() {
    var changed = false;
    for (var i = 0; i < _items.length; i++) {
      if (!_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void clearAll() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _reminders.clear();
    _liveAlerts.close();
    super.dispose();
  }
}
