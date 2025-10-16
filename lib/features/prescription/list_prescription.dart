import 'package:cached_network_image/cached_network_image.dart';
import 'package:savemom/components/reusable/mother_required.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/api/requests/prescription_api.dart';
import 'package:savemom/components/show_custom_dialog.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/prescription/addprescription.dart';
import 'package:savemom/features/prescription/view_prescription.dart';

class PrescriptionList extends StatefulWidget {
  const PrescriptionList({super.key});

  @override
  State<PrescriptionList> createState() => _PrescriptionListState();
}

class _PrescriptionListState extends State<PrescriptionList> {
  Widget selectPage = SizedBox();
  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      endDrawer: Drawer(
        shape: RoundedRectangleBorder(),
        child: SafeArea(child: selectPage),
      ),
      appBar: AppBar(title: Text("Prescription".tr)),
      body: Column(
        children: [
          _buildAddPrescriptionButton(context, width),
          Expanded(
              child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildPrescriptionList(width),
          )),
        ],
      ),
    );
  }

  Widget _buildAddPrescriptionButton(BuildContext context, double width) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Builder(builder: (context) {
        return OutlinedButton(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
          onPressed: width < 600
              ? () {
                  if (checkMotherStatus()) {
                    return;
                  }

                  Get.to(() => AddPrescription(
                        onPrescriptionAdded: () {
                          setState(() {});
                        },
                      ));
                }
              : () {
                  if (checkMotherStatus()) {
                    return;
                  }
                  Scaffold.of(context).openEndDrawer();

                  setState(() {
                    selectPage = AddPrescription(
                      onPrescriptionAdded: () {
                        setState(() {});
                      },
                    );
                  });
                },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Icon(Icons.camera),
              Text("SCAN AND ADD NEW REPORT".tr),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPrescriptionList(double width) {
    return FutureBuilder(
      future: PrescriptionApi.getPrescriptions(Userapi.getUserID()!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Skeletonizer(
            enabled: true,
            child: ListView.builder(
              itemCount: 5,
              itemBuilder: (context, index) {
                return Card(
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    title: Container(
                      width: double.infinity,
                      height: 16,
                      color: Colors.grey[300],
                    ),
                    subtitle: Container(
                      width: 120,
                      height: 14,
                      color: Colors.grey[200],
                      margin: const EdgeInsets.only(top: 8),
                    ),
                  ),
                );
              },
            ),
          );
        } else if (snapshot.hasError) {
          return Center(child: Text("Error: ���{snapshot.error}".tr));
        } else if (!snapshot.hasData || snapshot.data!.items.isEmpty) {
          return Center(
              child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.list_alt,
                size: 64,
                color: Colors.grey[400],
              ),
              SizedBox(
                height: 16,
              ),
              Text(
                "No prescriptions found".tr,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please scan and create new report'.tr,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ));
        } else {
          final prescriptions = snapshot.data!.items;
          return ListView.builder(
            itemCount: prescriptions.length,
            itemBuilder: (context, index) {
              final prescription = prescriptions[index];
              return _buildPrescriptionTile(prescription, context,width);
            },
          );
        }
      },
    );
  }

  Widget _buildPrescriptionTile(Map<String, dynamic> prescription, context,double width) {
    return Dismissible(
      key: Key(prescription["id"].toString()),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        bool deleted = false;
        await showCustomDialog(
          context: context,
          title: "Delete Prescription",
          subtitle: "Are you sure you want to delete this prescription?",
          onActionPressed: () async {
            final req =
                await PrescriptionApi.deletePrescription(prescription["id"]);
            if (req.success) {
              setState(() {});
              Navigator.of(context).pop();
              deleted = true;
            }
            showToast(req.detail, req.success);
          }  ,
        );
        return deleted;
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap:width<600? () async {
              await Get.to(
                () => ViewPrescription(
                  prescriptionId: prescription["id"],
                ),
                transition: Transition.rightToLeft,
              );
              setState(() {});
            }: () {
                  Scaffold.of(context).openEndDrawer();

                  setState(() {
                    selectPage = ViewPrescription(
                  prescriptionId: prescription["id"],
                );
                  });
                },
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                        imageUrl: prescription["imageUrl"] ?? "",
                        placeholder: (context, url) => Center(
                              child: CircularProgressIndicator(),
                            ),
                        height: 80,
                        width: 80,
                        fit: BoxFit.cover,
                        errorWidget: (context, error, stackTrace) =>
                            Image.asset(
                              "assets/icons/medicine.png",
                              height: 20,
                              width: 20,
                            )),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat.yMMMd().format(
                            DateTime.parse(prescription["createdAt"]),
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          prescription["description"] == null ||
                                  prescription["description"].toString().isEmpty
                              ? "No description available".tr
                              : prescription["description"],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
