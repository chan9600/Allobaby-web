

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:savemom/api/requests/BabyCryAPI.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/utils/date_time.dart';

// Global Audio Manager
class GlobalAudioManager extends GetxController {
  final Rx<String?> currentlyPlayingId = Rx<String?>(null);

  void setCurrentlyPlaying(String? id) {
    currentlyPlayingId.value = id;
  }
  
  bool isCurrentlyPlaying(String id) {
    return currentlyPlayingId.value == id;
  }
}

// GetX Controller for Cry History
class CryHistoryController extends GetxController {
  final RxList cryHistory = [].obs;
  final RxBool isLoading = true.obs;
  final RxBool sortAscending = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCrys();
  }

  Future<void> fetchCrys() async {
    isLoading.value = true;
    try {
      final data = await Babycryapi.getcrys();
      cryHistory.value = data.items;
    } catch (e) {
      print('Error fetching cry history: $e');
      Get.snackbar(
        'Error'.tr,
        'Failed to load cry history'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void sortList() {
    sortAscending.value = !sortAscending.value;
    cryHistory.sort((a, b) {
      final DateTime dateA = DateTime.parse(a['createdAt']);
      final DateTime dateB = DateTime.parse(b['createdAt']);
      return sortAscending.value
          ? dateA.compareTo(dateB)
          : dateB.compareTo(dateA);
    });
  }

  String getReasonEmoji(String reason) {
    switch (reason) {
      case 'Hungry Cry':
        return '🍼';
      case 'Sleepy Cry':
        return '😴';
      case 'Pain Cry':
        return '🤕';
      case 'Discomfort Cry':
        return '😣';
      case 'Colic Cry':
        return '😢';
      default:
        return '👶';
    }
  }

  Future<void> deleteCry(dynamic id) async {
    try {
      final req = await Babycryapi.deleteCry(id);
      if (req.success) {
        showToast("Deleted Successfully", true);
        await fetchCrys();
      } else {
        showToast("Please Try Again Later", false);
      }
    } catch (e) {
      print('Error deleting cry: $e');
      showToast("Error Deleting Cry", false);
    }
  }
}

// Individual Audio Controller for each CryTile
class CryTileAudioController extends GetxController {
  final AudioPlayer audioPlayer = AudioPlayer();
  final RxBool isPlaying = false.obs;
  final RxBool isExpanded = false.obs;
  final RxBool isLoading = false.obs;
  final Rx<Duration?> duration = Rx<Duration?>(null);
  final Rx<Duration> position = Duration.zero.obs;
  final String cryId;
  final String audioUrl;
  
  CryTileAudioController({required this.cryId, required this.audioUrl});
  
  @override
  void onInit() {
    super.onInit();
    _setupAudioPlayer();
  }
  
  void _setupAudioPlayer() {
    audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        // Reset the player when audio completes
        resetPlayer();
      }
    });

    audioPlayer.positionStream.listen((pos) {
      // Only update if the difference is significant to reduce rebuilds
      if ((position.value.inMilliseconds - pos.inMilliseconds).abs() > 200) {
        position.value = pos;
      }
    });

    audioPlayer.durationStream.listen((dur) {
      duration.value = dur;
    });
  }
  
  // Reset player state completely
  Future<void> resetPlayer() async {
    try {
      isPlaying.value = false;
      position.value = Duration.zero;
      
      // Actually seek to position zero to ensure next play starts from beginning
      await audioPlayer.seek(Duration.zero);
      
      // Clear global playing state if this was the playing audio
      final globalManager = Get.find<GlobalAudioManager>();
      if (globalManager.isCurrentlyPlaying(cryId)) {
        globalManager.setCurrentlyPlaying(null);
      }
    } catch (e) {
      print('Error resetting player: $e');
    }
  }
  
  Future<void> togglePlay() async {
    try {
      final globalManager = Get.find<GlobalAudioManager>();
      
      // If another audio is playing, pause it first
      if (globalManager.currentlyPlayingId.value != null && 
          globalManager.currentlyPlayingId.value != cryId) {
        // Find the controller of the currently playing audio and pause it
        final String tag = 'audio_controller_${globalManager.currentlyPlayingId.value}';
        if (Get.isRegistered<CryTileAudioController>(tag: tag)) {
          final otherController = Get.find<CryTileAudioController>(tag: tag);
          await otherController.pauseAudio();
        }
      }
      
      if (isPlaying.value) {
        await pauseAudio();
      } else {
        await playAudio();
      }
    } catch (e) {
      print('Error toggling play: $e');
      isPlaying.value = false;
      isLoading.value = false;
      Get.snackbar(
        'Error'.tr,
        'Error playing audio'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
  
  Future<void> playAudio() async {
    try {
      // Prevent multiple rapid taps
      if (isLoading.value || audioPlayer.processingState == ProcessingState.loading) {
        return;
      }
      
      isLoading.value = true;
      isExpanded.value = true;
      
      // Set as the globally playing audio
      final globalManager = Get.find<GlobalAudioManager>();
      globalManager.setCurrentlyPlaying(cryId);
      
      // Initialize if needed
      if (audioPlayer.processingState == ProcessingState.idle) {
        await audioPlayer.setUrl(audioUrl);
      }
      
      // Ensure we're starting from the beginning if the audio was previously completed
      if (audioPlayer.processingState == ProcessingState.completed) {
        await audioPlayer.seek(Duration.zero);
      }
      
      // Mark as playing before actually playing to update UI immediately
      isPlaying.value = true;
      isLoading.value = false;
      
      await audioPlayer.play();
    } catch (e) {
      print('Error playing audio: $e');
      isPlaying.value = false;
      isLoading.value = false;
      rethrow;
    }
  }
  
  Future<void> pauseAudio() async {
    try {
      await audioPlayer.pause();
      isPlaying.value = false;
      
      // Clear global playing state if this was the playing audio
      final globalManager = Get.find<GlobalAudioManager>();
      if (globalManager.isCurrentlyPlaying(cryId)) {
        globalManager.setCurrentlyPlaying(null);
      }
    } catch (e) {
      print('Error pausing audio: $e');
      rethrow;
    }
  }
  
  void toggleExpand() {
    isExpanded.value = !isExpanded.value;
  }
  
  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
  
  @override
  void onClose() {
    audioPlayer.dispose();
    super.onClose();
  }
}

// Individual Cry Tile Component
class CryTile extends StatelessWidget {
  final dynamic cry;
  final Color primaryColor;
  final Function(String) onDelete;
  
  const CryTile({
    required this.cry,
    required this.primaryColor,
    required this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Register a unique controller for this tile
    final String controllerTag = 'audio_controller_${cry['id']}';
    if (!Get.isRegistered<CryTileAudioController>(tag: controllerTag)) {
      Get.put(
        CryTileAudioController(
          cryId: cry['id'],
          audioUrl: cry['audioLink'],
        ),
        tag: controllerTag,
      );
    }
    
    final audioController = Get.find<CryTileAudioController>(tag: controllerTag);
    final cryController = Get.find<CryHistoryController>();
    
    final DateTime createdAt = formatDateTime(cry['createdAt']);
    final String formattedDate = DateFormat('MMM dd, yyyy').format(createdAt);
    final String formattedTime = DateFormat('hh:mm a').format(createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: () => audioController.toggleExpand(),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Color(0xffFFF0F1),
              ],
            ),
          ),
          child: Column(
            children: [
              Slidable(
                key: Key(cry['id'].toString()),
                endActionPane: ActionPane(
                  motion: ScrollMotion(),
                  children: [
                    SlidableAction(
                      onPressed: (BuildContext context) async {
                        Loadingbar.use("Deleting Cry", () async {
                          await onDelete(cry["id"]);
                        });
                      },
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      icon: Icons.delete,
                      label: 'Delete',
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.all(16),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        cryController.getReasonEmoji(cry['text']).tr,
                        style: TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  title: Text(
                    "${cry['text']}".tr,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: primaryColor,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.calendar_today,
                              size: 14, color: Colors.black54),
                          SizedBox(width: 4),
                          Text(
                            formattedDate.tr,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          SizedBox(width: 16),
                          Icon(Icons.access_time,
                              size: 14, color: Colors.black54),
                          SizedBox(width: 4),
                          Text(
                            formattedTime.tr,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Obx(() {
                    final isLoading = audioController.isLoading.value;
                    
                    if (isLoading) {
                      return SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                          strokeWidth: 2,
                        ),
                      );
                    }
                    
                    return IconButton(
                      icon: Icon(
                        audioController.isPlaying.value
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_filled,
                        color: primaryColor,
                        size: 32,
                      ),
                      onPressed: () => audioController.togglePlay(),
                    );
                  }),
                ),
              ),
              // Audio Player Controls
              Obx(() {
                if (audioController.isExpanded.value) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: AudioControls(controllerTag: controllerTag),
                  );
                } else {
                  return SizedBox.shrink();
                }
              }),
            ],
          ),
        ),
      ),
    );
  }
}

// Audio Controls Component
class AudioControls extends StatelessWidget {
  final String controllerTag;
  final Color primaryColor = Color(0xffFF626F);
  
  AudioControls({
    required this.controllerTag,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final audioController = Get.find<CryTileAudioController>(tag: controllerTag);
    
    return Column(
      children: [
        Obx(() {
          final position = audioController.position.value;
          final duration = audioController.duration.value ?? Duration.zero;
          final max = duration.inSeconds.toDouble();
          
          return SliderTheme(
            data: SliderThemeData(
              activeTrackColor: primaryColor,
              inactiveTrackColor: primaryColor.withOpacity(0.2),
              thumbColor: primaryColor,
              overlayColor: primaryColor.withOpacity(0.1),
            ),
            child: Slider(
              value: position.inSeconds.toDouble().clamp(0, max == 0 ? 1 : max),
              max: max == 0 ? 1 : max,
              onChanged: (value) {
                audioController.audioPlayer.seek(Duration(seconds: value.toInt()));
              },
            ),
          );
        }),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Obx(() {
            final position = audioController.position.value;
            final duration = audioController.duration.value ?? Duration.zero;
            
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  audioController.formatDuration(position).tr,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                Text(
                  audioController.formatDuration(duration).tr,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}

// Main CryHistory Widget
class CryHistory extends StatelessWidget {
  final primaryColor = Color(0xffFF626F);

  CryHistory({super.key});
  
  @override
  Widget build(BuildContext context) {
    // Initialize global controllers
    if (!Get.isRegistered<GlobalAudioManager>()) {
      Get.put(GlobalAudioManager());
    }
    if (!Get.isRegistered<CryHistoryController>()) {
      Get.put(CryHistoryController());
    }
    
    final cryController = Get.find<CryHistoryController>();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Cry History".tr,
          style: GoogleFonts.poppins(
            color: primaryColor,
          ),
        ),
        actions: [
          Obx(() => IconButton(
            icon: Icon(
              cryController.sortAscending.value ? Icons.arrow_upward : Icons.arrow_downward,
              color: primaryColor,
            ),
            onPressed: cryController.sortList,
          )),
        ],
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      body: Obx(() {
        if (cryController.isLoading.value) {
          return Center(child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
          ));
        }
        
        if (cryController.cryHistory.isEmpty) {
          return Center(
            child: Text(
              "No cry history found".tr,
              style: GoogleFonts.poppins(
                color: Colors.black54,
                fontSize: 16,
              ),
            ),
          );
        }
        
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: cryController.cryHistory.length,
          itemBuilder: (context, index) {
            return CryTile(
              cry: cryController.cryHistory[index],
              primaryColor: primaryColor,
              onDelete: (id) => cryController.deleteCry(id),
            );
          },
        );
      }),
    );
  }
}