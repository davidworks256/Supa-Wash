import 'package:flutter/material.dart';

enum ServiceType { washAndFold, dryCleaning, ironingOnly, bedding }

extension ServiceTypeX on ServiceType {
  String get label => switch (this) {
    ServiceType.washAndFold => 'Wash and fold',
    ServiceType.dryCleaning => 'Dry cleaning',
    ServiceType.ironingOnly => 'Ironing only',
    ServiceType.bedding => 'Bedding',
  };

  String get subtitle => switch (this) {
    ServiceType.washAndFold => 'Everyday laundry',
    ServiceType.dryCleaning => 'Delicates & suits',
    ServiceType.ironingOnly => 'Steam & press',
    ServiceType.bedding => 'Duvets & sheets',
  };

  IconData get icon => switch (this) {
    ServiceType.washAndFold => Icons.local_laundry_service_rounded,
    ServiceType.dryCleaning => Icons.approval_rounded,
    ServiceType.ironingOnly => Icons.iron_rounded,
    ServiceType.bedding => Icons.bed_rounded,
  };

  Color get iconTint => switch (this) {
    ServiceType.washAndFold => const Color(0xFF1D4ED8),
    ServiceType.dryCleaning => const Color(0xFF1D4ED8),
    ServiceType.ironingOnly => const Color(0xFFD97706),
    ServiceType.bedding => const Color(0xFF059669),
  };

  String get imageAsset => switch (this) {
    ServiceType.washAndFold => 'assets/images/service_wash_fold.jpg',
    ServiceType.dryCleaning => 'assets/images/service_dry_cleaning.jpg',
    ServiceType.ironingOnly => 'assets/images/service_ironing.jpg',
    ServiceType.bedding => 'assets/images/service_bedding.jpg',
  };

  /// Short label used in the New Order segmented chips.
  String get chipLabel => switch (this) {
    ServiceType.washAndFold => 'Wash and fold',
    ServiceType.dryCleaning => 'Dry clean',
    ServiceType.ironingOnly => 'Iron',
    ServiceType.bedding => 'Bedding',
  };

  static ServiceType fromName(String name) =>
      ServiceType.values.firstWhere((e) => e.name == name);
}
