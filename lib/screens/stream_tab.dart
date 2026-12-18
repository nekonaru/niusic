part of 'screens.dart';

/// One online video as a queue track. Used by the channel and online playlist
/// screens so play all queues every video, not just the first.
Track _trackFromVideo(VideoResult video) {
  return Track.remote(
    videoId: video.videoId,
    title: video.title,
    author: video.author,
    thumbnailUrl: video.thumbnailUrl,
    durationSeconds: video.durationSeconds,
  );
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({required this.state, required this.strings, super.key});

  final AppState state;
  final AppStrings strings;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<VideoResult> results = <VideoResult>[];
  List<ChannelResult> channels = <ChannelResult>[];
  List<PlaylistResult> onlinePlaylists = <PlaylistResult>[];
  String filter = 'videos';
  bool loading = false;
  bool failed = false;
  bool searched = false;
  Timer? _debounce;
  List<String> suggestions = <String>[];
  // Older requests must never overwrite newer ones.
  int _searchToken = 0;

  Future<void> _loadSuggestions(String query, int token) async {
    try {
      final found = await widget.state.suggestionsService.fetch(query);
      if (!mounted || token != _searchToken) return;
      setState(() => suggestions = found);
    } catch (_) {
      if (!mounted || token != _searchToken) return;
      setState(() => suggestions = <String>[]);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    // Cancels any in-flight request, including the suggestions.
    final token = ++_searchToken;
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final query = value.trim();
      if (query.isEmpty) {
        setState(() {
          results = <VideoResult>[];
          channels = <ChannelResult>[];
          onlinePlaylists = <PlaylistResult>[];
          suggestions = <String>[];
          searched = false;
          failed = false;
          loading = false;
        });
        return;
      }
      setState(() {
        loading = true;
        failed = false;
      });
      unawaited(_loadSuggestions(query, token));
      try {
        final found = await widget.state.streamService.search(query);
        List<ChannelResult> foundChannels = <ChannelResult>[];
        List<PlaylistResult> foundPlaylists = <PlaylistResult>[];
        try {
          foundChannels = await widget.state.streamService.searchChannels(
            query,
          );
        } catch (_) {
          foundChannels = <ChannelResult>[];
        }
        try {
          foundPlaylists = await widget.state.streamService.searchPlaylists(
            query,
          );
        } catch (_) {
          foundPlaylists = <PlaylistResult>[];
        }
        if (!mounted || token != _searchToken) return;
        setState(() {
          results = found;
          channels = foundChannels;
          onlinePlaylists = foundPlaylists;
          loading = false;
          searched = true;
        });
      } catch (_) {
        if (!mounted || token != _searchToken) return;
        setState(() {
          loading = false;
          searched = true;
          failed = true;
        });
      }
    });
  }

  void _onFilter(String value) {
    setState(() => filter = value);
    _onChanged(_controller.text);
  }

  void _remember() {
    widget.state.addSearchQuery(_controller.text);
  }

  void _useHistory(String query) {
    _controller.text = query;
    _controller.selection = TextSelection.collapsed(offset: query.length);
    _onChanged(query);
  }

  void _openArtist(VideoResult video) {
    if (video.author.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => ArtistScreen(
          state: widget.state,
          strings: widget.strings,
          artist: video.author,
          channelId: video.channelId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final theme = Theme.of(context);
    return Column(
      children: [
        if (filter != 'radio')
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: TextField(
              controller: _controller,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: strings.searchOnlineHint,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (v) {
                _remember();
                _onChanged(v);
              },
            ),
          ),
        if (suggestions.isNotEmpty)
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final suggestion in suggestions)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      avatar: const Icon(Icons.search, size: 16),
                      label: Text(suggestion),
                      onPressed: () {
                        _controller.text = suggestion;
                        _controller.selection = TextSelection.collapsed(
                          offset: suggestion.length,
                        );
                        setState(() => suggestions = <String>[]);
                        _onChanged(suggestion);
                      },
                    ),
                  ),
              ],
            ),
          ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: filter == 'radio' ? 16 : 0,
          ),
          child: Row(
            children: [
              _filterChip(context, 'videos', strings.videos, Icons.music_note),
              const SizedBox(width: 8),
              _filterChip(context, 'channels', strings.channels, Icons.person),
              const SizedBox(width: 8),
              _filterChip(
                context,
                'playlists',
                strings.playlists,
                Icons.playlist_play,
              ),
              const SizedBox(width: 8),
              _filterChip(context, 'radio', strings.radio, Icons.radio),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (filter == 'radio')
          Expanded(
            child: RadioOnlineView(state: widget.state, strings: strings),
          )
        else if (loading)
          Expanded(child: _SearchSkeleton(animate: !widget.state.reduceMotion))
        else if (failed)
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(strings.searchError, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => _onChanged(_controller.text),
                    child: Text(strings.retry),
                  ),
                ],
              ),
            ),
          )
        else if (searched && _itemCount == 0)
          Expanded(
            child: _EmptyState(
              icon: Icons.search_off,
              title: strings.noResults,
            ),
          )
        else if (_itemCount > 0)
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _itemCount,
              itemBuilder: (context, index) => _itemAt(index, strings),
            ),
          )
        else
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (widget.state.searchHistory.isNotEmpty) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          strings.history,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: widget.state.clearSearchHistory,
                        child: Text(strings.clear),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final query in widget.state.searchHistory)
                        InputChip(
                          avatar: const Icon(Icons.history, size: 18),
                          label: Text(query),
                          onPressed: () => _useHistory(query),
                          onDeleted: () =>
                              widget.state.removeSearchQuery(query),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
                Column(
                  children: [
                    Icon(
                      Icons.search,
                      size: 64,
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.searchOnlineHint,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  int get _itemCount {
    switch (filter) {
      case 'channels':
        return channels.length;
      case 'playlists':
        return onlinePlaylists.length;
      default:
        return results.length;
    }
  }

  Widget _itemAt(int index, AppStrings strings) {
    switch (filter) {
      case 'channels':
        return _channelTile(channels[index], strings);
      case 'playlists':
        return _playlistTile(onlinePlaylists[index], strings);
      default:
        return _videoTile(results[index], strings);
    }
  }

  Widget _filterChip(
    BuildContext context,
    String value,
    String label,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    final selected = filter == value;
    return Expanded(
      child: Material(
        color: selected
            ? theme.colorScheme.primary
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _onFilter(value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? theme.colorScheme.onPrimary : null,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? theme.colorScheme.onPrimary : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _videoAction(
    BuildContext context,
    VideoResult video,
    String action,
  ) async {
    final state = widget.state;
    final strings = widget.strings;
    final messenger = ScaffoldMessenger.of(context);
    if (action == 'queue') {
      state.addToQueue(video);
      messenger.showSnackBar(SnackBar(content: Text(strings.enqueue)));
      return;
    }
    if (action == 'download') {
      messenger.showSnackBar(SnackBar(content: Text(strings.downloading)));
      try {
        await state.downloadVideo(video);
        messenger.showSnackBar(SnackBar(content: Text(strings.downloadDone)));
      } catch (_) {
        messenger.showSnackBar(SnackBar(content: Text(strings.searchError)));
      }
      return;
    }
    if (action == 'playlist') {
      final track = Track.remote(
        videoId: video.videoId,
        title: video.title,
        author: video.author,
        thumbnailUrl: video.thumbnailUrl,
        durationSeconds: video.durationSeconds,
      );
      final playlists = state.playlists
          .where((playlist) => playlist.id != 'favorites')
          .toList();
      Playlist? target;
      if (playlists.isEmpty) {
        target = await state.createPlaylist(strings.newPlaylist);
      } else if (playlists.length == 1) {
        target = playlists.first;
      } else {
        target = await showModalBottomSheet<Playlist>(
          context: context,
          builder: (context) => ListView.builder(
            shrinkWrap: true,
            itemCount: playlists.length,
            itemBuilder: (context, index) => ListTile(
              title: Text(playlists[index].name),
              subtitle: Text(
                '${playlists[index].length} ${strings.tracksCount}',
              ),
              onTap: () => Navigator.pop(context, playlists[index]),
            ),
          ),
        );
      }
      if (target != null) {
        await state.addToPlaylist(target, track);
      }
    }
  }

  Widget _videoTile(VideoResult video, AppStrings strings) {
    final isCurrent = widget.state.current?.videoId == video.videoId;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: _squareThumb(video.thumbnailUrl),
        title: Text(
          video.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.2,
            color: isCurrent ? Theme.of(context).colorScheme.primary : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Flexible(
                child: InkWell(
                  onTap: () => _openArtist(video),
                  child: Text(
                    video.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      decoration: video.author.isEmpty
                          ? TextDecoration.none
                          : TextDecoration.underline,
                    ),
                  ),
                ),
              ),
              if (video.durationSeconds != null)
                Text(
                  '  ·  ${fmt(Duration(seconds: video.durationSeconds!))}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PopupMenuButton<String>(
              tooltip: strings.moreActions,
              onSelected: (action) => _videoAction(context, video, action),
              itemBuilder: (context) => [
                PopupMenuItem(value: 'queue', child: Text(strings.enqueue)),
                PopupMenuItem(value: 'download', child: Text(strings.download)),
                PopupMenuItem(
                  value: 'playlist',
                  child: Text(strings.addToPlaylist),
                ),
              ],
            ),
            IconButton(
              icon: isCurrent
                  ? _PlayingBars(size: 22, animate: !widget.state.reduceMotion)
                  : const Icon(Icons.play_circle_fill),
              iconSize: 44,
              color: Theme.of(context).colorScheme.primary,
              tooltip: strings.playNow,
              onPressed: () {
                _remember();
                widget.state.playVideo(video);
              },
            ),
          ],
        ),
        onTap: () {
          _remember();
          widget.state.playVideo(video);
        },
      ),
    );
  }

  Widget _channelTile(ChannelResult channel, AppStrings strings) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: _squareThumb(channel.thumbnailUrl, isCircle: true),
        title: Text(channel.name),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            channel.verified == true
                ? '${channel.subscriberCount ?? 0} ${strings.subscribers} · Verified'
                : '${channel.subscriberCount ?? 0} ${strings.subscribers}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => ChannelScreen(
                state: widget.state,
                strings: strings,
                channelId: channel.channelId,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _playlistTile(PlaylistResult playlist, AppStrings strings) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: _squareThumb(playlist.thumbnailUrl),
        title: Text(playlist.name, maxLines: 2),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(playlist.author ?? ''),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => OnlinePlaylistScreen(
                state: widget.state,
                strings: strings,
                playlistId: playlist.playlistId,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _squareThumb(String? url, {bool isCircle = false}) {
    final size = isCircle ? 56.0 : 80.0;
    final fallback = Icon(Icons.music_note, size: size * 0.5);
    if (url == null || url.isEmpty || Uri.tryParse(url)?.scheme != 'https') {
      if (isCircle) {
        return CircleAvatar(radius: 28, child: fallback);
      }
      return SizedBox(width: size, height: size, child: fallback);
    }
    final image = Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.cover,
      // Decode at display size instead of the full upload resolution.
      cacheWidth: 160,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
    if (isCircle) {
      return ClipOval(child: image);
    }
    return ClipRRect(borderRadius: BorderRadius.circular(8), child: image);
  }
}

class ChannelScreen extends StatefulWidget {
  const ChannelScreen({
    required this.state,
    required this.strings,
    required this.channelId,
    super.key,
  });

  final AppState state;
  final AppStrings strings;
  final String channelId;

  @override
  State<ChannelScreen> createState() => _ChannelScreenState();
}

class _ChannelScreenState extends State<ChannelScreen> {
  ChannelDetail? detail;
  bool loading = true;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = await widget.state.streamService.fetchChannel(widget.channelId);
      if (!mounted) return;
      setState(() {
        detail = d;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    return Scaffold(
      appBar: AppBar(title: Text(detail?.name ?? strings.channel)),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : failed || detail == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(strings.searchError),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        loading = true;
                        failed = false;
                      });
                      _load();
                    },
                    child: Text(strings.retry),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (detail!.bannerUrl != null &&
                    Uri.tryParse(detail!.bannerUrl!)?.scheme == 'https')
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      detail!.bannerUrl!,
                      height: 120,
                      fit: BoxFit.cover,
                      cacheWidth: 1024,
                    ),
                  ),
                SizedBox(height: 16),
                Row(
                  children: [
                    if (detail!.avatarUrl != null &&
                        Uri.tryParse(detail!.avatarUrl!)?.scheme == 'https')
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: NetworkImage(detail!.avatarUrl!),
                      ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            detail!.name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          if (detail!.subscriberCount != null)
                            Text(
                              '${detail!.subscriberCount} ${strings.subscribers}',
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (detail!.description != null &&
                    detail!.description!.isNotEmpty) ...[
                  SizedBox(height: 12),
                  Text(detail!.description!),
                ],
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.uploads,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (detail!.uploads.isNotEmpty)
                      FilledButton.icon(
                        onPressed: () => widget.state.playTracksNow(
                          detail!.uploads.map(_trackFromVideo).toList(),
                        ),
                        icon: const Icon(Icons.play_arrow),
                        label: Text(strings.playAll),
                      ),
                  ],
                ),
                SizedBox(height: 8),
                if (detail!.uploads.isEmpty)
                  Text(strings.noResults)
                else
                  ...detail!.uploads.map(
                    (video) => ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.music_note),
                      ),
                      title: Text(video.title),
                      subtitle: Text(video.author),
                      onTap: () => widget.state.playVideo(video),
                    ),
                  ),
              ],
            ),
    );
  }
}

class OnlinePlaylistScreen extends StatefulWidget {
  const OnlinePlaylistScreen({
    required this.state,
    required this.strings,
    required this.playlistId,
    super.key,
  });

  final AppState state;
  final AppStrings strings;
  final String playlistId;

  @override
  State<OnlinePlaylistScreen> createState() => _OnlinePlaylistScreenState();
}

class _OnlinePlaylistScreenState extends State<OnlinePlaylistScreen> {
  OnlinePlaylistDetail? detail;
  bool loading = true;
  bool failed = false;
  bool saving = false;

  Future<void> _savePlaylist() async {
    final current = detail;
    if (current == null || saving) {
      return;
    }
    setState(() => saving = true);
    final playlist = await widget.state.createPlaylist(current.name);
    for (final video in current.videos) {
      await widget.state.addToPlaylist(playlist, _trackFromVideo(video));
    }
    if (!mounted) {
      return;
    }
    setState(() => saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(widget.strings.playlistSaved)));
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = await widget.state.streamService.fetchPlaylist(
        widget.playlistId,
      );
      if (!mounted) return;
      setState(() {
        detail = d;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    return Scaffold(
      appBar: AppBar(title: Text(detail?.name ?? strings.newPlaylist)),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : failed || detail == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(strings.searchError),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        loading = true;
                        failed = false;
                      });
                      _load();
                    },
                    child: Text(strings.retry),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (detail!.description != null &&
                    detail!.description!.isNotEmpty)
                  Text(detail!.description!),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: detail!.videos.isEmpty
                            ? null
                            : () => widget.state.playTracksNow(
                                detail!.videos.map(_trackFromVideo).toList(),
                              ),
                        icon: Icon(Icons.play_arrow),
                        label: Text(strings.playAll),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: saving || detail!.videos.isEmpty
                            ? null
                            : _savePlaylist,
                        icon: saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.playlist_add),
                        label: Text(strings.saveAsPlaylist),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                ...detail!.videos.map(
                  (video) => ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.music_note)),
                    title: Text(video.title),
                    subtitle: Text(video.author),
                    trailing: IconButton(
                      icon: const Icon(Icons.playlist_add),
                      tooltip: strings.enqueue,
                      onPressed: () => widget.state.addToQueue(video),
                    ),
                    onTap: () => widget.state.playVideo(video),
                  ),
                ),
              ],
            ),
    );
  }
}
