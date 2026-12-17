import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/billing/store.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';

/// Paywall. Closing the first paywall immediately shows the discount offer
/// with real discount products; closing that goes home. Prices always come
/// from the store, never from constants.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.discount = false});
  final bool discount;
  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  String? _selectedKind;

  void _close() {
    if (!widget.discount) {
      context.pushReplacement('/paywall?discount=1');
    } else {
      context.go('/');
    }
  }

  String _planName(AppLocalizations l, String kind) => switch (kind) {
        BillingConfig.weekly => l.planWeekly,
        BillingConfig.monthly => l.planMonthly,
        BillingConfig.yearly => l.planYearly,
        BillingConfig.lifetime => l.planLifetime,
        BillingConfig.discountYearly => l.planYearlyDiscount,
        _ => l.planLifetimeDiscount,
      };

  String _planNote(AppLocalizations l, String kind) => switch (kind) {
        BillingConfig.weekly => l.renewsWeekly,
        BillingConfig.monthly => l.renewsMonthly,
        BillingConfig.yearly || BillingConfig.discountYearly => l.renewsYearly,
        _ => l.lifetimeNote,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final billing = ref.watch(billingProvider);
    final scheme = Theme.of(context).colorScheme;
    final plans = widget.discount
        ? (billing.welcome?.plans ?? const <StorePlan>[])
        : (billing.current?.plans ?? const <StorePlan>[]);
    final order = widget.discount
        ? BillingConfig.discountKinds
        : const [
            BillingConfig.weekly,
            BillingConfig.monthly,
            BillingConfig.yearly,
            BillingConfig.lifetime,
          ];
    final sorted = [
      for (final k in order)
        ...plans.where((p) => p.kind == k),
    ];
    _selectedKind ??= sorted.any((p) => p.kind == BillingConfig.yearly)
        ? BillingConfig.yearly
        : sorted.firstOrNull?.kind;
    final selected =
        sorted.where((p) => p.kind == _selectedKind).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _close,
        ),
        title: Text(widget.discount ? l.discountTitle : l.paywallTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(child: ClinicalBadge(size: 118)),
          const SizedBox(height: 14),
          EcgLine(color: scheme.secondary),
          const SizedBox(height: 12),
          Text(
            widget.discount ? l.discountTitle : l.paywallTitle,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            widget.discount ? l.discountBody : l.paywallBody,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          if (billing.pro)
            Card(
              color: scheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l.proActive,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
            )
          else if (!billing.ready || billing.loading && sorted.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 12),
                Text(l.plansLoading),
              ]),
            )
          else if (sorted.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l.plansUnavailable),
              ),
            )
          else
            for (final plan in sorted) ...[
              Card(
                color: plan.kind == _selectedKind
                    ? (widget.discount
                        ? scheme.secondaryContainer
                        : scheme.primaryContainer)
                    : null,
                child: ListTile(
                  minTileHeight: 72,
                  leading: Icon(
                    plan.kind == _selectedKind
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Row(children: [
                    Flexible(child: Text(_planName(l, plan.kind))),
                    if (plan.kind == BillingConfig.yearly) ...[
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(l.bestValue),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ]),
                  subtitle: Text(_planNote(l, plan.kind)),
                  trailing: Text(
                    plan.priceString,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  onTap: () => setState(() => _selectedKind = plan.kind),
                ),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 8),
          if (!billing.pro)
            FilledButton(
              onPressed: selected == null || billing.loading
                  ? null
                  : () async {
                      final ok = await ref
                          .read(billingProvider.notifier)
                          .buy(selected);
                      if (!context.mounted) return;
                      if (ok) {
                        context.go('/');
                      } else if (ref.read(billingProvider).error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l.purchaseFailed)));
                      }
                    },
              child: Text(l.buyNow),
            ),
          TextButton(
            onPressed: billing.loading
                ? null
                : () async {
                    final ok =
                        await ref.read(billingProvider.notifier).restore();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(ok ? l.restoreDone : l.restoreNone)));
                    if (ok) context.go('/');
                  },
            child: Text(l.restore),
          ),
          const SizedBox(height: 8),
          Text(l.legalSub, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(l.termsPrivacy, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
