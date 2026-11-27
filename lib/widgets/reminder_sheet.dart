import 'package:flutter/material.dart';

import '../main.dart';
import '../models/movie.dart';
import '../services/notification_service.dart';

Future<void> showReminderSheet(
  BuildContext context, {
  required Movie movie,
  required NotificationService notificationService,
}) async {
  final hasReminder = notificationService.hasReminderFor(movie.id);
  final selected = await showModalBottomSheet<Duration?>(
    context: context,
    showDragHandle: true,
    backgroundColor: paper,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pengingat Nonton',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              movie.title,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            _option(
              context,
              icon: Icons.bolt_outlined,
              title: '5 detik lagi (Demo cepat)',
              subtitle: 'Cocok untuk menguji notifikasi langsung',
              duration: const Duration(seconds: 5),
            ),
            _option(
              context,
              icon: Icons.timer_outlined,
              title: '1 menit lagi',
              subtitle: 'Pengingat singkat sebelum mulai menonton',
              duration: const Duration(minutes: 1),
            ),
            _option(
              context,
              icon: Icons.schedule_outlined,
              title: '15 menit lagi',
              subtitle: 'Siapkan camilan sebelum film dimulai',
              duration: const Duration(minutes: 15),
            ),
            _option(
              context,
              icon: Icons.nightlight_outlined,
              title: '1 jam lagi',
              subtitle: 'Jadwalkan untuk sesi santai nanti',
              duration: const Duration(hours: 1),
            ),
            if (hasReminder) ...[
              const Divider(height: 24),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.notifications_off_outlined, color: Colors.redAccent),
                title: const Text(
                  'Batalkan pengingat aktif',
                  style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600),
                ),
                onTap: () => Navigator.pop(context, Duration.zero),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  if (selected == null || !context.mounted) return;
  if (selected == Duration.zero) {
    notificationService.cancelReminder(movie.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Pengingat untuk "${movie.title}" dibatalkan.')),
    );
    return;
  }

  notificationService.scheduleWatchReminder(movie, selected);
  final label = selected.inSeconds < 60
      ? '${selected.inSeconds} detik'
      : selected.inMinutes < 60
      ? '${selected.inMinutes} menit'
      : '${selected.inHours} jam';
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Pengingat "${movie.title}" dijadwalkan $label lagi.'),
    ),
  );
}

Widget _option(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String subtitle,
  required Duration duration,
}) => ListTile(
  contentPadding: EdgeInsets.zero,
  leading: CircleAvatar(
    backgroundColor: const Color(0xFFDDE6DB),
    foregroundColor: ink,
    child: Icon(icon, size: 20),
  ),
  title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
  subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
  onTap: () => Navigator.pop(context, duration),
);
