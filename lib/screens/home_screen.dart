import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import 'products_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final inventory = Get.find<InventoryController>();
    final supabase = Get.find<SupabaseService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pharmacy Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => auth.signOut(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: inventory.refreshAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Dashboard',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.ink,
                      ),
                    ),
                  ),
                  Obx(
                    () => Chip(
                      label: Text(auth.displayRole.toUpperCase()),
                      backgroundColor: AppTheme.tealSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Obx(
                () {
                  final name = auth.displayName.value;
                  final role = auth.displayRole;
                  final text = name == null || name.isEmpty
                      ? 'Logged in as $role'
                      : 'Hello, $name • $role';
                  return Text(
                    text,
                    style: const TextStyle(color: AppTheme.muted),
                  );
                },
              ),
              const SizedBox(height: 16),
              if (!supabase.isReady)
                Card(
                  elevation: 0,
                  color: const Color(0xFFFFF7ED),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFFFDBA74)),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: AppTheme.amber),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Supabase keys are not added yet. Add the project URL and anon key in lib/config/supabase_config.dart to load live data.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (!supabase.isReady) const SizedBox(height: 16),
              Obx(
                () => GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.35,
                  children: [
                    StatCard(
                      title: 'Total Products',
                      value: '${inventory.totalProducts}',
                      icon: Icons.medication,
                    ),
                    StatCard(
                      title: 'Low Stock',
                      value: '${inventory.lowStockCount}',
                      icon: Icons.warning_amber_rounded,
                      accent: AppTheme.amber,
                    ),
                    StatCard(
                      title: "Today's Movements",
                      value: '${inventory.todaysMovements}',
                      icon: Icons.swap_horiz,
                      accent: AppTheme.tealLight,
                    ),
                    Card(
                      elevation: 0,
                      color: AppTheme.teal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => Get.to(() => const ProductsScreen()),
                        child: const Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                'All Products',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'View stock list →',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
