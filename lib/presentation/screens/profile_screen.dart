import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../widgets/cart_button.dart';
import '../widgets/common.dart';
import 'edit_profile_screen.dart';
import 'order_details_screen.dart';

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

  Future<void> _signOut() async {
    final navigator = Navigator.of(context);
    final cart = context.read<CartProvider>();
    await context.read<AuthProvider>().logout();
    cart.detach();
    navigator.popUntil((route) => route.isFirst);
  }

  Future<void> _deleteAccount() async {
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final navigator = Navigator.of(context);
    final ok = await confirmDialog(
      context,
      title: 'Delete account',
      message: 'Your account will be deleted (DELETE /users/{id}).',
      confirm: 'Delete',
    );
    if (!ok) return;
    try {
      await auth.deleteAccount();
      cart.detach();
      navigator.popUntil((route) => route.isFirst);
    } catch (e) {
      if (mounted) showMessage(context, 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();
    final user = auth.user;
    if (user == null) {
      return const SafeArea(child: Center(child: CircularProgressIndicator()));
    }
    final address = user.address;
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => cart.loadOrders(user.id),
        child: ListView(
          children: [
            const SizedBox(height: 12),
            const ScreenTitle('Profile', trailing: CartButton()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.peach,
                    foregroundColor: AppColors.indigo,
                    child: Text(
                      user.name.firstname.isEmpty
                          ? '?'
                          : user.name.firstname[0].toUpperCase(),
                      style: const TextStyle(fontSize: 26),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '@${user.username} · id ${user.id}',
                          style: const TextStyle(color: AppColors.textGrey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit profile',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EditProfileScreen(user: user),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: Text(user.email),
            ),
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: Text(user.phone.isEmpty ? '-' : user.phone),
            ),
            if (address != null)
              ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: Text(
                  '${address.street} ${address.number}, ${address.city}',
                ),
                subtitle: Text(address.zipcode),
              ),
            const Divider(color: AppColors.line),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Text(
                'My orders (${cart.orders.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (cart.ordersLoading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (cart.orders.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('No orders yet'),
              )
            else
              for (final order in cart.orders)
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text('Order #${order.id}'),
                  subtitle: Text(
                    '${order.products.length} products, '
                    '${order.products.fold(0, (s, p) => s + p.quantity)} pcs',
                  ),
                  trailing: Text(
                    order.date == null
                        ? ''
                        : order.date!.toIso8601String().substring(0, 10),
                    style: const TextStyle(color: AppColors.textGrey),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => OrderDetailsScreen(order: order),
                    ),
                  ),
                ),
            const Divider(color: AppColors.line),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign out'),
              onTap: _signOut,
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever_outlined),
              iconColor: Colors.red,
              textColor: Colors.red,
              title: const Text('Delete account'),
              onTap: _deleteAccount,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
