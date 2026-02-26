import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/auth_controller.dart';
import '../controller/product_controller.dart';
import '../model/product_model.dart';
import '../model/cart_item_model.dart';
import 'settings_sheet.dart';

class SalesPage extends StatelessWidget {
  const SalesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth   = Get.find<AuthController>();
    final scheme = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Obx(() => Text(
            'app_title'.tr + '  ·  ' + (auth.currentUser.value ?? ''),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          )),
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1E2130)
                  : Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onSelected: (value) {
                if (value == 'inventory') Get.toNamed('/inventory');
                if (value == 'settings')  showSettingsSheet(context);
                if (value == 'logout')    Get.find<AuthController>().logout();
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'inventory',
                  child: Row(children: [
                    const Icon(Icons.inventory_2_outlined, size: 20),
                    const SizedBox(width: 12),
                    Text('inventory'.tr),
                  ]),
                ),
                PopupMenuItem(
                  value: 'settings',
                  child: Row(children: [
                    const Icon(Icons.settings_outlined, size: 20),
                    const SizedBox(width: 12),
                    Text('settings'.tr),
                  ]),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(children: [
                    Icon(Icons.logout, size: 20, color: Colors.red.shade400),
                    const SizedBox(width: 12),
                    Text('logout'.tr,
                        style: TextStyle(color: Colors.red.shade400)),
                  ]),
                ),
              ],
            ),
          ],
          bottom: TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: [
              Tab(icon: const Icon(Icons.grid_view_rounded),    text: 'tab_products'.tr),
              Tab(icon: const Icon(Icons.shopping_cart_rounded), text: 'tab_cart'.tr),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_ProductsTab(), _CartTab()],
        ),
      ),
    );
  }
}

class _ProductsTab extends StatelessWidget {
  const _ProductsTab();

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<ProductController>();
    return Obx(() => GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.72,
      ),
      itemCount: ctrl.products.length,
      itemBuilder: (_, i) => _ProductCard(product: ctrl.products[i]),
    ));
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final ctrl       = Get.find<ProductController>();
    final scheme     = Theme.of(context).colorScheme;
    final isDark     = Theme.of(context).brightness == Brightness.dark;
    final hasStock   = product.stock > 0;
    final stockColor = product.stock <= 5
        ? Colors.red.shade500
        : Colors.green.shade600;
    final imgBg = isDark ? const Color(0xFF252840) : const Color(0xFFE8EAF6);
    final tagBg = isDark ? const Color(0xFF2A2F4A) : const Color(0xFFE8EAF6);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: Container(
              color: imgBg,
              child: product.imageUrl != null
                  ? Image.network(
                product.imageUrl!,
                fit: BoxFit.contain,
                loadingBuilder: (_, child, prog) => prog == null
                    ? child
                    : const Center(
                    child: CircularProgressIndicator(strokeWidth: 2)),
                errorBuilder: (_, __, ___) => _PlaceholderIcon(),
              )
                  : _PlaceholderIcon(),
            ),
          ),
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, height: 1.3),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: tagBg, borderRadius: BorderRadius.circular(4)),
                    child: Text(product.category,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10, color: scheme.primary)),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('\$${product.price.toStringAsFixed(0)}',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: scheme.primary)),
                      Row(children: [
                        Icon(Icons.inventory_2_outlined, size: 11, color: stockColor),
                        const SizedBox(width: 2),
                        Text('${product.stock}',
                            style: TextStyle(
                                fontSize: 11, color: stockColor,
                                fontWeight: FontWeight.w600)),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity, height: 34,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        hasStock ? scheme.primary : Colors.grey.shade500,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: hasStock ? () => ctrl.addToCart(product) : null,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(hasStock
                              ? Icons.add_shopping_cart
                              : Icons.block,
                              size: 15),
                          const SizedBox(width: 4),
                          Text(
                              hasStock ? 'add'.tr : 'out_of_stock'.tr,
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(Icons.medication_rounded,
          size: 52,
          color: Theme.of(context).colorScheme.primary.withOpacity(0.35)),
    );
  }
}

class _CartTab extends StatelessWidget {
  const _CartTab();

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<ProductController>();
    return Column(
      children: [
        Expanded(
          child: Obx(() {
            if (ctrl.cart.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.shopping_cart_outlined,
                        size: 72,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.2)),
                    const SizedBox(height: 12),
                    Text('cart_empty'.tr,
                        style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.5),
                            fontSize: 16)),
                    const SizedBox(height: 4),
                    Text('cart_empty_sub'.tr,
                        style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.35),
                            fontSize: 13)),
                  ],
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              itemCount: ctrl.cart.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) => _CartItemCard(item: ctrl.cart[i]),
            );
          }),
        ),
        _CartFooter(),
      ],
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({required this.item});
  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final ctrl   = Get.find<ProductController>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final imgBg  = isDark ? const Color(0xFF252840) : const Color(0xFFE8EAF6);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 54, height: 54, color: imgBg,
                child: item.product.imageUrl != null
                    ? Image.network(item.product.imageUrl!, fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                        Icons.medication_rounded,
                        color: scheme.primary.withOpacity(0.4)))
                    : Icon(Icons.medication_rounded,
                    size: 30, color: scheme.primary.withOpacity(0.4)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.product.name,
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('\$${item.product.price.toStringAsFixed(0)} ${'each'.tr}',
                      style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurface.withOpacity(0.55))),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('\$${item.subtotal.toStringAsFixed(0)}',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: scheme.primary)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _QtyBtn(
                        icon: Icons.remove,
                        onTap: () => ctrl.removeFromCart(item),
                        color: Colors.red.shade500),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('${item.quantity}',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                    _QtyBtn(
                        icon: Icons.add,
                        onTap: () => ctrl.addToCart(item.product),
                        color: scheme.primary),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  const _QtyBtn({required this.icon, required this.onTap, required this.color});
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(6),
    child: Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(6)),
      child: Icon(icon, size: 16, color: color),
    ),
  );
}

class _CartFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl   = Get.find<ProductController>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg     = isDark ? const Color(0xFF1E2130) : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
              blurRadius: 12,
              offset: const Offset(0, -4))
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
                color: Colors.grey.shade500,
                borderRadius: BorderRadius.circular(2)),
          ),
          Obx(() => Column(
            children: [
              _SumRow(
                label: 'items'.tr,
                value: '${ctrl.cart.fold(0, (s, i) => s + i.quantity)}',
              ),
              const SizedBox(height: 4),
              _SumRow(
                label: 'total'.tr,
                value: '\$${ctrl.total.value.toStringAsFixed(0)}',
                big: true,
              ),
            ],
          )),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade500,
                    side: BorderSide(color: Colors.red.shade400),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                  label: Text('clear'.tr,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  onPressed: ctrl.clearCart,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.point_of_sale_rounded, size: 18),
                  label: Text('charge'.tr,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                  onPressed: () {
                    if (ctrl.cart.isEmpty) {
                      Get.snackbar('cart_void_title'.tr, 'cart_void_body'.tr,
                          snackPosition: SnackPosition.BOTTOM);
                      return;
                    }
                    ctrl.confirmSale();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SumRow extends StatelessWidget {
  const _SumRow({required this.label, required this.value, this.big = false});
  final String label;
  final String value;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: big ? 17 : 13,
                fontWeight: big ? FontWeight.w700 : FontWeight.normal,
                color: scheme.onSurface
                    .withOpacity(big ? 0.9 : 0.55))),
        Text(value,
            style: TextStyle(
                fontSize: big ? 22 : 14,
                fontWeight: FontWeight.w800,
                color: big ? scheme.primary : scheme.onSurface)),
      ],
    );
  }
}
