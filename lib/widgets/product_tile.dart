import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';

class ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductTile({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
          child: const Icon(Icons.medication, color: AppTheme.primary),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${product.category} • ${product.unit}\n'
          'Cost Rs ${product.costPrice.toStringAsFixed(0)} • '
          'Sell Rs ${product.sellPrice.toStringAsFixed(0)}',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${product.stockQuantity} in stock',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: product.isLowStock ? AppTheme.danger : AppTheme.ink,
              ),
            ),
            if (product.isLowStock)
              const Text(
                'Low stock',
                style: TextStyle(fontSize: 12, color: AppTheme.danger),
              ),
          ],
        ),
      ),
    );
  }
}
