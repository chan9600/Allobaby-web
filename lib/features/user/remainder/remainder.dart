import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/user/remainder_routes.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/user/remainder/model.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:savemom/components/skeleton/skeleton_card_list.dart';


class Reminder {
  String? id;
  String name;
  IconData icon;
  List<String> selectedChannels;
  String frequency;
  DateTime startDate;
  DateTime endDate;

  String slug;
  bool active;
  bool configurable = true;

  Reminder({
    required this.name,
    required this.icon,
    this.selectedChannels = const [],
    this.frequency = 'Monthly',
    required this.startDate,
    required this.endDate,
    this.slug = '',
    this.active = true,
    this.id,
    this.configurable = true,
  });

  
}

class ManageRemindersScreen extends StatefulWidget {
  final String userId;
  const ManageRemindersScreen({super.key, required this.userId});

  @override
  State<ManageRemindersScreen> createState() => _ManageRemindersScreenState();
}

class _ManageRemindersScreenState extends State<ManageRemindersScreen> {
  bool _isLoading = true;
  // Initial list of reminders with default values
  final List<Reminder> _reminders = [
  ];

  @override
  void initState() {
    super.initState();
    _fetchReminders();
  }

  Future<void> refreshRemindersWithLoader() async {
     setState(() {
      _isLoading = true;
    });
    await _fetchReminders();
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _fetchReminders() async {
    final response = await RemainderRoutes.getReminders(widget.userId);
    print('Fetched reminders in page:');
    // print(response.items);
    final List<dynamic> items = response.items ?? [];

    List<ReminderData> reminders = items.map((item) {
      return ReminderData.fromJson(item);
    }).toList();

    final modremainders = reminders.map((reminder) {
      return Reminder(
        name: reminder.remainderType ?? 'Reminder',
        icon: Icons.notifications, // Default icon, can be customized
        selectedChannels: reminder.channels?.map((channel) => channel.capitalize!).toList() ?? [],
        frequency: reminder.frequency?.capitalize ?? 'Monthly',
        startDate: reminder.startDate ?? DateTime.now(),
        endDate: reminder.endDate ?? DateTime.now().add(const Duration(days: 1)),
        active: reminder.enabled ?? true,
        id: reminder.id,
        configurable: reminder.configurable?? true,
      );
    }).toList();

    setState(() {
      _reminders.clear();
      _reminders.addAll(modremainders);
      _isLoading = false;
    });


  }

  void _showReminderSettingsDialog(int index) async {
    final reminder = _reminders[index];
    
    final updatedReminder = await showDialog<Reminder>(
      context: context,
      barrierDismissible: false, // User must tap button to close
      builder: (BuildContext context) {
        return ReminderSettingsDialog(initialReminder: reminder, userId: widget.userId);
      },
    );

    // If the user saved changes, update the state
    if (updatedReminder != null) {
      setState(() {
        _reminders[index] = updatedReminder;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = getPrimaryColor(context);
    return Scaffold(
      appBar: AppBar(
        title:  Text('Manage Reminders'.tr),
      ),
      body: _isLoading
          ? SkeletonCardList(count: 5, cardHeight: 70, cardWidth: double.infinity, padding: 16)
          : _reminders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_off, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        'No Reminders Found'.tr,
                        style: TextStyle(fontSize: 20, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You have no reminders yet.'.tr,
                        style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: refreshRemindersWithLoader,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: _reminders.length,
                    itemBuilder: (context, index) {
                      final reminder = _reminders[index];
                      return ReminderCard(
                        icon: reminder.icon,
                        title: reminder.name,
                        subtitle: reminder.frequency,
                        onTap: () => _showReminderSettingsDialog(index),
                        color: primaryColor,
                      );
                    },
                  ),
                ),
    );
  }
}

// A custom widget for the reminder cards on the main screen
class ReminderCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color color;

  const ReminderCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      shadowColor: color.withOpacity(0.1),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(
          title.capitalize!.tr,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          subtitle.capitalize!.tr,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: color.withOpacity(0.7)),
      ),
    );
  }
}


// The Dialog widget for reminder settings
class ReminderSettingsDialog extends StatefulWidget {
  final String userId;
  final Reminder initialReminder;

  const ReminderSettingsDialog({super.key, required this.initialReminder, required this.userId});

  @override
  State<ReminderSettingsDialog> createState() => _ReminderSettingsDialogState();
}

class _ReminderSettingsDialogState extends State<ReminderSettingsDialog> {
  late List<String> _selectedChannels;
  late String _selectedFrequency;
  late DateTime _startDate;
  late DateTime _endDate;
  late bool _active;
  
  final List<String> _channels = ['Push', 'Whatsapp', 'SMS', 'Call'];
  final List<String> _frequencies = ['Monthly', 'Bi - Weekly', 'Weekly'];

  @override
  void initState() {
    super.initState();
    // Initialize state from the passed reminder object
    _selectedChannels = List.from(widget.initialReminder.selectedChannels);
    _selectedFrequency = widget.initialReminder.frequency;
    _startDate = widget.initialReminder.startDate;
    _endDate = widget.initialReminder.endDate;
    _active = widget.initialReminder.active;
  }
  
  void _toggleChannel(String channel) {
    setState(() {
      if (_selectedChannels.contains(channel)) {
        _selectedChannels.remove(channel);
      } else {
        _selectedChannels.add(channel);
      }
    });
  }

  void _selectFrequency(String frequency) {
    setState(() {
      _selectedFrequency = frequency;
    });
  }
  
  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final initialDate = _startDate.isBefore(firstDate) ? firstDate : _startDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final firstDate = _startDate;
    final initialDate = _endDate.isBefore(firstDate) ? firstDate : _endDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _endDate) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  void _onSave() async {
    final updatedReminder = Reminder(
      name: widget.initialReminder.name,
      icon: widget.initialReminder.icon,
      selectedChannels: widget.initialReminder.configurable ? _selectedChannels : widget.initialReminder.selectedChannels,
      frequency: widget.initialReminder.configurable ? _selectedFrequency : widget.initialReminder.frequency,
      startDate: widget.initialReminder.configurable ? _startDate : widget.initialReminder.startDate,
      endDate: widget.initialReminder.configurable ? _endDate : widget.initialReminder.endDate,
      active: _active,
      id: widget.initialReminder.id,
      configurable: widget.initialReminder.configurable,
    );
    final data = {
      "name": updatedReminder.name,
      "selectedChannels": updatedReminder.selectedChannels.map((v)=> v.toLowerCase()).toList(),
      "frequency": updatedReminder.frequency.toLowerCase(),
      "startDate": DateFormat('yyyy-MM-dd').format(updatedReminder.startDate),
      "endDate": DateFormat('yyyy-MM-dd').format(updatedReminder.endDate),
      "active": updatedReminder.active,
    };

    final response = await RemainderRoutes.updateReminders(updatedReminder.id!, data);
    final success = response.success;

    if(success){
      Navigator.of(context).pop(updatedReminder);
      final parentState = context.findAncestorStateOfType<_ManageRemindersScreenState>();
      parentState?.refreshRemindersWithLoader();
    }
    showToast(response.detail, success);
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = getPrimaryColor(context);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        "${widget.initialReminder.name.capitalize}".tr,
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: primaryColor),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.initialReminder.configurable) ...[
              Text('Channel'.tr, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: primaryColor)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _channels.map((channel) {
                  final isSelected = _selectedChannels.contains(channel);
                  return ChoiceChip(
                    checkmarkColor: Colors.white,
                    label: Text(channel.tr),
                    selected: isSelected,
                    onSelected: (selected) => _toggleChannel(channel),
                    selectedColor: primaryColor,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? primaryColor : Colors.grey.shade300
                      )
                    ),
                    backgroundColor: Colors.white,
                    pressElevation: 0,
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
            ],

            if (widget.initialReminder.configurable) ...[
              // Frequency Section
              Text('Frequency'.tr, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: primaryColor)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _frequencies.map((frequency) {
                  final isSelected = _selectedFrequency == frequency;
                  return ChoiceChip(
                    checkmarkColor: Colors.white,
                    label: Text(frequency.tr),
                    selected: isSelected,
                    onSelected: (selected) => _selectFrequency(frequency),
                    selectedColor: primaryColor,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? primaryColor : Colors.grey.shade300
                      )
                    ),
                    backgroundColor: Colors.white,
                    pressElevation: 0,
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
            ],

            if (widget.initialReminder.configurable) ...[
              // Start Date Section
              Text('Start Date'.tr, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: primaryColor)),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => _selectDate(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_month_outlined, color: primaryColor),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('dd-MM-yyyy').format(_startDate),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      Icon(Icons.arrow_drop_down, color: primaryColor),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            if (widget.initialReminder.configurable) ...[
              // End Date Section
              Text('End Date'.tr, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: primaryColor)),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => _selectEndDate(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_month_outlined, color: primaryColor),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('dd-MM-yyyy').format(_endDate),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      Icon(Icons.arrow_drop_down, color: primaryColor),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Active Toggle Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Active'.tr, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: primaryColor)),
                Switch(
                  value: _active,
                  onChanged: (val) {
                    setState(() {
                      _active = val;
                    });
                  },
                  activeColor: primaryColor,
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(), // Close without saving
          child: Text('Cancel'.tr, style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          onPressed: _onSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child:  Text('Save'.tr),
        ),
      ],
      actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }
}
