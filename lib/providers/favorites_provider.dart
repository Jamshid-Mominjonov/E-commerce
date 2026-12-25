import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._prefs)
    : _ids = (_prefs.getStringList(_key) ?? []).map(int.parse).toSet();

  static const _key = 'favorite_products';

  final SharedPreferences _prefs;
  final Set<int> _ids;

  Set<int> get ids => Set.unmodifiable(_ids);

  bool contains(int id) => _ids.contains(id);

  Future<void> toggle(int id) async {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
    await _prefs.setStringList(_key, _ids.map((e) => '$e').toList());
  }
}
