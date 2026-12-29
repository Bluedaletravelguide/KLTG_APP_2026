import 'package:flutter/material.dart';
import 'package:kltheguide/core/theme/app_spacing.dart';
import 'package:kltheguide/core/theme/app_text_styles.dart';
import 'package:kltheguide/core/theme/app_theme.dart';
import 'package:kltheguide/data/models/reward.dart';
import 'package:kltheguide/features/home/widgets/home_common.dart';
import 'package:kltheguide/features/rewards/reward_format.dart';
import 'package:kltheguide/features/rewards/widgets/reward_common.dart';
import 'package:kltheguide/l10n/category_names.dart';
import 'package:kltheguide/l10n/l10n.dart';

/// A voucher: the partner, what it gives, how to use it and until when
/// the PARTNER takes it (not to be mixed up with the office's deadline).
class VoucherCard extends StatelessWidget {
  const VoucherCard({super.key, required this.voucher, this.stamp});

  final RewardVoucher voucher;

  /// Under the title: the ticket's "RESERVED" stamp.
  final Widget? stamp;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = context.tokenColors;
    final extra = context.tokenExtraColors;
    final text = AppTextStyles.textTheme;
    final validUntil = voucher.partnerValidUntil;
    return HomeCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PartnerLogo(url: voucher.partnerLogo, size: 48),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(voucher.partnerName,
                        style: text.labelMedium
                            ?.copyWith(color: c.onSurfaceVariant)),
                    if (voucher.category != null)
                      Text(categoryName(s, voucher.category!),
                          style:
                              text.labelMedium?.copyWith(color: c.secondary)),
                  ],
                ),
              ),
              if (voucher.value != null) ...[
                const SizedBox(width: AppSpacing.sm),
                HomeChip(
                  label: voucher.value!,
                  background: extra.accent,
                  foreground: extra.onAccent,
                  mono: true,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(voucher.title,
              style: text.headlineMedium?.copyWith(color: c.onSurface)),
          if (stamp != null)
            Align(alignment: AlignmentDirectional.centerEnd, child: stamp),
          if (voucher.howToUse != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(s.rewardsHowToUse,
                style: text.labelLarge?.copyWith(color: c.onSurface)),
            const SizedBox(height: AppSpacing.xs),
            Text(voucher.howToUse!,
                style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
          ],
          if (validUntil != null) ...[
            const SizedBox(height: AppSpacing.md),
            Divider(height: 1, color: c.outlineVariant.withValues(alpha: 0.4)),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.storefront_outlined,
                    size: 18, color: c.onSurfaceVariant),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                      s.rewardsPartnerUntil(rewardDate(context, validUntil)),
                      style: text.labelLarge?.copyWith(color: c.onSurface)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
