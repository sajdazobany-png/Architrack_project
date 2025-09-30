
import 'dart:io';
import 'package:architrack/controller/controller_profile.dart';
import 'package:architrack/controller/notification_controller.dart';
import 'package:architrack/firebase_options.dart';
import 'package:architrack/model/subtype_model.dart';
import 'package:architrack/services/local_notification_service.dart';
import 'package:architrack/services/push_notification_service.dart';
import 'package:architrack/view/stripe.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:architrack/controller/auth_controller.dart';
import 'package:architrack/controller/build_typecontroller.dart';
import 'package:architrack/controller/controller_auth.dart';
import 'package:architrack/controller/settings_controller.dart';
import 'package:architrack/controller/controller_Pricedatelisbuild.dart';
import 'package:architrack/services/api_service.dart';
import 'package:architrack/view/HomePage.dart';
import 'package:architrack/view/auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:architrack/view/translations.dart';


class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

// التعامل مع الإشعار بالخلفية (terminated)
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  LocalNotificationService.showBasicNotification(message);
}


final SettingsController settingsController = Get.put(SettingsController());


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kDebugMode) {
    HttpOverrides.global = MyHttpOverrides();
  }

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);


  await Future.wait([
    PushNotificationsService.init(),
    LocalNotificationService.init(),
  ]);

  // Inject API service and controllers
  final apiService = ApiService();
  Get.put(apiService);
  Get.put(AuthController(apiService));
  Get.put(AuthController2(apiService));
   Get.put(ProfileController());

  Get.put(NotificationController());
FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  final notificationController = Get.find<NotificationController>();

  final newNotif = NotificationModel(
    id: int.parse(message.data['id'] ?? '0'), // استخدم id الصحيح من Firebase
    title: message.notification?.title ?? 'إشعار جديد',
    body: message.notification?.body ?? '',
    isRead: false,
    createdAt: DateTime.now().toString(),
  );

  // أضف الإشعار الجديد مباشرة بدون تكرار
  notificationController.addNotification(newNotif);
});



  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {

    return Obx(() => GetMaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.light(),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.grey[900],
        primaryColor: Colors.grey[800],
        cardColor: Colors.grey[850],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey[850],
          iconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: MaterialStatePropertyAll(Colors.grey),
          trackColor: MaterialStatePropertyAll(Colors.white24),
        ),
        dropdownMenuTheme: DropdownMenuThemeData(

          textStyle: const TextStyle(color: Colors.white),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[700],
            foregroundColor: Colors.white,
          ),
        ),
      ),

      themeMode: settingsController.isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
          locale: settingsController.locale.value,
          translations: AppTranslations(),
       // home:StripePaymentButton(),
        home:AuthView()
        ));

  }
}