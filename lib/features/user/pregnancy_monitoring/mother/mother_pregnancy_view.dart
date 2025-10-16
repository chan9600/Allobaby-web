import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/components/reusable/list_tile.dart';
import 'package:savemom/features/health_profile/parent_view.dart';
import 'package:savemom/features/user/anc_calendar/anc_calendar.dart';
import 'package:savemom/features/user/immunization/mother/mother_immunization_list.dart';
import 'package:savemom/features/user/lab_test_checklist/mother_lab_test_checklist.dart';
import 'package:savemom/features/user/pregnancy_dashboard/pregnancy_dashboard.dart';

class MotherPregnancyView extends StatefulWidget {
  final String userId;
  final PregnancyInfo? pregnancyInfo;

  const MotherPregnancyView({
    super.key,
    required this.userId,
    this.pregnancyInfo,
  });

  @override
  State<MotherPregnancyView> createState() => _MotherPregnancyViewState();
}

class _MotherPregnancyViewState extends State<MotherPregnancyView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Widget selectPageView2 = const SizedBox();

  void _openDrawer(Widget page) {
    setState(() {
      selectPageView2 = page;
    });

    // Ensure drawer opens after rebuild
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scaffoldKey.currentState?.openEndDrawer();
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: Drawer(
        shape: const RoundedRectangleBorder(),
        child: selectPageView2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ParentView(),
              const SizedBox(height: 20),
              Text(
                "Pregnancy Monitoring".tr,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: getPrimaryColor(context),
                ),
              ),
              const SizedBox(height: 12),
              buildStandardTile(
                "icons/calendar.png",
                "ANC Calendar",
                "View ANC Calendar",
                () {
                  if (width < 600) {
                    Get.to(() => AncCalendar(userId: widget.userId));
                  } else {
                    _openDrawer(AncCalendar(userId: widget.userId));
                  }
                },
                context,
              ),
              const SizedBox(height: 8),
              buildStandardTile(
                "icons/immunization.png",
                "Vaccine List",
                "View Mother's Vaccine List",
                () {
                  if (width < 600) {
                    Get.to(() =>
                        MotherImmunizationList(user_id: widget.userId));
                  } else {
                    _openDrawer(
                        MotherImmunizationList(user_id: widget.userId));
                  }
                },
                context,
              ),
              const SizedBox(height: 8),
              buildStandardTile(
                "icons/bloodtest.png",
                "Lab Test Checklist",
                "View Mother's Lab Test Checklist",
                () {
                  if (width < 600) {
                    Get.to(() =>
                        MotherLabTestChecklist(user_id: widget.userId));
                  } else {
                    _openDrawer(
                        MotherLabTestChecklist(user_id: widget.userId));
                  }
                },
                context,
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}
