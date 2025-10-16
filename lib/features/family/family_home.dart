import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/familyApi.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/controllers/family_controller.dart';
import 'package:savemom/features/family/family_requests.dart';
import 'package:savemom/features/family/widgets/ask_to_join.dart';
import 'package:savemom/features/family/widgets/family_detail.dart';
import 'package:savemom/model/family_data.dart';

class FamilyHome extends StatefulWidget {
  const FamilyHome({super.key});

  @override
  State<FamilyHome> createState() => _FamilyHomeState();
}

class _FamilyHomeState extends State<FamilyHome> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:Text("Family".tr),

        // actions: [
        //   IconButton(onPressed: (){
        //     Get.to(()=> AskToJoinFamily());
        //   }, icon: Icon(Icons.abc)),


        //   TextButton.icon(
        //     label: Text("Join Requests".tr),
        //     icon: const Icon(Icons.family_restroom),
        //     onPressed: () {
        //       Get.to(() => FamilyRequests());
        //     },
        //   ),
        // ]
   
      ),
      body: SafeArea(
        child: FutureBuilder<APIResponse>(
          future: Familyapi.getMyFamily(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'.tr));
            } else {

              final response = snapshot.data!;
          
              if(!response.success){
        
                return Center(child: Text("Network Error".tr));
              }
        
              final data = response.item !=null ? FamilyData.fromJson(response.item) : null;

              Get.find<FamilyController>().updateFamilyData(data);

              return data != null ?
              FamilyDetail(data: data)
              
              : AskToJoinFamily(onJoinFamily: () {
                
                setState(() {
                  
                });
                
              },);
            }
          },
        ),
      ),
    );
  }
}