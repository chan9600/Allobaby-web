import 'package:flutter/material.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/features/family/widgets/components/parent_card.dart';
import 'package:savemom/model/recent_user.dart';

class FatherMotherView extends StatelessWidget {

  final UserModel? father;
  final UserModel? mother;

  const FatherMotherView({super.key, required this.father, required this.mother});

  @override
  Widget build(BuildContext context) {

    return Container(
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
              // borderRadius: const BorderRadius.only(
              //   bottomLeft: Radius.circular(24),
              //   bottomRight: Radius.circular(24),
              // ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
  
                  // Parent cards
                  ParentCard(mother: mother, father: father),
                ],
              ),
            ),
          );
  }
}