import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/product.dart';
import '../../providers/favorites_provider.dart';
import '../screens/product_detail_screen.dart';
import 'common.dart';

void openProduct(BuildContext context, Product product) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ProductDetailScreen(product: product),
    ),
  );
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final favorite = context.watch<FavoritesProvider>().contains(product.id);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => openProduct(context, product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.tile(product.id),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Hero(
                    tag: 'product-${product.id}',
                    child: NetImage(url: product.image),
                  ),
                ),
                Positioned(
                  top: 2,
                  right: 2,
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () =>
                        context.read<FavoritesProvider>().toggle(product.id),
                    icon: Icon(
                      favorite ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: favorite ? AppColors.orange : AppColors.textGrey,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            product.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.textDark),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  money(product.price),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const Icon(Icons.star, size: 12, color: AppColors.star),
              Text(
                ' ${product.rating.rate}',
                style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProductRow extends StatelessWidget {
  const ProductRow({super.key, required this.product, this.trailing});

  final Product product;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openProduct(context, product),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        money(product.price),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 8),
                      Stars(rating: product.rating.rate, size: 12),
                    ],
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
