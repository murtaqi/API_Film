import 'dart:async';

import 'package:flutter/material.dart';

import '../main.dart';
import '../models/app_notification.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';
import '../services/notification_service.dart';
import '../services/watchlist_service.dart';
import 'catalog_page.dart';
import 'explore_page.dart';
import 'watchlist_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    this.service,
    this.watchlistService,
    this.notificationService,
  });

  final MovieService? service;
  final WatchlistService? watchlistService;
  final NotificationService? notificationService;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final MovieService _movieService;
  late final WatchlistService _watchlistService;
  late final NotificationService _notificationService;
  StreamSubscription<AppNotification>? _alertSub;

  int _index = 0;
  WatchlistTab _watchlistInitialTab = WatchlistTab.watchlist;
  List<Movie> _movies = const [];

  @override
  void initState() {
    super.initState();
    _movieService = widget.service ?? MovieService();
    _watchlistService = widget.watchlistService ?? WatchlistService();
    _notificationService =
        widget.notificationService ?? NotificationService();
    _alertSub = _notificationService.liveAlerts.listen(_onLiveAlert);
  }

  void _onLiveAlert(AppNotification alert) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              alert.title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              alert.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFFD5E0D7), fontSize: 12),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'Lihat',
          textColor: const Color(0xFFCDDBA2),
          onPressed: _openNotificationsTab,
        ),
      ),
    );
  }

  void _openNotificationsTab() {
    setState(() {
      _watchlistInitialTab = WatchlistTab.notifications;
      _index = 2;
    });
  }

  void _handleMoviesLoaded(List<Movie> movies) {
    if (!mounted) return;
    if (_movies.length != movies.length) {
      setState(() => _movies = movies);
    }
    _notificationService.maybeSendInitialRecommendation(movies);
  }

  @override
  void dispose() {
    _alertSub?.cancel();
    if (widget.service == null) _movieService.close();
    if (widget.watchlistService == null) _watchlistService.dispose();
    if (widget.notificationService == null) _notificationService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bell = AnimatedBuilder(
      animation: _notificationService,
      builder: (context, _) {
        final unread = _notificationService.unreadCount;
        return IconButton(
          tooltip: 'Pusat Notifikasi',
          onPressed: _openNotificationsTab,
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text('$unread'),
            child: const Icon(Icons.notifications_outlined),
          ),
        );
      },
    );

    final pages = [
      CatalogPage(
        service: _movieService,
        watchlistService: _watchlistService,
        notificationService: _notificationService,
        notificationBell: bell,
        onMoviesLoaded: _handleMoviesLoaded,
      ),
      ExplorePage(
        service: _movieService,
        movies: _movies,
        notificationBell: bell,
      ),
      WatchlistPage(
        movies: _movies,
        watchlistService: _watchlistService,
        notificationService: _notificationService,
        initialTab: _watchlistInitialTab,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: AnimatedBuilder(
        animation: Listenable.merge([_watchlistService, _notificationService]),
        builder: (context, _) {
          final unread = _notificationService.unreadCount;
          return NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (value) => setState(() {
              _index = value;
              if (value == 2) {
                _watchlistInitialTab = WatchlistTab.watchlist;
              }
            }),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.movie_outlined),
                selectedIcon: Icon(Icons.movie),
                label: 'Katalog',
              ),
              const NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Jelajah',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.bookmark_outline),
                ),
                selectedIcon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.bookmark),
                ),
                label: 'Watchlist',
              ),
            ],
          );
        },
      ),
    );
  }
}
