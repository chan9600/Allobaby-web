

import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:savemom/features/user/baby/add_baby_popup.dart';

Widget noBabyPage(BuildContext context, Function fetchBabyRecords) {
 

return     
    Scaffold(

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/General/baby.png',
              width: 150,
              height: 150,
            ),
            const SizedBox(height: 20),
             Text(
              'No Baby Records Found'.tr,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
             Text(
              'Please add a baby record to get started.'.tr,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
       
          ],
        ),
      ),
    );
  
  


}
