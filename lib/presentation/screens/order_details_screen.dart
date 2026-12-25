import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/cart.dart';
import '../../providers/cart_provider.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, required this.order});

  final Cart order;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late Future<OrderDetails> _future = _load();

  Future<OrderDetails> _load() =>
      context.read<CartProvider>().orderDetails(widget.order);

  @override
  Widget build(BuildContext context) {
    final date = widget.order.date;
    return Scaffold(
      appBar: backAppBar(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenTitle(
            'Order #${widget.order.id}',
            subtitle: date == null
                ? 'GET /carts/${widget.order.id}'
                : '${date.toIso8601String().substring(0, 10)} · '
                      'GET /carts/${widget.order.id}',
          ),
          Expanded(
            child: FutureBuilder<OrderDetails>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: '${snapshot.error}',
                    onRetry: () => setState(() => _future = _load()),
                  );
                }
                final details = snapshot.requireData;
                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    for (final item in details.items)
                      ProductRow(
                        product: item.product,
                        trailing: Text(
                          '× ${item.quantity}\n${money(item.total)}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    const Divider(color: AppColors.line, height: 32),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Total',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                        Text(
                          money(details.total),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.indigo,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () {
                        final cart = context.read<CartProvider>();
                        for (final item in details.items) {
                          cart.add(item.product, item.quantity);
                        }
                        showMessage(context, 'Items added to your cart');
                      },
                      icon: const Icon(Icons.replay),
                      label: const Text('Order again'),
                    ),
                    const SizedBox(height: 24),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
