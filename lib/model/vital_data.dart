  class VitalData {
    int bloodPressureH;
    int bloodPressureL;
    double temperature;
    String temperatureUnit; // Added temperature unit
    double bloodSaturation;
    int heartRate;
    int bmiHeight;
    double bmiWeight;
    int respiratoryRate;
    double hB;
    double bloodGlucose;
    String bloodGlucoseUnit;
    DateTime? createdAt;

    VitalData({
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
      this.bloodGlucoseUnit = "mg/dl",
      this.createdAt,
    this.temperatureUnit = '°C', // Default to Celsius
    });

    factory VitalData.fromJson(Map<String, dynamic> json) {

      return VitalData(
        bloodPressureH: json['bloodPressureH'] ?? 0,
        bloodPressureL: json['bloodPressureL'] ?? 0,
        temperature: (json['temperature'] ?? 0).toDouble(),
        bloodSaturation: (json['bloodSaturation'] ?? 0).toDouble(),
        heartRate: json['heartRate'] ?? 0,
        bmiHeight: json['bmiHeight'] ?? 0,
        bmiWeight: (json['bmiWeight'] ?? 0).toDouble(),
        respiratoryRate: json['respiratoryRate'] ?? 0,
        hB: (json['hB'] ?? 0).toDouble(),
        bloodGlucose: (json['bloodGlucose'] ?? 0).toDouble(),
        bloodGlucoseUnit: json['bloodGlucoseUnit'] ?? '',
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : null,
        temperatureUnit: json['temperatureMetric']?.toString() ?? 'C', // Default to Celsius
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
        'createdAt': createdAt?.toIso8601String(),
      };
    }

    static List<VitalData> fromJsonArray(List<dynamic> jsonArray) {
      return jsonArray.map((json) => VitalData.fromJson(json)).toList();
    }
  }
