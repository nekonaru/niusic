part of 'screens.dart';

class RadioOnlineView extends StatefulWidget {
  const RadioOnlineView({
    required this.state,
    required this.strings,
    super.key,
  });

  final AppState state;
  final AppStrings strings;

  @override
  State<RadioOnlineView> createState() => _RadioOnlineViewState();
}

class _RadioOnlineViewState extends State<RadioOnlineView> {
  final TextEditingController _controller = TextEditingController();
  List<RadioStation> stations = <RadioStation>[];
  bool loading = true;
  bool failed = false;
  // Drops responses of older loads so a slow request cannot overwrite a newer
  // country or search selection.
  int _loadToken = 0;
  Timer? _debounce;
  String? countryFilter;

  @override
  void initState() {
    super.initState();
    _loadTop();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadTop() async {
    final token = ++_loadToken;
    setState(() {
      loading = true;
      failed = false;
      countryFilter = null;
    });
    try {
      final found = await widget.state.radioService.topStations();
      if (!mounted || token != _loadToken) return;
      setState(() {
        stations = found;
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

  Future<void> _loadCountry(String country) async {
    final token = ++_loadToken;
    setState(() {
      loading = true;
      failed = false;
      countryFilter = country;
    });
    try {
      final found = await widget.state.radioService.byCountry(country);
      if (!mounted || token != _loadToken) return;
      setState(() {
        stations = found;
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

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final q = value.trim();
      if (q.isEmpty) {
        await _loadTop();
        return;
      }
      final token = ++_loadToken;
      setState(() {
        loading = true;
        failed = false;
      });
      try {
        final found = await widget.state.radioService.search(q);
        if (!mounted || token != _loadToken) return;
        setState(() {
          stations = found;
          loading = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          loading = false;
          failed = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: TextField(
            controller: _controller,
            style: theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: strings.radioSearchHint,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            onSubmitted: (v) => _onChanged(v),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              FilterChip(
                label: Text(strings.topStations),
                selected: countryFilter == null,
                onSelected: (_) => _loadTop(),
              ),
              for (final country in <String>[
                'Indonesia',
                'United States',
                'United Kingdom',
                'Germany',
                'France',
              ])
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: FilterChip(
                    label: Text(country),
                    selected: countryFilter == country,
                    onSelected: (_) => _loadCountry(country),
                  ),
                ),
            ],
          ),
        ),
        if (loading)
          Expanded(child: Center(child: CircularProgressIndicator()))
        else if (failed)
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(strings.searchError, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: _loadTop, child: Text(strings.retry)),
                ],
              ),
            ),
          )
        else if (stations.isEmpty)
          Expanded(child: Center(child: Text(strings.noStations)))
        else
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(8),
              itemCount: stations.length,
              separatorBuilder: (context, index) => const SizedBox(height: 4),
              itemBuilder: (context, index) =>
                  _stationTile(stations[index], strings),
            ),
          ),
      ],
    );
  }

  String _subtitle(RadioStation station) {
    return <String?>[
      station.country,
      if (station.codec != null && station.codec!.isNotEmpty)
        station.codec!.toUpperCase(),
      if (station.bitrate != null && station.bitrate! > 0)
        '${station.bitrate} kbps',
    ].where((e) => e != null && e.isNotEmpty).join(' · ');
  }

  Future<void> _playStation(RadioStation station, AppStrings strings) async {
    final messenger = ScaffoldMessenger.of(context);
    // Start playback first. The reachability check is advisory only, because
    // a HEAD request can fail on servers that stream fine over GET.
    widget.state.playRadioStation(station);
    final reachable = await widget.state.radioService.isStreamReachable(
      station.streamUrl,
    );
    if (!mounted || reachable) return;
    final index = stations.indexWhere(
      (item) => item.stationUuid == station.stationUuid,
    );
    final alternative = index >= 0 && index + 1 < stations.length
        ? stations[index + 1]
        : null;
    messenger.showSnackBar(
      SnackBar(
        content: Text(strings.stationInvalid),
        action: alternative == null
            ? null
            : SnackBarAction(
                label: strings.tryAnother,
                onPressed: () => _playStation(alternative, strings),
              ),
      ),
    );
  }

  Widget _stationTile(RadioStation station, AppStrings strings) {
    final theme = Theme.of(context);
    final favicon = station.favicon;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: favicon == null
              ? Icon(Icons.radio, color: theme.colorScheme.onPrimaryContainer)
              : ClipOval(
                  child: Image.network(
                    favicon,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    cacheWidth: 160,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.radio,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
        ),
        title: Text(
          station.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          _subtitle(station),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: strings.favorites,
              icon: Icon(
                widget.state.isFavoriteStation(station.stationUuid)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: widget.state.isFavoriteStation(station.stationUuid)
                    ? theme.colorScheme.error
                    : null,
              ),
              onPressed: () => widget.state.toggleFavoriteStation(station),
            ),
            IconButton(
              icon: const Icon(Icons.info_outline),
              tooltip: strings.stationDetails,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => StationDetailScreen(
                    state: widget.state,
                    strings: strings,
                    station: station,
                  ),
                ),
              ),
            ),
            Icon(
              Icons.play_circle_fill,
              size: 40,
              color: theme.colorScheme.primary,
            ),
          ],
        ),
        onTap: () => _playStation(station, strings),
      ),
    );
  }
}
