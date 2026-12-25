import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../widgets/common.dart';

void backToShop(BuildContext context) {
  Navigator.of(
    context,
  ).popUntil((route) => route.isFirst || route.settings.name == 'main');
}

class ShippingAddressScreen extends StatefulWidget {
  const ShippingAddressScreen({super.key, this.editing = false});

  final bool editing;

  @override
  State<ShippingAddressScreen> createState() => _ShippingAddressScreenState();
}

class _ShippingAddressScreenState extends State<ShippingAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  late final CartProvider _cart = context.read<CartProvider>();
  late final _country = TextEditingController(
    text: _cart.address?.country ?? 'Uzbekistan',
  );
  late final _city = TextEditingController(
    text: _cart.address?.city ?? _userAddress?.city,
  );
  late final _postcode = TextEditingController(
    text: _cart.address?.postcode ?? _userAddress?.zipcode,
  );
  late final _street = TextEditingController(
    text: _cart.address?.street ?? _userAddress?.street,
  );

  Address? get _userAddress => context.read<AuthProvider>().user?.address;

  @override
  void dispose() {
    for (final c in [_country, _city, _postcode, _street]) {
      c.dispose();
    }
    super.dispose();
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    _cart.setAddress(
      ShippingAddress(
        country: _country.text.trim(),
        city: _city.text.trim(),
        postcode: _postcode.text.trim(),
        street: _street.text.trim(),
      ),
    );
    if (widget.editing) {
      Navigator.pop(context);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const PaymentMethodScreen()),
      );
    }
  }

  String? _required(String? v) =>
      (v ?? '').trim().isEmpty ? 'Required field' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: backAppBar(context),
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            const ScreenTitle('Shipping Address'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  TextFormField(
                    controller: _country,
                    decoration: const InputDecoration(labelText: 'Country'),
                    validator: _required,
                  ),
                  TextFormField(
                    controller: _city,
                    decoration: const InputDecoration(labelText: 'Town/City'),
                    validator: _required,
                  ),
                  TextFormField(
                    controller: _postcode,
                    decoration: const InputDecoration(labelText: 'Postcode'),
                    validator: _required,
                  ),
                  TextFormField(
                    controller: _street,
                    decoration: const InputDecoration(labelText: 'Street'),
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'We will deliver your order to this address. '
                    'Make sure it is correct.',
                    style: TextStyle(color: AppColors.textGrey, fontSize: 12),
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: _next,
                    child: Text(widget.editing ? 'Save' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key, this.editing = false});

  final bool editing;

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  final _formKey = GlobalKey<FormState>();
  late final CartProvider _cart = context.read<CartProvider>();
  late PaymentType _type = _cart.payment?.type ?? PaymentType.mastercard;
  late final _holder = TextEditingController(
    text: _cart.payment?.holder ?? context.read<AuthProvider>().user?.fullName,
  );
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();

  @override
  void dispose() {
    for (final c in [_holder, _number, _expiry, _cvv]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _card => _type != PaymentType.paypal;

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    final digits = _number.text.replaceAll(' ', '');
    _cart.setPayment(
      PaymentInfo(
        type: _type,
        holder: _holder.text.trim(),
        last4: digits.length >= 4 ? digits.substring(digits.length - 4) : '',
      ),
    );
    if (widget.editing) {
      Navigator.pop(context);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const CheckoutScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: backAppBar(context),
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            const ScreenTitle('Payment Method'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final type in PaymentType.values)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: ChoiceChip(
                            label: Text(switch (type) {
                              PaymentType.paypal => 'PayPal',
                              PaymentType.mastercard => 'Mastercard',
                              PaymentType.visa => 'VISA',
                            }),
                            selected: _type == type,
                            selectedColor: AppColors.indigo,
                            labelStyle: TextStyle(
                              color: _type == type ? Colors.white : null,
                            ),
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _type = type),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _holder,
                    decoration: InputDecoration(
                      labelText: _card ? 'Name on card' : 'PayPal account',
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Required field' : null,
                  ),
                  if (_card) ...[
                    TextFormField(
                      controller: _number,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                        LengthLimitingTextInputFormatter(19),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Card number',
                      ),
                      validator: (v) =>
                          (v ?? '').replaceAll(' ', '').length < 16
                          ? 'Enter 16 digits'
                          : null,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _expiry,
                            decoration: const InputDecoration(
                              labelText: 'Expiry date (MM/YY)',
                            ),
                            validator: (v) =>
                                RegExp(r'^\d{2}/\d{2}$').hasMatch(v ?? '')
                                ? null
                                : 'MM/YY',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _cvv,
                            obscureText: true,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'CVV',
                            ),
                            validator: (v) =>
                                (v ?? '').length != 3 ? '3 digits' : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text(
                    'Demo checkout: card details are not sent anywhere.',
                    style: TextStyle(color: AppColors.textGrey, fontSize: 12),
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: _next,
                    child: Text(widget.editing ? 'Save' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  String _paymentText(PaymentInfo? payment) {
    if (payment == null) return '-';
    final card = payment.last4.isEmpty ? '' : ' **** ${payment.last4}';
    return '${payment.label}$card\n${payment.holder}';
  }

  Future<void> _placeOrder(BuildContext context) async {
    final cart = context.read<CartProvider>();
    final userId = context.read<AuthProvider>().user?.id ?? 1;
    try {
      final order = await cart.checkout(userId);
      if (!context.mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OrderPlacedScreen(orderId: order.id),
        ),
      );
    } catch (e) {
      if (context.mounted) showMessage(context, 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: backAppBar(context),
      body: ListView(
        children: [
          const ScreenTitle('Checkout'),
          _Section(
            title: 'Shipping Address',
            onChange: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ShippingAddressScreen(editing: true),
              ),
            ),
            child: Text('${cart.address ?? '-'}'),
          ),
          _Section(
            title: 'Payment',
            onChange: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PaymentMethodScreen(editing: true),
              ),
            ),
            child: Text(_paymentText(cart.payment)),
          ),
          _Section(
            title: 'Review Products',
            child: SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: cart.items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final item = cart.items[index];
                  return Badge(
                    label: Text('${item.quantity}'),
                    backgroundColor: AppColors.indigo,
                    child: Container(
                      width: 56,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.tile(item.product.id),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: NetImage(url: item.product.image),
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: cart.checkingOut || cart.items.isEmpty
                  ? null
                  : () => _placeOrder(context),
              child: cart.checkingOut
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Place Order'),
                        Text(
                          money(cart.total),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.onChange});

  final String title;
  final Widget child;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (onChange != null)
                TextButton(onPressed: onChange, child: const Text('Change')),
            ],
          ),
          DefaultTextStyle.merge(
            style: const TextStyle(color: AppColors.textGrey, fontSize: 13),
            child: child,
          ),
          const Divider(color: AppColors.line, height: 24),
        ],
      ),
    );
  }
}

class OrderPlacedScreen extends StatelessWidget {
  const OrderPlacedScreen({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) backToShop(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.peach,
        body: Stack(
          children: [
            const Positioned(
              top: -30,
              right: -40,
              child: Blob(color: AppColors.orange, width: 150, height: 180),
            ),
            const Positioned(
              bottom: 120,
              right: -50,
              child: Blob(color: AppColors.yellow, width: 150, height: 140),
            ),
            const Positioned(
              bottom: -60,
              left: -40,
              child: Blob(color: Color(0xFFFBD8C4), width: 220, height: 200),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    const Spacer(),
                    const Text(
                      'Congratulations',
                      style: TextStyle(fontSize: 26, color: AppColors.indigo),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your order has been successfully placed.\n'
                      'Order #$orderId (POST /carts)',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.indigo),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () => backToShop(context),
                      child: const Text('Continue Shopping'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
