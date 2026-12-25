abstract final class ApiConstants {
  static const baseUrl = 'https://fakestoreapi.com';

  static const products = '/products';
  static const categories = '/products/categories';
  static String product(int id) => '/products/$id';
  static String category(String name) => '/products/category/$name';

  static const carts = '/carts';
  static String cart(int id) => '/carts/$id';
  static String userCarts(int userId) => '/carts/user/$userId';

  static const users = '/users';
  static String user(int id) => '/users/$id';

  static const login = '/auth/login';

  static const demoUsername = 'mor_2314';
  static const demoPassword = '83r5^_';
}
