import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:musaf_pro/screens/notifications_screen.dart';
import 'package:musaf_pro/widgets/custom_button.dart';
import 'package:musaf_pro/screens/settings_screen.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  int _currentIndex = 0;
  final Color musafRed = const Color(0xFFB7131A); // الأحمر الأساسي لمسعف
  final Color musafTeal = const Color(0xFF006D77); // الأخضر الطبي للمكتبة

  String _userName = '...';

  @override
  void initState() {
    super.initState();
    _fetchUserName();
  }

  Stream<int> _getIncomingMedsCount() {
    String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return Stream.value(0);

    return FirebaseFirestore.instance
        .collection('medications')
        .where('userId', isEqualTo: userId)
        .where('isTakenToday', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
          int count = 0;
          DateTime now = DateTime.now();

          for (var doc in snapshot.docs) {
            List times = doc['times'] ?? [];
            for (String timeStr in times) {
              try {
                int medHour = int.parse(timeStr.trim().split(':')[0]);
                int medMinute = int.parse(timeStr.trim().split(':')[1]);

                DateTime medDateTime = DateTime(
                  now.year,
                  now.month,
                  now.day,
                  medHour,
                  medMinute,
                );
                int diff = medDateTime.difference(now).inMinutes;

                if (diff >= -30 && diff <= 5) {
                  count++;
                }
              } catch (e) {
                continue;
              }
            }
          }
          return count;
        });
  }

  Future<void> _fetchUserName() async {
    try {
      String? userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId != null) {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .get();
        if (userDoc.exists && userDoc.data() != null) {
          String fullName = userDoc.get('displayName') ?? '';
          if (fullName.isNotEmpty) {
            setState(() {
              _userName = fullName.split(' ')[0];
            });
          } else {
            setState(() => _userName = 'بك');
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching user name: $e");
      setState(() => _userName = 'بك');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // 1️⃣ البار العلوي (AppBar): الإشعارات فقط على اليسار وكلمة مسعف في النص
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: Center(
          child: StreamBuilder<int>(
            stream: _getIncomingMedsCount(),
            builder: (context, snapshot) {
              int count = snapshot.data ?? 0;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.notifications_none_rounded),
                      color: Colors.black87,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NotificationsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  if (count > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        title: Text(
          'مُسعف',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: musafRed,
          ),
        ),
        centerTitle: true,
      ),

      // محتوى الشاشة الأصلي كامل
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'أهلاً، $_userName',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 25),

              // --- 1. كارد القياسات الحيوية ---
              InkWell(
                onTap: () => Navigator.pushNamed(context, '/health_vitals'),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.arrow_back_ios, size: 18, color: musafRed),
                      Row(
                        children: [
                          const Text(
                            'تحديث القياسات الحيوية',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: musafRed.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.monitor_heart_outlined,
                              color: musafRed,
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --- 2. كارد حالة الطوارئ (SOS) ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: musafRed.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: musafRed.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'حالة الطوارئ',
                          style: TextStyle(
                            color: musafRed,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(Icons.warning_rounded, color: musafRed, size: 30),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'اضغط على الزر أدناه لطلب مساعدة فورية وتنبيه المرافقين.',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    CustomButton(
                      text: 'طلب تدخل طارئ (SOS)',
                      isPrimary: true,
                      backgroundColor: musafRed,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // --- 3. كارد المكتبة التعليمية ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDF4F4),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: musafTeal.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'المكتبة التعليمية',
                          style: TextStyle(
                            color: musafTeal,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: musafTeal.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.menu_book_rounded,
                            color: musafTeal,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'تصفح المقالات والإرشادات الطبية الموثوقة لحياة صحية أفضل لك ولمن تحب.',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    CustomButton(
                      text: 'تصفح المكتبة',
                      isPrimary: true,
                      backgroundColor: musafTeal,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),

      // 2️⃣ زر الكاميرا البارز والمنحوت في منتصف الناف بار تماماً (FAB)
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          debugPrint("فتح الكاميرا للمسح الذكي");
        },
        backgroundColor: musafRed,
        shape: const CircleBorder(),
        child: const Icon(Icons.camera_alt, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // 3️⃣ الناف بار السفلي المرتب: 4 أزرار موزعة بمسافات متساوية
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0, // كبرت القوس شوي عشان الكاميرا ترتاح
        color: Colors.white,
        elevation: 15,
        child: SizedBox(
          height: 65, // رفعته شوي عشان الأيقونات تاخذ مساحتها
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // الجهة اليسرى: أطبائي + الإعدادات
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavItem(Icons.favorite_border_rounded, 'أطبائي', 2),
                    _buildNavItem(
                      Icons.settings,
                      'إعدادات',
                      3,
                      onTap: () {
                        // 🎯 تم إضافة كود الانتقال الفعلي لشاشة الإعدادات
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // مساحة محجوزة في المنتصف عشان الكاميرا ما تغطي على الأيقونات
              const SizedBox(width: 48),

              // الجهة اليمنى: الأدوية + الرئيسية
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavItem(
                      Icons.medical_services_outlined,
                      'الأدوية',
                      1,
                      onTap: () => Navigator.pushNamed(context, '/medications'),
                    ),
                    _buildNavItem(Icons.home, 'الرئيسية', 0, isActive: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // دالة بناء الأزرار بشكل متناسق وموزون
  Widget _buildNavItem(
    IconData icon,
    String label,
    int index, {
    bool isActive = false,
    VoidCallback? onTap,
  }) {
    Color itemColor = isActive ? musafRed : Colors.grey.shade600;
    return InkWell(
      onTap: onTap ?? () => setState(() => _currentIndex = index),
      borderRadius: BorderRadius.circular(10), // لمسة ناعمة عند الضغط
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: itemColor, size: 24), // كبرت الأيقونة شعرة
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: itemColor,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
