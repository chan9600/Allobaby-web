import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:savemom/features/user/baby/edit_baby_popup.dart';
import 'package:savemom/model/baby_record.dart';
import 'package:intl/intl.dart';

class BabyDashboard extends StatefulWidget {
  BabyRecord record;
  
  BabyDashboard({super.key, required this.record});

  @override
  State<BabyDashboard> createState() => _BabyDashboardState();
}

class _BabyDashboardState extends State<BabyDashboard> {
  String get babyAge {
    final now = DateTime.now();
    final difference = now.difference(widget.record.deliveryDate);
    
    if (difference.inDays < 30) {
      return '${difference.inDays} days old';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      final remainingDays = difference.inDays % 30;
      if (remainingDays == 0) {
        return '${months}m old';
      } else {
        return '${months}m ${remainingDays}d old';
      }
    } else {
      final years = (difference.inDays / 365).floor();
      final remainingMonths = ((difference.inDays % 365) / 30).floor();
      if (remainingMonths == 0) {
        return '${years}y old';
      } else {
        return '${years}y ${remainingMonths}m old';
      }
    }
  }

  String get formattedDeliveryDate {
    return DateFormat("MMM d, yyyy").format(widget.record.deliveryDate);
  }

  String get weightDisplay {
    if (widget.record.weight != null) {
      return '${widget.record.weight!.toStringAsFixed(2)} kg';
    }
    return 'Not recorded';
  }

  String get conditionDisplay {
    return widget.record.condition ?? 'Healthy';
  }

  Color get conditionColor {
    switch (widget.record.condition?.toLowerCase()) {
      case 'critical':
        return Colors.red;
      case 'moderate':
        return Colors.orange;
      case 'healthy':
      case null:
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  IconData get genderIcon {
    switch (widget.record.gender?.toLowerCase()) {
      case 'male':
        return Icons.male;
      case 'female':
        return Icons.female;
      default:
        return Icons.child_care;
    }
  }

  Color get genderColor {
    switch (widget.record.gender?.toLowerCase()) {
      case 'male':
        return Colors.blue;
      case 'female':
        return Colors.pink;
      default:
        return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {

        print(widget.record.name);
        print(widget.record.gender);

        // return;
        showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        enableDrag: true,
        isDismissible: true,
        useSafeArea: true,
        builder: (context) {
          return EditBabyPopup(
            id: widget.record.id,
            onBabyEdited: (data) {
            widget.record.name = data['name'];
            widget.record.gender = data['gender'];

            Navigator.pop(context);

            setState(() {
              
            });
            

          },
          
          name: widget.record.name,
          birthDate: widget.record.deliveryDate,
          gender: widget.record.gender,
          );


        },
      );
      },
      child: Container(
        margin: const EdgeInsets.all(16),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              genderColor.withOpacity(0.8),
              genderColor.withOpacity(0.6),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.record.name.tr,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    genderIcon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Top row - Age and Birth Date
            Row(
              children: [
                Expanded(
                  child: _buildInfoCard(
                    'Age',
                    babyAge,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInfoCard(
                    'Birth Date',
                    formattedDeliveryDate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Middle row - Weight and Blood Group
            // Row(
            //   children: [
            //     Expanded(
            //       child: _buildInfoCard(
            //         'Weight',
            //         weightDisplay,
            //       ),
            //     ),
            //     const SizedBox(width: 12),
            //     Expanded(
            //       child: _buildInfoCard(
            //         'Blood Group',
            //         widget.record.bloodGroup ?? 'Unknown',
            //       ),
            //     ),
            //   ],
            // ),
            // const SizedBox(height: 12),
            
            // // Media section (if photos or videos exist)
            // if ((widget.record.photo?.isNotEmpty ?? false) || (widget.record.video?.isNotEmpty ?? false))
            //   ...[
            //     const SizedBox(height: 12),
            //     _buildMediaCard(),
            //   ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.tr,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value.tr,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Condition'.tr,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                conditionDisplay.tr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMediaCard() {
    final photoCount = widget.record.photo?.length ?? 0;
    final videoCount = widget.record.video?.length ?? 0;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Media'.tr,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$photoCount photos, $videoCount videos'.tr,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.photo_library,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}