

    class HealthData {
      String? id;
      String? userId;
      double? height;
      double? weight;
      String? rchId;
      double? averageCycle;
      DateTime? lmpDate;

      DateTime? createdAt;
      String? recoveryPhone;
      String? recoveryEmail;

      String? pregnancyStatus;
      DateTime? edDate;
      DateTime? lastDeliveryDate;

      DateTime? lastScreeningDate;

      String? riskStatus;

      String? healthStatus;


      HealthData({
        this.id,
        this.userId,
        this.height,
        this.weight,
        this.rchId,
        this.averageCycle,
        this.lmpDate,
        this.createdAt,
        this.recoveryPhone,
        this.recoveryEmail,
        this.pregnancyStatus,
        this.edDate,
        this.lastDeliveryDate,
        this.lastScreeningDate,
        this.riskStatus,
        this.healthStatus,
      });

      factory HealthData.fromJson(Map<String, dynamic> json) {
        return HealthData(
          id: json['id'] as String?,
          userId: json['UserID'] as String?,
          height: (json['height'] as num?)?.toDouble(),
          weight: (json['weight'] as num?)?.toDouble(),
          rchId: json['rch_id'] as String?,
          averageCycle: (json['averageCycle'] as num?)?.toDouble(),
          lmpDate: json['lmpDate'] != null ? DateTime.tryParse(json['lmpDate']) : null,
          createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
          recoveryPhone: json['recoveryPhone'] as String?,
          recoveryEmail: json['recoveryEmail'] as String?,
          pregnancyStatus: json['pregnancyStatus'] as String?,
          edDate: json['edDate'] != null ? DateTime.tryParse(json['edDate']) : null,
          lastDeliveryDate: json['lastDeliveryDate'] != null ? DateTime.tryParse(json['lastDeliveryDate']) : null,
          lastScreeningDate: json['lastScreeningDate'] != null ? DateTime.tryParse(json['lastScreeningDate']) : null,
          riskStatus: json['riskStatus'] as String?,
          healthStatus: json['healthStatus'] as String?,
        );
      }

      Map<String, dynamic> toJson() {
        return {
          'id': id,
          'UserID': userId,
          'height': height,
          'weight': weight,
          'rch_id': rchId,
          'averageCycle': averageCycle,
          'lmpDate': lmpDate?.toIso8601String(),
          'createdAt': createdAt?.toIso8601String(),
          'recoveryPhone': recoveryPhone,
          'recoveryEmail': recoveryEmail,
          'pregnancyStatus': pregnancyStatus,
          'edDate': edDate?.toIso8601String(),
          'lastDeliveryDate': lastDeliveryDate?.toIso8601String(),
        };
       }
    }