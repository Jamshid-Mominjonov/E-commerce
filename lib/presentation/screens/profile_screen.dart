import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int? _loadedFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = Provider.of<AuthProvider>(context).user;
    if (user != null && _loadedFor != user.id) {
      _loadedFor = user.id;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<CartProvider>().loadOrders(user.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();
    final user = auth.user;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              final navigator = Navigator.of(context);
              await auth.logout();
              navigator.popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    child: Text(
                      user.name.firstname[0].toUpperCase(),
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.fullName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  '@${user.username}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: Text(user.email),
                      ),
                      ListTile(
                        leading: const Icon(Icons.phone_outlined),
                        title: Text(user.phone),
                      ),
                      if (user.address != null)
                        ListTile(
                          leading: const Icon(Icons.location_on_outlined),
                          title: Text(
                            '${user.address!.street} ${user.address!.number}, '
                            '${user.address!.city}',
                          ),
                          subtitle: Text(user.address!.zipcode),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('My orders', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                if (cart.ordersLoading)
                  const Center(child: CircularProgressIndicator())
                else if (cart.orders.isEmpty)
                  const Text('No orders yet')
                else
                  for (final order in cart.orders)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long),
                        title: Text('Order #${order.id}'),
                        subtitle: Text(
                          '${order.products.length} products, '
                          '${order.products.fold(0, (s, p) => s + p.quantity)}'
                          ' pcs',
                        ),
                        trailing: Text(
                          order.date == null
                              ? ''
                              : order.date!.toIso8601String().substring(0, 10),
                        ),
                      ),
                    ),
              ],
            ),
    );
  }
}
