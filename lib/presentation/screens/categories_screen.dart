import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/product_provider.dart';
import '../widgets/cart_button.dart';
import '../widgets/common.dart';
import 'category_products_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          const ScreenTitle('Categories', trailing: CartButton()),
          Expanded(
            child: provider.loading && provider.categories.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : provider.error != null && provider.categories.isEmpty
                ? ErrorView(message: provider.error!, onRetry: provider.load)
                : GridView.builder(
                    padding: const EdgeInsets.all(20),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 240,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.9,
                        ),
                    itemCount: provider.categories.length,
                    itemBuilder: (context, index) {
                      final name = provider.categories[index];
                      final items = provider.productsIn(name);
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                CategoryProductsScreen(category: name),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.tiles[index % AppColors.tiles.length],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Center(
                                  child: items.isEmpty
                                      ? const Icon(Icons.category_outlined)
                                      : NetImage(url: items.first.image),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                name[0].toUpperCase() + name.substring(1),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${items.length} products',
                                style: const TextStyle(
                                  color: AppColors.textGrey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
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
