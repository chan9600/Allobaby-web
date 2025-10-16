import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:savemom/model/recent_user.dart';
import 'package:savemom/Config/Colors.dart';
import 'user_card.dart';

class ParentCard extends StatelessWidget {
  final UserModel? mother;
  final UserModel? father;

  const ParentCard({
    super.key,
    required this.mother,
    required this.father,
  });

  @override
  Widget build(BuildContext context) {
    // Handle cases where one or both parents might be null
    if (mother == null && father == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.family_restroom_outlined,
              color: Colors.white.withOpacity(0.7),
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              "No parent information available".tr,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (mother != null) ...[
          UserCard(user: mother!, userType: "Mother"),
          if (father != null) const SizedBox(width: 16),
        ],
        if (father != null)
          UserCard(user: father!, userType: "Father"),
      ],
    );
  }
}
