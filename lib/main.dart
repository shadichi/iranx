// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_web_plugins/url_strategy.dart';

// Project imports:
import '/../start_iran_exchange_app.dart';
import 'controllers/font_controller.dart';
import 'controllers/service_worker/service_worker_controller.dart';

// import 'package:firebase_core/firebase_core.dart';

// import 'controllers/notification/firebase_messaging_controller.dart';
// import 'firebase_options.dart';

// FirebaseMessagingController firebaseMessagingController =
//     FirebaseMessagingController();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // //init firebase
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );

  //remove # in webApp
  usePathUrlStrategy();


  // Start SW update listening as early as possible so deployments are picked up
  // before deferred routes start loading chunks.
  if (kIsWeb) {
    ServiceWorkerController().startListening();
  }

  //lock the orientation to portrait only
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(const MyApp());

  // Preload app fonts in the background after runApp.
  unawaited(FontController.loadAllFonts());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // WidgetsBinding.instance.addPostFrameCallback((_) async {
    //   //handle notification
    //   firebaseMessagingController
    //     ..handleForegroundNotification()
    //     ..handleBackgroundNotificationInteraction();
    // });
  }

  @override
  Widget build(BuildContext context) {
    return const StartIranExchangeApp();
  }
}
