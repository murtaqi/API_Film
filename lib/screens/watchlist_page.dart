import 'package:flutter/material.dart';

import '../main.dart';
import '../models/app_notification.dart';
import '../models/movie.dart';
import '../services/notification_service.dart';
import '../services/watchlist_service.dart';
import '../widgets/movie_image.dart';
import '../widgets/reminder_sheet.dart';
import 'detail_page.dart';

enum WatchlistTab { watchlist, notifications }

class WatchlistPage extends StatefulWidget {
  const WatchlistPage({
    super.key,
    required this.movies,
    required this.watchlistService,
    required this.notificationService,
    this.initialTab = WatchlistTab.watchlist,
  });

  final List<Movie> movies;
  final WatchlistService watchlistService;
  final NotificationService notificationService;
  final WatchlistTab initialTab;

  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage> {
  late WatchlistTab _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  void didUpdateWidget(covariant WatchlistPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _tab = widget.initialTab;
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([
      widget.watchlistService,
      widget.notificationService,
    ]),
    builder: (context, _) {
      final favorites = widget.movies
          .where((m) => widget.watchlistService.isFavorite(m.id))
          .toList();
      final notifications = widget.notificationService.items;
      final unread = widget.notificationService.unreadCount;

      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'watchlist & notifikasi',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
          ),
          actions: [
            if (_tab == WatchlistTab.notifications && notifications.isNotEmpty)
              TextButton(
                onPressed: widget.notificationService.markAllAsRead,
                child: const Text('Tandai dibaca'),
              ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<WatchlistTab>(
                  segments: [
                    ButtonSegment(
                      value: WatchlistTab.watchlist,
                      icon: const Icon(Icons.bookmark_outline),
                      label: Text('Watchlist (${favorites.length})'),
                    ),
                    ButtonSegment(
                      value: WatchlistTab.notifications,
                      icon: const Icon(Icons.notifications_outlined),
                      label: Text(
                        unread > 0 ? 'Notifikasi ($unread)' : 'Notifikasi',
                      ),
                    ),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (selection) =>
                      setState(() => _tab = selection.first),
                ),
              ),
            ),
            Expanded(
              child: _tab == WatchlistTab.watchlist
                  ? _buildWatchlist(favorites)
                  : _buildNotifications(notifications),
            ),
          ],
        ),
      );
    },
  );

  Widget _buildWatchlist(List<Movie> favorites) {
    final watchedCount = favorites
        .where((m) => widget.watchlistService.isWatched(m.id))
        .length;
    final reminderCount = widget.notificationService.reminders.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ink,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _stat('${favorites.length}', 'Disimpan'),
              _stat('$watchedCount', 'Ditonton'),
              _stat('$reminderCount', 'Pengingat'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (favorites.isEmpty)
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.bookmark_add_outlined, size: 44, color: ink),
                  SizedBox(height: 12),
                  Text(
                    'Watchlist masih kosong',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Tekan ikon simpan pada kartu atau detail film untuk menambahkan ke watchlist dan mengatur pengingat nonton.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
          )
        else
          ...favorites.map(_favoriteCard),
      ],
    );
  }

  Widget _stat(String value, String label) => Column(
    children: [
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        style: const TextStyle(color: Color(0xFFCDDBA2), fontSize: 12),
      ),
    ],
  );

  Widget _favoriteCard(Movie movie) {
    final isWatched = widget.watchlistService.isWatched(movie.id);
    final hasReminder = widget.notificationService.hasReminderFor(movie.id);
    final note = widget.watchlistService.noteFor(movie.id);

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => DetailPage(
              movie: movie,
              watchlistService: widget.watchlistService,
              notificationService: widget.notificationService,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 68,
                      height: 92,
                      child: MovieImage(url: movie.image),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${movie.year} · ${movie.minutes} menit · ★ ${movie.score}%',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        if (note.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Catatan: $note',
                            style: const TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: ink,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus dari watchlist',
                    onPressed: () =>
                        widget.watchlistService.toggleFavorite(movie),
                    icon: const Icon(Icons.bookmark_remove_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    selected: isWatched,
                    label: Text(isWatched ? 'Sudah ditonton' : 'Tandai selesai'),
                    avatar: Icon(
                      isWatched ? Icons.check_circle : Icons.circle_outlined,
                      size: 18,
                    ),
                    onSelected: (_) =>
                        widget.watchlistService.toggleWatched(movie),
                  ),
                  ActionChip(
                    avatar: Icon(
                      hasReminder
                          ? Icons.notifications_active
                          : Icons.alarm_add_outlined,
                      size: 18,
                    ),
                    label: Text(
                      hasReminder ? 'Pengingat aktif' : 'Ingatkan nonton',
                    ),
                    onPressed: () => showReminderSheet(
                      context,
                      movie: movie,
                      notificationService: widget.notificationService,
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.edit_note_outlined, size: 18),
                    label: Text(note.isEmpty ? 'Tambah catatan' : 'Edit catatan'),
                    onPressed: () => _editNoteDialog(movie, note),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editNoteDialog(Movie movie, String currentNote) async {
    final controller = TextEditingController(text: currentNote);
    final saved = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Catatan: ${movie.title}'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Tulis kesan atau jadwal menonton...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (saved != null) {
      widget.watchlistService.setNote(movie.id, saved);
    }
  }

  Widget _buildNotifications(List<AppNotification> notifications) {
    final reminders = widget.notificationService.reminders;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Notifikasi Rekomendasi Film',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Kirim rekomendasi film terbaik otomatis saat katalog dimuat',
                  ),
                  value: widget.notificationService.recommendationsEnabled,
                  onChanged:
                      widget.notificationService.setRecommendationsEnabled,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: widget.movies.isEmpty
                            ? null
                            : () => widget.notificationService
                                  .sendRecommendation(widget.movies),
                        icon: const Icon(Icons.auto_awesome_outlined),
                        label: const Text('Kirim Rekomendasi'),
                      ),
                    ),
                    if (notifications.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Hapus semua notifikasi',
                        onPressed: widget.notificationService.clearAll,
                        icon: const Icon(Icons.delete_sweep_outlined),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        if (reminders.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Pengingat Terjadwal',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: ink,
            ),
          ),
          const SizedBox(height: 8),
          ...reminders.map(
            (r) => Card(
              elevation: 0,
              color: const Color(0xFFEAF1E7),
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const Icon(Icons.alarm_on, color: ink),
                title: Text(
                  r.movieTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Dijadwalkan pukul ${_formatTime(r.scheduledFor)}',
                ),
                trailing: IconButton(
                  tooltip: 'Batalkan',
                  onPressed: () =>
                      widget.notificationService.cancelReminder(r.movieId),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        const Text(
          'Riwayat Notifikasi',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: ink,
          ),
        ),
        const SizedBox(height: 8),
        if (notifications.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: Text(
                'Belum ada notifikasi masuk.',
                style: TextStyle(color: Colors.black54),
              ),
            ),
          )
        else
          ...notifications.map(_notificationCard),
      ],
    );
  }

  Widget _notificationCard(AppNotification item) {
    final icon = switch (item.kind) {
      NotificationKind.reminder => Icons.alarm,
      NotificationKind.recommendation => Icons.auto_awesome,
      NotificationKind.info => Icons.notifications_none,
    };

    return Card(
      elevation: 0,
      color: item.isRead ? Colors.white : const Color(0xFFEAF1E7),
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: item.isRead ? const Color(0xFFEDF1EC) : ink,
          foregroundColor: item.isRead ? ink : Colors.white,
          child: Icon(icon, size: 20),
        ),
        title: Text(
          item.title,
          style: TextStyle(
            fontWeight: item.isRead ? FontWeight.w600 : FontWeight.w800,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('${item.body}\n${_formatTime(item.createdAt)}'),
        ),
        isThreeLine: true,
        trailing: item.isRead
            ? null
            : const Icon(Icons.circle, size: 10, color: ink),
        onTap: () => widget.notificationService.markAsRead(item.id),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    final ss = time.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }
}
