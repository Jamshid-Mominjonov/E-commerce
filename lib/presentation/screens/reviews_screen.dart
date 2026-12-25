import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/product.dart';
import '../widgets/common.dart';

class ReviewsScreen extends StatelessWidget {
  const ReviewsScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final rating = product.rating;
    return Scaffold(
      appBar: backAppBar(context),
      body: ListView(
        children: [
          ScreenTitle('Reviews(${rating.count})', subtitle: product.title),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  rating.rate.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w700,
                    color: AppColors.indigo,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stars(rating: rating.rate, size: 22),
                    const SizedBox(height: 4),
                    Text(
                      'Based on ${rating.count} ratings',
                      style: const TextStyle(color: AppColors.textGrey),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: rating.rate / 5,
                minHeight: 10,
                color: AppColors.star,
                backgroundColor: AppColors.line,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'FakeStoreAPI returns only the average rating and the number '
              'of ratings for each product, so individual review texts are '
              'not available.',
              style: TextStyle(color: AppColors.textGrey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
