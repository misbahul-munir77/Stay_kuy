import 'package:flutter/material.dart';
import 'favorite_item.dart';
import '../main.dart';
import '../hotel/hotel_detail_page.dart';
import '../core/api_service.dart';

class FavoriteItemCard extends StatelessWidget {
  final FavoriteItem item;
  final VoidCallback onRemove;

  const FavoriteItemCard({
    super.key,
    required this.item,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    // Fix dead ngrok URLs for saved favorites
    String displayUrl = item.imageUrl;
    if (displayUrl.contains('/img/')) {
      final parts = displayUrl.split('/img/');
      displayUrl = '${ApiService.baseUrl}/img/${parts.last}';
    } else if (displayUrl.startsWith('img/')) {
      displayUrl = '${ApiService.baseUrl}/$displayUrl';
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              final fixedItem = item.toJson();
              fixedItem['imageUrl'] = displayUrl;
              return HotelDetailPage(hotel: fixedItem);
            },
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.grey.shade100,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 4,
              offset: const Offset(0, 2),
              spreadRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image - Left Section (Square with rounded left corners)
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                bottomLeft: Radius.circular(10),
              ),
              child: SizedBox(
                width: 90,
                height: 90,
                child: displayUrl.startsWith('http')
                    ? Image.network(
                        displayUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.hotel, color: Colors.grey, size: 30),
                        ),
                      )
                    : Image.asset(
                        item.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.hotel, color: Colors.grey, size: 30),
                        ),
                      ),
              ),
            ),
          
          // Content - Right Section
          Expanded(
            child: Container(
              height: 90,
              padding: const EdgeInsets.all(10),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Main content - left aligned, with right padding for heart icon
                  Padding(
                    padding: const EdgeInsets.only(right: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Top section: Name, Location, Rating
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Name - Large, bold, dark grey (#424242), 14px
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF424242),
                                height: 1.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            
                            // Location - Grey icon + dark grey text, 11px
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 12,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    item.location,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF424242),
                                      fontWeight: FontWeight.normal,
                                      height: 1.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            
                            // Rating - Yellow star + dark grey text, 11px
                            Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  size: 12,
                                  color: Colors.amber,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  item.rating.toString(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF424242),
                                    fontWeight: FontWeight.normal,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        
                        // Bottom section: Price (at bottom, left aligned)
                        RichText(
                          text: TextSpan(
                            children: [
                              // Price - Bright cyan-blue (#00C5F7), bold, 13px
                              TextSpan(
                                text: 'Rp ${_formatPrice(item.price)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: MyApp.primaryBlue,
                                  height: 1.2,
                                ),
                              ),
                              // "/ Day" - Dark grey, regular, 11px
                              TextSpan(
                                text: ' / Day',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.normal,
                                  color: Color(0xFF424242),
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Heart icon - Bottom right corner, 22px
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: onRemove,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.favorite,
                          color: Colors.red,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        ),
        ),
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}

