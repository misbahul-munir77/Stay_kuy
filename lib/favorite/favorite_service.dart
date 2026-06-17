import 'package:flutter/foundation.dart';
import 'favorite_item.dart';

class FavoriteService extends ChangeNotifier {
  final List<FavoriteItem> _favorites = [];

  List<FavoriteItem> get favorites => List.unmodifiable(_favorites);

  bool get isEmpty => _favorites.isEmpty;

  // Remove favorite item
  void removeFavorite(String id) {
    _favorites.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  // Add favorite item
  void addFavorite(FavoriteItem item) {
    if (!_favorites.any((favorite) => favorite.id == item.id)) {
      _favorites.add(item);
      notifyListeners();
    }
  }

  // Check if item is favorite
  bool isFavorite(String id) {
    return _favorites.any((item) => item.id == id);
  }

  // Get favorite by id
  FavoriteItem? getFavoriteById(String id) {
    try {
      return _favorites.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }

  // Search favorites by query (search in name and location)
  List<FavoriteItem> searchFavorites(String query) {
    if (query.isEmpty) {
      return _favorites;
    }
    
    final lowerQuery = query.toLowerCase();
    return _favorites.where((item) {
      return item.name.toLowerCase().contains(lowerQuery) ||
          item.location.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}

