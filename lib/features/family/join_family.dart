import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/familyApi.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/main_screen.dart';

class JoinFamilyPage extends StatelessWidget {
  const JoinFamilyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        title:  Text(
          'Join Family'.tr,
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Container(
            //   width: double.infinity,
            //   padding: const EdgeInsets.all(20),
            //   decoration: BoxDecoration(
            //     color: Colors.white,
            //     borderRadius: BorderRadius.circular(12),
            //     boxShadow: [
            //       BoxShadow(
            //         color: Colors.grey.withOpacity(0.1),
            //         spreadRadius: 1,
            //         blurRadius: 4,
            //         offset: const Offset(0, 2),
            //       ),
            //     ],
            //   ),
            //   child: Row(
            //     children: [
            //       Container(
            //         padding: const EdgeInsets.all(12),
            //         decoration: BoxDecoration(
            //           color: Colors.blue.withOpacity(0.1),
            //           borderRadius: BorderRadius.circular(8),
            //         ),
            //         child: Icon(
            //           Icons.qr_code_scanner,
            //           color: Colors.blue,
            //           size: 24,
            //         ),
            //       ),
            //       const SizedBox(width: 16),
            //       const Text(
            //         'Scan QR Code',
            //         style: TextStyle(
            //           fontSize: 18,
            //           fontWeight: FontWeight.w500,
            //           color: Colors.black87,
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            
            // const SizedBox(height: 16),
            

            GestureDetector(
              onTap: () async {
                String? enteredCode = await showDialog<String>(
                  context: context,
                  builder: (context) {
                    String code = '';
                    return AlertDialog(
                      title:  Text('Enter Family Code'.tr),
                      content: TextField(
                        autofocus: true,
                        decoration:  InputDecoration(
                          hintText: 'Enter code'.tr,
                        ),
                        onChanged: (value) {
                          code = value;
                        },
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop(); // Cancel
                          },
                          child:  Text('Cancel'.tr),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop(code); // Submit
                          },
                          child:  Text('Submit'.tr),
                        ),
                      ],
                    );
                  },
                );
                if (enteredCode != null && enteredCode.isNotEmpty) {
                  print('Entered code: $enteredCode');
                  Loadingbar.use("Joining Family", () async {
                    final response = await Familyapi.joinFamily(enteredCode);

                    if (response.success) {
                      Get.find<MainController>().loadProfileData();
                      Get.offAll(()=> MainScreen(),
                        transition: Transition.rightToLeft,
                        duration: const Duration(milliseconds: 500));

                    }

                    showToast(response.detail, response.success);
                  });
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.code,
                        color: Colors.black87,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                     Text(
                      'Join using Code'.tr,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            
            // Description Text
             Text(
              'Choose a Method to\nquickly join your Family'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
                height: 1.5,
              ),
            ),
            
            const SizedBox(height: 60),
            
            // Family Illustration
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(25),
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Image.asset(
                  'assets/features/family/family_walking.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}