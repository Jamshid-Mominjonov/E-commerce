import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/cart_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/product_provider.dart';
import '../widgets/cart_button.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final provider = context.watch<ProductProvider>();
    final products = [
      for (final id in favorites.ids) ?provider.byId(id),
    ];
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          ScreenTitle(
            'Favorites',
            subtitle: '${products.length} items',
            trailing: const CartButton(),
          ),
          Expanded(
            child: products.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.favorite_border,
                          size: 56,
                          color: AppColors.textGrey,
                        ),
                        SizedBox(height: 12),
                        Text('No favorites yet'),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: products.length,
                    separatorBuilder: (_, _) =>
                        const Divider(color: AppColors.line),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return ProductRow(
                        product: product,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Add to Cart',
                              onPressed: () {
                                context.read<CartProvider>().add(product);
                                showMessage(context, 'Added to cart');
                              },
                              icon: const Icon(Icons.add_shopping_cart),
                            ),
                            IconButton(
                              tooltip: 'Remove',
                              onPressed: () => favorites.toggle(product.id),
                              icon: const Icon(
                                Icons.favorite,
                                color: AppColors.orange,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
