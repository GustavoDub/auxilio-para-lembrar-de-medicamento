import 'package:flutter/material.dart';

class Medication {
  final int? id;
  final String name;
  final double dosageAmount;
  final String dosageUnit;
  final List<TimeOfDay> times;

  Medication({
    this.id,
    required this.name,
    required this.dosageAmount,
    required this.dosageUnit,
    required this.times,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'dosageAmount': dosageAmount,
      'dosageUnit': dosageUnit,
      'times': times
          .map(
            (time) => '${time.hour}:${time.minute}',
          )
          .join(','),
    };
  }

  factory Medication.fromMap(
    Map<String, dynamic> map,
  ) {
    final String timesString =
        map['times'] as String;

    final List<TimeOfDay> times =
        timesString
            .split(',')
            .where(
              (value) => value.isNotEmpty,
            )
            .map((value) {
              final parts = value.split(':');

              return TimeOfDay(
                hour: int.parse(parts[0]),
                minute: int.parse(parts[1]),
              );
            })
            .toList();

    return Medication(
      id: map['id'] as int?,
      name: map['name'] as String,

      dosageAmount:
          (map['dosageAmount'] as num)
              .toDouble(),

      dosageUnit:
          map['dosageUnit'] as String,

      times: times,
    );
  }
}