import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';

/// One product as a Teacher-style card: white with a very light
/// pastel tint, large rounded corners, a colored icon in a
/// colored rounded square, a bold black name, grey details, and
/// the stock count on the right with a low-stock warning.
/// Tapping the card opens the detail screen; the pencil button
/// on the right opens the edit screen instead — it sits outside
/// the InkWell, so its tap never also opens the detail.
class ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  const ProductTile({
    super.key,
    required this.product,
    this.onTap,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.pastel(AppTheme.primary),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: [AppTheme.softShadow],
      ),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(AppTheme.cardRadius),
                ),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.all(10),
                        child: const Icon(
                          Icons.medication,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${product.category} • ${product.unit}\n'
                              'Cost Rs ${product.costPrice.toStringAsFixed(0)} • '
                              'Sell Rs ${product.sellPrice.toStringAsFixed(0)}',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${product.stockQuantity} in stock',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: product.isLowStock
                                  ? AppTheme.danger
                                  : AppTheme.ink,
                            ),
                          ),
                          if (product.isLowStock)
                            const Text(
                              'Low stock',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.danger,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right,
                        color: AppTheme.muted,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // The pencil only shows when an edit action is given —
          // staff see no edit button at all, and the Stock list
          // (which passes none) shows a plain tile.
          if (onEdit != null) ...[
            IconButton(
              onPressed: onEdit,
              tooltip: 'Edit product',
              icon: const Icon(
                Icons.edit_outlined,
                color: AppTheme.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}
