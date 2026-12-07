import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'lucky_image.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onToggleLike,
    this.isLiked,
    this.width,
  });

  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback? onToggleLike;
  final bool? isLiked;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final liked = isLiked ?? product.likes;
    final hasDiscount =
        product.discountRate > 0 && product.discountPrice < product.price;
    final theme = Theme.of(context);

    final content = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: LuckyImage(
                  fileName: product.thumbnail,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              if (onToggleLike != null)
                Positioned(
                  right: 6,
                  bottom: 6,
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.35),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: onToggleLike,
                      customBorder: const CircleBorder(),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          liked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 18,
                          color: liked ? AppColors.heart : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (product.isNewBadge || product.isBestBadge || product.isEventBadge)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  if (product.isBestBadge)
                    const _BadgeChip(
                      label: 'BEST',
                      bg: AppColors.badgeBestBg,
                      fg: AppColors.badgeBestFg,
                    ),
                  if (product.isNewBadge)
                    const _BadgeChip(
                      label: 'NEW',
                      bg: AppColors.badgeNewBg,
                      fg: AppColors.badgeNewFg,
                    ),
                  if (product.isEventBadge)
                    const _BadgeChip(
                      label: 'EVENT',
                      bg: AppColors.badgeEventBg,
                      fg: AppColors.badgeEventFg,
                    ),
                ],
              ),
            ),
          if (product.shopName.isNotEmpty)
            Text(
              product.shopName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              if (hasDiscount) ...[
                Text(
                  '${product.discountRate}%',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.badgeBestFg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  formatPrice(product.effectivePrice),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (hasDiscount)
            Text(
              formatPrice(product.price),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          if (product.reviewCount > 0) ...[
            const SizedBox(height: 3),
            Row(
              children: [
                const Icon(Icons.star_rounded, size: 14, color: AppColors.star),
                const SizedBox(width: 2),
                Text(
                  '${product.reviewAverage.toStringAsFixed(1)} (${product.reviewCount})',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: content);
    }
    return content;
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          height: 1.1,
        ),
      ),
    );
  }
}
