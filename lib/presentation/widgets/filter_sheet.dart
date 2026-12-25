import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/product_provider.dart';
import 'common.dart';

Future<ProductFilter?> showFilterSheet(
  BuildContext context, {
  required ProductFilter current,
  required double maxPrice,
}) {
  return showModalBottomSheet<ProductFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => _FilterSheet(current: current, maxPrice: maxPrice),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.current, required this.maxPrice});

  final ProductFilter current;
  final double maxPrice;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late RangeValues _price = RangeValues(
    (widget.current.minPrice ?? 0).clamp(0, widget.maxPrice).toDouble(),
    (widget.current.maxPrice ?? widget.maxPrice)
        .clamp(0, widget.maxPrice)
        .toDouble(),
  );
  late double _rating = widget.current.minRating;
  late ProductSort _sort = widget.current.sort;

  static const _sorts = {
    ProductSort.none: 'Default',
    ProductSort.priceLow: 'Price: low → high',
    ProductSort.priceHigh: 'Price: high → low',
    ProductSort.rating: 'Top rated',
    ProductSort.newest: 'Newest',
  };

  void _apply() {
    Navigator.pop(
      context,
      ProductFilter(
        minPrice: _price.start <= 0 ? null : _price.start,
        maxPrice: _price.end >= widget.maxPrice ? null : _price.end,
        minRating: _rating,
        sort: _sort,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const label = TextStyle(fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Text(
            'Price: ${money(_price.start)} – ${money(_price.end)}',
            style: label,
          ),
          RangeSlider(
            values: _price,
            min: 0,
            max: widget.maxPrice,
            divisions: 50,
            activeColor: AppColors.indigo,
            onChanged: (value) => setState(() => _price = value),
          ),
          Text('Rating: ${_rating.toStringAsFixed(1)}+', style: label),
          Slider(
            value: _rating,
            max: 5,
            divisions: 10,
            activeColor: AppColors.indigo,
            onChanged: (value) => setState(() => _rating = value),
          ),
          const Text('Sort by', style: label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in _sorts.entries)
                ChoiceChip(
                  label: Text(entry.value),
                  selected: _sort == entry.key,
                  onSelected: (_) => setState(() => _sort = entry.key),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () =>
                      Navigator.pop(context, const ProductFilter()),
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _apply,
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
