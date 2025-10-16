import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/features/user/baby/add_baby_popup.dart';
import 'package:savemom/features/user/baby/baby_info.dart';
import 'package:savemom/model/baby_record.dart';
import 'package:savemom/components/skeleton/skeleton_baby_list.dart';

class BabyRecordList extends StatefulWidget {
  const BabyRecordList({super.key});

  @override
  State<BabyRecordList> createState() => _BabyRecordListState();
}

class _BabyRecordListState extends State<BabyRecordList> {
  Key _futureBuilderKey = UniqueKey();
  
  void _refreshData() {
    setState(() {
      _futureBuilderKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title:  Text(
          'Baby Records'.tr,
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {

          showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          enableDrag: true,
          isDismissible: true,
          useSafeArea: true,
          
          builder:(context) {
            return AddBabyPopup(onBabyAdded: (){
              _refreshData();
              Navigator.of(context).pop();
            },);
          },);
          
        },
      label: Text("Add Baby".tr),
      icon: const Icon(Icons.add),
      ),

      body: FutureBuilder<APIResponse>(
        key: _futureBuilderKey, // Add key to force rebuild
        future: PregnancyApi.getBirthRecords(Userapi.getUserID()),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SkeletonBabyList(itemCount: 3);
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading records'.tr,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}'.tr,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshData,
                    child:  Text('Retry'.tr),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasData) {
            final data = snapshot.data!;
            final bool success = data.success;
            final List<dynamic> items = data.items ?? [];

            if (!success || items.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.baby_changing_station,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'No baby records found'.tr,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Baby records will appear here once available'.tr,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            final records = items.map((item) => BabyRecord.fromJson(item)).toList();
            
            return RefreshIndicator(
              onRefresh: () async {
                _refreshData();
                // Small delay to ensure the refresh animation completes
                await Future.delayed(const Duration(milliseconds: 500));
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: records.length,
                itemBuilder: (context, index) {
                  return BabyRecordCard(
                    record: records[index],
                    onRecordUpdated: _refreshData, // Pass refresh callback
                  );
                },
              ),
            );
          } else {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.baby_changing_station,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No baby records found'.tr,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshData,
                    child:  Text('Refresh'.tr),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
class BabyRecordCard extends StatelessWidget {
  final BabyRecord record;
  final VoidCallback? onRecordUpdated;

  const BabyRecordCard({
    super.key, 
    required this.record,
    this.onRecordUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          Get.to(() => BabyInfo(record: record));
          if (onRecordUpdated != null) {
            onRecordUpdated!();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Baby Image
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: Colors.pink[50],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: record.photo?.isNotEmpty == true
                      ? Image.network(
                          record.photo!.first,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildDefaultAvatar();
                          },
                        )
                      : _buildDefaultAvatar(),
                ),
              ),
              const SizedBox(width: 16),
              
              // Baby Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Baby Name
                    Text(
                      record.name.tr,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    
                    // Age
                    Text(
                      _calculateAge(record.deliveryDate),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    
                    // Gender
                    Row(
                      children: [
                        Icon(
                          record.gender?.toLowerCase() == 'male' 
                            ? Icons.boy 
                            : record.gender?.toLowerCase() == 'female'
                              ? Icons.girl
                              : Icons.baby_changing_station,
                          color: record.gender?.toLowerCase() == 'male' 
                            ? Colors.blue[400]
                            : record.gender?.toLowerCase() == 'female'
                              ? Colors.pink[400]
                              : Colors.grey[400],
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          record.gender?.toUpperCase() ?? 'N/A'.tr,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Arrow Icon
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey[400],
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.pink[50],
        borderRadius: BorderRadius.circular(30),
      ),
      child: Icon(
        record.gender?.toLowerCase() == 'male' 
          ? Icons.boy 
          : record.gender?.toLowerCase() == 'female'
            ? Icons.girl
            : Icons.baby_changing_station,
        color: record.gender?.toLowerCase() == 'male' 
          ? Colors.blue[400]
          : record.gender?.toLowerCase() == 'female'
            ? Colors.pink[400]
            : Colors.grey[400],
        size: 30,
      ),
    );
  }

  String _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    final difference = now.difference(birthDate);
    
    final years = (difference.inDays / 365).floor();
    final months = ((difference.inDays % 365) / 30).floor();
    final days = difference.inDays % 30;
    
    if (years > 0) {
      if (months > 0) {
        return '$years year${years > 1 ? 's' : ''}, $months month${months > 1 ? 's' : ''}';
      }
      return '$years year${years > 1 ? 's' : ''} old';
    } else if (months > 0) {
      return '$months month${months > 1 ? 's' : ''} old';
    } else {
      return '$days day${days > 1 ? 's' : ''} old';
    }
  }
}