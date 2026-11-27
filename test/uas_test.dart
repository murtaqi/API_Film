import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uts/main.dart';
import 'package:uts/models/movie.dart';
import 'package:uts/services/movie_service.dart';
import 'package:uts/services/notification_service.dart';
import 'package:uts/services/watchlist_service.dart';

MovieService _mockService() {
  http.Response jsonResponse(Object data) => http.Response.bytes(
    utf8.encode(jsonEncode(data)),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  final client = MockClient((request) async {
    if (request.url.path == '/films') {
      return jsonResponse([
        {
          'id': 'film-1',
          'title': 'Spirited Away',
          'original_title': '千と千尋の神隠し',
          'description': 'A young girl enters a spirit world.',
          'director': 'Hayao Miyazaki',
          'producer': 'Toshio Suzuki',
          'release_date': '2001',
          'running_time': '124',
          'rt_score': '97',
          'image': '',
          'movie_banner': '',
        },
      ]);
    }
    if (request.url.path == '/people') {
      return jsonResponse([
        {
          'id': 'char-1',
          'name': 'Chihiro Ogino',
          'gender': 'Female',
          'age': '10',
          'eye_color': 'Brown',
          'hair_color': 'Brown',
          'films': ['https://ghibliapi.vercel.app/films/film-1'],
        },
      ]);
    }
    if (request.url.path == '/locations') {
      return jsonResponse([
        {
          'id': 'loc-1',
          'name': 'Bathhouse',
          'climate': 'Temperate',
          'terrain': 'City',
          'surface_water': '30',
          'films': ['https://ghibliapi.vercel.app/films/film-1'],
        },
      ]);
    }
    return http.Response('Not found', 404);
  });
  return MovieService(client: client);
}

void main() {
  test('MovieService parses films, characters, and locations', () async {
    final service = _mockService();
    final movies = await service.fetchMovies();
    final chars = await service.fetchCharacters();
    final locs = await service.fetchLocations();

    expect(movies.length, 1);
    expect(movies.first.title, 'Spirited Away');
    expect(chars.length, 1);
    expect(chars.first.name, 'Chihiro Ogino');
    expect(locs.length, 1);
    expect(locs.first.name, 'Bathhouse');
    service.close();
  });

  test('WatchlistService toggles favorite, watched, and notes', () {
    final watchlist = WatchlistService();
    const movie = Movie(
      id: 'film-1',
      title: 'Spirited Away',
      originalTitle: '千と千尋の神隠し',
      description: 'Desc',
      director: 'Hayao Miyazaki',
      producer: 'Toshio Suzuki',
      year: 2001,
      minutes: 124,
      score: 97,
      image: '',
      banner: '',
    );

    expect(watchlist.toggleFavorite(movie), isTrue);
    expect(watchlist.isFavorite('film-1'), isTrue);
    expect(watchlist.toggleWatched(movie), isTrue);
    expect(watchlist.isWatched('film-1'), isTrue);

    watchlist.setNote('film-1', 'Tonton akhir pekan');
    expect(watchlist.noteFor('film-1'), 'Tonton akhir pekan');

    expect(watchlist.toggleFavorite(movie), isFalse);
    expect(watchlist.isFavorite('film-1'), isFalse);
  });

  test('NotificationService schedules and cancels reminders', () async {
    final notifications = NotificationService();
    const movie = Movie(
      id: 'film-1',
      title: 'Spirited Away',
      originalTitle: '千と千尋の神隠し',
      description: 'Desc',
      director: 'Hayao Miyazaki',
      producer: 'Toshio Suzuki',
      year: 2001,
      minutes: 124,
      score: 97,
      image: '',
      banner: '',
    );

    notifications.scheduleWatchReminder(
      movie,
      const Duration(milliseconds: 50),
    );
    expect(notifications.hasReminderFor('film-1'), isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(notifications.hasReminderFor('film-1'), isFalse);
    expect(notifications.unreadCount, 1);
    expect(notifications.items.first.title, contains('Spirited Away'));

    notifications.markAllAsRead();
    expect(notifications.unreadCount, 0);
    notifications.dispose();
  });

  testWidgets('HomeShell navigates across Katalog, Jelajah, and Watchlist', (
    tester,
  ) async {
    final service = _mockService();
    await tester.pumpWidget(MyApp(service: service));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Spirited Away'), findsOneWidget);

    await tester.tap(find.text('Jelajah'));
    await tester.pumpAndSettle();
    expect(find.text('Chihiro Ogino'), findsOneWidget);

    await tester.tap(find.text('Lokasi'));
    await tester.pumpAndSettle();
    expect(find.text('Bathhouse'), findsOneWidget);

    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();
    expect(find.text('Watchlist masih kosong'), findsOneWidget);
  });
}
