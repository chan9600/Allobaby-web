import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:savemom/api/requests/familyApi.dart';
import 'package:savemom/model/recent_user.dart';



class FamilyRequestData {
  final String id;
  final UserModel user;

  const FamilyRequestData({
    required this.id,
    required this.user,
  });
}


final List<FamilyRequestData> _mockRequests = [
  FamilyRequestData(
    id: 'req_101',
    user: UserModel(
      id: 'user_01',
      name: 'Maya',
      image: 'https://i.pravatar.cc/150?img=25',
      phone: "",
      email: ""
    ),
  ),
  FamilyRequestData(
    id: 'req_102',
    user: UserModel(
      id: 'user_02',
      name: 'Alex Johnson',
      image: 'https://i.pravatar.cc/150?img=11',
      phone: "",
      email: ""
    ),
  ),
  FamilyRequestData(
    id: 'req_103',
    user:  UserModel(
      id: 'user_03',
      name: 'Leo',
      image: 'https://i.pravatar.cc/150?img=36',
      phone: "",
      email: ""
    ),
  ),
];



class FamilyRequests extends StatefulWidget {
  const FamilyRequests({super.key});

  @override
  State<FamilyRequests> createState() => _FamilyRequestsState();
}

class _FamilyRequestsState extends State<FamilyRequests> {

  List<FamilyRequestData> items = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    Familyapi.getFamilyRequest().then((response){

      if(response.success){
        final List<dynamic> data = response.items ?? [];
        print(data);
        items = data.map((item) {
          return FamilyRequestData(
            id: item['id'],
            user: UserModel.fromJson(item['user']),
          );
        }).toList();
      }

    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text('Family Requests'.tr),
        centerTitle: true,
      ),
      body: ListView.builder(
        // Use the mock data list to build the UI
        itemCount: items.length,
        itemBuilder: (context, index) {
          final request = items[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              // User's profile image
              leading: CircleAvatar(
                radius: 28,
                backgroundImage: NetworkImage(request.user.image ?? 'https://i.pravatar.cc/150?img=1'),
              ),
              // User's name
              title: Text(
                request.user.name.tr,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle:  Text('Wants to join your family'.tr),
              // Accept and Decline action buttons
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Accept Button
                  IconButton(
                    icon: const Icon(Icons.check_circle_outline,
                        color: Colors.green, size: 30),
                    onPressed: () {
                      // TODO: Implement accept logic
                      print('Accepted request from ${request.user.name}');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                'Accepted request from ${request.user.name}'.tr)),
                      );
                    },
                    tooltip: 'Accept',
                  ),
                  // Decline Button
                  IconButton(
                    icon: const Icon(Icons.cancel_outlined,
                        color: Colors.red, size: 30),
                    onPressed: () {
                      // TODO: Implement decline logic
                      print('Declined request from ${request.user.name}');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                'Declined request from ${request.user.name}'.tr)),
                      );
                    },
                    tooltip: 'Decline',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}