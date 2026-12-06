import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'invoice.dart';
import 'product.dart';
import 'profile.dart';

/// One row in the notifications panel.
enum AppNotificationKind { lowStock, pendingPayment, pendingApproval }

/// A notification built from live app data. `product` is set for
/// low-stock rows, `invoice` for pending-payment rows; tapping a
/// row opens the thing it points at.
class AppNotification {
  final AppNotificationKind kind;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Product? product;
  final Invoice? invoice;

  const AppNotification({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    this.product,
    this.invoice,
  });
}

String _capitalize(String value) =>
    value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);

/// Build the notification list from live data. Pure function, so
/// it is easy to test: low-stock products first, then invoices
/// awaiting payment, then signups waiting for approval — the last
/// group only for the admin, everyone else never sees it.
List<AppNotification> buildNotifications({
  required List<Product> lowStockProducts,
  required List<Invoice> pendingInvoices,
  required Map<String, String> shopNames,
  required List<Profile> pendingUsers,
  required bool isAdmin,
}) {
  final items = <AppNotification>[];
  for (final p in lowStockProducts) {
    items.add(
      AppNotification(
        kind: AppNotificationKind.lowStock,
        title: '${p.name} is low on stock',
        subtitle: '${p.stockQuantity} left, minimum ${p.minStock}',
        icon: Icons.warning_amber_rounded,
        accent: AppTheme.amber,
        product: p,
      ),
    );
  }
  for (final invoice in pendingInvoices) {
    final shop = shopNames[invoice.shopId] ?? 'Shop';
    items.add(
      AppNotification(
        kind: AppNotificationKind.pendingPayment,
        title: 'Invoice ${invoice.invoiceNumber} to $shop',
        subtitle: 'Rs ${invoice.total.toStringAsFixed(0)} pending',
        icon: Icons.receipt_long,
        accent: AppTheme.cardTeal,
        invoice: invoice,
      ),
    );
  }
  if (isAdmin) {
    for (final user in pendingUsers) {
      items.add(
        AppNotification(
          kind: AppNotificationKind.pendingApproval,
          title:
              'New signup waiting: ${user.name.isEmpty ? user.email : user.name}',
          subtitle: '${_capitalize(user.role)} — waiting for approval',
          icon: Icons.how_to_reg,
          accent: AppTheme.cardPurple,
        ),
      );
    }
  }
  return items;
}
