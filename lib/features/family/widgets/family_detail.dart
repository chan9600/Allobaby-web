import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';
import 'package:savemom/components/skeleton/skeleton_card_list.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/family/widgets/add_mother_popup.dart';
import 'package:savemom/model/family_data.dart';
import 'package:savemom/model/recent_user.dart';
import 'package:savemom/model/baby_record.dart';
import 'package:savemom/features/user/baby_monitoring/baby_monitoring.dart';
import 'package:share_plus/share_plus.dart';
import 'package:savemom/components/skeleton/skeleton_family_loader.dart'; // Import skeleton loader
import 'components/family_member_card.dart';
import 'components/parent_card.dart';
import 'components/user_card.dart';
import 'components/empty_family_state.dart';


class FamilyDetail extends StatelessWidget {
  final FamilyData data;
  const FamilyDetail({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      floatingActionButton: data.mother == null
          ? FloatingActionButton.extended(
              onPressed: () {
                Get.to(() => MotherAddWidget(familyID: data.id));
              },
              label: Text("Add".tr),
              icon: const Icon(Icons.add),
            )
          : null,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    getPrimaryColor(context),
                    getPrimaryColor(context).withOpacity(0.8),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // Family title
                    Text(
                      "Family Overview".tr,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Parent cards
                    ParentCard(mother: data.mother, father: data.father),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            if(Get.find<MainController>().healthData?.userId == Userapi.getUserID())
            ...[
      
                        
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(
                            Icons.family_restroom,
                            size: 32,
                            color: getPrimaryColor(context),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Father Code".tr,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
      
                          SizedBox(height: 8),
      
                          Text(
                            "Share this code with the father to join the family.”".tr,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  data.code ?? "No Family Code".tr,
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    // fontSize: 16,
                                    letterSpacing: 3,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                                SizedBox(width: 16,),
                                
                                Material(
                                  color: getPrimaryColor(context).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      Clipboard.setData(ClipboardData(text: data.code ?? ""));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content:  Row(
                                            children: [
                                              Icon(Icons.check_circle, color: Colors.white, size: 20),
                                              SizedBox(width: 8),
                                              Text("Family code copied!".tr),
                                            ],
                                          ),
                                          backgroundColor: Colors.green,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Icon(
                                        Icons.copy_rounded,
                                        color: getPrimaryColor(context),
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                
                // Expanded(child: Container(
                //   padding: const EdgeInsets.all(24),
                //   child: QrImageView(
                //   data: data.id,
                //   version: QrVersions.auto,
                //   gapless: false,
                // )
                // ))
                ],
              ),
            ),
      
            const SizedBox(height: 32),
      
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (){
      
                  final shareMessage = """👨‍👩‍👧 Join my family on SaveMom! \n Let’s stay connected and support each other. 💚\n🔐 Family Code: ${data.code}\nDownload the app and enter the code to join!""";
      
      
                    SharePlus.instance.share(ShareParams(text: shareMessage));
      
      
                }, child: Text("Share Family Code".tr, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: getPrimaryColor(context),
                  ),
                ),
              ),
            )
      
            
      
      
            ],
      
      
            const SizedBox(height: 24),
      
      


                              Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 24.0),

                                child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons.people_rounded,
                                                        color: getPrimaryColor(context),
                                                        size: 28,
                                                      ),
                                                      const SizedBox(width: 12),
                                                      Text(
                                                        "Family Members".tr,
                                                        style: theme.textTheme.titleLarge?.copyWith(
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                              ),

                              const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: FutureBuilder<List<dynamic>>(
                future: Future.wait([
                  Future.value(data.users ?? []), // Family members
                  _fetchBabyRecords(), // Baby list
                ]),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SkeletonCardList(); // Show skeleton loader
                  } else if (snapshot.hasError) {
                    return  Text("Error loading data".tr);
                  } else if (snapshot.hasData) {
                    final familyMembers = snapshot.data![0] as List<UserModel>;
                    final babies = snapshot.data![1] as List<BabyRecord>;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (familyMembers.isNotEmpty)
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: familyMembers.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final user = familyMembers[index];
                              return FamilyMemberCard(
                                user: user,
                                index: index,
                                showArrow: false,
                              );
                            },
                          ),

                        const SizedBox(height: 16),

                        if (babies.isNotEmpty)
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: babies.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final baby = babies[index];
                              return GestureDetector(
                                onTap: () {
                                  // Navigate to BabyMonitoring with selected baby using parameter
                                  Get.to(() => BabyMonitoring(
                                    userId: Userapi.getUserID() ?? '',
                                    selectedBabyId: baby.id,
                                  ));
                                },
                                child: FamilyMemberCard(
                                  user: UserModel(
                                    id: baby.id,
                                    name: baby.name,
                                    image: baby.profilePic,
                                    email: "", // Placeholder as email is not available in BabyRecord
                                    phone: "", // Placeholder as phone is not available in BabyRecord
                                  ),
                                  index: index,
                                  gender: baby.gender, // Pass gender to FamilyMemberCard
                                ),
                              );
                            },
                          ),
                      ],
                    );
                  } else {
                    return const EmptyFamilyState();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<List<BabyRecord>> _fetchBabyRecords() async {
    final response = await PregnancyApi.getBirthRecords(Userapi.getUserID());
    if (response.success ) {
      final data = response.items as List<dynamic>;
      return data.map((item) => BabyRecord.fromJson(item)).toList();
    }
    return [];
  }
}