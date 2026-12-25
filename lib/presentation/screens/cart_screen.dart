import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/cart_provider.dart';
import '../widgets/common.dart';
import 'checkout_screens.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _deleteAll(BuildContext context) async {
    final cart = context.read<CartProvider>();
    final ok = await confirmDialog(
      context,
      title: 'Empty Cart',
      message: 'Are you sure you want to remove all items from your cart?',
      confirm: 'Empty Cart',
    );
    if (ok) cart.clear();
  }

  Future<void> _deleteItem(BuildContext context, CartItem item) async {
    final cart = context.read<CartProvider>();
    final ok = await confirmDialog(
      context,
      title: 'Delete "${item.product.title}"',
      message: 'Are you sure you want to delete this item from your cart?',
      confirm: 'Delete',
    );
    if (ok) cart.remove(item.product);
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items;
    return Scaffold(
      appBar: backAppBar(
        context,
        actions: [
          if (items.isNotEmpty)
            IconButton(
              tooltip: 'Delete All',
              onPressed: () => _deleteAll(context),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: items.isEmpty
          ? const _EmptyCart()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScreenTitle('Your Cart', subtitle: '${cart.count} items'),
                _SyncStatus(cart: cart),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const Divider(color: AppColors.line),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final product = item.product;
                      return Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.tile(product.id),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: NetImage(url: product.image),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                Row(
                                  children: [
                                    _QtyButton(
                                      icon: Icons.remove,
                                      onTap: () => cart.decrease(product),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Text('${item.quantity}'),
                                    ),
                                    _QtyButton(
                                      icon: Icons.add,
                                      onTap: () => cart.add(product),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Text(
                            money(item.total),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          IconButton(
                            tooltip: 'Delete item',
                            onPressed: () => _deleteItem(context, item),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ShippingAddressScreen(),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Check Out'),
                          Text(
                            money(cart.total),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SyncStatus extends StatelessWidget {
  const _SyncStatus({required this.cart});

  final CartProvider cart;

  @override
  Widget build(BuildContext context) {
    final String text;
    final IconData icon;
    if (cart.userId == null) {
      text = 'Not synced: sign in to save your cart';
      icon = Icons.cloud_off_outlined;
    } else if (cart.syncing) {
      text = 'Syncing with server...';
      icon = Icons.cloud_sync_outlined;
    } else if (cart.syncError != null) {
      text = 'Sync failed: ${cart.syncError}';
      icon = Icons.error_outline;
    } else {
      text = cart.serverCartId == null
          ? 'Synced with server'
          : 'Synced with server · cart #${cart.serverCartId}';
      icon = Icons.cloud_done_outlined;
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textGrey),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
            ),
          ),
          if (cart.syncError != null)
            TextButton(onPressed: cart.push, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, size: 14),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 48,
              color: AppColors.textGrey,
            ),
            const SizedBox(height: 16),
            const Text('Your cart is empty', style: TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            const Text(
              'Looking for ideas?',
              style: TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(context).popUntil(
                (route) => route.isFirst || route.settings.name == 'main',
              ),
              child: const Text('Explore from Products'),
            ),
          ],
        ),
      ),
    );
  }
}
