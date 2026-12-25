import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/product_provider.dart';
import '../widgets/cart_button.dart';
import '../widgets/common.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  bool _searching = false;
  bool _grid = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggleSearch(ProductProvider provider) {
    setState(() => _searching = !_searching);
    if (!_searching) {
      _search.clear();
      provider.search('');
    }
  }

  Future<void> _openFilter(ProductProvider provider) async {
    final result = await showFilterSheet(
      context,
      current: provider.filter,
      maxPrice: provider.highestPrice,
    );
    if (result != null) provider.applyFilter(result);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final products = provider.products;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: _searching
                      ? TextField(
                          controller: _search,
                          autofocus: true,
                          onChanged: provider.search,
                          decoration: const InputDecoration(
                            hintText: 'Search products',
                            isDense: true,
                          ),
                        )
                      : const Text(
                          'Product List',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
                IconButton(
                  tooltip: 'Search',
                  onPressed: () => _toggleSearch(provider),
                  icon: Icon(_searching ? Icons.close : Icons.search),
                ),
                const CartButton(),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _CategoryTab(
                  label: 'All',
                  selected: provider.category == null,
                  onTap: () => provider.selectCategory(null),
                ),
                for (final category in provider.categories)
                  _CategoryTab(
                    label: category,
                    selected: provider.category == category,
                    onTap: () => provider.selectCategory(category),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 8, 0),
            child: Row(
              children: [
                Text(
                  '${products.length} products',
                  style: const TextStyle(color: AppColors.textGrey),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Filter',
                  onPressed: () => _openFilter(provider),
                  icon: Badge(
                    isLabelVisible: provider.filter.isActive,
                    backgroundColor: AppColors.orange,
                    smallSize: 8,
                    child: const Icon(Icons.tune, size: 20),
                  ),
                ),
                IconButton(
                  tooltip: _grid ? 'List view' : 'Grid view',
                  onPressed: () => setState(() => _grid = !_grid),
                  icon: Icon(
                    _grid ? Icons.view_list_outlined : Icons.grid_view,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(provider)),
        ],
      ),
    );
  }

  Widget _buildBody(ProductProvider provider) {
    if (provider.loading && provider.all.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null && provider.all.isEmpty) {
      return ErrorView(message: provider.error!, onRetry: provider.load);
    }
    final products = provider.products;
    return RefreshIndicator(
      onRefresh: provider.load,
      child: products.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 100),
                const Center(child: Text('No products found')),
                if (provider.filter.isActive)
                  Center(
                    child: TextButton(
                      onPressed: provider.resetFilter,
                      child: const Text('Reset filters'),
                    ),
                  ),
              ],
            )
          : _grid
          ? GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.72,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) =>
                  ProductCard(product: products[index]),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              itemCount: products.length,
              separatorBuilder: (_, _) => const Divider(color: AppColors.line),
              itemBuilder: (context, index) =>
                  ProductRow(product: products[index]),
            ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.textDark : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label[0].toUpperCase() + label.substring(1),
          style: TextStyle(
            fontSize: 13,
            color: selected ? AppColors.textDark : AppColors.textGrey,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
