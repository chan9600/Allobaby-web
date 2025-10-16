import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';

import 'package:savemom/model/home_content.dart';

class LiveAvatarCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  // final int likes;
  // final int views;
  // final int shares;
  final HomeContent item;
  final bool isLive;
  final double width;
  final double height;
  final VoidCallback? onTap;

  const LiveAvatarCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.item,
    // required this.likes,
    // required this.views,
    // required this.shares,
    this.isLive = true,
    this.width = double.infinity,
    this.height = 280,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Doctor image
                  CachedNetworkImage(
                    imageUrl:  imageUrl,
                    fit: BoxFit.cover,
                  ),
                  
                  // Live pill
                  if (isLive)
                    Positioned(
                      left: 12,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child:  Text(
                          'Live'.tr,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Info section
            Container(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    title.tr,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // // Engagement metrics
                  // Row(
                  //   children: [
                  //     // Likes
                  //     _buildEngagementItem(Icons.favorite_border, likes.toString()),
                      
                  //     const SizedBox(width: 16),
                      
                  //     // Views
                  //     _buildEngagementItem(Icons.visibility_outlined, views.toString()),
                      
                  //     const SizedBox(width: 16),
                      
                  //     // Shares
                  //     _buildEngagementItem(Icons.share_outlined, shares.toString()),
                  //   ],
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEngagementItem(IconData icon, String count) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.black54,
        ),
        const SizedBox(width: 4),
        Text(
          count,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }
}
