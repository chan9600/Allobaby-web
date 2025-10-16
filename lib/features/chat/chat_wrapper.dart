import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/custom_app_bar.dart';
import 'package:savemom/features/chat/connect/connect_with_users.dart';
import 'package:savemom/features/chat/conversations_page.dart';

class ChatWrapper extends StatefulWidget {
  const ChatWrapper({super.key});

  @override
  State<ChatWrapper> createState() => _ChatWrapperState();
}

class _ChatWrapperState extends State<ChatWrapper> with SingleTickerProviderStateMixin {

  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
      var width = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar:width<600? CustomAppBar("Chat", context,0):null,
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              height: 70,
              child: TabBar(
                indicatorAnimation: TabIndicatorAnimation.elastic,
                tabs: [
                Container(
                  height: 70,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.connect_without_contact),
                      SizedBox(width: 8),
                      Text("Connect".tr),
                    ],
                  ),
                ),
              
                Container(
                  height: 70,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline),
                      SizedBox(width: 8),
                      Text("Conversations".tr),
                    ],
                  ),
                ),
              ],
              controller: tabController,),
            ),
            
            
            Expanded(
              child: TabBarView(
                controller: tabController,
                children: [
                  ConnectWithUsers(),
                  ConversationsPage(id: Userapi.getUserID()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}