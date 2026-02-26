import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/product_controller.dart';
import '../model/product_model.dart';
import 'settings_sheet.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl   = Get.find<ProductController>();
    final scheme = Theme.of(context).colorScheme;
    final appBarBg = Theme.of(context).appBarTheme.backgroundColor
        ?? const Color(0xFF1A237E);

    return Scaffold(
      appBar: AppBar(
        title: Text('inventory'.tr,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Get.back(),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF1E2130)
                : Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            onSelected: (value) {
              if (value == 'settings') showSettingsSheet(context);
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'settings',
                child: Row(children: [
                  const Icon(Icons.settings_outlined, size: 20),
                  const SizedBox(width: 12),
                  Text('settings'.tr),
                ]),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Obx(() {
            final totalUnits = ctrl.products.fold(0, (s, p) => s + p.stock);
            final lowStock   = ctrl.products.where((p) => p.stock <= 5).length;
            return Container(
              color: appBarBg,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Row(
                children: [
                  _StatChip(
                      icon: Icons.medication_rounded,
                      label: 'products_label'.tr,
                      value: '${ctrl.products.length}'),
                  const SizedBox(width: 10),
                  _StatChip(
                      icon: Icons.inventory_2_outlined,
                      label: 'units_label'.tr,
                      value: '$totalUnits'),
                  const SizedBox(width: 10),
                  _StatChip(
                      icon: Icons.warning_amber_rounded,
                      label: 'low_stock_label'.tr,
                      value: '$lowStock',
                      isAlert: lowStock > 0),
                ],
              ),
            );
          }),
          Expanded(
            child: Obx(() => ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: ctrl.products.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) =>
                  _InventoryCard(product: ctrl.products[i]),
            )),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    this.isAlert = false,
  });
  final IconData icon;
  final String label;
  final String value;
  final bool isAlert;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: isAlert
            ? Colors.red.shade700.withOpacity(0.9)
            : Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800)),
                Text(label,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _InventoryCard extends StatelessWidget {
  const _InventoryCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final scheme     = Theme.of(context).colorScheme;
    final isDark     = Theme.of(context).brightness == Brightness.dark;
    final isLow      = product.stock <= 5;
    final stockColor = isLow ? Colors.red.shade500 : Colors.green.shade600;
    final imgBg      = isDark ? const Color(0xFF252840) : const Color(0xFFE8EAF6);
    final tagBg      = isDark ? const Color(0xFF2A2F4A) : const Color(0xFFE8EAF6);
    final stockBg    = isLow
        ? (isDark ? Colors.red.shade900.withOpacity(0.4) : Colors.red.shade50)
        : (isDark ? Colors.green.shade900.withOpacity(0.4) : Colors.green.shade50);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 60, height: 60, color: imgBg,
                child: product.imageUrl != null
                    ? Image.network(product.imageUrl!, fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                        Icons.medication_rounded,
                        color: scheme.primary.withOpacity(0.4), size: 30))
                    : Icon(Icons.medication_rounded,
                    color: scheme.primary.withOpacity(0.4), size: 30),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: tagBg,
                            borderRadius: BorderRadius.circular(4)),
                        child: Text(product.category,
                            style: TextStyle(
                                fontSize: 10, color: scheme.primary)),
                      ),
                      const SizedBox(width: 6),
                      Text('\$${product.price.toStringAsFixed(0)}',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: scheme.primary)),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: stockBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: stockColor.withOpacity(0.4)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${product.stock}',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: stockColor)),
                      Text('units_short'.tr,
                          style:
                          TextStyle(fontSize: 9, color: stockColor)),
                    ],
                  ),
                ),
                if (isLow) ...[
                  const SizedBox(height: 4),
                  Icon(Icons.warning_amber_rounded,
                      size: 14, color: Colors.red.shade500),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
