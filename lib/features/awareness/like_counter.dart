import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:savemom/api/requests/ContentApi.dart';
import 'package:savemom/features/home/home.dart';
import 'package:savemom/model/home_content.dart';

class LikeCounter extends StatefulWidget {
   HomeContent content;

   LikeCounter({super.key, required this.content});

  @override
  State<LikeCounter> createState() => _LikeCounterState();
}

class _LikeCounterState extends State<LikeCounter> with TickerProviderStateMixin {

  late int likeCount;
  late int viewCount;
  bool isLiked = false;

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    likeCount = widget.content.likeCount;
    viewCount = widget.content.viewCount;

    isLiked = localStorage.getItem(widget.content.id.toString()) != null;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _toggleLike() async {
    if (!isLiked) {
      final response = await Contentapi.increaseLikeCount(widget.content.id);

      if (response.success) {

        widget.content.likeCount = widget.content.likeCount+1;

        setState(() {
          likeCount++;
          isLiked = true;
          localStorage.setItem(widget.content.id.toString(), "liked");
        });

        _animationController.forward().then((_) {
          _animationController.reverse();
        });
      } else {
        debugPrint("Failed to like content.");
      }
    }
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          Column(
            children: [
              const Icon(
                Icons.visibility,
                color: Colors.white,
                size: 28,
              ),
              Text(
                _formatCount(viewCount),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: [
              AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: GestureDetector(
                      onTap: _toggleLike,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isLiked ? Colors.red.shade100 : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isLiked ? Icons.favorite : Icons.favorite_border,
                          color: isLiked ? Colors.red : Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                  );
                },
              ),
              Text(
                _formatCount(likeCount),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isLiked ? Colors.red.shade700 : Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
