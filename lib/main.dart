import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:savemom/api/api_routes.dart';
import 'package:savemom/components/language_dialog.dart';
import 'package:savemom/controllers/config_controller.dart';
import 'package:savemom/features/family/widgets/add_mother_popup.dart';
import 'package:savemom/features/main_screen.dart';
import 'package:savemom/features/signin/Signin.dart';
import 'package:savemom/features/signin/signup/Initial/MomOrDad.dart';
import 'package:savemom/firebase_options.dart';
import 'package:savemom/intl/TranslationService.dart';
import 'package:savemom/routes.dart';
import 'package:savemom/services/notification_service.dart';

import 'package:flutter_native_splash/flutter_native_splash.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // print('Handling a background message: ${message.messageId}');
}

Locale? initialLocale() {
  final lang = localStorage.getItem("lang");

  final Locale? initialLocale = lang != null
      ? TranslationService.getLocaleFromLanguage(lang)
      : TranslationService.fallbackLocale;

  return initialLocale;
}

class MyAppLifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      print("App Resumed");
    } else if (state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      print("App Closing or Background");
    }
  }
}

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  Apiroutes apicont = Get.put(Apiroutes());
  await initLocalStorage();
  await TranslationService.init();
  final observer = MyAppLifecycleObserver();
  WidgetsBinding.instance.addObserver(observer);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await NotificationService.initLocalNotificationsPlugin();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp(initLang: initialLocale()));
}

class MyApp extends StatefulWidget {
  final Locale? initLang;
  const MyApp({super.key, required this.initLang});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool loading = false;

  Locale? _currentLocale;

  ConfigController controller = Get.put(ConfigController());

  LanguageController langc = Get.put(LanguageController());

  @override
  void initState() {
    super.initState();

    _currentLocale = widget.initLang;

    print("----------------------");
    print(widget.initLang);
    print("----------------------");

    // Ensure Get.locale is set
    langc.locale =
        TranslationService.getLanguageFromLocal(_currentLocale!.languageCode) ??
            "";
    if (_currentLocale != null) {
      Get.updateLocale(_currentLocale!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ConfigController>(
      builder: (controller) {
        return GetMaterialApp(
          title: 'Savemom',
          theme: controller.theme,
          home: 
          (controller.loading)
              ? Scaffold(body: Center(child: CircularProgressIndicator()))
              : Apiroutes.checkUser()
                  ? MainScreen()
                  : Signinview(),
          locale: widget.initLang,
          fallbackLocale: TranslationService.fallbackLocale,
          translations: TranslationService(),
          getPages: AppRoutes.routes,
        );
      },
    );
  }
}
