# E-Commerce

[FakeStoreAPI](https://fakestoreapi.com/) asosidagi Flutter onlayn do'kon ilovasi.

- **Tarmoq:** `dio` (interceptor orqali `Authorization: Bearer <token>`, xatolar `ApiException` ga o'giriladi)
- **Modellar:** `freezed` + `json_serializable`
- **Holat:** `provider`, token `shared_preferences` da saqlanadi

## Imkoniyatlar
- Login (`POST /auth/login`), demo: `mor_2314` / `83r5^_`
- Mahsulotlar, kategoriyalar, kategoriya bo'yicha filtr, qidiruv, saralash
- Mahsulot sahifasi (`GET /products/{id}`), miqdor tanlash
- Savat va buyurtma berish (`POST /carts`)
- Profil (`GET /users`) va buyurtmalar tarixi (`GET /carts/user/{id}`)

## Loyiha tuzilmasi
```
lib/
├── main.dart
├── app.dart                         Provider va DI
├── core/
│   ├── constants/api_constants.dart barcha endpointlar
│   ├── network/dio_client.dart      Dio sozlamalari, interceptorlar
│   ├── network/api_exception.dart
│   └── theme/app_theme.dart
├── data/
│   ├── models/                      freezed modellar: Product, Rating, Cart, CartProduct, User, Name, Address, Geolocation, LoginRequest, AuthToken
│   └── services/                    ProductService, CartService, UserService, AuthService (barcha CRUD metodlari)
├── providers/                       AuthProvider, ProductProvider, CartProvider
└── presentation/
    ├── screens/                     login, main, home, product_detail, cart, profile
    └── widgets/                     product_card, common
postman/FakeStoreAPI.postman_collection.json   29 ta so'rov + testlar
```

## Postman
`postman/FakeStoreAPI.postman_collection.json` faylini Postman'ga **Import** qiling va **Run collection** bosing. Products, Carts, Users va Auth bo'limlaridagi barcha endpointlar (GET, limit, sort, kategoriya, sana oralig'i, POST, PUT, PATCH, DELETE, login) status kodi, javob turi va maydonlar bo'yicha avtomatik tekshiriladi. Login javobidagi token `{{token}}` o'zgaruvchisiga saqlanadi.

## Ishga tushirish
```bash
flutter create --project-name e_commerce --platforms android,ios,web,windows .
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
flutter test
```
