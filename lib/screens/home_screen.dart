import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';
import 'favorites_screen.dart';
import 'recently_played_screen.dart';

enum SortMode { title, artist, album, dateAdded }
enum FilterMode { none, artist, album }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final OnAudioQuery _query = OnAudioQuery();
  final TextEditingController _searchCtl = TextEditingController();

  List<SongModel> _raw = const [];
  List<AppSong> _songs = const [];

  bool _loading = true;
  bool _hasPermission = true;

  SortMode _sortMode = SortMode.title;
  FilterMode _filterMode = FilterMode.none;
  String? _filterValue;

  @override
  void initState() {
    super.initState();
    _searchCtl.addListener(() => setState(() {}));
    _fetchSongs();
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  Future<void> _fetchSongs() async {
    setState(() {
      _loading = true;
      _hasPermission = true;
    });

    final ok = await _query.permissionsRequest();
    if (!ok) {
      if (!mounted) return;
      setState(() {
        _hasPermission = false;
        _loading = false;
      });
      return;
    }

    final data = await _query.querySongs(
      sortType: SongSortType.DATE_ADDED,
      orderType: OrderType.DESC_OR_GREATER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );

    final mapped = data.map(AppSong.fromAudioQuery).toList();

    if (!mounted) return;
    setState(() {
      _raw = data;
      _songs = mapped;
      _filterValue = null;
      _loading = false;
    });

    await context.read<AudioProvider>().restoreLastFromLibrary(_songs);
  }

  String _norm(String s) {
    final lower = s.toLowerCase().trim();
    return lower
        .replaceAll('à', 'a')
        .replaceAll('á', 'a')
        .replaceAll('ả', 'a')
        .replaceAll('ã', 'a')
        .replaceAll('ạ', 'a')
        .replaceAll('ă', 'a')
        .replaceAll('ằ', 'a')
        .replaceAll('ắ', 'a')
        .replaceAll('ẳ', 'a')
        .replaceAll('ẵ', 'a')
        .replaceAll('ặ', 'a')
        .replaceAll('â', 'a')
        .replaceAll('ầ', 'a')
        .replaceAll('ấ', 'a')
        .replaceAll('ẩ', 'a')
        .replaceAll('ẫ', 'a')
        .replaceAll('ậ', 'a')
        .replaceAll('đ', 'd')
        .replaceAll('è', 'e')
        .replaceAll('é', 'e')
        .replaceAll('ẻ', 'e')
        .replaceAll('ẽ', 'e')
        .replaceAll('ẹ', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('ề', 'e')
        .replaceAll('ế', 'e')
        .replaceAll('ể', 'e')
        .replaceAll('ễ', 'e')
        .replaceAll('ệ', 'e')
        .replaceAll('ì', 'i')
        .replaceAll('í', 'i')
        .replaceAll('ỉ', 'i')
        .replaceAll('ĩ', 'i')
        .replaceAll('ị', 'i')
        .replaceAll('ò', 'o')
        .replaceAll('ó', 'o')
        .replaceAll('ỏ', 'o')
        .replaceAll('õ', 'o')
        .replaceAll('ọ', 'o')
        .replaceAll('ô', 'o')
        .replaceAll('ồ', 'o')
        .replaceAll('ố', 'o')
        .replaceAll('ổ', 'o')
        .replaceAll('ỗ', 'o')
        .replaceAll('ộ', 'o')
        .replaceAll('ơ', 'o')
        .replaceAll('ờ', 'o')
        .replaceAll('ớ', 'o')
        .replaceAll('ở', 'o')
        .replaceAll('ỡ', 'o')
        .replaceAll('ợ', 'o')
        .replaceAll('ù', 'u')
        .replaceAll('ú', 'u')
        .replaceAll('ủ', 'u')
        .replaceAll('ũ', 'u')
        .replaceAll('ụ', 'u')
        .replaceAll('ư', 'u')
        .replaceAll('ừ', 'u')
        .replaceAll('ứ', 'u')
        .replaceAll('ử', 'u')
        .replaceAll('ữ', 'u')
        .replaceAll('ự', 'u')
        .replaceAll('ỳ', 'y')
        .replaceAll('ý', 'y')
        .replaceAll('ỷ', 'y')
        .replaceAll('ỹ', 'y')
        .replaceAll('ỵ', 'y');
  }

  List<String> get _artistOptions {
    final set = <String>{};
    for (final s in _songs) {
      final v = s.artist.trim();
      if (v.isNotEmpty) set.add(v);
    }
    final list = set.toList()..sort((a, b) => _norm(a).compareTo(_norm(b)));
    return list;
  }

  List<String> get _albumOptions {
    final set = <String>{};
    for (final s in _songs) {
      final v = s.album.trim();
      if (v.isNotEmpty) set.add(v);
    }
    final list = set.toList()..sort((a, b) => _norm(a).compareTo(_norm(b)));
    return list;
  }

  List<AppSong> get _viewSongs {
    final q = _norm(_searchCtl.text);

    final idxs = <int>[];
    for (var i = 0; i < _songs.length; i++) {
      final s = _songs[i];

      if (_filterMode == FilterMode.artist && _filterValue != null) {
        if (s.artist != _filterValue) continue;
      }
      if (_filterMode == FilterMode.album && _filterValue != null) {
        if (s.album != _filterValue) continue;
      }

      if (q.isNotEmpty) {
        final ok = _norm(s.title).contains(q) ||
            _norm(s.artist).contains(q) ||
            _norm(s.album).contains(q);
        if (!ok) continue;
      }

      idxs.add(i);
    }

    idxs.sort((ia, ib) {
      final a = _songs[ia];
      final b = _songs[ib];

      switch (_sortMode) {
        case SortMode.title:
          return _norm(a.title).compareTo(_norm(b.title));
        case SortMode.artist:
          final c = _norm(a.artist).compareTo(_norm(b.artist));
          return c != 0 ? c : _norm(a.title).compareTo(_norm(b.title));
        case SortMode.album:
          final c = _norm(a.album).compareTo(_norm(b.album));
          return c != 0 ? c : _norm(a.title).compareTo(_norm(b.title));
        case SortMode.dateAdded:
          final da = _raw[ia].dateAdded ?? 0;
          final db = _raw[ib].dateAdded ?? 0;
          return db.compareTo(da);
      }
    });

    return idxs.map((i) => _songs[i]).toList();
  }

  String _sortLabel(SortMode m) {
    switch (m) {
      case SortMode.title:
        return 'Title';
      case SortMode.artist:
        return 'Artist';
      case SortMode.album:
        return 'Album';
      case SortMode.dateAdded:
        return 'Date added';
    }
  }

  String _filterLabel(FilterMode m) {
    switch (m) {
      case FilterMode.none:
        return 'None';
      case FilterMode.artist:
        return 'Artist';
      case FilterMode.album:
        return 'Album';
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _viewSongs;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('My Music'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
            icon: const Icon(Icons.favorite_rounded),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RecentlyPlayedScreen()),
              );
            },
            icon: const Icon(Icons.history),
          ),
          IconButton(
            onPressed: _fetchSongs,
            icon: const Icon(Icons.refresh),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(116),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search songs, artists...',
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(Icons.search, color: Colors.white54),
                    suffixIcon: _searchCtl.text.isEmpty
                        ? null
                        : IconButton(
                      onPressed: () => _searchCtl.clear(),
                      icon: const Icon(Icons.clear, color: Colors.white54),
                    ),
                    filled: true,
                    fillColor: Colors.white10,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _DropChip<SortMode>(
                        label: 'Sort: ${_sortLabel(_sortMode)}',
                        items: SortMode.values,
                        itemLabel: _sortLabel,
                        onSelected: (v) => setState(() => _sortMode = v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DropChip<FilterMode>(
                        label: 'Filter: ${_filterLabel(_filterMode)}',
                        items: FilterMode.values,
                        itemLabel: _filterLabel,
                        onSelected: (v) => setState(() {
                          _filterMode = v;
                          _filterValue = null;
                        }),
                      ),
                    ),
                  ],
                ),
                if (_filterMode != FilterMode.none) ...[
                  const SizedBox(height: 10),
                  _DropString(
                    label: _filterMode == FilterMode.artist ? 'Artist' : 'Album',
                    value: _filterValue,
                    items: _filterMode == FilterMode.artist
                        ? _artistOptions
                        : _albumOptions,
                    onChanged: (v) => setState(() => _filterValue = v),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : !_hasPermission
                ? Center(
              child: ElevatedButton(
                onPressed: _fetchSongs,
                child: const Text('Grant permission & retry'),
              ),
            )
                : list.isEmpty
                ? const Center(
              child: Text(
                'No songs found',
                style: TextStyle(color: Colors.white60),
              ),
            )
                : RefreshIndicator(
              onRefresh: _fetchSongs,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: list.length,
                separatorBuilder: (_, __) =>
                const Divider(height: 1, color: Colors.white12),
                itemBuilder: (context, i) {
                  return SongTile(
                    song: list[i],
                    onTap: () => context
                        .read<AudioProvider>()
                        .setQueueAndPlay(list, i),
                  );
                },
              ),
            ),
          ),
          Consumer<AudioProvider>(
            builder: (context, p, _) => p.nowPlaying == null
                ? const SizedBox.shrink()
                : const MiniPlayer(),
          ),
        ],
      ),
    );
  }
}

class _DropChip<T> extends StatelessWidget {
  final String label;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T> onSelected;

  const _DropChip({
    required this.label,
    required this.items,
    required this.itemLabel,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      onSelected: onSelected,
      itemBuilder: (ctx) => items
          .map((e) => PopupMenuItem<T>(
        value: e,
        child: Text(itemLabel(e)),
      ))
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.expand_more, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}

class _DropString extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropString({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          dropdownColor: const Color(0xFF1E1E1E),
          value: value,
          isExpanded: true,
          hint: Text('Select $label', style: const TextStyle(color: Colors.white54)),
          icon: const Icon(Icons.expand_more, color: Colors.white54),
          items: items
              .map((e) => DropdownMenuItem<String>(
            value: e,
            child: Text(e, style: const TextStyle(color: Colors.white)),
          ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
