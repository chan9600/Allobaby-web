import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:savemom/api/requests/user/baby_api.dart';
import 'package:savemom/components/skeleton/skeleton_pregnancy_list.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/Config/Colors.dart';

// Enhanced Milestone model with media support
class InteractiveBabyMilestone {
  final int id;
  final DateTime expectedDate;
  final String milestone;
  final String description;
  final DateTime? completed;
  final String? imageUrl;
  final String? videoUrl;

  InteractiveBabyMilestone({
    required this.id,
    required this.expectedDate,
    required this.milestone,
    required this.description,
    this.completed,
    this.imageUrl,
    this.videoUrl,
  });

  factory InteractiveBabyMilestone.fromJson(Map<String, dynamic> json) {
    return InteractiveBabyMilestone(
      id: json['id'] as int,
      expectedDate: DateTime.parse(json['expected_date']),
      milestone: json['milestone'] as String? ?? '',
      description: json['description'] as String? ?? '',
      completed:
          json['completed'] != null ? DateTime.parse(json['completed']) : null,
      imageUrl: json['image_url'] as String?,
      videoUrl: json['video_url'] as String?,
    );
  }

  static List<InteractiveBabyMilestone> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => InteractiveBabyMilestone.fromJson(json))
        .toList();
  }

  // For demo purposes, add dummy media URLs
  InteractiveBabyMilestone copyWithDummyMedia() {
    final dummyImages = [
      'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=800',
      'https://images.unsplash.com/photo-1596230064285-ec0463e0c0b9?w=800',
      'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?w=800',
      'https://images.unsplash.com/photo-1476703993599-0035a21b17a9?w=800',
      'https://images.unsplash.com/photo-1493131172022-3e2d1e8a8b67?w=800',
    ];

    final dummyVideos = [
      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    ];

    return InteractiveBabyMilestone(
      id: id,
      expectedDate: expectedDate,
      milestone: milestone,
      description: description,
      completed: completed,
      imageUrl: imageUrl ?? dummyImages[id % dummyImages.length],
      videoUrl: id % 3 == 0 ? dummyVideos[id % dummyVideos.length] : videoUrl,
    );
  }
}

class BabyMilestoneInteractive extends StatefulWidget {
  final String birthId;
  const BabyMilestoneInteractive({super.key, required this.birthId});

  @override
  State<BabyMilestoneInteractive> createState() =>
      _BabyMilestoneInteractiveState();
}

class _BabyMilestoneInteractiveState extends State<BabyMilestoneInteractive> {
  List<InteractiveBabyMilestone> allMilestones = [];
  List<InteractiveBabyMilestone> pendingMilestones = [];
  List<InteractiveBabyMilestone> completedMilestones = [];
  bool isLoading = true;
  String? errorMessage;
  bool showCompleted = false;
  PageController pageController = PageController();
  int currentPageIndex = 0;
  Map<String, VideoPlayerController> videoControllers = {};

  @override
  void initState() {
    super.initState();
    fetchMilestones();
  }

  @override
  void dispose() {
    pageController.dispose();
    // Dispose all video controllers
    for (var controller in videoControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> fetchMilestones() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final response = await BabyApi.getBabyMileStones(widget.birthId);

      if (response.success) {
        final list = response.items as List<dynamic>;
        final milestones = list
            .map((item) =>
                InteractiveBabyMilestone.fromJson(item).copyWithDummyMedia())
            .toList();

        setState(() {
          allMilestones = milestones;
          pendingMilestones =
              milestones.where((m) => m.completed == null).toList();
          completedMilestones =
              milestones.where((m) => m.completed != null).toList();
          isLoading = false;
        });

        // Initialize video controllers for visible milestones
        _initializeVideoControllers();
      } else {
        throw Exception('Failed to load milestones');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to fetch milestones: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  void _initializeVideoControllers() {
    final currentMilestones =
        showCompleted ? completedMilestones : pendingMilestones;
    for (var milestone in currentMilestones) {
      if (milestone.videoUrl != null &&
          !videoControllers.containsKey(milestone.videoUrl)) {
        final controller =
            VideoPlayerController.networkUrl(Uri.parse(milestone.videoUrl!));
        videoControllers[milestone.videoUrl!] = controller;
        controller.initialize().catchError((error) {
          print('Error initializing video: $error');
        });
      }
    }
  }

  String _getDateStatus(InteractiveBabyMilestone milestone) {
    if (milestone.completed != null) {
      return 'Completed';
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedDate = DateTime(milestone.expectedDate.year,
        milestone.expectedDate.month, milestone.expectedDate.day);
    final difference = expectedDate.difference(today).inDays;

    if (difference < 0) {
      return 'Overdue';
    } else if (difference == 0) {
      return 'Due Today';
    } else {
      return 'Due in $difference days';
    }
  }

  Color _getStatusColor(InteractiveBabyMilestone milestone) {
    if (milestone.completed != null) {
      return Colors.green;
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expectedDate = DateTime(milestone.expectedDate.year,
        milestone.expectedDate.month, milestone.expectedDate.day);
    final difference = expectedDate.difference(today).inDays;

    if (difference < 0) {
      return Colors.red;
    } else if (difference == 0) {
      return Colors.orange;
    } else if (difference <= 7) {
      return Colors.amber;
    } else {
      return getPrimaryColor(context);
    }
  }

  void _showMarkCompletedDialog(InteractiveBabyMilestone milestone) {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    ).then((selectedDate) {
      if (selectedDate != null) {
        _markMilestoneCompleted(milestone, selectedDate);
      }
    });
  }

  Future<void> _markMilestoneCompleted(
      InteractiveBabyMilestone milestone, DateTime completedDate) async {
    try {
      final req = await BabyApi.markMilestoneCompleted(
          milestone.id, completedDate.toIso8601String());

      if (req.success) {
        fetchMilestones();
      }

      showToast(req.detail, req.success);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to mark milestone: $e'.tr)),
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildMediaSection(InteractiveBabyMilestone milestone) {
    if (milestone.videoUrl != null) {
      final controller = videoControllers[milestone.videoUrl];
      if (controller != null && controller.value.isInitialized) {
        return Container(
          height: 250,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.black,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              alignment: Alignment.center,
              children: [
                AspectRatio(
                  aspectRatio: controller.value.aspectRatio,
                  child: VideoPlayer(controller),
                ),
                Positioned(
                  bottom: 10,
                  left: 10,
                  right: 10,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() {
                            if (controller.value.isPlaying) {
                              controller.pause();
                            } else {
                              controller.play();
                            }
                          });
                        },
                        icon: Icon(
                          controller.value.isPlaying
                              ? Icons.pause
                              : Icons.play_arrow,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      Expanded(
                        child: VideoProgressIndicator(
                          controller,
                          allowScrubbing: true,
                          colors: VideoProgressColors(
                            playedColor: Theme.of(context).primaryColor,
                            bufferedColor: Colors.grey,
                            backgroundColor: Colors.white.withOpacity(0.3),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        return Container(
          height: 250,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.grey[300],
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 10),
                Text('Loading video...'.tr),
              ],
            ),
          ),
        );
      }
    } else if (milestone.imageUrl != null) {
      return Container(
        height: 250,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: CachedNetworkImage(
            imageUrl: milestone.imageUrl!,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey[300],
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[300],
              child: Center(
                child: Icon(Icons.image_not_supported,
                    size: 50, color: Colors.grey),
              ),
            ),
          ),
        ),
      );
    } else {
      return Container(
        height: 250,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.grey[200],
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.child_care, size: 60, color: Colors.grey[400]),
              SizedBox(height: 10),
              Text(
                'No media available'.tr,
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildMilestoneCard(InteractiveBabyMilestone milestone) {
    final statusColor = _getStatusColor(milestone);
    final statusText = _getDateStatus(milestone);
    final isCompleted = milestone.completed != null;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Media Section
          _buildMediaSection(milestone),

          SizedBox(height: 20),

          // Title and Status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      milestone.milestone.isNotEmpty
                          ? milestone.milestone.tr
                          : 'Milestone ${milestone.id}'.tr,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Development Milestone'.tr,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Text(
                  statusText.tr,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 16),

          // Description
          if (milestone.description.isNotEmpty) ...[
            Text(
              milestone.description,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
            SizedBox(height: 20),
          ],

          // Expected Date Chip
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.calendar_today, size: 18, color: Colors.blue[600]),
                SizedBox(width: 8),
                Text(
                  'Expected: ${_formatDate(milestone.expectedDate)}'.tr,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.blue[800],
                  ),
                ),
              ],
            ),
          ),

          if (isCompleted) ...[
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, size: 18, color: Colors.green[600]),
                  SizedBox(width: 8),
                  Text(
                    'Completed: ${_formatDate(milestone.completed!)}'.tr,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.green[800],
                    ),
                  ),
                ],
              ),
            ),
          ],

          SizedBox(height: 24),

          // Action Button
          if (!isCompleted)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showMarkCompletedDialog(milestone),
                icon: Icon(Icons.check_circle_outline, size: 20),
                label: Text('Mark as Completed'.tr),
                style: ElevatedButton.styleFrom(
                  backgroundColor: statusColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPaginationIndicator() {
    final currentMilestones =
        showCompleted ? completedMilestones : pendingMilestones;

    if (currentMilestones.isEmpty) return SizedBox.shrink();

    return Column(
      children: [
        //  Row(
        //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //   children: [
        //    IconButton(onPressed: (){}, icon: Icon(Icons.arrow_back_ios_new)),
        //     IconButton(onPressed: (){}, icon: Icon(Icons.arrow_forward_ios))
        //   ],
        // ),
        Container(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            //  spacing: 15,
            children: [
              Container(
                color: Colors.grey[300],
                padding: EdgeInsets.all(2),
                child: InkWell(
                    onTap: () {
                      if (currentPageIndex == 0) {
                      } else {
                        setState(() {
                          currentPageIndex = currentPageIndex - 1;
                        });
                      }
                      pageController.animateToPage(
                        currentPageIndex,
                        duration: (const Duration(milliseconds: 300)),
                        curve: Curves.linear,
                      );
                    },
                    child: Center(
                        child: Icon(Icons.keyboard_double_arrow_left_sharp,
                            size: 18))),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  currentMilestones.length,
                  (index) => AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    margin: EdgeInsets.symmetric(horizontal: 2.5),
                    height: 5,
                    width: currentPageIndex == index ? 15 : 5,
                    decoration: BoxDecoration(
                      color: currentPageIndex == index
                          ? Theme.of(context).primaryColor
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              Container(
                  color: Colors.grey[300],
                  padding: EdgeInsets.all(2),
                  child: InkWell(
                    onTap: () {
                      if (currentPageIndex ==currentMilestones.length-1) {
                      } else {
                          setState(() {
                        currentPageIndex = currentPageIndex + 1;
                      });
                      }
                    
                      pageController.animateToPage(
                        currentPageIndex,
                        duration: (const Duration(milliseconds: 300)),
                        curve: Curves.linear,
                      );
                    },
                    child: Center(
                      child: Icon(
                        Icons.keyboard_double_arrow_right_sharp,
                        size: 18,
                      ),
                    ),
                  ))
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentMilestones =
        showCompleted ? completedMilestones : pendingMilestones;

    return Scaffold(
      appBar: AppBar(
        title: Text("Baby Milestones".tr),
      ),
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar with Toggle
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              if (showCompleted) {
                                setState(() {
                                  showCompleted = false;
                                  currentPageIndex = 0;
                                });
                                pageController.animateToPage(
                                  0,
                                  duration: Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                                _initializeVideoControllers();
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: !showCompleted
                                    ? Theme.of(context).primaryColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Pending'.tr,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: !showCompleted
                                      ? Colors.white
                                      : Colors.grey[600],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              if (!showCompleted) {
                                setState(() {
                                  showCompleted = true;
                                  currentPageIndex = 0;
                                });
                                pageController.animateToPage(
                                  0,
                                  duration: Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                                _initializeVideoControllers();
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: showCompleted
                                    ? Theme.of(context).primaryColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Completed'.tr,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: showCompleted
                                      ? Colors.white
                                      : Colors.grey[600],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: isLoading
                  ? const SkeletonPregnancyList()
                  : errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.error_outline,
                                  size: 64, color: Colors.red[300]),
                              SizedBox(height: 16),
                              Text('Error'.tr,
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500)),
                              SizedBox(height: 8),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 32),
                                child: Text(errorMessage!.tr,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 14, color: Colors.grey[500])),
                              ),
                              SizedBox(height: 24),
                              ElevatedButton(
                                  onPressed: fetchMilestones,
                                  child: Text('Retry'.tr)),
                            ],
                          ),
                        )
                      : currentMilestones.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.child_care,
                                      size: 64, color: Colors.grey[400]),
                                  SizedBox(height: 16),
                                  Text(
                                    showCompleted
                                        ? 'No completed milestones yet'.tr
                                        : 'No pending milestones'.tr,
                                    style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.grey[600],
                                        fontWeight: FontWeight.w500),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    showCompleted
                                        ? 'Completed milestones will appear here'
                                            .tr
                                        : 'All milestones are completed!'.tr,
                                    style: TextStyle(
                                        fontSize: 14, color: Colors.grey[500]),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              children: [
                                Expanded(
                                  child: PageView.builder(
                                    controller: pageController,
                                    onPageChanged: (index) {
                                      setState(() {
                                        currentPageIndex = index;
                                      });
                                    },
                                    itemCount: currentMilestones.length,
                                    itemBuilder: (context, index) {
                                      return SingleChildScrollView(
                                        child: _buildMilestoneCard(
                                            currentMilestones[index]),
                                      );
                                    },
                                  ),
                                ),
                                _buildPaginationIndicator(),
                              ],
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
