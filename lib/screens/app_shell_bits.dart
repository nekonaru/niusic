part of 'screens.dart';

/// Consistent empty state for lists and tabs: icon, title, optional message
/// and action.
class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(NiSpace.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
            ),
            const SizedBox(height: NiSpace.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: NiSpace.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: NiSpace.xl),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class _ImmersiveController extends StatefulWidget {
  const _ImmersiveController({required this.enabled});

  final bool enabled;

  @override
  State<_ImmersiveController> createState() => _ImmersiveControllerState();
}

class _ImmersiveControllerState extends State<_ImmersiveController> {
  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  @override
  void didUpdateWidget(_ImmersiveController oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled && !widget.enabled) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _FocusGate extends StatefulWidget {
  const _FocusGate({
    required this.enabled,
    required this.strings,
    required this.child,
  });

  final bool enabled;
  final AppStrings strings;
  final Widget child;

  @override
  State<_FocusGate> createState() => _FocusGateState();
}

class _FocusGateState extends State<_FocusGate> {
  bool _revealed = false;

  @override
  void didUpdateWidget(_FocusGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled && !widget.enabled) {
      _revealed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _revealed) {
      return GestureDetector(
        onTap: () {
          if (widget.enabled && _revealed) {
            setState(() => _revealed = false);
          }
        },
        child: widget.child,
      );
    }
    return GestureDetector(
      onTap: () => setState(() => _revealed = true),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Text(
          widget.strings.focusHint,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _AlbumArtImage extends StatelessWidget {
  const _AlbumArtImage({
    required this.state,
    required this.albumId,
    required this.size,
  });

  final AppState state;
  final int albumId;
  final double size;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: state.albumArtPathCached(albumId),
      builder: (context, snap) {
        final path = snap.data;
        if (path == null || path.isEmpty) {
          return SizedBox(
            width: size,
            height: size,
            child: Icon(Icons.album, size: size * 0.5),
          );
        }
        return Image.file(
          File(path),
          width: size,
          height: size,
          fit: BoxFit.cover,
          // Album art can be 1000 px or more. Decode only what is shown.
          cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
          errorBuilder: (context, error, stackTrace) =>
              Icon(Icons.album, size: size * 0.5),
        );
      },
    );
  }
}

/// Three animated bars marking the track that is playing. Stays static when
/// motion is reduced.
class _PlayingBars extends StatefulWidget {
  const _PlayingBars({this.size = 20, this.animate = true});

  final double size;
  final bool animate;

  @override
  State<_PlayingBars> createState() => _PlayingBarsState();
}

class _PlayingBarsState extends State<_PlayingBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(_PlayingBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value * 2 * pi;
          final heights = <double>[
            0.45 + 0.35 * sin(t).abs(),
            0.75 + 0.25 * sin(t + 1.6).abs(),
            0.35 + 0.40 * sin(t + 3.1).abs(),
          ];
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final height in heights)
                Container(
                  width: widget.size / 5,
                  height: widget.size * height,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Sliding highlight over placeholder shapes. Static when motion is reduced.
class _Shimmer extends StatefulWidget {
  const _Shimmer({required this.child, this.animate = true});

  final Widget child;
  final bool animate;

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate) {
      return widget.child;
    }
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHighest;
    final highlight = Color.alphaBlend(
      scheme.onSurface.withValues(alpha: 0.08),
      base,
    );
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            colors: <Color>[base, highlight, base],
            stops: const <double>[0.35, 0.5, 0.65],
            transform: _SlideGradient(_controller.value),
          ).createShader(bounds),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.progress);

  final double progress;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    // Sweep the highlight band from the left edge to the right edge.
    return Matrix4.translationValues(bounds.width * (progress * 2 - 1), 0, 0);
  }
}

/// Placeholder rows shown while online search results load.
class _SearchSkeleton extends StatelessWidget {
  const _SearchSkeleton({this.animate = true});

  final bool animate;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget box(double? width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(4),
      ),
    );
    return _Shimmer(
      animate: animate,
      child: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          for (var i = 0; i < 6; i++)
            Card(
              clipBehavior: Clip.antiAlias,
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Container(
                      width: 80,
                      height: 56,
                      decoration: BoxDecoration(
                        color: base,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          box(null, 12),
                          const SizedBox(height: 8),
                          box(140, 10),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
