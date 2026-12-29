import 'package:kltheguide/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_text_theme.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/features/auth/auth_flow.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/features/ebook/ebook_library_view_model.dart';
import 'package:kltheguide/features/ebook/ebook_navigation.dart';
import 'package:kltheguide/features/ebook/widgets/ebook_common.dart';
import 'package:kltheguide/features/ebook/widgets/ebook_states.dart';
import 'package:kltheguide/features/shell/widgets/travel_buddy_fab.dart';
import 'package:provider/provider.dart';

/// "Read free" (design 15): guest strip, latest edition, then one cover
/// grid per category.
class ReadFreeView extends StatelessWidget {
  const ReadFreeView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EbookLibraryViewModel>();
    final isGuest = context.select<AuthViewModel, bool>((a) => a.isGuest);

    if (vm.isInitialLoading) return const EbookLoadingView();
    if (vm.hasError) return EbookErrorView(onRetry: vm.load);

    final hero = vm.latestEdition;
    final sections = vm.readSections;
    return RefreshIndicator(
      onRefresh: vm.refresh,
      child: ListView(
        // Clear of the dock and the Travel Buddy button.
        padding: EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.lg,
            AppSpacing.page,
            TravelBuddyFab.clearance + MediaQuery.paddingOf(context).bottom),
        children: [
          if (isGuest) ...[
            _GuestStrip(pages: vm.previewPages),
            const SizedBox(height: AppSpacing.xl),
          ],
          if (hero != null) ...[
            _LatestEditionCard(book: hero),
            const SizedBox(height: AppSpacing.xl),
          ],
          for (final section in sections) ...[
            _CategorySection(
                key: ValueKey(section.category.code), section: section),
            const SizedBox(height: AppSpacing.xl),
          ],
          if (hero == null && sections.isEmpty && !vm.isLoading)
            EbookEmptyView(
              message: context.l10n.ebookNoneToRead,
            ),
        ],
      ),
    );
  }
}

class _GuestStrip extends StatelessWidget {
  const _GuestStrip({required this.pages});

  final int pages;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.primaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.ebookGuestPreview(pages),
              style: text.bodyMedium?.copyWith(color: c.onPrimaryContainer),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          FilledButton(
            onPressed: () => showSignIn(context),
            style: FilledButton.styleFrom(
              backgroundColor: ebookCardColor(context),
              foregroundColor: c.brightness == Brightness.dark
                  ? c.primary
                  : BrandConfig.navy,
              minimumSize: const Size(0, AppSpacing.minTouch),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: const StadiumBorder(),
              textStyle: text.labelMedium,
              elevation: 1,
            ),
            child: Text(context.l10n.authSignIn),
          ),
        ],
      ),
    );
  }
}

class _LatestEditionCard extends StatelessWidget {
  const _LatestEditionCard({required this.book});

  final EbookItem book;

  @override
  Widget build(BuildContext context) {
    final text = AppTextStyles.textTheme;
    final cover = SizedBox(
      width: 112,
      child: EbookCover(
        url: book.image,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        semanticLabel: context.l10n.ebookCoverOf(book.title),
      ),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EbookBadge(
          label: context.l10n.ebookLatestEdition,
          background: BrandConfig.orange,
          foreground: BrandConfig.onOrange,
        ),
        const SizedBox(height: 10),
        Text(
          book.title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: text.headlineMedium
              ?.copyWith(color: BrandConfig.onNavy),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: () => openEbookReader(context, book),
          style: orangePillStyle(),
          icon: const Icon(Icons.menu_book, size: 18),
          label: Text(context.l10n.ebookReadNow),
        ),
      ],
    );
    return Semantics(
      container: true,
      label: context.l10n.ebookLatestEdition,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: BrandConfig.navy,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E1B1F5E),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: context.hasHugeText
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  cover,
                  const SizedBox(height: AppSpacing.lg),
                  details,
                ],
              )
            : Row(
                children: [
                  cover,
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(child: details),
                ],
              ),
      ),
    );
  }
}

class _CategorySection extends StatefulWidget {
  const _CategorySection({super.key, required this.section});

  final EbookSection section;

  @override
  State<_CategorySection> createState() => _CategorySectionState();
}

class _CategorySectionState extends State<_CategorySection> {
  /// Rows shown before "Show all".
  static const _collapsedRows = 2;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    final text = AppTextStyles.textTheme;
    final books = widget.section.books;

    return LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth >= 600
          ? 5
          : context.hasLargeText
              ? 2
              : 3;
      final collapsedCount = columns * _collapsedRows;
      final canCollapse = books.length > collapsedCount;
      final visible =
          _expanded || !canCollapse ? books : books.take(collapsedCount).toList();
      const gap = AppSpacing.md;
      final tileWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;
      final titleHeight = MediaQuery.textScalerOf(context).scale(16) * 2;
      final tileHeight = tileWidth * 4 / 3 +
          titleHeight +
          AppSpacing.sm * 2 +
          2; // rounding headroom

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(widget.section.category.title,
                style: AppTextStyles.sectionTitle
                    .copyWith(color: c.onSurface)),
          ),
          const SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: visible.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: gap,
              mainAxisSpacing: gap,
              mainAxisExtent: tileHeight,
            ),
            itemBuilder: (context, i) => _CoverTile(book: visible[i]),
          ),
          if (canCollapse)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, AppSpacing.minTouch),
                  foregroundColor:
                      c.brightness == Brightness.dark ? c.primary : BrandConfig.navy,
                  textStyle: text.labelLarge,
                ),
                child: Text(_expanded
                    ? context.l10n.showLess
                    : context.l10n.ebookShowAll(books.length)),
              ),
            ),
        ],
      );
    });
  }
}

class _CoverTile extends StatelessWidget {
  const _CoverTile({required this.book});

  final EbookItem book;

  @override
  Widget build(BuildContext context) {
    final c = context.tokenColors;
    return Semantics(
      button: true,
      label: context.l10n.ebookReadTitle(book.title),
      excludeSemantics: true,
      child: Material(
        color: ebookCardColor(context),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openEbookReader(context, book),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EbookCover(url: book.image),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.textTheme.labelMedium
                      ?.copyWith(color: c.onSurface),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
