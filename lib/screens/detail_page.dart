import 'package:flutter/material.dart';

import '../main.dart';
import '../models/movie.dart';
import '../services/notification_service.dart';
import '../services/watchlist_service.dart';
import '../widgets/movie_image.dart';
import '../widgets/reminder_sheet.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({
    super.key,
    required this.movie,
    this.watchlistService,
    this.notificationService,
  });

  final Movie movie;
  final WatchlistService? watchlistService;
  final NotificationService? notificationService;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Detail film'),
      actions: [
        if (watchlistService != null)
          AnimatedBuilder(
            animation: watchlistService!,
            builder: (context, _) {
              final saved = watchlistService!.isFavorite(movie.id);
              return IconButton(
                tooltip: saved
                    ? 'Hapus dari watchlist'
                    : 'Simpan ke watchlist',
                onPressed: () {
                  final added = watchlistService!.toggleFavorite(movie);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 2),
                      content: Text(
                        added
                            ? '"${movie.title}" disimpan ke Watchlist.'
                            : '"${movie.title}" dihapus dari Watchlist.',
                      ),
                    ),
                  );
                },
                icon: Icon(
                  saved ? Icons.bookmark : Icons.bookmark_border,
                ),
              );
            },
          ),
      ],
    ),
    body: SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: MovieImage(url: movie.banner),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'STUDIO GHIBLI  /  KOLEKSI FILM',
                      style: TextStyle(
                        color: ink,
                        letterSpacing: 2,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      movie.title,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: ink,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      movie.originalTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(label: Text('${movie.year}')),
                        Chip(
                          label: Text('${movie.minutes} menit'),
                          avatar: const Icon(Icons.schedule, size: 18),
                        ),
                        Chip(
                          label: Text('${movie.score}% Rotten Tomatoes'),
                          avatar: const Icon(Icons.star_rounded, size: 18),
                        ),
                      ],
                    ),
                    if (watchlistService != null ||
                        notificationService != null) ...[
                      const SizedBox(height: 16),
                      _actionRow(context),
                    ],
                    const SizedBox(height: 24),
                    const Text(
                      'Di balik cerita',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 21,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _credit('Sutradara', movie.director),
                    _credit('Produser', movie.producer),
                    const Divider(height: 40),
                    const Text(
                      'Sinopsis',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      movie.description.isEmpty
                          ? 'Sinopsis belum tersedia.'
                          : movie.description,
                      style: const TextStyle(fontSize: 16, height: 1.7),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Sinopsis mengikuti bahasa asli dari API (Inggris).\nSumber data: Studio Ghibli API. Skor berasal dari Rotten Tomatoes.',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _actionRow(BuildContext context) {
    final listenables = <Listenable>[
      if (watchlistService != null) watchlistService!,
      if (notificationService != null) notificationService!,
    ];
    return AnimatedBuilder(
      animation: Listenable.merge(listenables),
      builder: (context, _) {
        final saved = watchlistService?.isFavorite(movie.id) ?? false;
        final watched = watchlistService?.isWatched(movie.id) ?? false;
        final hasReminder =
            notificationService?.hasReminderFor(movie.id) ?? false;

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (watchlistService != null)
              FilledButton.tonalIcon(
                onPressed: () => watchlistService!.toggleFavorite(movie),
                icon: Icon(saved ? Icons.bookmark : Icons.bookmark_add_outlined),
                label: Text(saved ? 'Di Watchlist' : 'Simpan Watchlist'),
              ),
            if (watchlistService != null)
              FilterChip(
                selected: watched,
                label: Text(watched ? 'Sudah Ditonton' : 'Tandai Selesai'),
                avatar: Icon(
                  watched ? Icons.check_circle : Icons.circle_outlined,
                  size: 18,
                ),
                onSelected: (_) => watchlistService!.toggleWatched(movie),
              ),
            if (notificationService != null)
              ActionChip(
                avatar: Icon(
                  hasReminder
                      ? Icons.notifications_active
                      : Icons.alarm_add_outlined,
                  size: 18,
                ),
                label: Text(
                  hasReminder ? 'Pengingat Aktif' : 'Ingatkan Nonton',
                ),
                onPressed: () => showReminderSheet(
                  context,
                  movie: movie,
                  notificationService: notificationService!,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _credit(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.black54, fontSize: 12),
        ),
        Text(value.isEmpty ? '-' : value, style: const TextStyle(fontSize: 16)),
      ],
    ),
  );
}
