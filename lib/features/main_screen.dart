import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/components/bottom_navigation.dart';
import 'package:savemom/components/responsive_layout/responsive_layout.dart';
import 'package:savemom/controllers/CallController.dart';
import 'package:savemom/controllers/family_controller.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/controllers/nav_controller.dart';
import 'package:savemom/controllers/pregnancy_controller.dart';
import 'package:savemom/features/actions/allobot_new.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';
import 'package:savemom/features/bottom_sheet/bottom_sheet_model.dart';
import 'package:savemom/features/home/home_common.dart';
import 'package:savemom/features/newsfeed/state/content_state.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int i = 0;
  PageController pageController = PageController();

  NavController navController = Get.put(NavController());
  PregnancyController pregController = Get.put(PregnancyController());

  MainController mainc = Get.put(MainController());

  GlobalUserController globalUserController = Get.put(GlobalUserController());

  BottomSheetController bottomSheetController =
      Get.put(BottomSheetController());

  CallController callController = Get.put(CallController());

  FamilyController familyController = Get.put(FamilyController());

  final cont = Get.put(ContentState());

  @override
  void initState() {
    super.initState();

    callController.listenForCall();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    var width = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBody: true,
      // bottomNavigationBar:bottomNavigationBar(navController, context) ,
      bottomNavigationBar: width < 600
          ? CustomBottomNavigationBar(navController: navController)
          : null,

      floatingActionButtonLocation: width < 600
          ? FloatingActionButtonLocation.centerDocked
          : FloatingActionButtonLocation.startFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.transparent,
        child: Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  primaryColor.withValues(alpha: 0.9),
                  primaryColor,
                ],
              ),
            ),
            child: Image.asset("assets/baby_white.png")),
        onPressed: () {
          // Get.to(()=>
          // // AddContentListDrawer(),
          // AddBabyRecordPage(),

          // transition: Transition.rightToLeft);

          // showAllobotModalWithEmoji(context);
          // Get.to(()=> AllobotNew(),
          // transition: Transition.zoom,);
          showModalBottomSheet(
            context: context,
            showDragHandle: true,
            isScrollControlled: true,
            builder: (context) {
              return DraggableScrollableSheet(
                expand: true,
                initialChildSize: 1.0,
                minChildSize: 1.0,
                maxChildSize: 1.0,
                builder: (context, scrollController) {
                  return AllobotNew(
                    showAppBar: false,
                  );
                },
              );
            },
          );
        },
      ),

      body: ResponsiveLayout(
        mobileBody: GetBuilder<NavController>(builder: (controller) {
          try {
            //           pageController.animateToPage(
            // controller.selectedIndex.value,
            // duration: Duration(seconds: 1),
            // curve: Curves.linearToEaseOut);
            pageController.jumpToPage(controller.selectedIndex.value);
          } catch (e) {}

          return PageView(
            controller: pageController,
            children: bodyRoutes,
            onPageChanged: (value) {
              print(value);
              navController.selectedIndex.value = value;
            },
          );
        }),
        DesktopBody: HomeCommon(),
      ),
    );
  }
}
