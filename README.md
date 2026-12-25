# E-Commerce

[FakeStoreAPI](https://fakestoreapi.com/) asosidagi Flutter onlayn do'kon ilovasi.

- **Tarmoq:** `dio` (interceptor orqali `Authorization: Bearer <token>`, xatolar `ApiException` ga o'giriladi)
- **Modellar:** `freezed` + `json_serializable`
- **Holat:** `provider`, token `shared_preferences` da saqlanadi

## Dizayn
UI [Overflow: Online Shop user flow](https://overflow.io/s/W2U581Q9/) asosida: Welcome, Sign in / Sign up, Product List, Product Details, Reviews, Cart (Delete item / Empty cart), Shipping Address, Payment Method, Checkout, Congratulations.

## Imkoniyatlar
- Login (`POST /auth/login`), demo: `mor_2314` / `83r5^_`
- Platzi Store kabi: mahsulotlar ro'yxati (grid/list), kategoriyalar sahifasi va kategoriya mahsulotlari (`GET /products/categories`, `GET /products/category/{name}`), nom bo'yicha qidiruv, narx oralig'i, reyting va saralash filtrlari, o'xshash mahsulotlar, sevimlilar
- Mahsulot sahifasi (`GET /products/{id}`), miqdor tanlash
- **Login:** `POST /auth/login`, JWT ichidagi `sub` orqali foydalanuvchi aniqlanadi (`GET /users/{id}`), token saqlanadi va har so'rovga `Authorization` qo'shiladi
- **Users:** ro'yxatdan o'tish (`POST /users`, username/email bandligini `GET /users` bilan tekshirish), profilni tahrirlash (`PUT /users/{id}`), akkauntni o'chirish (`DELETE /users/{id}`), parolni tiklash oqimi (email bo'yicha qidirish + `PATCH /users/{id}`)
- **Cart:** savat serverga sinxronlanadi — kirishda oxirgi savat tiklanadi (`GET /carts/user/{id}`), o'zgarishlar `POST`/`PUT /carts/{id}`, bo'shatish `DELETE /carts/{id}`; buyurtma berish `POST /carts`; buyurtmalar tarixi va buyurtma tafsilotlari (`GET /carts/{id}`), "Order again"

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
├── providers/                       AuthProvider, ProductProvider (filtrlar), CartProvider, FavoritesProvider
└── presentation/
    ├── screens/                     welcome, login, sign_up, main, home (Product List), product_detail, reviews, categories, category_products, favorites, cart, checkout_screens, profile
    └── widgets/                     product_card, filter_sheet, cart_button, common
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
