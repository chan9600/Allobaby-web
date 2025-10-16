import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/api_base.dart';
import 'package:savemom/components/update_required.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/controllers/pregnancy_controller.dart';

import 'package:savemom/features/awareness/Awareness.dart';
import 'package:savemom/features/babycry/allocry_home.dart';
import 'package:savemom/features/family/family_home.dart';
import 'package:savemom/features/prescription/list_prescription.dart';
import 'package:savemom/features/user/Report/ReportListPage.dart';
import 'package:savemom/features/user/appointment/appointment_tabs.dart';
import 'package:savemom/features/user/checkup/checkupList.dart';
import 'package:savemom/features/user/selfscreening/list_self_screening.dart';



class HomeSlider extends StatelessWidget {
   HomeSlider({super.key});

   final PregnancyController pregnancyController = Get.find<PregnancyController>();

    final List<SliderItemData> ls = [

          SliderItemData( 
          imageasset: "assets/icons/babycry.png",
         title: "Allocry".tr,
         onTap: () {
            Get.to(() => Crytellhome());
          },
          
          ),

          SliderItemData(
            imageasset: "assets/icons/awareness.png",
            title: "Awareness".tr,
            onTap: () {
              Get.to(() => Awareness(),
                  transition: Transition.rightToLeft);
            },
          ),
          // SliderItemData(
          //   imageasset: "assets/icons/appointment.png",
          //   title: "Appointments".tr,
          //   onTap: () {
          //     Get.to(() =>
          //     AppointmentTabs(),
          //     transition: Transition.rightToLeft);
          //   },
          // ),
          // SliderItemData(
          //   imageasset: "assets/icons/tempcheck.png",
          //   title: "Screening".tr,
          //   onTap: () {
          //     Get.to(()=> SelfScreeningList(userid: Get.find<GlobalUserController>().user.id),
          //         transition: Transition.rightToLeft);
          //   },
          // ),
          // SliderItemData(
          //   imageasset: "assets/icons/report.png",
          //   title: "Report".tr,
          //   onTap: () {

          //     Get.to(() => ReportListPage(),
          //         transition: Transition.rightToLeft);

          //   },
          // ),
          // SliderItemData(
          //   imageasset: "assets/icons/prescription.png",
          //   title: "Prescription".tr,
          //   onTap: () {
          //     Get.to(()=> PrescriptionList());
          //   },
          // ),
          // SliderItemData(
          //   imageasset: "assets/icons/checkup.png",
          //   title: "Checkup".tr,
          //   onTap: () {
          //     Get.to(()=> CheckupList(),
          //         transition: Transition.rightToLeft);
          //   },


          // ),




                  SliderItemData( 
          imageasset: "assets/General/family.png",
         title: "Family".tr,
         onTap: () {
            Get.to(()=>FamilyHome());
          },

          info: GetBuilder<MainController>(builder:(controller) {

           return Get.find<MainController>().familyID != null ?
          buildContainer("Joined".tr) : Container();
            
          },)
          
          ),






         
        // SliderItemData( 
        //   imageasset: "assets/live.png",
        //  title: "Live".tr,
        //  onTap: () {
        //     Get.to(() => BroadcasterLiveStreamsPage(),
        //         transition: Transition.rightToLeft);
        //   }
        //   ),




  
    ];

     final List<SliderItemData> ls2 = [

          SliderItemData( 
          imageasset: "assets/icons/babycry.png",
         title: "Allocry".tr,
         onTap: () {
            final mainController = Get.find<MainController>();
      final fullView =  Crytellhome();
      mainController.openEndDrawerWith(fullView);
            
          },
          
          ),

          SliderItemData(
            imageasset: "assets/icons/awareness.png",
            title: "Awareness".tr,
            onTap: () {    final mainController = Get.find<MainController>();
      final fullView = Awareness();
      mainController.openEndDrawerWith(fullView);
              
         
            },
          ),
   


                  SliderItemData( 
          imageasset: "assets/General/family.png",
         title: "Family".tr,
         onTap: () {    final mainController = Get.find<MainController>();
      final fullView = FamilyHome();
      mainController.openEndDrawerWith(fullView);
          
          },

          info: GetBuilder<MainController>(builder:(controller) {

           return Get.find<MainController>().familyID != null ?
          buildContainer("Joined".tr) : Container();
            
          },)
          
          ),




  
    ];
  

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: 
        width < 600
            ? Row(
          children: ls.map((v)=> SliderCard(item: v)).toList()
        ):SizedBox(width: 1060,
              child: GridView(
                shrinkWrap: true,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3),
                  physics: NeverScrollableScrollPhysics(),
                  children: ls2.map((v) => SliderCard(item: v)).toList()),
            )
    );
  }
}

class SliderCard extends StatelessWidget {
  final SliderItemData item;
  const SliderCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return  Card(
      
      child: Stack(
        children: [
          InkWell(
            onTap: item.onTap,
            child: SizedBox(
              width: Get.width*0.28,
              child: AspectRatio(
                aspectRatio: 1/1,
                child: Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 55,
                        child: Image.asset(
                          item.imageasset,
                        
                        
                        ),
                      ),
          
                      SizedBox(height: 8,),
                  
                      Center(child: Text(item.title.tr))
                    
                    ],
            
                  
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            right: 0,
            top: 0,
            child: item.info != null ? Padding(
              padding: const EdgeInsets.all(8.0),
              child: item.info!,
            ) : const SizedBox.shrink(),
          )
        ],
      ),
    );
  }
}


class SliderItemData {

  String title;
  String imageasset;
  Function () onTap;
  Widget? info;

  SliderItemData({
    required this.imageasset,
    required this.title,
    required this.onTap,
    this.info

  });
}


Widget buildContainer(String content){

 return Container(
              padding: const EdgeInsets.all(5.0),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(50.0),
              ),
              child: Text(
                content.toString().tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold
                ),
              ),
            );


}

