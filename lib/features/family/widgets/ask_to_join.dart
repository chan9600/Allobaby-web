import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/familyApi.dart';
import 'package:savemom/components/snackbar.dart';

import 'package:savemom/features/family/join_family.dart';

import 'package:savemom/Config/Colors.dart';

class AskToJoinFamily extends StatelessWidget {
  final VoidCallback? onJoinFamily;
  const AskToJoinFamily({super.key, this.onJoinFamily});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(

            child: Image.asset(
              'assets/General/family.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 32),
          // Restore old styling for the text
         Text(
            "Connect and Grow Together with\nyour family in this Journey".tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 32),
          // Service-style tiles for actions
          Column(
            children: [
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  side: BorderSide(color: Colors.grey.withOpacity(0.9)),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8.0),
                  highlightColor: SecondaryColor.withOpacity(0.1),
                  splashColor: SecondaryColor.withOpacity(0.5),
                  onTap: () {
                    Get.to(() => const JoinFamilyPage());
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: ListTile(
                      leading: Image.asset(
                        'assets/icons/group_add.png',
                        scale: 6,
                        errorBuilder: (context, error, stackTrace) => Icon(Icons.group_add, color: SecondaryColor, size: 32),
                      ),
                      title:  Text(
                        "Join Family".tr,
                        style: TextStyle(fontSize: 18),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  side: BorderSide(color: Colors.grey.withOpacity(0.9)),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8.0),
                  highlightColor: Colors.green.withOpacity(0.1),
                  splashColor: Colors.green.withOpacity(0.5),
                  onTap: () {
                    TextEditingController _familyNameController = TextEditingController();
                    FocusNode _focusNode = FocusNode();
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      builder: (BuildContext context) {
                        return StatefulBuilder(
                          builder: (context, setState) {
                            if (!_focusNode.hasFocus && _familyNameController.text.isEmpty) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                FocusScope.of(context).requestFocus(_focusNode);
                              });
                            }
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: MediaQuery.of(context).viewInsets.bottom,
                                left: 24,
                                right: 24,
                                top: 24,
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Center(
                                      child: Container(
                                        width: 40,
                                        height: 4,
                                        margin: const EdgeInsets.only(bottom: 16),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ),
                                    ),
                                    Text('Enter Family Name'.tr, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 16),
                                    TextField(
                                      controller: _familyNameController,
                                      focusNode: _focusNode,
                                      autofocus: true,
                                      decoration:  InputDecoration(
                                        labelText: 'Family Name'.tr,
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                          child: Text('Cancel'.tr),
                                        ),
                                        ElevatedButton(
                                          onPressed: () async {
                                            String familyName = _familyNameController.text.trim();
                                            if (familyName.isNotEmpty) {
                                              final req = await Familyapi.createFamily(familyName);
                                              if(req.success){
                                                Navigator.of(context).pop();
                                                onJoinFamily?.call();
                                                showTextToast(req.detail, true, context);
                                              }else{
                                                showTextToast("Unable to create Family".tr, false, context);
                                              }
                                            }
                                          },
                                          child:  Text('Create'.tr),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: ListTile(
                      leading: Image.asset(
                        'assets/icons/create_family.png',
                        scale: 6,
                        errorBuilder: (context, error, stackTrace) => Icon(Icons.create, color: Colors.green, size: 32),
                      ),
                      title: Text(
                        "Create Family".tr,
                        style: TextStyle(fontSize: 18),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}