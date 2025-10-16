import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get_utils/src/extensions/export.dart';

class ReportIconButton extends StatefulWidget {

  String response;

  ReportIconButton({super.key, required this.response});


  @override
  _ReportIconButtonState createState() => _ReportIconButtonState();
}

class _ReportIconButtonState extends State<ReportIconButton> {
  String _reportCategory = 'Inaccurate Information'; // Default category
  String _reportDescription = '';
  // Hidden fields (You'll need to populate these programmatically)
  final String _reportedContentId = 'unknown'; // Example, this should be set to the ID of the reported message.
  //Optional
  String _contactEmail = '';
  //Optional
  final String _location = 'Unknown';

  void _showReportDialog(BuildContext context) {
    bool _isValidEmail(String email) {
      final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
      return emailRegex.hasMatch(email);
    }
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              title:  Text('Report Content'.tr),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    DropdownButtonFormField<String>(
                      value: _reportCategory,
                      onChanged: (String? newValue) {
                        setState(() {
                          _reportCategory = newValue!;
                        });
                      },
                      items: <String>[
                        'Inaccurate Information',
                        'Offensive Language',
                        'Privacy Violation',
                        'Technical Issue',
                        'Other',
                      ].map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value.tr),
                        );
                      }).toList(),
                      decoration: InputDecoration(
                        labelText: 'Report Category'.tr,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (value) {
                        _reportDescription = value;
                      },
                      decoration: InputDecoration(
                        labelText: 'Detailed Description'.tr,
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (value) {
                        _contactEmail = value;
                      },
                      decoration: InputDecoration(
                        labelText: "Contact Email (Optional)".tr,
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child:  Text('Cancel'.tr),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child:  Text('Submit'.tr),
                  onPressed: () async {
                    // Validation
                    if (_reportCategory.isEmpty || _reportDescription.trim().isEmpty) {
                      Navigator.of(context).pop(); // Close dialog
                      ScaffoldMessenger.of(context).showSnackBar(
                         SnackBar(content: Text('Please select a category and enter a description.'.tr)),
                      );
                      return;
                    }
                    if (_contactEmail.isNotEmpty && !_isValidEmail(_contactEmail)) {
                      Navigator.of(context).pop(); // Close dialog
                      ScaffoldMessenger.of(context).showSnackBar(
                       SnackBar(content: Text('Please enter a valid email address.'.tr)),
                      );
                      return;
                    }
                    final timestamp = DateTime.now().toIso8601String();
                    final reportData = {
                      'category': _reportCategory,
                      'description': _reportDescription,
                      'content': widget.response,
                      'email': _contactEmail,
                      'timestamp': timestamp,
                    };
                    try {
                      await FirebaseFirestore.instance
                          .collection('aireports')
                          .doc('allobaby')
                          .collection('reports')
                          .add(reportData);
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Report Submitted Successfully'.tr)),
                      );
                    } catch (e) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to submit report'.tr)),
                      );
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (String value) {
        if (value == 'report') {
          _showReportDialog(context);
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          value: 'report',
          child: Text('Report'.tr),
        ),
      ],
    );
  }
}