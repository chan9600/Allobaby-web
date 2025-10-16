

import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/features/chat/chat_page.dart';
import 'package:savemom/model/recent_user.dart';
import 'package:savemom/services/firebase.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> navigateToChat(UserModel user,[String? type]) async {


      final cid = await OurFirebase.getConversationId(
      Userapi.getUserID()! , user.id);

      if(cid==null){
      Get.to(()=> 
        ChatPage(conversationId: null, currentUserId: Userapi.getUserID() ?? "", 
        otherUserId: user.id, name: user.name, image:user.image,
        type: type,
        )
        );
      }else{

        Get.to(()=>
        ChatPage(conversationId: cid,
        currentUserId: Userapi.getUserID() ?? "", 
        otherUserId: user.id, name: user.name, image:user.image,
        type: type,
        )
        );
      

      }



}


void makePhoneCall(String phoneNumber) async {
  final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);

  if (await canLaunchUrl(phoneUri)) {
    await launchUrl(phoneUri);
  } else {
    throw 'Could not launch $phoneNumber';
  }
}


Future<void> makeVideoCall(String userid,{ String type = "Patient"}) async {

            await Permission.microphone.request();
          await Permission.camera.request();

          
          if (await Permission.camera.isGranted &&
          await Permission.microphone.isGranted
              ) {
                print("Call Triggered");
                await OurFirebase.createCall(userid,type);
              }



}
