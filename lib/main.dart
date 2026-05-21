import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

// استيراد خدمة التنبيهات
import 'package:musaf_pro/services/notification_service.dart';

// 1. استيراد شاشات البداية والترحيب
import 'package:musaf_pro/screens/splash_screen.dart';
import 'package:musaf_pro/screens/onboarding_screen.dart';

// 2. استيراد شاشة اختيار الدور
import 'package:musaf_pro/screens/patient_or_the_companion/role_selection_screen.dart';

// 3. استيراد شاشات مجلد auth (تسجيل الدخول والبيانات)
import 'package:musaf_pro/screens/auth/login_screen.dart';
import 'package:musaf_pro/screens/auth/register_screen.dart';
import 'package:musaf_pro/screens/auth/pairing_code_screen.dart';
import 'package:musaf_pro/screens/auth/health_data_screen.dart';
import 'package:musaf_pro/screens/auth/patient_register_screen.dart';
import 'package:musaf_pro/screens/auth/caregiver_register_screen.dart';

// 4. استيراد الشاشات الرئيسية والأدوات
import 'package:musaf_pro/screens/patient_home_screen.dart';
import 'package:musaf_pro/screens/caregiver_home_screen.dart';
import 'package:musaf_pro/screens/health_vitals_screen.dart';
import 'package:musaf_pro/screens/medications_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // 🚀 شلنا الـ await من هنا عشان التطبيق يفتح فوراً وما يعلق على الأبيض
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مُسعف',
      
      // 🎨 هنا تم تحديد خط المراعي ليكون الخط الافتراضي لكل نصوص التطبيق
      theme: ThemeData(
        fontFamily: 'Almarai',
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: Colors.white,
      ),

      // 🎯 البوابة الجديدة اللي بتعرض السبلاش فوراً وتخفي الشاشة البيضاء
      home: const AppInitGate(),

      routes: {
        '/splash': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/role_selection': (context) => const RoleSelectionScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/patient_register': (context) => const PatientRegisterScreen(),
        '/caregiver_register': (context) => const CaregiverRegisterScreen(),
        '/pairing': (context) => const PairingCodeScreen(),
        '/health_data': (context) => const HealthDataScreen(),
        '/health_vitals': (context) => const HealthVitalsScreen(),
        '/medications': (context) => const MedicationsScreen(),
        '/patient_home': (context) => const PatientHomeScreen(),
        '/caregiver_home': (context) => const CaregiverHomeScreen(),
      },
    );
  }
}

// 🚀 بوابة التحميل السريعة (الحل الجذري للشاشة البيضاء)
class AppInitGate extends StatefulWidget {
  const AppInitGate({super.key});

  @override
  State<AppInitGate> createState() => _AppInitGateState();
}

class _AppInitGateState extends State<AppInitGate> {
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    // نبدأ تحميل الفايربيس والإشعارات أول ما تفتح الشاشة
    _initFuture = _initializeServices();
  }

  Future<void> _initializeServices() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await NotificationService.init();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initFuture,
      builder: (context, snapshot) {
        // ⏳ طول ما الفايربيس قاعد يحمل، نعرض السبلاش حقتك تدور (بدون شاشة بيضاء)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        // 🎯 إذا خلص تحميل الخدمات، ننتخل لبوابة فحص الحساب
        return const AuthGate();
      },
    );
  }
}

// 🛡️ بوابة الفحص والتحقق التلقائي من الحساب
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        // 🎯 الحساب مسجل دخول مسبقاً -> نقرأ دور الحساب من الفايرستور
        if (snapshot.hasData && snapshot.data != null) {
          final String uid = snapshot.data!.uid;

          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .get(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const SplashScreen();
              }

              if (userSnapshot.hasData && userSnapshot.data!.exists) {
                final data = userSnapshot.data!.data() as Map<String, dynamic>?;
                final String role = data?['role'] ?? 'patient';

                // التوجيه التلقائي للمريض أو المرافق
                if (role == 'caregiver') {
                  return const CaregiverHomeScreen();
                } else {
                  return const PatientHomeScreen();
                }
              }
              return const PatientHomeScreen();
            },
          );
        }

        // 🚪 الحساب غير مسجل دخول -> يفتح الـ Onboarding أو اختيار الدور
        return const OnboardingScreen();
      },
    );
  }
}