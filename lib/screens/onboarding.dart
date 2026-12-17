import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../ui/ni_tokens.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    required this.strings,
    required this.onDone,
    this.reduceMotion = false,
    this.onRequestAccess,
    super.key,
  });

  final AppStrings strings;
  final VoidCallback onDone;
  final bool reduceMotion;

  /// Shown on the last page when the platform needs a media permission.
  final VoidCallback? onRequestAccess;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _controller = PageController();
  int _page = 0;

  // Slow breathing gradient behind the pages. Ambient only.
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reduceMotion) {
      _ambient.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ambient.dispose();
    _controller.dispose();
    super.dispose();
  }

  Widget _backdrop(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _ambient,
      builder: (context, child) {
        final t = _ambient.value;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + 0.6 * t, -1),
              end: Alignment(1, 1 - 0.5 * t),
              colors: [
                scheme.primary.withValues(alpha: 0.35),
                scheme.surface,
                scheme.tertiary.withValues(alpha: 0.25),
              ],
            ),
          ),
        );
      },
    );
  }

  void _next() {
    if (_page < 2) {
      _controller.nextPage(
        duration: NiMotion.of(widget.reduceMotion, NiMotion.page),
        curve: NiMotion.emphasized,
      );
    } else {
      widget.onDone();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final theme = Theme.of(context);
    final pages = <(IconData, String, String)>[
      (Icons.library_music, strings.onboardingTitle1, strings.onboardingDesc1),
      (Icons.headphones, strings.onboardingTitle2, strings.onboardingDesc2),
      (
        Icons.notifications_none,
        strings.onboardingTitle3,
        strings.onboardingDesc3,
      ),
    ];
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(child: _backdrop(context)),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    onPressed: widget.onDone,
                    child: Text(strings.skip),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    onPageChanged: (index) => setState(() => _page = index),
                    itemCount: pages.length,
                    itemBuilder: (context, index) {
                      final page = pages[index];
                      return Padding(
                        padding: const EdgeInsets.all(NiSpace.xxl),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (index == 0)
                              Image.asset(
                                'assets/niusic-mark.png',
                                width: 96,
                                height: 96,
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(
                                      page.$1,
                                      size: 96,
                                      color: theme.colorScheme.primary,
                                    ),
                              )
                            else
                              Icon(
                                page.$1,
                                size: 96,
                                color: theme.colorScheme.primary,
                              ),
                            const SizedBox(height: NiSpace.xxl),
                            Text(
                              page.$2,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: NiSpace.md),
                            Text(
                              page.$3,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      AnimatedContainer(
                        duration: NiMotion.micro,
                        margin: const EdgeInsets.symmetric(
                          horizontal: NiSpace.xs,
                        ),
                        width: _page == i ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _page == i
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant.withValues(
                                  alpha: 0.3,
                                ),
                          borderRadius: BorderRadius.circular(NiRadius.sm),
                        ),
                      ),
                  ],
                ),
                if (_page == 2 && widget.onRequestAccess != null)
                  TextButton.icon(
                    onPressed: widget.onRequestAccess,
                    icon: const Icon(Icons.library_music),
                    label: Text(strings.onboardingAccess),
                  ),
                Padding(
                  padding: const EdgeInsets.all(NiSpace.xxl),
                  child: FilledButton(
                    onPressed: _next,
                    child: Text(
                      _page == 2 ? strings.getStarted : strings.onboardingNext,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
