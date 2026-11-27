import 'package:flutter/material.dart';

import '../main.dart';
import '../models/explore_models.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';

enum ExploreTab { characters, locations }

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    required this.service,
    required this.movies,
    this.notificationBell,
  });

  final MovieService service;
  final List<Movie> movies;
  final Widget? notificationBell;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  ExploreTab _tab = ExploreTab.characters;
  late Future<List<GhibliCharacter>> _characters;
  late Future<List<GhibliLocation>> _locations;
  final _search = TextEditingController();
  String? _filter;

  @override
  void initState() {
    super.initState();
    _characters = widget.service.fetchCharacters();
    _locations = widget.service.fetchLocations();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() {
      if (_tab == ExploreTab.characters) {
        _characters = widget.service.fetchCharacters();
      } else {
        _locations = widget.service.fetchLocations();
      }
    });
    try {
      if (_tab == ExploreTab.characters) {
        await _characters;
      } else {
        await _locations;
      }
    } catch (_) {
      // Ditampilkan oleh FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'jelajah dunia ghibli',
        style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      ),
      actions: [
        if (widget.notificationBell != null) widget.notificationBell!,
        IconButton(
          onPressed: _reload,
          tooltip: 'Muat ulang data',
          icon: const Icon(Icons.refresh),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ExploreTab>(
                  segments: const [
                    ButtonSegment(
                      value: ExploreTab.characters,
                      icon: Icon(Icons.people_outline),
                      label: Text('Karakter'),
                    ),
                    ButtonSegment(
                      value: ExploreTab.locations,
                      icon: Icon(Icons.landscape_outlined),
                      label: Text('Lokasi'),
                    ),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (selection) => setState(() {
                    _tab = selection.first;
                    _filter = null;
                    _search.clear();
                  }),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: _tab == ExploreTab.characters
                      ? 'Cari nama karakter...'
                      : 'Cari nama lokasi atau medan...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () => setState(_search.clear),
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _tab == ExploreTab.characters
              ? _buildCharacters()
              : _buildLocations(),
        ),
      ],
    ),
  );

  Widget _buildCharacters() => FutureBuilder<List<GhibliCharacter>>(
    future: _characters,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return _errorState('${snapshot.error}');
      }
      final items = snapshot.data ?? [];
      if (items.isEmpty) {
        return _emptyState('Belum ada data karakter dari API.');
      }
      final genders = items
          .map((e) => e.gender)
          .where((g) => g.isNotEmpty && g.toUpperCase() != 'NA')
          .toSet()
          .toList()
        ..sort();
      final selectedFilter = genders.contains(_filter) ? _filter : null;
      final query = _search.text.trim().toLowerCase();
      final filtered = items.where((c) {
        final matchFilter = selectedFilter == null || c.gender == selectedFilter;
        final matchQuery =
            query.isEmpty || c.name.toLowerCase().contains(query);
        return matchFilter && matchQuery;
      }).toList();

      return RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            _filterChips(genders, selectedFilter),
            const SizedBox(height: 12),
            Text(
              '${filtered.length} karakter ditemukan',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: ink,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              _emptySearch()
            else
              ...filtered.map(_characterCard),
          ],
        ),
      );
    },
  );

  Widget _buildLocations() => FutureBuilder<List<GhibliLocation>>(
    future: _locations,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return _errorState('${snapshot.error}');
      }
      final items = snapshot.data ?? [];
      if (items.isEmpty) {
        return _emptyState('Belum ada data lokasi dari API.');
      }
      final climates = items
          .map((e) => e.climate)
          .where((c) => c.isNotEmpty && c.toUpperCase() != 'TODO')
          .toSet()
          .toList()
        ..sort();
      final selectedFilter = climates.contains(_filter) ? _filter : null;
      final query = _search.text.trim().toLowerCase();
      final filtered = items.where((loc) {
        final matchFilter =
            selectedFilter == null || loc.climate == selectedFilter;
        final matchQuery =
            query.isEmpty ||
            '${loc.name} ${loc.terrain} ${loc.climate}'
                .toLowerCase()
                .contains(query);
        return matchFilter && matchQuery;
      }).toList();

      return RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            _filterChips(climates, selectedFilter),
            const SizedBox(height: 12),
            Text(
              '${filtered.length} lokasi ditemukan',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: ink,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              _emptySearch()
            else
              ...filtered.map(_locationCard),
          ],
        ),
      );
    },
  );

  Widget _filterChips(List<String> options, String? selected) {
    if (options.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: const Text('Semua'),
            selected: selected == null,
            onSelected: (_) => setState(() => _filter = null),
          ),
          ...options.map(
            (option) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: FilterChip(
                label: Text(option),
                selected: selected == option,
                onSelected: (_) => setState(
                  () => _filter = selected == option ? null : option,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _characterCard(GhibliCharacter character) => Card(
    elevation: 0,
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFDDE6DB),
        foregroundColor: ink,
        child: Text(
          character.name[0].toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      title: Text(
        character.name,
        style: const TextStyle(fontWeight: FontWeight.w700, color: ink),
      ),
      subtitle: Text(
        '${character.gender.isEmpty ? '-' : character.gender} · Usia: ${character.age.isEmpty ? '-' : character.age}',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showDetailSheet(
        title: character.name,
        badge: 'KARAKTER STUDIO GHIBLI',
        details: {
          'Gender': character.gender,
          'Usia': character.age,
          'Warna Mata': character.eyeColor,
          'Warna Rambut': character.hairColor,
        },
        filmUrls: character.filmUrls,
      ),
    ),
  );

  Widget _locationCard(GhibliLocation location) => Card(
    elevation: 0,
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: const CircleAvatar(
        backgroundColor: Color(0xFFDDE6DB),
        foregroundColor: ink,
        child: Icon(Icons.place_outlined),
      ),
      title: Text(
        location.name,
        style: const TextStyle(fontWeight: FontWeight.w700, color: ink),
      ),
      subtitle: Text(
        'Iklim: ${location.climate.isEmpty ? '-' : location.climate} · Medan: ${location.terrain.isEmpty ? '-' : location.terrain}',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showDetailSheet(
        title: location.name,
        badge: 'LOKASI STUDIO GHIBLI',
        details: {
          'Iklim': location.climate,
          'Medan': location.terrain,
          'Permukaan Air': location.surfaceWater.isEmpty
              ? '-'
              : '${location.surfaceWater}%',
        },
        filmUrls: location.filmUrls,
      ),
    ),
  );

  void _showDetailSheet({
    required String title,
    required String badge,
    required Map<String, String> details,
    required List<String> filmUrls,
  }) {
    final relatedMovies = widget.movies
        .where((m) => filmUrls.any((url) => url.endsWith(m.id)))
        .map((m) => m.title)
        .toList();

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: paper,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                badge,
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: details.entries
                    .map(
                      (entry) => Chip(
                        label: Text(
                          '${entry.key}: ${entry.value.isEmpty ? '-' : entry.value}',
                        ),
                      ),
                    )
                    .toList(),
              ),
              if (relatedMovies.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Muncul di film:',
                  style: TextStyle(fontWeight: FontWeight.w700, color: ink),
                ),
                const SizedBox(height: 6),
                Text(relatedMovies.join(', ')),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _errorState(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 56, color: ink),
          const SizedBox(height: 12),
          const Text(
            'Data belum bisa dimuat',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ],
      ),
    ),
  );

  Widget _emptyState(String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );

  Widget _emptySearch() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      children: [
        const Icon(Icons.search_off, size: 40, color: ink),
        const SizedBox(height: 8),
        const Text('Data tidak ditemukan'),
        TextButton(
          onPressed: () => setState(() {
            _search.clear();
            _filter = null;
          }),
          child: const Text('Reset pencarian & filter'),
        ),
      ],
    ),
  );
}
