import 'package:kltheguide/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/basket_checkout_page.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/features/ebook/ebook_basket_view_model.dart';
import 'package:kltheguide/features/ebook/widgets/ebook_common.dart';
import 'package:kltheguide/services/book_basket_service.dart';
import 'package:provider/provider.dart';

/// The print basket (design 29): quantity steppers, line totals, subtotal,
/// and Checkout into the existing checkout (receipt upload, region price).
/// Pops with the order message after a successful checkout.
class EbookBasketPage extends StatelessWidget {
  const EbookBasketPage({super.key});

  Future<void> _checkout(BuildContext context) async {
    final vm = context.read<EbookBasketViewModel>();
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/merchandise/checkout'),
        builder: (_) => BasketCheckoutPage(items: vm.items),
      ),
    );
    if (message == null || !context.mounted) return;
    await vm.clear();
    if (context.mounted) Navigator.of(context).pop(message);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final vm = context.watch<EbookBasketViewModel>();
    final count = vm.itemCount;

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page, vertical: AppSpacing.md),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                      color: c.outlineVariant.withValues(alpha: 0.4)),
                ),
              ),
              child: Row(
                children: [
                  _RoundIconButton(
                    icon: Icons.arrow_back,
                    tooltip: context.l10n.placeBack,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(context.l10n.basketTitle,
                            style: text.headlineMedium
                                ?.copyWith(color: c.onSurface)),
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: c.brightness == Brightness.dark
                          ? c.surfaceContainer
                          : c.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      context.l10n.basketItems(count),
                      style: AppTextStyles.monoMedium
                          .copyWith(color: c.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: !vm.isLoaded
                  ? Center(child: CircularProgressIndicator(color: c.primary))
                  : vm.items.isEmpty
                      ? const _EmptyBasket()
                      : ListView(
                          padding: const EdgeInsets.all(AppSpacing.page),
                          children: [
                            EbookNoteStrip(
                              icon: Icons.local_shipping_outlined,
                              text: context.l10n.basketDelivery,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            for (final item in vm.items) ...[
                              _BasketLine(key: ValueKey(item.id), item: item),
                              const SizedBox(height: AppSpacing.md),
                            ],
                          ],
                        ),
            ),
            if (vm.isLoaded && vm.items.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: ebookCardColor(context),
                  border: Border(
                    top: BorderSide(
                        color: c.outlineVariant.withValues(alpha: 0.4)),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(context.l10n.basketSubtotal,
                            style: text.bodyLarge
                                ?.copyWith(color: c.onSurfaceVariant)),
                        Text(
                          formatRm(vm.subtotal),
                          style: AppTextStyles.monoMedium.copyWith(
                            fontSize: text.titleLarge?.fontSize,
                            height: 24 / 18,
                            color: c.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      onPressed: () => _checkout(context),
                      style: orangePillStyle(minHeight: 48),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(child: Text(context.l10n.basketCheckout)),
                          SizedBox(width: AppSpacing.sm),
                          Icon(Icons.arrow_forward, size: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BasketLine extends StatelessWidget {
  const _BasketLine({super.key, required this.item});

  final BasketItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final vm = context.read<EbookBasketViewModel>();
    final atStock = item.quantity >= item.stockQuantity;
    final mono = AppTextStyles.monoMedium;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ebookCardColor(context),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: context.cardShadow,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: EbookCover(
              url: item.imageUrl,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(color: c.onSurface)),
                const SizedBox(height: 2),
                Text(formatRm(item.unitPrice),
                    style: mono.copyWith(color: c.secondary)),
                const SizedBox(height: AppSpacing.sm),
                // The line total goes below when it doesn't fit beside.
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: c.brightness == Brightness.dark
                              ? c.surfaceContainer
                              : c.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _StepButton(
                              icon: item.quantity == 1
                                  ? Icons.delete_outline
                                  : Icons.remove,
                              tooltip: item.quantity == 1
                                  ? context.l10n.basketRemoveTitle(item.title)
                                  : context.l10n.quantityDecrease,
                              onPressed: () => vm.decrement(item),
                            ),
                            ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 28),
                              child: Semantics(
                                label: context.l10n.quantityValue(item.quantity),
                                excludeSemantics: true,
                                child: Text('${item.quantity}',
                                    textAlign: TextAlign.center,
                                    style: mono.copyWith(color: c.onSurface)),
                              ),
                            ),
                            _StepButton(
                              icon: Icons.add,
                              tooltip: atStock
                                  ? context.l10n.quantityNoMore
                                  : context.l10n.quantityIncrease,
                              onPressed: atStock ? null : () => vm.increment(item),
                            ),
                          ],
                        ),
                      ),
                      Text(formatRm(vm.lineTotal(item)),
                          style: mono.copyWith(color: c.onSurface)),
                    ],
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

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: 18),
        color: context.tokenColors.onSurface,
        constraints: const BoxConstraints.tightFor(
            width: AppSpacing.minTouch, height: AppSpacing.minTouch),
        padding: EdgeInsets.zero,
      );
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: 20),
        color: context.tokenColors.onSurface,
        style: IconButton.styleFrom(
          backgroundColor: ebookCardColor(context),
          fixedSize: const Size.square(AppSpacing.minTouch),
        ),
      );
}

class _EmptyBasket extends StatelessWidget {
  const _EmptyBasket();

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_basket_outlined,
                size: 56, color: c.onSurfaceVariant),
            const SizedBox(height: AppSpacing.md),
            Text(context.l10n.basketEmpty,
                style: AppTextStyles.textTheme.bodyLarge
                    ?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).maybePop(),
              style: navyPillStyle(),
              icon: const Icon(Icons.menu_book_outlined, size: 18),
              label: Text(context.l10n.basketBrowse),
            ),
          ],
        ),
      ),
    );
  }
}
