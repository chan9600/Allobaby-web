

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/utils.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:savemom/api/requests/dailyApi.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/features/user/Vitals/widgets/blood_glucose.dart';
import 'package:savemom/features/user/Vitals/widgets/blood_pressure.dart';
import 'package:savemom/features/user/Vitals/widgets/blood_saturation.dart';
import 'package:savemom/features/user/Vitals/widgets/bmi.dart';
import 'package:savemom/features/user/Vitals/widgets/hb.dart';
import 'package:savemom/features/user/Vitals/widgets/heart_rate.dart';
import 'package:savemom/features/user/Vitals/widgets/respiratory_rate.dart';
import 'package:savemom/features/user/Vitals/widgets/temperature.dart';
import 'package:savemom/model/vital_data.dart';
import 'package:savemom/api/requests/UserApi.dart';

class DailyVitalEditor extends StatefulWidget {
  final VitalData? vitalData;
  const DailyVitalEditor({super.key, this.vitalData});

  @override
  State<DailyVitalEditor> createState() => _DailyVitalEditorState();
}

class _DailyVitalEditorState extends State<DailyVitalEditor> {
  int? bloodPressureHigh;
  int? bloodPressureLow;
  double? temperature;
  String? temperatureUnit ;
  double? bloodSaturation;
  int? heartRate;
  double? bmiWeight;
  int? bmiHeight;
  int? respiratoryRate;
  double? hbValue;
  double? bloodGlucose;
  String? bloodGlucoseUnit;

  bool _loading = true;

  Future<void> fetchTodayVital() async {
    setState(() { _loading = true; });
    try {
      final userId = Userapi.getUserID();
      if (userId == null) {
        setState(() { _loading = false; });
        return;
      }
      final today = DateTime.now();
      final dateStr = "${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
      final res = await Dailyapi.getVitalByDate(userId, dateStr);
      if (res.success && res.item != null) {
        final item = res.item;
        print(item);
        setState(() {
          bloodPressureHigh = item['bloodPressureH'] is int ? item['bloodPressureH'] : (item['bloodPressureH'] is double ? (item['bloodPressureH'] as double).toInt() : null);
          bloodPressureLow = item['bloodPressureL'] is int ? item['bloodPressureL'] : (item['bloodPressureL'] is double ? (item['bloodPressureL'] as double).toInt() : null);
          temperature = item['temperature'] is double ? item['temperature'] : (item['temperature'] is int ? (item['temperature'] as int).toDouble() : null);
          bloodSaturation = item['bloodSaturation'] is double ? item['bloodSaturation'] : (item['bloodSaturation'] is int ? (item['bloodSaturation'] as int).toDouble() : null);
          heartRate = item['heartRate'] is int ? item['heartRate'] : (item['heartRate'] is double ? (item['heartRate'] as double).toInt() : null);
          bmiWeight = item['bmiWeight'] is double ? item['bmiWeight'] : (item['bmiWeight'] is int ? (item['bmiWeight'] as int).toDouble() : null);
          bmiHeight = item['bmiHeight'] is int ? item['bmiHeight'] : (item['bmiHeight'] is double ? (item['bmiHeight'] as double).toInt() : null);
          respiratoryRate = item['respiratoryRate'] is int ? item['respiratoryRate'] : (item['respiratoryRate'] is double ? (item['respiratoryRate'] as double).toInt() : null);
          hbValue = item['hB'] is double ? item['hB'] : (item['hB'] is int ? (item['hB'] as int).toDouble() : null);
          bloodGlucose = item['bloodGlucose'] is double ? item['bloodGlucose'] : (item['bloodGlucose'] is int ? (item['bloodGlucose'] as int).toDouble() : null);
          bloodGlucoseUnit = item['bloodGlucoseUnit']?.toString()??"mmol/L";
          temperatureUnit = item['temperatureMetric']?.toString() ?? "C";
        });
      }
    } catch (e) {
      // Optionally log error
    } finally {
      setState(() { _loading = false; });
    }
  }

  @override
  void initState() {
    super.initState();
    bloodPressureHigh = widget.vitalData?.bloodPressureH;
    bloodPressureLow = widget.vitalData?.bloodPressureL;
    temperature = widget.vitalData?.temperature;
    bloodSaturation = widget.vitalData?.bloodSaturation;
    heartRate = widget.vitalData?.heartRate;
    bmiWeight = widget.vitalData?.bmiWeight;
    bmiHeight = widget.vitalData?.bmiHeight;
    respiratoryRate = widget.vitalData?.respiratoryRate;
    hbValue = widget.vitalData?.hB;
    bloodGlucose = widget.vitalData?.bloodGlucose;
    bloodGlucoseUnit = widget.vitalData?.bloodGlucoseUnit;
    temperatureUnit = widget.vitalData?.temperatureUnit;
    fetchTodayVital();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Daily Vital Recorder".tr),
      ),
      body: Skeletonizer(
        enabled: _loading,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 34.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today, color: Colors.blueAccent),
                  SizedBox(width: 8),
                  Text(
                    "${DateTime.now().day.toString().padLeft(2, '0')}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().year}",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.count(
                shrinkWrap: true,
              //  physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12.0,
                mainAxisSpacing: 12.0,
                childAspectRatio: 1,
                children: [
                  BloodPressureVitalWidget(
                    bloodPressureHigh: bloodPressureHigh,
                    bloodPressureLow: bloodPressureLow,
                    onLowChanged: (p0) {
                      setState(() {
                        bloodPressureLow = p0;
                      });
                    },
                    onHighChanged: (p0) {
                      setState(() {
                        bloodPressureHigh = p0;
                      });
                    },
                  ),
                  TemperatureVitalWidget(
                    temperatureUnit: temperatureUnit,
                    temperature: temperature,
                    onTemperatureChanged: (p0) {
                      setState(() {
                        temperature = p0;
                      });
                    },
                    onUnitChanged: (p0) {
                      setState(() {
                        temperatureUnit = p0;
                      });
                    },
                  ),
                  BloodSaturationVitalWidget(
                    bloodSaturation: bloodSaturation,
                    onChanged: (p0) {
                      setState(() {
                        bloodSaturation = p0;
                      });
                    },
                  ),
                  HeartRateVitalWidget(
                    heartRate: heartRate,
                    onChanged: (p0) {
                      setState(() {
                        heartRate = p0;
                      });
                    },
                  ),
                  BMIVitalWidget(
                    weight: bmiWeight,
                    height: bmiHeight,
                    onHeightChanged: (p0) {
                      setState(() {
                        bmiHeight = p0;
                      });
                    },
                    onWeightChanged: (p0) {
                      setState(() {
                        bmiWeight = p0;
                      });
                    },
                  ),
                  RespiratoryRateVitalWidget(
                    respiratoryRate: respiratoryRate,
                    onChanged: (p0) {
                      setState(() {
                        respiratoryRate = p0;
                      });
                    },
                  ),
                  HBVitalWidget(
                    hbValue: hbValue,
                    onChanged: (p0) {
                      setState(() {
                        hbValue = p0;
                      });
                    },
                  ),
                  BloodGlucoseVitalWidget(
                    bloodGlucoseUnit:   bloodGlucoseUnit,
                    bloodGlucose: bloodGlucose,
                    onValueChanged: (p0) {
                      setState(() {
                        bloodGlucose = p0;
                      });
                    },
                    onUnitChanged: (p0) {
                      setState(() {
                        bloodGlucoseUnit = p0;
                      });
                    },
                  )
                ],
              ),
            ),
            SizedBox(height: 70,)
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final Map<String, dynamic> vitalJson = {
            "bloodPressureH": bloodPressureHigh,
            "bloodPressureL": bloodPressureLow,
            "temperature": temperature,
            "temperatureMetric": temperatureUnit,
            "bloodSaturation": bloodSaturation,
            "heartRate": heartRate,
            "bmiWeight": bmiWeight,
            "bmiHeight": bmiHeight,
            "respiratoryRate": respiratoryRate,
            "hB": hbValue,
            "bloodGlucose": bloodGlucose,
            "bloodGlucoseUnit": bloodGlucoseUnit,
            "record_date": DateTime.now().toIso8601String(),
          };
          print(vitalJson);

          final req = await Dailyapi.createDailyVital(vitalJson);

          if (req.success) {
            Get.back(result: true);
            showToast("Vital data saved successfully", true);
          } else {
            showToast(req.detail, false);
          }
        },
        child: Icon(Icons.check),
        tooltip: 'Save Vital Data',
      ),
    );
  }
}