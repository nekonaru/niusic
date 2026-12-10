part of 'screens.dart';

/// Full details for a radio station plus similar stations to explore.
class StationDetailScreen extends StatefulWidget {
  const StationDetailScreen({
    required this.state,
    required this.strings,
    required this.station,
    super.key,
  });

  final AppState state;
  final AppStrings strings;
  final RadioStation station;

  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen> {
  List<RadioStation> nearby = <RadioStation>[];
  bool loading = true;

  AppState get state => widget.state;
  AppStrings get strings => widget.strings;
  RadioStation get station => widget.station;

  @override
  void initState() {
    super.initState();
    _loadNearby();
  }

  Future<void> _loadNearby() async {
    try {
      List<RadioStation> found;
      final country = station.country;
      if (country != null && country.isNotEmpty) {
        found = await state.radioService.byCountry(country);
      } else if (station.tagList.isNotEmpty) {
        found = await state.radioService.search(station.tagList.first);
      } else {
        found = await state.radioService.topStations();
      }
      if (!mounted) return;
      setState(() {
        nearby = found
            .where((item) => item.stationUuid != station.stationUuid)
            .take(12)
            .toList();
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => loading = false);
    }
  }

  String _summary() {
    return <String?>[
      station.country,
      if (station.codec != null && station.codec!.isNotEmpty)
        station.codec!.toUpperCase(),
      if (station.bitrate != null && station.bitrate! > 0)
        '${station.bitrate} kbps',
      if (station.votes != null) '${station.votes} ${strings.votes}',
    ].where((item) => item != null && item.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favorite = state.isFavoriteStation(station.stationUuid);
    final favicon = station.favicon;
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.stationDetails),
        actions: [
          IconButton(
            icon: Icon(
              favorite ? Icons.favorite : Icons.favorite_border,
              color: favorite ? theme.colorScheme.error : null,
            ),
            tooltip: strings.favorites,
            onPressed: () async {
              await state.toggleFavoriteStation(station);
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: favicon == null
                      ? Icon(
                          Icons.radio,
                          color: theme.colorScheme.onPrimaryContainer,
                        )
                      : ClipOval(
                          child: Image.network(
                            favicon,
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                            cacheWidth: 200,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.radio,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _summary(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => state.playRadioStation(station),
                    icon: const Icon(Icons.play_arrow),
                    label: Text(strings.playAll),
                  ),
                ),
              ],
            ),
          ),
          if (station.tagList.isNotEmpty) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final tag in station.tagList) Chip(label: Text(tag)),
                ],
              ),
            ),
          ],
          if (station.homepage != null && station.homepage!.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(station.homepage!),
              subtitle: Text(strings.homepage),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                tooltip: strings.copy,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: station.homepage!));
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(strings.copied)));
                },
              ),
            ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              strings.nearbyStations,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (nearby.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text(strings.noResults)),
            )
          else
            for (final item in nearby)
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.radio)),
                title: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  <String?>[item.country, item.codec]
                      .where((value) => value != null && value.isNotEmpty)
                      .join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.play_arrow),
                onTap: () => state.playRadioStation(item),
              ),
        ],
      ),
    );
  }
}
