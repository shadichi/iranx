// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import '../res/key/all_storages_key.dart';

class LandingIntroController extends GetxController {
  final int limitOfDays = 14;
  final int limitOfSeenLanding = 3;

  bool isSeenIntro = false;

  bool isSeenLanding = false;

  //Intro related methods
  Future<void> setSeenIntroStatus(bool status) async {
    final preferences = await SharedPreferences.getInstance();
    final value = await preferences.setBool(
      AllStoragesKey.seenIntroKey,
      status,
    );
    isSeenIntro = value;
  }

  //Able to see onboarding twice
  //then after the limitOfDays, able to see onboarding again for one more time
  //with the total limit of seen landing as 3
  Future<void> checkSeenLandingStatus() async {
    final DateTime now = DateTime.now().toUtc();
    final SharedPreferences preferences = await SharedPreferences.getInstance();

    // Retrieve the stored record
    String? jsonString = preferences.getString(
      AllStoragesKey.landingTimeRecordKey,
    );

    LandingTimeRecord? record;
    if (jsonString != null) {
      try {
        record = LandingTimeRecord.fromJson(jsonDecode(jsonString));
      } catch (e) {
        debugPrint('Error decoding LandingTimeRecord: $e');
      }
    }

    // Initialize if no record exists
    record ??= LandingTimeRecord(
      seenLandingCount: 0,
      timeStamp: now.millisecondsSinceEpoch,
    );

    // Check if 14 days have passed since the last shown time
    DateTime lastShown = DateTime.fromMillisecondsSinceEpoch(record.timeStamp);
    int diffInDays = now.difference(lastShown).inDays;

    if (diffInDays >= limitOfDays) {
      // Reset the count and update the timestamp to show one more time
      record = LandingTimeRecord(
        seenLandingCount: 2,
        timeStamp: now.millisecondsSinceEpoch,
      );
    } else {
      // Increment the count if less than 2 weeks have passed
      record = LandingTimeRecord(
        seenLandingCount: record.seenLandingCount + 1,
        timeStamp: record.timeStamp,
      );
    }

    //if exceed limit of seen landing, set isSeenLanding to true and return immediately
    if (record.seenLandingCount >= limitOfSeenLanding) {
      isSeenLanding = true;
      return;
    }

    // Save the updated record back to SharedPreferences
    await preferences.setString(
      AllStoragesKey.landingTimeRecordKey,
      jsonEncode(record.toJson()),
    );

    // Determine if the landing should be shown
    isSeenLanding = record.seenLandingCount > 2;
  }

  //delete landing time record
  Future<void> deleteLandingTimeRecord() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(AllStoragesKey.landingTimeRecordKey);
  }
}

class LandingTimeRecord {
  final int seenLandingCount;
  final int timeStamp;

  LandingTimeRecord({required this.seenLandingCount, required this.timeStamp});

  // Convert to JSON
  Map<String, dynamic> toJson() => {
    'seenLandingCount': seenLandingCount,
    'timeStamp': timeStamp,
  };

  // Create from JSON
  factory LandingTimeRecord.fromJson(Map<String, dynamic> json) =>
      LandingTimeRecord(
        seenLandingCount: json['seenLandingCount'],
        timeStamp: json['timeStamp'],
      );
}
