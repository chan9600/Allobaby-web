import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/spacings.dart';
import 'package:savemom/components/reusable/summary_card_modern.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/data/weekly_summart.dart';
import 'package:savemom/features/health_profile/heath_monitoring.dart';
import 'package:savemom/features/user/pregnancy_dashboard/pregnancy_dashboard.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/pregnancy_info_horizontal_tile.dart';
import 'package:savemom/utils/date_time.dart';

class BabyPregnancyView extends StatelessWidget {
  final PregnancyInfo? pregnancyInfo;
  const BabyPregnancyView({super.key, this.pregnancyInfo});

  @override
  Widget build(BuildContext context) {
    int currentWeek = pregnancyInfo != null ? calculateWeekDifference(pregnancyInfo!.lmpDate) : 0;
    return SingleChildScrollView(

      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 0),
            buildBabyInfo(context, pregnancyInfo!.lmpDate),
            mediumSpacingBox(),
            PregnancyInfoHorizontalTile(pregnancyInfo: pregnancyInfo),
            mediumSpacingBox(),
            Text(
              "Pregnancy Summary".tr,
              style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: getPrimaryColor(context),
                      ),
            
            ),
            SizedBox(height: 8),
            PregnancySummaryHorizontalList(currentWeek: currentWeek-1),
            SizedBox(height: 70,)
          ],
        ),
      ),
    );
  }

  Widget buildBabyInfo(BuildContext context, DateTime datetime) {
    return Center(
      child: Column(
        children: [
          SizedBox(
              width: 180,
              child: Image.asset(
                "assets/bottomsheet/water/baby.png",
              )),
          Text(
            getPregnancyDuration(datetime).tr,
            style: TextStyle(
                fontSize: 20,
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class PregnancySummaryHorizontalList extends StatefulWidget {
  final int currentWeek;
  const PregnancySummaryHorizontalList({Key? key, required this.currentWeek}) : super(key: key);

  @override
  State<PregnancySummaryHorizontalList> createState() => _PregnancySummaryHorizontalListState();
}

class _PregnancySummaryHorizontalListState extends State<PregnancySummaryHorizontalList> {


  // Helper to truncate summary with ellipsis for card preview
  String _truncateWithEllipsis(String text, int maxLines, BuildContext context) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: Theme.of(context).textTheme.bodyMedium),
      maxLines: maxLines,
      textDirection: TextDirection.ltr,
      ellipsis: '…',
    )..layout(maxWidth: cardWidth - 32);
    if (textPainter.didExceedMaxLines) {
      // Find the end offset of the last visible line
      final pos = textPainter.getPositionForOffset(Offset(cardWidth - 32, textPainter.preferredLineHeight * (maxLines - 1)));
      int endOffset = pos.offset;
      if (endOffset < text.length) {
        return text.substring(0, endOffset).trimRight() + '…';
      }
    }
    return text;
  }
  late final PageController _pageController;
  final double cardWidth = 320;
  final double cardPadding = 12;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: (widget.currentWeek).clamp(0, weeklysummary.length - 1));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: PageView.builder(
        controller: _pageController,
        itemCount: weeklysummary.length,
        itemBuilder: (context, idx) {
          int week = idx;
          bool isCurrent = week == widget.currentWeek;
          String summary = weeklysummary[week];
          return Center(
            child: GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  builder: (context) {
                    return DraggableScrollableSheet(
                      expand: false,
                      initialChildSize: 0.7,
                      minChildSize: 0.4,
                      maxChildSize: 0.95,
                      builder: (context, scrollController) {
                        return SingleChildScrollView(
                          controller: scrollController,
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      isCurrent
                                          ? ("This Week".tr + " (Week ".tr+(week+1).toString()+")".tr)
                                          : ("Week "+(week+1).toString().tr),
                                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.close),
                                    onPressed: () => Navigator.of(context).pop(),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),
                              Text(
                                summary.tr,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              SizedBox(height: 24),
                              Text(
                                "Weekly Tip".tr,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
              child: Container(
               
                child: SummaryCardModern(
                  maxHeight: 150,
                  maxLines: 3,
                  title: isCurrent
                      ? ("This Week".tr + " (Week "+(week+1).toString()+")")
                      : ("Week "+(week+1).toString()),
                  desc: summary,
                  tip: "Weekly Tip".tr,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


