import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/controllers/main_controller.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({super.key});

  @override
  Widget build(BuildContext context) {

    final primaryColor = Colors.black54;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: GetBuilder<MainController>(
        builder: (controller) {
          return Container(
            padding: EdgeInsets.all(10),
            // width: 350,

            child: Row(
              children: [
                renderUserImage(controller.image),
                SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    // mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        controller.name.text.tr,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 5),
                      // Row(
                      //   children: [
                      //     Icon(Icons.call, color: primaryColor, size: 18),
                      //     SizedBox(width: 8),
                      //     Text(
                      //       controller.phone.text,
                      //       style: TextStyle(
                      //         color: primaryColor,
                      //         fontSize: 14,
                      //         fontWeight: FontWeight.w500
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            (controller.email.text != null && controller.email.text.trim().isNotEmpty)
                                ? Icons.email
                                : Icons.call,
                            color: primaryColor,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            (controller.email.text != null && controller.email.text.trim().isNotEmpty)
                                ? controller.email.text.tr
                                : controller.phone.text.tr,
                            style: TextStyle(
                              color: primaryColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                IconButton(onPressed:(){
                  print(Get.find<MainController>().userId.text);
                  showModalBottomSheet(context: context, 
                  showDragHandle: true,
                  builder:(context) {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: QrImageView(
                        data: Get.find<MainController>().userId.text,
                      ),
                    );
                  },);
                }, icon: Icon(Icons.qr_code))
              ],
            ),
          );
        }
      ),
    );
  }
}