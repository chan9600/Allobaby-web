import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/controllers/main_controller.dart';

class IntroCardRight extends StatelessWidget {
  const IntroCardRight({super.key});

  @override
  Widget build(BuildContext context) {

      final PrimaryColor = Theme.of(context).primaryColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Container(
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(40),
                    color: PrimaryColor),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Colors.white,
                )),

                SizedBox(
              width: 18,
            ),
            Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text("Worker ID".tr,
                    style: TextStyle(
                        color: Colors.black.withOpacity(0.6),
                        fontSize: 14)),


                        
    
                Text(
                    Userapi.getUserID()!.substring(0,8).tr,
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                        fontWeight: FontWeight.w700),
                  ),
                
              ],
            ),
          ],
        ),
        SizedBox(
          height: 18,
        ),
        Row(
          children: [
            Container(
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(40),
                    color: PrimaryColor),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Colors.white,
                )),
            SizedBox(
              width: 18,
            ),
            GetBuilder<MainController>(
              builder: (controller) {
              return
              Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                
                Text("Mobile Number".tr,
                    style: TextStyle(
                        color: Colors.black.withOpacity(0.6),
                        fontSize: 14)),
                Text( 
                    controller.phone.text.tr,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    )),
              ],
            );    

              },
            )
            
          ],
        ),
      

      ],
    );
                            
  }
}