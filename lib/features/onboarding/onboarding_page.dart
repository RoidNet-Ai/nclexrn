import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';

/// Three simple steps, one per page. The paywall is shown once after
/// onboarding (never during it, never to a subscriber).
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  Future<void> _finish() async {
    final firstRun = ref.read(firstRunProvider.notifier);
    firstRun.markOnboarded();
    // Wait briefly for the entitlement check so a subscriber never sees
    // the post-onboarding paywall; fail-closed after the timeout.
    try {
      await ref
          .read(billingProvider.notifier)
          .ensureReady()
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
    if (!mounted) return;
    final billing = ref.read(billingProvider);
    if (!billing.pro && !ref.read(firstRunProvider).paywallShown) {
      firstRun.markPaywallShown();
      context.go('/paywall');
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final pages = [
      (Icons.favorite, l.onboarding1Title, l.onboarding1Body),
      (Icons.replay_circle_filled, l.onboarding2Title, l.onboarding2Body),
      (Icons.lock_open, l.onboarding3Title, l.onboarding3Body),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(onPressed: _finish, child: Text(l.skip)),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (v) => setState(() => _page = v),
                itemBuilder: (context, idx) {
                  final (icon, title, body) = pages[idx];
                  return Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 56,
                          backgroundColor: scheme.primaryContainer,
                          child: Icon(icon, size: 56, color: scheme.primary),
                        ),
                        const SizedBox(height: 24),
                        EcgLine(color: scheme.primary),
                        const SizedBox(height: 24),
                        Text(title,
                            style:
                                Theme.of(context).textTheme.headlineSmall,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        Text(body,
                            style: Theme.of(context).textTheme.bodyLarge,
                            textAlign: TextAlign.center),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var idx = 0; idx < pages.length; idx++)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _page == idx ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _page == idx
                          ? scheme.primary
                          : scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: FilledButton(
                onPressed: () {
                  if (_page < pages.length - 1) {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  } else {
                    _finish();
                  }
                },
                child: Text(
                    _page < pages.length - 1 ? l.continueButton : l.startNow),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
