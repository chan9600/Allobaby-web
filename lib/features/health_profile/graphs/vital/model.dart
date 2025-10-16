  
  
  class VitalGraphData {
    int bloodPressureH;
    int bloodPressureL;
    double temperature;
    double bloodSaturation;
    int heartRate;
    int bmiHeight;
    double bmiWeight;
    int respiratoryRate;
    double hB;
    double bloodGlucose;
    String bloodGlucoseUnit;
    DateTime? createdAt;
    String label;
    

    VitalGraphData({
      this.bloodPressureH = 0,
      this.bloodPressureL = 0,
      this.temperature = 0.0,
      this.bloodSaturation = 0.0,
      this.heartRate = 0,
      this.bmiHeight = 0,
      this.bmiWeight = 0.0,
      this.respiratoryRate = 0,
      this.hB = 0.0,
      this.bloodGlucose = 0.0,
      this.bloodGlucoseUnit = '',
      this.createdAt,
      required this.label
    });

    factory VitalGraphData.fromJson(Map<String, dynamic> json) {

      return VitalGraphData(
        bloodPressureH: (json['bloodPressureH'] is double)
        ? (json['bloodPressureH'] as double).toInt()
        : (json['bloodPressureH'] ?? 0),
        bloodPressureL: (json['bloodPressureL'] is double)
        ? (json['bloodPressureL'] as double).toInt()
        : (json['bloodPressureL'] ?? 0),
        temperature: (json['temperature'] ?? 0).toDouble(),
        bloodSaturation: (json['bloodSaturation'] ?? 0).toDouble(),
        heartRate: (json['heartRate'] is double)
        ? (json['heartRate'] as double).toInt()
        : (json['heartRate'] ?? 0),
        bmiHeight: (json['bmiHeight'] is double)
        ? (json['bmiHeight'] as double).toInt()
        : (json['bmiHeight'] ?? 0),
        bmiWeight: (json['bmiWeight'] ?? 0).toDouble(),
        respiratoryRate: (json['respiratoryRate'] is double)
        ? (json['respiratoryRate'] as double).toInt()
        : (json['respiratoryRate'] ?? 0),
        hB: (json['hB'] ?? 0).toDouble(),
        bloodGlucose: (json['bloodGlucose'] ?? 0).toDouble(),
        bloodGlucoseUnit: json['bloodGlucoseUnit'] ?? '',
        createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'])
        : null,
        label: json["label"] ?? ""
      );
    }

    Map<String, dynamic> toJson() {
      return {
        'bloodPressureH': bloodPressureH,
        'bloodPressureL': bloodPressureL,
        'temperature': temperature,
        'bloodSaturation': bloodSaturation,
        'heartRate': heartRate,
        'bmiHeight': bmiHeight,
        'bmiWeight': bmiWeight,
        'respiratoryRate': respiratoryRate,
        'hB': hB,
        'bloodGlucose': bloodGlucose,
        'bloodGlucoseUnit': bloodGlucoseUnit,
      };
    }

    static List<VitalGraphData> fromJsonArray(List<dynamic> jsonArray) {
      return jsonArray.map((json) => VitalGraphData.fromJson(json)).toList();
    }
  }
