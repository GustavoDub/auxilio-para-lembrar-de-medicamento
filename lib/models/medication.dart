import 'package:flutter/material.dart';

class Medication {
  final String name;
  final String dosage;
  final TimeOfDay time;
  final int frequency;

  Medication({
    required this.name,
    required this.dosage,
    required this.time,
    required this.frequency,
  });
}