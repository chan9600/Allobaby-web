import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:localstorage/localstorage.dart';
import 'package:savemom/api/requests/ContentApi.dart';
import 'package:savemom/model/home_content.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';

class ActionBar extends StatefulWidget {
  int likeCount;
  int viewCount;
  final HomeContent content;
  final int shareCount;
  final int commentCount;
  final List<Map<String, dynamic>> actions;
  final int id;

  ActionBar({
    super.key,
    required this.content,
    required this.likeCount,
    required this.viewCount,
    required this.shareCount,
    required this.commentCount,
    required this.actions,
    required this.id,
  });

  @override
  State<ActionBar> createState() => _ActionBarState();
}

class _ActionBarState extends State<ActionBar> with TickerProviderStateMixin {
  late int likeCount;
  bool isLiked = false;
  bool isSpeaking = false;
  bool isPaused = false;
  bool showActionsMenu = false;
  double currentProgress = 0.0;
  double totalDuration = 0.0;
  String currentTimeText = "00:00";
  String totalTimeText = "00:00";
  Timer? progressTimer;
  String fullTextToSpeak = "";
  
  late AnimationController _animationController;
  late AnimationController _progressAnimationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _progressHeightAnimation;

  FlutterTts flutterTts = FlutterTts();

  Future<void> _initTts() async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);

    flutterTts.setCompletionHandler(() {
      _stopProgress();
      setState(() {
        isSpeaking = false;
        isPaused = false;
        currentProgress = 0.0;
        currentTimeText = "00:00";
      });
      _progressAnimationController.reverse();
    });

    flutterTts.setErrorHandler((msg) {
      _stopProgress();
      setState(() {
        isSpeaking = false;
        isPaused = false;
        currentProgress = 0.0;
        currentTimeText = "00:00";
      });
      _progressAnimationController.reverse();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Text-to-speech error occurred'.tr),
          backgroundColor: Colors.red,
        ),
      );
    });

    // Set up progress handler
    flutterTts.setProgressHandler((String text, int start, int end, String word) {
      if (fullTextToSpeak.isNotEmpty && !isPaused) {
        double progress = end / fullTextToSpeak.length;
        setState(() {
          currentProgress = progress.clamp(0.0, 1.0);
          currentTimeText = _formatTime((progress * totalDuration).round());
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _initTts();
    likeCount = widget.likeCount;
    isLiked = localStorage.getItem(widget.id.toString()) == null ? false : true;
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _progressAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _progressHeightAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  double _estimateReadingTime(String text) {
    // Estimate reading time based on average words per minute (150-200 WPM for TTS)
    int wordCount = text.split(' ').length;
    double wordsPerSecond = 2.5; // Approximately 150 WPM
    return wordCount / wordsPerSecond;
  }

  void _startProgress() {
    progressTimer = Timer.periodic(Duration(milliseconds: 100), (timer) {
      if (!isPaused && isSpeaking) {
        // This will be handled by the TTS progress handler
        // But we keep this as a fallback
      }
    });
  }

  void _stopProgress() {
    progressTimer?.cancel();
    progressTimer = null;
  }

  Future<void> _speak() async {
    if (isSpeaking && !isPaused) {
      // Pause
      await flutterTts.pause();
      setState(() {
        isPaused = true;
      });
      return;
    }

    if (isPaused) {
      // Resume (TTS doesn't have resume, so we'll restart from current position)
      setState(() {
        isPaused = false;
      });
      // await flutterTts.start
      // For now, we'll just continue - full resume would require storing position
          setState(() {
      isSpeaking = true;
      isPaused = false;
      currentProgress = 0.0;
      currentTimeText = "00:00";
    });
    await flutterTts.stop();
      // return;
    }

    // Start new playback
    fullTextToSpeak = "${widget.content.title}. ${widget.content.description}";
    totalDuration = _estimateReadingTime(fullTextToSpeak);
    totalTimeText = _formatTime(totalDuration.round());
    
    
    setState(() {
      isSpeaking = true;
      isPaused = false;
      currentProgress = 0.0;
      currentTimeText = "00:00";
    });
    
    _progressAnimationController.forward();
    _startProgress();
    await flutterTts.speak(fullTextToSpeak);
  }

  Future<void> _stopSpeaking() async {
    await flutterTts.stop();
    _stopProgress();
    setState(() {
      isSpeaking = false;
      isPaused = false;
      currentProgress = 0.0;
      currentTimeText = "00:00";
    });
    _progressAnimationController.reverse();
  }

  void _onProgressChanged(double value) {
    return;
    setState(() {
      currentProgress = value;
      currentTimeText = _formatTime((value * totalDuration).round());
    });
    
    // For scrubbing, we'd need to implement text chunking and restart from position
    // This is a simplified version - full implementation would require more complex logic
    // if (isSpeaking) {
    //   _stopSpeaking();
    //   // In a full implementation, you'd restart from the scrubbed position
    // }
  }

  void _toggleLike() {
    if (isLiked == false) {
      Contentapi.increaseLikeCount(widget.content.id).then((response) {
        if (response.success) {
          widget.content.likeCount = widget.content.likeCount + 1;
          setState(() {
            likeCount++;
            isLiked = true;
            localStorage.setItem(widget.id.toString(), "dk");
          });
        }
      });
    }
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      debugPrint('Could not launch $url');
    }
  }

  void _toggleActionsMenu() {
    setState(() {
      showActionsMenu = !showActionsMenu;
    });
    
    if (showActionsMenu) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  Widget _buildProgressBar() {
    return AnimatedBuilder(
      animation: _progressHeightAnimation,
      builder: (context, child) {
        return SizedBox(
          height: _progressHeightAnimation.value * 150,
          child: _progressHeightAnimation.value > 0.1 ? Column(
            children: [
              // Progress bar
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: Colors.blue.shade600,
                        inactiveTrackColor: Colors.blue.shade100,
                        thumbColor: Colors.blue.shade700,
                        overlayColor: Colors.blue.shade100,
                        trackHeight: 4.0,
                        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8.0),
                      ),
                      child: Slider(
                        value: currentProgress,
                        onChanged: _onProgressChanged,
                        
                        
                        min: 0.0,
                        max: 1.0,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          currentTimeText.tr,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          totalTimeText.tr,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Audio controls
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: _stopSpeaking,
                      icon: Icon(Icons.stop, size: 24),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.grey.shade100,
                      ),
                    ),
                    SizedBox(width: 16),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade600, Colors.blue.shade700],
                        ),
                      ),
                      child: IconButton(
                        onPressed: _speak,
                        icon: Icon(
                          isPaused ? Icons.play_arrow : Icons.pause,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.volume_up,
                            size: 16,
                            color: Colors.blue.shade700,
                          ),
                          SizedBox(width: 4),
                          Text(
                            isPaused ? 'Paused'.tr : 'Playing'.tr,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ) : SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildSpeakButton() {
    if (isSpeaking) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [Colors.blue.shade600, Colors.blue.shade700],
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: _speak,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isPaused ? Icons.play_arrow : Icons.pause,
                    color: Colors.white,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    isPaused ? 'Restart'.tr : 'Stop'.tr,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            Colors.blue.shade50,
            Colors.blue.shade100,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: _speak,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.play_circle_filled,
                  color: Colors.blue.shade700,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Play'.tr,
                  style: TextStyle(
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionsDropUp() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Action trigger button
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              colors: [Colors.green.shade600, Colors.green.shade700],
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: _toggleActionsMenu,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Actions'.tr,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(width: 4),
                    AnimatedRotation(
                      turns: showActionsMenu ? 0.5 : 0,
                      duration: Duration(milliseconds: 200),
                      child: Icon(
                        Icons.keyboard_arrow_up,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Drop-up menu
        if (showActionsMenu)
          Positioned(
            bottom: 45,
            right: 0,
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  alignment: Alignment.bottomRight,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Container(
                      constraints: BoxConstraints(minWidth: 120),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 10,
                            offset: Offset(0, -4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: widget.actions.map((action) {
                          final label = action['label'] ?? 'Action';
                          final url = action['url'] ?? '';
                          final color = action['color'] ?? '#4CAF50';
                          
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                _toggleActionsMenu();
                                if (url.isNotEmpty) {
                                  _launchUrl(url);
                                } else {
                                  debugPrint("Action pressed: $label");
                                }
                              },
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: _hexToColor(color),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                       "${ label}".tr,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.open_in_new,
                                      size: 16,
                                      color: Colors.grey.shade600,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _stopProgress();
    flutterTts.stop();
    _animationController.dispose();
    _progressAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (showActionsMenu) {
          _toggleActionsMenu();
        }
      },
      child: Card(
        elevation: isSpeaking ? 8.0 : 4.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            // Progress bar section (only visible when speaking)
            _buildProgressBar(),
            
            // Main action bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left side - Like and View count
                  Row(
                    children: [
                      _likeButton(),
                      const SizedBox(width: 15),
                      // _iconWithText(Icons.remove_red_eye_outlined, widget.viewCount),
                      _buildSpeakButton(),

                    ],
                  ),



                  
                  // Right side - Actions and Play button
                  Row(
                    children: [
                      // Actions (if any)
                      if (widget.actions.isEmpty)
                       _singleActionButton({"label":"Thanks","url":"https://razorpay.me/@savemom"}),
                      if (widget.actions.isNotEmpty) ...[
                        if (widget.actions.length == 1)
                          _singleActionButton(widget.actions.first)
                        else
                          _buildActionsDropUp(),
                        const SizedBox(width: 12),
                      ],
                      
                      // Play button (always rightmost)
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _likeButton() {


    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            Colors.blue.shade50,
            Colors.blue.shade100,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: _toggleLike,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: Colors.red.shade700,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  '$likeCount'.tr,
                  style: TextStyle(
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return InkWell(
      onTap: _toggleLike,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: EdgeInsets.all(4),
        child: Row(
          children: [
            AnimatedSwitcher(
              duration: Duration(milliseconds: 200),
              child: Icon(
                isLiked ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(isLiked),
                size: 20,
                color: isLiked ? Colors.red : Colors.grey.shade600,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$likeCount',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconWithText(IconData icon, int count) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Colors.grey.shade600,
        ),
        const SizedBox(width: 6),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget _singleActionButton(Map<String, dynamic> action) {
    final label = action['label'] ?? 'Action';
    final color = action['color'] ?? '#4CAF50';
    final url = action['url'] ?? '';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          colors: [
            _hexToColor(color),
            _hexToColor(color).withOpacity(0.8),
          ],
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            if (url.isNotEmpty) {
              _launchUrl(url);
            } else {
              debugPrint("Action pressed: $label");
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              "${label}".tr,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
}