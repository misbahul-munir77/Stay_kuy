import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'favorite_service.dart';
import 'empty_favorite_state.dart';
import 'search_not_found_state.dart';
import 'favorite_item_card.dart';
import 'delete_confirmation_dialog.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // Title
            const Padding(
              padding: EdgeInsets.only(top: 16, bottom: 12),
              child: Text(
                'Disukai',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.grey.shade300,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade200,
                      blurRadius: 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari...',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 13,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Colors.grey.shade400,
                      size: 20,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
            ),
            
            // Content - List, Empty State, or Search Not Found
            Expanded(
              child: Consumer<FavoriteService>(
                builder: (context, favoriteService, child) {
                  // If no favorites at all
                  if (favoriteService.isEmpty) {
                    return const EmptyFavoriteState();
                  }

                  // Search functionality
                  final filteredFavorites = favoriteService.searchFavorites(_searchQuery);

                  // If search query exists but no results found
                  if (_searchQuery.isNotEmpty && filteredFavorites.isEmpty) {
                    return SearchNotFoundState(searchQuery: _searchQuery);
                  }

                  // Show filtered or all favorites
                  if (filteredFavorites.isEmpty) {
                    return const EmptyFavoriteState();
                  }

                  final displayFavorites = filteredFavorites;

                  return ListView.builder(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 8,
                      bottom: 100, // Padding untuk navbar
                    ),
                    itemCount: displayFavorites.length,
                    itemBuilder: (context, index) {
                      final item = displayFavorites[index];
                      return FavoriteItemCard(
                        item: item,
                        onRemove: () async {
                          // Show confirmation dialog
                          final confirmed = await DeleteConfirmationDialog.show(context);
                          if (confirmed == true && context.mounted) {
                            // Remove from favorites
                            favoriteService.removeFavorite(item.id);
                            // Clear search if the removed item was the last in search results
                            if (displayFavorites.length == 1) {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            }
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

