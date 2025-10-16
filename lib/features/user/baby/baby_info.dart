import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/features/user/baby/baby_dashboard/baby_dashboard.dart';
import 'package:savemom/features/user/baby/baby_immunization/baby_immunization_list.dart';
import 'package:savemom/features/user/baby/milestone/baby_milestone_list.dart';
import 'package:savemom/model/baby_record.dart';

class BabyInfo extends StatefulWidget {
  final BabyRecord record;
   BabyInfo({super.key, required this.record});

  @override
  State<BabyInfo> createState() => _BabyInfoState();
}

class _BabyInfoState extends State<BabyInfo> with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
  }


  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Baby Info'.tr),
      ),
      body: Column(
        children: [
          
          BabyDashboard(record: widget.record),

          Expanded(
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                                        Container(
            padding: const EdgeInsets.all(8.0),
            height: 70,
            child: TabBar(
              indicatorAnimation: TabIndicatorAnimation.elastic,
              tabs: [
              Container(
                height: 70,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.date_range),
                    SizedBox(width: 8),
                    Text("Immunization".tr),
                  ],
                ),
              ),
            

                            Container(
                height: 70,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.celebration),
                    SizedBox(width: 8),
                    Text("Milestones".tr),
                  ],
                ),
              ),
            ],
            controller: tabController,),
          ),
 
                  Expanded(
                    child: TabBarView(
                      controller: tabController,
                      children: [
                        BabyImmunizationList(
                  baby_record_id: widget.record.id, 
                  user_id: Userapi.getUserID()!),
                        BabyMilestoneList(birthId: widget.record.id,)
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}