import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/dio_client.dart';
import 'core/theme/app_theme.dart';
import 'data/services/auth_service.dart';
import 'data/services/cart_service.dart';
import 'data/services/product_service.dart';
import 'data/services/user_service.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/main_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';

class ECommerceApp extends StatefulWidget {
  const ECommerceApp({super.key, required this.prefs, this.dio});

  final SharedPreferences prefs;
  final Dio? dio;

  @override
  State<ECommerceApp> createState() => _ECommerceAppState();
}

class _ECommerceAppState extends State<ECommerceApp> {
  late final AuthProvider _auth;
  late final DioClient _client;

  @override
  void initState() {
    super.initState();
    _client = DioClient(dio: widget.dio, tokenProvider: () => _auth.token);
    _auth = AuthProvider(
      authService: AuthService(_client),
      userService: UserService(_client),
      prefs: widget.prefs,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(ProductService(_client))..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => CartProvider(CartService(_client)),
        ),
      ],
      child: MaterialApp(
        title: 'E-Commerce',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) =>
              auth.isLoggedIn ? const MainScreen() : const LoginScreen(),
        ),
      ),
    );
  }
}
