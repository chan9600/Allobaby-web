import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/features/user/Vitals/vital_grid_view.dart';
import 'package:savemom/features/user/checkup/model/appointment_checkup_model.dart';
import 'package:savemom/features/user/checkup/waiting_for_doctor.dart';
import 'package:savemom/features/user/medical_report/medical_report_page.dart';
import 'package:savemom/model/self_screen_model.dart';

class CheckUpReport extends StatefulWidget {
  FullAppointmentReport data;
  CheckUpReport({super.key, required this.data});

  @override
  State<CheckUpReport> createState() => _CheckUpReportState();
}

class _CheckUpReportState extends State<CheckUpReport> {
  Widget selectPage = SizedBox();
  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    List<String> ls = [];

    final PrimaryColor = getPrimaryColor(context);

    print(widget.data);
    // return Container();

    // if (data?["prescription"] != null) {
    //   items = data["prescription"];
    // }

    return Scaffold(
      endDrawer: Drawer(
        shape: RoundedRectangleBorder(),
        child: SafeArea(child: selectPage),
      ),
      appBar: AppBar(
        title: Text(
          "Checkup Details".tr,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        elevation: 0,
        // backgroundColor: PrimaryColor.withOpacity(0.1),
        actions: [
          if (widget.data.checkupDate != null)
            Builder(
              builder: (context) {
                return Container(
                  // margin: const EdgeInsets.only(right: 12),
                  child: TextButton.icon(
                    onPressed: width < 600
                        ? () {
                            Get.to(() => MedicalReportPage(
                                  patientId: "",
                                  appointmentData: widget.data,
                                  date: widget.data.checkupDate!,
                                  screeningData: widget.data.selfScreening != null
                                      ? SelfScreeningModel.fromJson(
                                          widget.data.selfScreening!.toJson())
                                      : null,
                                  title: "Appointment Report".tr,
                                ));
                            // Get.to(() => CheckupReportGenerator(
                            //   id: data["id"],
                            //   reportDetails: data,
                            // ));
                          }
                        : () {
                            Scaffold.of(context).openEndDrawer();
                
                            setState(() {
                              selectPage = MedicalReportPage(
                                patientId: "",
                                appointmentData: widget.data,
                                date: widget.data.checkupDate!,
                                screeningData: widget.data.selfScreening != null
                                    ? SelfScreeningModel.fromJson(
                                        widget.data.selfScreening!.toJson())
                                    : null,
                                title: "Appointment Report".tr,
                              );
                            });
                          },
                    icon: Icon(Icons.file_copy, color: PrimaryColor),
                    label: Text(
                      "Report".tr,
                      style: TextStyle(
                        color: PrimaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      // backgroundColor: PrimaryColor.withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                );
              }
            )
        ],
      ),
      body: widget.data == null
          ? Center(
              child: Text(
                "Checkup Details Not Available".tr,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            )
          : Container(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.data.checkupDate == null)
                        const WaitingForDoctorWidget(),
                      if (widget.data.checkupDate != null)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                spreadRadius: 1,
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                flex: 4,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Doctor Name".tr,
                                      style: TextStyle(
                                        color: PrimaryColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 8.0),
                                    Text(
                                      widget.data.doctor?.name ?? "Unknown".tr,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 16.0),
                                    RichText(
                                      text: TextSpan(
                                        text: "Date:  ".tr,
                                        style: TextStyle(
                                          color: PrimaryColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: DateFormat('dd-MM-yyyy').format(
                                              widget.data.checkupDate!,
                                            ),
                                            style: const TextStyle(
                                              color: Black,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          )
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Column(
                                  children: [
                                    widget.data.healthStatus == null
                                        ? const Text("")
                                        : Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                            ),
                                            child: Image.asset(
                                              'assets/risk/${widget.data.healthStatus?.toLowerCase()}.png',
                                              scale: 3.7,
                                            ),
                                          ),
                                    const SizedBox(height: 6.0),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(),
                                      child: Text(
                                        "Risk Status: ".tr +
                                            (widget.data.healthStatus ??
                                                "Waiting for Input"),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      const SizedBox(height: 20.0),
                      if (widget.data.summary != null)
                        _buildSectionCard(
                          title: "Case Summary".tr,
                          child: Text(
                            widget.data.summary ?? "No summary available".tr,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              height: 1.6,
                              letterSpacing: 0.15,
                            ),
                            textAlign: TextAlign.justify,
                          ),
                        ),
                      const SizedBox(height: 20.0),

                      if (widget.data.prescriptions != null &&
                          widget.data.prescriptions!.isNotEmpty)
                        _buildSectionCard(
                          title: "Prescription".tr,
                          child: SizedBox(
                            width: double.infinity,
                            child: Theme(
                              data: Theme.of(context).copyWith(
                                dividerColor: PrimaryColor.withOpacity(0.1),
                              ),
                              child: DataTable(
                                columnSpacing: 0,
                                horizontalMargin: 0,
                                headingRowColor: MaterialStateColor.resolveWith(
                                  (states) => PrimaryColor,
                                ),
                                headingTextStyle: const TextStyle(
                                  color: White,
                                  fontWeight: FontWeight.bold,
                                ),
                                dataRowColor: MaterialStateColor.resolveWith(
                                  (states) => Colors.white,
                                ),
                                border: TableBorder.all(
                                  color: PrimaryColor.withOpacity(0.2),
                                  width: 1,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                columns: [
                                  DataColumn(
                                    headingRowAlignment:
                                        MainAxisAlignment.center,
                                    columnWidth: FlexColumnWidth(8),
                                    label: Text('Tablets'.tr),
                                  ),
                                  DataColumn(
                                    headingRowAlignment:
                                        MainAxisAlignment.center,
                                    columnWidth: FlexColumnWidth(8),
                                    label: Text('Units'.tr),
                                  ),
                                  DataColumn(
                                    headingRowAlignment:
                                        MainAxisAlignment.center,
                                    columnWidth: FlexColumnWidth(8),
                                    label: Text('Duration'.tr),
                                  ),
                                ],
                                rows: widget.data.prescriptions
                                        ?.elementAt(0)
                                        .medicines
                                        ?.map(
                                          (e) => DataRow(
                                            cells: <DataCell>[
                                              DataCell(
                                                Center(
                                                  child: Text(
                                                    e.medicineName ??
                                                        "Unknown Medicine".tr,
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        fontSize: 12),
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                Center(
                                                  child: Text(
                                                    e.dosage.toString().tr,
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        fontSize: 12),
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                Center(
                                                  child: Text(
                                                    e.durationDays.toString() +
                                                        " days".tr,
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        fontSize: 12),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                        .toList() ??
                                    [],
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 20.0),

                      if (widget.data.nextAppointment?.appointmentDate != null)
                        _buildSectionCard(
                          title: "Next Appointment Time".tr,
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                color: PrimaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                DateFormat('dd-MM-yyyy').format(
                                  widget.data.nextAppointment!.appointmentDate,
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20.0),
                      // if (data["labrequest"] != null)
                      //   _buildSectionCard(
                      //     title: "Lab Requests".tr,
                      //     child: Wrap(
                      //       spacing: 12.0,
                      //       runSpacing: 12.0,
                      //       children: List.generate(
                      //         labrequests.length,
                      //         (index) {
                      //           return Chip(
                      //             // backgroundColor: PrimaryColor.withOpacity(0.1),
                      //             shape: RoundedRectangleBorder(
                      //               borderRadius: BorderRadius.circular(10.0),

                      //             ),
                      //             label: Text(labrequests[index]),
                      //             labelStyle: TextStyle(
                      //               color: Get.isDarkMode ? White : PrimaryColor,
                      //               fontWeight: FontWeight.w600,
                      //             ),
                      //             padding: const EdgeInsets.symmetric(
                      //               horizontal: 8,
                      //               vertical: 4,
                      //             ),
                      //           );
                      //         },
                      //       ),
                      //     ),
                      //   ),
                      // const SizedBox(height: 20.0),
                      if (widget.data.selfScreening?.params?["symptoms"] !=
                          null)
                        _buildSectionCard(
                          title: "Symptoms".tr,
                          child: Wrap(
                            spacing: 12.0,
                            runSpacing: 12.0,
                            children: List.generate(
                              widget.data.selfScreening?.params?["symptoms"]
                                  .length,
                              (index) {
                                return Chip(
                                  // backgroundColor: Colors.red.withOpacity(0.1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                  label: Text(widget.data.selfScreening
                                      ?.params?["symptoms"][index]),
                                  labelStyle: TextStyle(
                                    color:
                                        Get.isDarkMode ? White : PrimaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      const SizedBox(height: 20.0),
                      if (widget.data.selfScreening?.vitalData != null)
                        _buildSectionCard(
                          title: "Vitals".tr,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          child: null,
                        ),

                      VitalGrid(
                        vitalData: widget.data.selfScreening?.vitalData,
                      )
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget? child,
    EdgeInsetsGeometry? padding,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: PrimaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: PrimaryColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (child != null)
            Padding(
              padding: padding ?? const EdgeInsets.all(16),
              child: child,
            ),
        ],
      ),
    );
  }
}

class vitals {
  String title;
  String image;
  String value;
  vitals({required this.title, required this.image, required this.value});
}
