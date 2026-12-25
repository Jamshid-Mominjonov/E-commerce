import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/services/product_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final user = context.watch<AuthProvider>().user;
    final theme = Theme.of(context);
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Salom, ${user?.name.firstname ?? 'mehmon'}!',
                        style: theme.textTheme.bodyLarge,
                      ),
                      Text(
                        'Bugun nima xarid qilamiz?',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: provider.sort == SortOrder.asc
                      ? 'Teskari tartib'
                      : "To'g'ri tartib",
                  onPressed: provider.toggleSort,
                  icon: Icon(
                    provider.sort == SortOrder.asc
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: provider.search,
              decoration: const InputDecoration(
                hintText: 'Mahsulot qidirish',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                ChoiceChip(
                  label: const Text('Hammasi'),
                  selected: provider.category == null,
                  onSelected: (_) => provider.selectCategory(null),
                ),
                for (final category in provider.categories) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(category),
                    selected: provider.category == category,
                    onSelected: (_) => provider.selectCategory(category),
                  ),
                ],
              ],
            ),
          ),
          Expanded(child: _ProductGrid(provider: provider)),
        ],
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({required this.provider});

  final ProductProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.loading && provider.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null && provider.products.isEmpty) {
      return ErrorView(message: provider.error!, onRetry: provider.load);
    }
    final products = provider.products;
    return RefreshIndicator(
      onRefresh: provider.load,
      child: products.isEmpty
          ? ListView(
              children: const [
                SizedBox(height: 120),
                Center(child: Text('Mahsulot topilmadi')),
              ],
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.62,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) => ProductCard(
                product: products[index],
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ProductDetailScreen(product: products[index]),
                  ),
                ),
              ),
            ),
    );
  }
}
