
import 'package:firebase_vertexai/firebase_vertexai.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/AIApi.dart';
import 'package:savemom/features/allobot/allobot.dart';
import 'package:savemom/services/firebase.dart';

class Allobotcontroller extends GetxController {

  var ai = OurFirebase.textai;

  List<Map<String,dynamic>> convs = [];


  TextEditingController input = TextEditingController();

  bool aithinking = false;

  Future<void> converseWithAI([bool init=false]) async {

    if(input.text=="" || input.text.isEmpty || input.text.trim().isEmpty){
        return;
    }

    String prompt = "you are a medical maternal AI named allobot. only answer to health related prompts , you can give advise .. respond in md . prompt = ${input.text}";
        convs.add({"user":true,"msg":input.text});


       if(init){
//         Get.bottomSheet(
// Allobot()
//         );
   Get.to(()=>Allobot());

       }
       aithinking=true;
        input.text = "";
    update();
  //  var d =  await ai.generateContent([Content.text(prompt)]);
  final req = await Aiapi.askAllobot(prompt);

   convs.add({"user":false,"msg":req.detail});
update();
   
   aithinking=false;

  }
}