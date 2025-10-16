
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';

Future<void> showToast(String desc,bool success) async {
   Get.snackbar(!success?"Failed !".tr: "Success !".tr,
      desc.tr,
      snackPosition: SnackPosition.BOTTOM,
      icon:!success? const Icon(Icons.error,color: White,) : const Icon(Icons.check, color: White,),
      backgroundColor: success?Colors.green:Colors.red,
      colorText: White,
      
      );
}

Future<void> showTextToast(String desc, bool success , BuildContext context) async {
  HapticFeedback.lightImpact();
   ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Row(
            children: [
              Icon(success ? Icons.check_circle : Icons.error, color: Colors.white, size: 20),
              SizedBox(width: 8),
              SizedBox(
                width: 320,
                child: AutoSizeText(desc.tr)),
            ],
          ),
          backgroundColor: success ? Colors.green : Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
}