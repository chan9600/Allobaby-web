import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/components/loading_bar.dart';

Future<APIResponse?> triggerUpdateLMPDialog(BuildContext context, {DateTime? currentLMPDate}) async {
  final success = await showDialog<APIResponse?>(
    context: context,
    builder: (context) => UpdateLMPDialog(
      currentLMPDate: currentLMPDate,
      onUpdate: ({required DateTime lmpDate, required String cycleType}) async {
        APIResponse? resp;

        await Loadingbar.use('Updating LMP Date', () async {
          final req = await Userapi.updateLMPDate(lmpDate, cycleType);

          resp = req;
        });

        return resp;
      },
    ),
  );

  return success;
}

class UpdateLMPDialog extends StatefulWidget {
  final DateTime? currentLMPDate;
  final Future<APIResponse?> Function({required DateTime lmpDate, required String cycleType}) onUpdate;

  const UpdateLMPDialog({
    super.key,
    this.currentLMPDate,
    required this.onUpdate,
  });

  @override
  State<UpdateLMPDialog> createState() => _UpdateLMPDialogState();
}

class _UpdateLMPDialogState extends State<UpdateLMPDialog> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _selectedLMPDate;
  String? _selectedCycleType;
  late PageController _pageController;
  late DateTime _currentMonth;

  final List<String> _cycleTypes = [
    'Early Cycle',
    'Regular Cycle', 
    'Late Cycle',
  ];

  @override
  void initState() {
    super.initState();
    _selectedLMPDate = widget.currentLMPDate ?? DateTime.now().subtract(Duration(days: 28));
    _selectedCycleType = 'Regular Cycle';
    _currentMonth = DateTime(_selectedLMPDate!.year, _selectedLMPDate!.month, 1);
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.maxFinite,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
          maxWidth: 400,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Dialog Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_month,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Update LMP Date'.tr,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Dialog Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              // Scrollable Calendar for LMP Date selection
              // Text(
              //   'Last Menstrual Period Date'.tr,
              //   style: TextStyle(
              //     fontSize: 16,
              //     fontWeight: FontWeight.w600,
              //     color: Colors.grey.shade700,
              //   ),
              // ),
              // const SizedBox(height: 12),
              Container(
                height: 350,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    // Calendar Header
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
                              });
                            },
                            icon: Icon(Icons.chevron_left, color: Theme.of(context).primaryColor),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                // Show month/year picker
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _currentMonth,
                                  firstDate: DateTime.now().subtract(Duration(days: 365)),
                                  lastDate: DateTime.now(),
                                  initialDatePickerMode: DatePickerMode.year,
                                );
                                if (picked != null) {
                                  setState(() {
                                    _currentMonth = DateTime(picked.year, picked.month, 1);
                                  });
                                }
                              },
                              child: Text(
                                DateFormat('MMMM yyyy').format(_currentMonth),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _currentMonth.isBefore(DateTime(DateTime.now().year, DateTime.now().month, 1)) ? () {
                              setState(() {
                                _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
                              });
                            } : null,
                            icon: Icon(
                              Icons.chevron_right, 
                              color: _currentMonth.isBefore(DateTime(DateTime.now().year, DateTime.now().month, 1)) 
                                  ? Theme.of(context).primaryColor 
                                  : Colors.grey.shade400
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Calendar Grid
                    Expanded(
                      child: _buildCalendarGrid(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              
              // Selected Date Display
              if (_selectedLMPDate != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: Theme.of(context).primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Selected: ${DateFormat('dd MMM yyyy').format(_selectedLMPDate!)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              
              // // Cycle Type Selection
              // Text(
              //   'Cycle Type'.tr,
              //   style: TextStyle(
              //     fontSize: 16,
              //     fontWeight: FontWeight.w600,
              //     color: Colors.grey.shade700,
              //   ),
              // ),
              // const SizedBox(height: 12),
              Row(
                children: _cycleTypes.map((cycleType) {
                  final isSelected = _selectedCycleType == cycleType;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCycleType = cycleType;
                          });
                        },
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? Theme.of(context).primaryColor.withOpacity(0.1)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected 
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                            boxShadow: isSelected 
                                ? [
                                    BoxShadow(
                                      color: Theme.of(context).primaryColor.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ]
                                : [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.1),
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: Duration(milliseconds: 200),
                                child: Icon(
                                  _getCycleIcon(cycleType),
                                  color: isSelected 
                                      ? Theme.of(context).primaryColor
                                      : Colors.grey.shade600,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                cycleType.tr,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected 
                                      ? Theme.of(context).primaryColor
                                      : Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _getCycleShortDescription(cycleType),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isSelected 
                                      ? Theme.of(context).primaryColor.withOpacity(0.8)
                                      : Colors.grey.shade600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              
              // Information Card
              Container(
                padding: const EdgeInsets.all(12),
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
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This information helps us calculate your next cycle date more accurately.'.tr,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Dialog Actions
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Cancel'.tr,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () async {
                      if (_formKey.currentState!.validate() && _selectedLMPDate != null && _selectedCycleType != null) {
                        final result = await widget.onUpdate(
                          lmpDate: _selectedLMPDate!,
                          cycleType: _selectedCycleType!,
                        );
                        Navigator.of(context).pop(result);
                      }
                    },
                    child: Text(
                      'Update'.tr,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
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
  }

  IconData _getCycleIcon(String cycleType) {
    switch (cycleType) {
      case 'Early Cycle':
        return Icons.fast_forward_rounded;
      case 'Regular Cycle':
        return Icons.access_time_rounded;
      case 'Late Cycle':
        return Icons.schedule_outlined;
      default:
        return Icons.access_time_rounded;
    }
  }

  String _getCycleShortDescription(String cycleType) {
    switch (cycleType) {
      case 'Early Cycle':
        return '21-25 days'.tr;
      case 'Regular Cycle':
        return '26-32 days'.tr;
      case 'Late Cycle':
        return '33+ days'.tr;
      default:
        return '';
    }
  }

  Widget _buildCalendarGrid() {
    final firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    final firstWeekday = firstDayOfMonth.weekday % 7; // Sunday = 0
    final daysInMonth = lastDayOfMonth.day;
    final now = DateTime.now();
    final maxSelectableDate = now;
    final minSelectableDate = now.subtract(Duration(days: 365)); // Max 1 year back

    List<Widget> calendarDays = [];

    // Add weekday headers
    final weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    for (String weekday in weekdays) {
      calendarDays.add(
        Container(
          height: 30,
          alignment: Alignment.center,
          child: Text(
            weekday.tr,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ),
      );
    }

    // Add empty cells for days before month starts
    for (int i = 0; i < firstWeekday; i++) {
      calendarDays.add(Container());
    }

    // Add days of the month
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_currentMonth.year, _currentMonth.month, day);
      final isSelected = _selectedLMPDate != null &&
          _selectedLMPDate!.year == date.year &&
          _selectedLMPDate!.month == date.month &&
          _selectedLMPDate!.day == date.day;
      final isSelectable = date.isAfter(minSelectableDate) && 
                          date.isBefore(maxSelectableDate.add(Duration(days: 1)));
      final isToday = date.year == now.year && 
                     date.month == now.month && 
                     date.day == now.day;

      calendarDays.add(
        GestureDetector(
          onTap: isSelectable ? () {
            setState(() {
              _selectedLMPDate = date;
            });
          } : null,
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSelected 
                  ? Theme.of(context).primaryColor
                  : isToday 
                      ? Theme.of(context).primaryColor.withOpacity(0.2)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: isToday && !isSelected
                  ? Border.all(color: Theme.of(context).primaryColor, width: 1)
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              day.toString(),
              style: TextStyle(
                color: !isSelectable
                    ? Colors.grey.shade400
                    : isSelected
                        ? Colors.white
                        : isToday
                            ? Theme.of(context).primaryColor
                            : Colors.black87,
                fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GridView.count(
        crossAxisCount: 7,
        childAspectRatio: 1,
        children: calendarDays,
      ),
    );
  }
}
