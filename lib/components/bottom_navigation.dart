
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:savemom/controllers/nav_controller.dart';
import 'package:savemom/features/chat/chat_wrapper.dart';

import 'package:savemom/features/home/home.dart';
import 'package:savemom/features/service/service_screen.dart';
import 'package:savemom/features/settings/settings_screen.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final NavController navController;
  const CustomBottomNavigationBar({super.key , required this.navController});

  @override
  Widget build(BuildContext context) {

    Color PrimaryColor = Theme.of(context).primaryColor;


  return Obx(
    () => BottomAppBar(
      
      // color: PrimaryColor,
      elevation: 2,
      shape: CircularNotchedRectangle(),
      notchMargin: 2,
      height: 70,
      child: Container(

        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                MaterialButton(
                  minWidth: 40,
                  onPressed: () {
                    navController.selectedIndex.value = 0;
                    navController.update();
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Icon(
                        Icons.home_outlined,
                        color: navController.selectedIndex.value == 0
                            ? PrimaryColor
                            : Colors.grey,
                      ),
    
    
    
                      Text(
                        "Home".tr,
                        style: TextStyle(
                          fontSize: 12,
                          color: navController.selectedIndex.value == 0
                              ? PrimaryColor
                              : Colors.grey,
                        ),
                      )
                    ],
                  ),
                ), SizedBox(width:70 ,),
                MaterialButton(
                  minWidth: 40,
                  onPressed: () {
                    navController.selectedIndex.value = 1;
                    navController.update();
    
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Icon(
                        Icons.auto_awesome_outlined,
                        color: navController.selectedIndex.value == 1
                            ? PrimaryColor
                            : Colors.grey,
                      ),
                      Text(
                        "Services".tr,
                        style: TextStyle(
                          fontSize: 12,
                          color: navController.selectedIndex.value == 1
                              ? PrimaryColor
                              : Colors.grey,
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MaterialButton(
                  minWidth: 40,
                  onPressed: () {
                    navController.selectedIndex.value = 2;
                    navController.update();
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        color: navController.selectedIndex.value == 2
                            ? PrimaryColor
                            : Colors.grey,
                      ),
                      Text(
                        "Chat".tr,
                        style: TextStyle(
                          fontSize: 12,
                          color: navController.selectedIndex.value == 2
                              ? PrimaryColor
                              : Colors.grey,
                        ),
                      )
                    ],
                  ),
                ),
                SizedBox(width:70 ,),
                MaterialButton(
                  minWidth: 40,
                  onPressed: () {
                    navController.selectedIndex.value = 3;
                    navController.update();
    
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Icon(
                        Icons.settings_outlined,
                        color: navController.selectedIndex.value == 3
                            ? PrimaryColor
                            : Colors.grey,
                      ),
                      Text(
                        "Settings".tr,
                        style: TextStyle(
                          fontSize: 12,
                          color: navController.selectedIndex.value == 3
                              ? PrimaryColor
                              : Colors.grey,
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );


  }
}

final List<Widget> bodyRoutes = <Widget>[
  Home(),
  // UsersList(),
  // UsersListPaginated(),
  ServiceScreen(),
  // ConversationsPage(id: Userapi.getUserID()),
  ChatWrapper(),
  // Awareness(),
  // ChatPage(),
  SettingsScreen()

];
