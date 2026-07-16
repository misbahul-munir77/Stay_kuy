import 'package:flutter/foundation.dart';
import '../core/api_service.dart';
import 'favorite_item.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoriteService extends ChangeNotifier {
  List<FavoriteItem> _favorites = [];
  String? _currentUserId;

  List<FavoriteItem> get favorites => List.unmodifiable(_favorites);
  bool get isEmpty => _favorites.isEmpty;

  // Load favorites from API
  Future<void> loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;
    _currentUserId = user?.uid;
    final userId = _currentUserId ?? 'dummy_user_id';
    
    if (true) { // Always load, fallback to dummy
      final data = await ApiService.getFavorites(userId);
      _favorites = data.map((json) {
        final hotel = json['hotel'];
        return FavoriteItem(
          id: json['hotel_id'],
          name: hotel != null ? hotel['name'] : 'Unknown Hotel',
          location: hotel != null ? hotel['location'] : 'Unknown Location',
          price: hotel != null ? hotel['price'] : 0,
          imageUrl: hotel != null ? hotel['image_url'] : 'assets/images/hotel1.jpg',
          rating: hotel != null ? (hotel['rating'] as num).toDouble() : 4.0,
        );
      }).toList();
      notifyListeners();
    }
  }

  // Toggle favorite (Add or Remove) sync with API
  Future<void> toggleFavoriteAPI(FavoriteItem item) async {
    if (_currentUserId == null) {
      final user = FirebaseAuth.instance.currentUser;
      _currentUserId = user?.uid;
    }
    
    // If STILL null (not logged in or dummy user), fallback to dummy id
    final userId = _currentUserId ?? 'dummy_user_id';
    
    // Optimistic UI update
    final exists = isFavorite(item.id);
    if (exists) {
      _favorites.removeWhere((fav) => fav.id == item.id);
    } else {
      _favorites.add(item);
    }
    notifyListeners();

    // Call API
    final isFavOnServer = await ApiService.toggleFavorite(userId, item.id);
    
    // If server result doesn't match optimistic update, reload
    if (isFavOnServer != !exists) {
      await loadFavorites();
    }
  }

  // Remove favorite item
  void removeFavorite(String id) {
    final item = getFavoriteById(id);
    if (item != null) {
      toggleFavoriteAPI(item);
    }
  }

  // Add favorite item
  void addFavorite(FavoriteItem item) {
    if (!isFavorite(item.id)) {
      toggleFavoriteAPI(item);
    }
  }

  // Check if item is favorite (sync)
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

  // Search favorites by query
  List<FavoriteItem> searchFavorites(String query) {
    if (query.isEmpty) return _favorites;
    final lowerQuery = query.toLowerCase();
    return _favorites.where((item) {
      return item.name.toLowerCase().contains(lowerQuery) ||
          item.location.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}

