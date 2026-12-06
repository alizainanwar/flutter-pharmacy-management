import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/admin_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../controllers/nav_controller.dart';
import '../controllers/shop_controller.dart';
import '../controllers/transfer_controller.dart';
import '../models/app_notification.dart';
import '../screens/invoice_detail_screen.dart';
import '../screens/product_detail_screen.dart';
import '../theme/app_theme.dart';

/// Open the notifications panel: a popup at the top right on
/// desktop, a bottom sheet on phones. Lists live alerts — low
/// stock, invoices awaiting payment, and (admin only) signups
/// waiting for approval.
Future<void> showNotificationsPanel(BuildContext context) {
  final width = MediaQuery.of(context).size.width;
  if (width >= 700) {
    return showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        alignment: Alignment.topRight,
        insetPadding: const EdgeInsets.only(
          top: 76,
          right: 16,
          left: 16,
          bottom: 16,
        ),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        ),
        child: const SizedBox(
          width: 380,
          height: 480,
          child: NotificationsPanel(),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTheme.cardRadius),
      ),
    ),
    isScrollControlled: true,
    builder: (context) => SizedBox(
      height: MediaQuery.of(context).size.height * 0.65,
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Expanded(child: NotificationsPanel()),
        ],
      ),
    ),
  );
}

/// The notifications list itself: a header with the count, then
/// one tappable row per alert, or a friendly empty state when
/// there is nothing to show.
class NotificationsPanel extends StatelessWidget {
  const NotificationsPanel({super.key});

  void _open(AppNotification item) {
    final nav = Get.find<NavController>();
    switch (item.kind) {
      case AppNotificationKind.lowStock:
        Get.back();
        if (item.product != null) {
          Get.to(() => ProductDetailScreen(product: item.product!));
        }
      case AppNotificationKind.pendingPayment:
        Get.back();
        if (item.invoice != null) {
          Get.to(() => InvoiceDetailScreen(invoice: item.invoice!));
        }
      case AppNotificationKind.pendingApproval:
        Get.back();
        nav.select(NavController.approvalsIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inventory = Get.find<InventoryController>();
    final transfer = Get.find<TransferController>();
    final shops = Get.find<ShopController>();
    final admin = Get.find<AdminController>();
    final auth = Get.find<AuthController>();
    return Obx(() {
      // Read the observables first, then pass plain values down.
      final items = buildNotifications(
        lowStockProducts: inventory.lowStockProducts,
        pendingInvoices: transfer.pendingInvoices,
        shopNames: {
          for (final s in shops.shops.toList()) s.id: s.name,
        },
        pendingUsers: admin.pendingUsers.toList(),
        isAdmin: auth.isAdmin,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 10, 12),
            child: Row(
              children: [
                const Text(
                  'Notifications',
                  style: TextStyle(
                    color: AppTheme.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(width: 8),
                if (items.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.pastel(AppTheme.primary),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${items.length}',
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  color: AppTheme.muted,
                  tooltip: 'Close',
                  onPressed: () => Get.back(),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.border),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.pastel(AppTheme.cardGreen),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle_outline,
                            color: AppTheme.cardGreen,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'All caught up',
                          style: TextStyle(
                            color: AppTheme.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'No notifications right now.',
                          style: TextStyle(
                            color: AppTheme.muted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1, color: AppTheme.border),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return InkWell(
                        onTap: () => _open(item),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: AppTheme.pastel(item.accent),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: item.accent,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: const TextStyle(
                                        color: AppTheme.ink,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.subtitle,
                                      style: const TextStyle(
                                        color: AppTheme.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: AppTheme.muted,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    });
  }
}
