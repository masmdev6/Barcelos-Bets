import 'package:flutter/foundation.dart'; // 👈 necessário para kIsWeb
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ⚠️ Importa só no mobile
// ignore: avoid_web_libraries_in_flutter
import 'package:firebase_in_app_messaging/firebase_in_app_messaging.dart' as fiim;

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

// 🔑 GlobalKey para mostrar diálogos a partir de qualquer lugar
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// 🔔 Configuração do Firebase Messaging
Future<void> setupFirebaseMessaging() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  await messaging.requestPermission();

  final token = await messaging.getToken();
  print("📱 Token FCM: $token");

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (message.notification != null) {
      final title = message.notification!.title ?? "Notificação";
      final body = message.notification!.body ?? "";

      print('📩 Notificação recebida: $title - $body');

      if (navigatorKey.currentContext != null) {
        if (kIsWeb) {
          ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
            SnackBar(content: Text("$title\n$body")),
          );
        } else {
          showDialog(
            context: navigatorKey.currentContext!,
            builder: (context) => AlertDialog(
              title: Text(title),
              content: Text(body),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text("OK"),
                ),
              ],
            ),
          );
        }
      } else {
        print("⚠️ navigatorKey ainda não disponível — ignorando diálogo.");
      }
    }
  });
}

// ⚙️ In-App Messaging (só para Android/iOS)
Future<void> setupInAppMessaging() async {
  if (kIsWeb) {
    debugPrint("🖥️ Web detected — In-App Messaging desativado");
    return;
  }

  final instance = fiim.FirebaseInAppMessaging.instance;
  await instance.setAutomaticDataCollectionEnabled(true);
  await instance.triggerEvent('app_start');

  print("🪄 Firebase In-App Messaging configurado e trigger 'app_start' enviado");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Inicializa Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ✅ Configura Ads e Mensagens apenas se não for Web
  if (!kIsWeb) {
    await MobileAds.instance.initialize();
  } else {
    debugPrint("🖥️ Web detected — anúncios desativados");
  }

  // ✅ Configura Firebase Messaging
  await setupFirebaseMessaging();

  // ✅ Configura In-App Messaging (só mobile)
  await setupInAppMessaging();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Barcelos Bets',
      theme: ThemeData(primarySwatch: Colors.red),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/home': (context) {
          final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return HomeScreen(userData: args);
        },
      },
    );
  }
}
