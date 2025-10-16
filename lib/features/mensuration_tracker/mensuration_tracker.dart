import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/components/loading_bar.dart';

class MensurationTracker extends StatefulWidget {
  final DateTime? initialLmpDate;
  final int? initialCycleLength;

  MensurationTracker({
    super.key,
    this.initialLmpDate,
    this.initialCycleLength,
  });

  @override
  State<MensurationTracker> createState() => _MensurationTrackerState();
}

class _MensurationTrackerState extends State<MensurationTracker> {
  late DateTime latestLmpDate;
  late int averageCycleLength;

  @override
  void initState() {
    super.initState();
    final mainController = Get.find<MainController>();

    // Use real data from MainController or fallback to provided/default values
    latestLmpDate = widget.initialLmpDate ??
        mainController.healthData?.lmpDate ??
        DateTime.now().subtract(Duration(days: 15));

    averageCycleLength = widget.initialCycleLength ??
        mainController.healthData?.averageCycle?.toInt() ??
        28;
  }

  // Calculate effective LMP date (adjusts if current date has passed next period)
  DateTime get effectiveLmpDate {
    DateTime currentLmp = latestLmpDate;
    while (currentLmp
        .add(Duration(days: averageCycleLength))
        .isBefore(DateTime.now())) {
      currentLmp = currentLmp.add(Duration(days: averageCycleLength));
    }
    return currentLmp;
  }

  // Calculate menstrual cycle data
  DateTime get nextPeriodDate =>
      effectiveLmpDate.add(Duration(days: averageCycleLength));
  DateTime get ovulationDate =>
      effectiveLmpDate.add(Duration(days: (averageCycleLength / 2).round()));
  DateTime get fertilityWindowStart =>
      ovulationDate.subtract(Duration(days: 5));
  DateTime get fertilityWindowEnd => ovulationDate.add(Duration(days: 1));

  int get currentCycleDay {
    final daysSinceLMP = DateTime.now().difference(effectiveLmpDate).inDays;
    final cycleDay = (daysSinceLMP % averageCycleLength);
    return cycleDay + 1;
  }

  double get cycleProgress =>
      (currentCycleDay / averageCycleLength).clamp(0.0, 1.0);

  // Check if period is overdue (based on original LMP + cycle length)
  DateTime get originalNextPeriodDate =>
      latestLmpDate.add(Duration(days: averageCycleLength));
  bool get isPeriodOverdue => DateTime.now().isAfter(originalNextPeriodDate);
  int get overdueDays => isPeriodOverdue
      ? DateTime.now().difference(originalNextPeriodDate).inDays
      : 0;

  String get currentPhase {
    if (currentCycleDay <= 5) return "Menstrual";
    if (currentCycleDay <= 13) return "Follicular";
    if (currentCycleDay <= 15) return "Ovulation";
    return "Luteal".tr;
  }

  Color get phaseColor {
    switch (currentPhase) {
      case "Menstrual":
        return Colors.red.shade400;
      case "Follicular":
        return Colors.green.shade400;
      case "Ovulation":
        return Colors.orange.shade400;
      case "Luteal":
        return Colors.purple.shade400;
      default:
        return Colors.blue.shade400;
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = getPrimaryColor(context);
    var width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          "Menstruation Tracker".tr,
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUpdateLMPDialog(context),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        icon: Icon(Icons.edit_calendar),
        label: Text("Update LMP".tr),
        elevation: 6,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overdue Period Card (shown at top if overdue)
            if (isPeriodOverdue) ...[
              _buildOverdueCard(primaryColor),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue.shade600,
                      size: 16,
                    ),
                    SizedBox(width: 8),
                    SizedBox(
                      width: 210,
                      child: AutoSizeText(
                        "Showing Possible Next Menstruation Details".tr,
                        maxLines: 1,
                        maxFontSize: 12,
                        minFontSize: 6,
                        style: TextStyle(
                          // fontSize: 12,
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
            ],

            // Cycle Progress Card
            _buildCycleProgressCard(primaryColor, width),

            SizedBox(height: 20),

            // Important Dates Grid
            _buildImportantDatesGrid(primaryColor,width),

            SizedBox(height: 20),

            // Current Phase Info
            _buildCurrentPhaseCard(primaryColor),

            SizedBox(height: 20),

            // Tips Section
            _buildTipsSection(primaryColor),

            SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildOverdueCard(Color primaryColor) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.red.shade100,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.warning_amber_rounded,
              color: Colors.red.shade600,
              size: 24,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Period Overdue".tr,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  overdueDays == 1
                      ? "Your period is 1 day overdue".tr
                      : "Your period is".tr +
                          " $overdueDays " +
                          "days overdue".tr,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red.shade700,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Consider taking a pregnancy test if applicable.".tr,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCycleProgressCard(Color primaryColor, double width) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryColor.withOpacity(0.8), primaryColor],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircularPercentIndicator(
                radius: width < 600 ? 60 : 50,
                lineWidth: 8,
                percent: cycleProgress,
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Day".tr + " $currentCycleDay",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // Text(
                    //   "of $averageCycleLength",
                    //   style: TextStyle(
                    //     color: Colors.white.withOpacity(0.8),
                    //     fontSize: 12,
                    //   ),
                    // ),
                  ],
                ),
                progressColor: Colors.white,
                backgroundColor: Colors.white.withOpacity(0.3),
                circularStrokeCap: CircularStrokeCap.round,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Current Cycle".tr,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: width < 600 ? 16 : 12,
                    ),
                  ),
                  Text(
                    "${'Day'.tr} $currentCycleDay ${'of'.tr} $averageCycleLength",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: width < 600 ? 24 : 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: phaseColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "${currentPhase.tr} ${'Phase'.tr}",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: width < 600 ? 12 : 8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImportantDatesGrid(Color primaryColor,double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Important Dates".tr,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
        SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: width<600?1.3:1,
          children: [
            _buildDateCard(
              "Last Period".tr,
              DateFormat('MMM dd').format(latestLmpDate),
              Icons.water_drop,
              Colors.red.shade400,
            ),
            _buildDateCard(
              "Next Period".tr,
              DateFormat('MMM dd').format(nextPeriodDate),
              Icons.calendar_today,
              Colors.blue.shade400,
            ),
            _buildDateCard(
              "Ovulation".tr,
              DateFormat('MMM dd').format(ovulationDate),
              Icons.favorite,
              Colors.orange.shade400,
            ),
            _buildDateCard(
              "Fertility Window".tr,
              "${DateFormat('MMM dd').format(fertilityWindowStart)} - ${DateFormat('dd').format(fertilityWindowEnd)}",
              Icons.eco,
              Colors.green.shade400,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateCard(String title, String date, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          Text(
            date,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPhaseCard(Color primaryColor) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: phaseColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getPhaseIcon(),
                  color: phaseColor,
                  size: 24,
                ),
              ),
              SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$currentPhase".tr + " ${'Phase'.tr}",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  Text(
                    _getPhaseDescription(),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: phaseColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _getPhaseTip(),
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsSection(Color primaryColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${'Tips for Day'.tr} $currentCycleDay",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
        SizedBox(height: 12),
        Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: _getTipsForCurrentDay()
                .map(
                  (tip) => Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: EdgeInsets.only(top: 4),
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            tip,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  IconData _getPhaseIcon() {
    switch (currentPhase) {
      case "Menstrual":
        return Icons.water_drop;
      case "Follicular":
        return Icons.wb_sunny;
      case "Ovulation":
        return Icons.favorite;
      case "Luteal":
        return Icons.nights_stay;
      default:
        return Icons.circle;
    }
  }

  String _getPhaseDescription() {
    switch (currentPhase) {
      case "Menstrual":
        return "Day 1-5 of cycle".tr;
      case "Follicular":
        return "Day 6-13 of cycle".tr;
      case "Ovulation":
        return "Day 14-15 of cycle".tr;
      case "Luteal":
        return "Day 16+ of cycle".tr;
      default:
        return "".tr;
    }
  }

  String _getPhaseTip() {
    switch (currentPhase) {
      case "Menstrual":
        return "Stay hydrated, use heat therapy for cramps, and get plenty of rest. Iron-rich foods can help replenish what you lose."
            .tr;
      case "Follicular":
        return "Energy levels are rising! This is a great time to start new projects and engage in higher intensity workouts."
            .tr;
      case "Ovulation":
        return "Peak fertility window! If trying to conceive, this is your best chance. You might feel more confident and social."
            .tr;
      case "Luteal":
        return "Focus on self-care and stress management. Gentle exercise and magnesium-rich foods can help with PMS symptoms."
            .tr;
      default:
        return "Listen to your body and track your symptoms to better understand your cycle."
            .tr;
    }
  }

  List<String> _getTipsForCurrentDay() {
    if (currentCycleDay <= 5) {
      return [
        "Stay hydrated with warm water and herbal teas.".tr,
        "Use a heating pad for cramps relief.".tr,
        "Eat iron-rich foods like spinach and lean meat.".tr,
        "Get adequate rest and avoid strenuous exercise.".tr,
        "Practice gentle yoga or stretching.".tr,
      ];
    } else if (currentCycleDay <= 13) {
      return [
        "Energy levels are increasing - great time for workouts.".tr,
        "Focus on protein-rich foods for muscle recovery.".tr,
        "Stay active with cardio and strength training.".tr,
        "Good time to schedule important meetings.".tr,
        "Skin may be clearer during this phase.".tr,
      ];
    } else if (currentCycleDay <= 15) {
      return [
        "Peak fertility - track ovulation signs.".tr,
        "Stay hydrated and eat fertility-supporting foods.".tr,
        "You might feel more confident and social.".tr,
        "Good time for important conversations.".tr,
        "Monitor cervical mucus changes.".tr,
      ];
    } else {
      return [
        "Focus on stress management and self-care.".tr,
        "Include magnesium-rich foods in your diet.".tr,
        "Practice mindfulness and relaxation techniques.".tr,
        "Gentle exercise may help with mood.".tr,
        "Prepare for potential PMS symptoms.".tr,
      ];
    }
  }

  void _showUpdateLMPDialog(BuildContext context) {
    DateTime selectedDate = latestLmpDate;
    final primaryColor = getPrimaryColor(context);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.edit_calendar,
                      color: primaryColor,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    "Update Last Period".tr,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "When did your last period start?".tr,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Selected Date".tr,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              DateFormat('EEE, dd-MM-yyyy')
                                  .format(selectedDate),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate:
                                  DateTime.now().subtract(Duration(days: 90)),
                              lastDate: DateTime.now(),
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: ColorScheme.light(
                                      primary: primaryColor,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              setState(() {
                                selectedDate = picked;
                              });
                            }
                          },
                          icon: Icon(Icons.calendar_today, color: primaryColor),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  if (_shouldShowWarning(selectedDate))
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.orange.shade600,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "This seems early for a new cycle. Please double-check the date."
                                  .tr,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    "Cancel".tr,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
                if (_shouldShowWarning(selectedDate))
                  TextButton(
                    onPressed: () =>
                        _showConfirmationDialog(context, selectedDate),
                    child: Text(
                      "Confirm Anyway".tr,
                      style: TextStyle(color: Colors.orange.shade600),
                    ),
                  ),
                ElevatedButton(
                  onPressed: _shouldShowWarning(selectedDate)
                      ? null
                      : () => _updateLMP(context, selectedDate),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text("Update".tr),
                ),
              ],
            );
          },
        );
      },
    );
  }

  bool _shouldShowWarning(DateTime newDate) {
    final daysSinceLastLMP = DateTime.now().difference(latestLmpDate).inDays;
    final daysSinceNewDate = DateTime.now().difference(newDate).inDays;

    // Show warning if the new date is less than 21 days from the current LMP
    // or if it's less than 21 days from today
    return daysSinceNewDate < 21 && daysSinceLastLMP < 21;
  }

  void _showConfirmationDialog(BuildContext context, DateTime selectedDate) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                Icons.help_outline,
                color: Colors.orange.shade600,
                size: 28,
              ),
              SizedBox(width: 12),
              Text(
                "Confirm Entry".tr,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Are you sure this is correct?".tr,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8),
              Text(
                "This date seems early for a new menstrual cycle. Typical cycles are 21-35 days apart."
                    .tr,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "If this is spotting or breakthrough bleeding, it might not be the start of a new cycle."
                      .tr,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue.shade700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                "Let me check".tr,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close confirmation dialog
                Navigator.of(context).pop(); // Close LMP dialog
                _updateLMP(context, selectedDate);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text("Yes, I'm sure".tr),
            ),
          ],
        );
      },
    );
  }

  void _updateLMP(BuildContext context, DateTime newDate) async {
    // Update local state immediately for UI responsiveness
    setState(() {
      latestLmpDate = newDate;
    });

    // Save to server
    APIResponse? response;
    await Loadingbar.use('Updating Period Date'.tr, () async {
      response = await Userapi.updateLMPDate(newDate, "Regular Cycle");
    });

    if (response != null && response!.success) {
      // Update the MainController data
      final mainController = Get.find<MainController>();
      await mainController.loadProfileData();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text("Period date updated successfully!".tr),
            ],
          ),
          backgroundColor: getPrimaryColor(context),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    } else {
      // Revert local state on failure
      setState(() {
        final mainController = Get.find<MainController>();
        latestLmpDate = mainController.healthData?.lmpDate ??
            DateTime.now().subtract(Duration(days: 15));
      });

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 8),
              Text("Failed to update period date. Please try again.".tr),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }

    Navigator.of(context).pop();
  }
}
