

import 'package:flutter/material.dart';
import 'package:savemom/features/user/Vitals/widgets/blood_glucose.dart';
import 'package:savemom/features/user/Vitals/widgets/blood_pressure.dart';
import 'package:savemom/features/user/Vitals/widgets/blood_saturation.dart';
import 'package:savemom/features/user/Vitals/widgets/bmi.dart';
import 'package:savemom/features/user/Vitals/widgets/hb.dart';
import 'package:savemom/features/user/Vitals/widgets/heart_rate.dart';
import 'package:savemom/features/user/Vitals/widgets/respiratory_rate.dart';
import 'package:savemom/features/user/Vitals/widgets/temperature.dart';
import 'package:savemom/model/vital_data.dart';

class VitalGrid extends StatelessWidget {
  final VitalData? vitalData;
  const VitalGrid({super.key, this.vitalData});

  @override
  Widget build(BuildContext context) {
    return 

    GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: 12.0,
                            mainAxisSpacing: 12.0,
                            childAspectRatio: 0.9,
                            children: [


                              BloodPressureVitalWidget(
                                bloodPressureHigh: vitalData?.bloodPressureH,
                                bloodPressureLow: vitalData?.bloodPressureL,
                              ),

                              TemperatureVitalWidget(
                                temperature: vitalData?.temperature,
                                
                              ),

                              BloodSaturationVitalWidget(
                                bloodSaturation: vitalData?.bloodSaturation,
                              ),

                              HeartRateVitalWidget(
                                heartRate: vitalData?.heartRate,

                              ),

                              BMIVitalWidget(
                                weight: vitalData?.bmiWeight,
                                height: vitalData?.bmiHeight,
                              ),

                              RespiratoryRateVitalWidget(
                                respiratoryRate: vitalData?.respiratoryRate,
                              ),

                              HBVitalWidget(
                                hbValue: vitalData?.hB,
                              ),

                              BloodGlucoseVitalWidget(
                                bloodGlucose: vitalData?.bloodGlucose,
                              )

                              

                            ]
                            
                            
                            
                          );
  }
}