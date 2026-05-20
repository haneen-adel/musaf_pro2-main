import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;

  // 🚀 إضافات جديدة عشان عهد: الأيقونة، اللون المخصص، والارتفاع!
  final IconData? icon;
  final Color? backgroundColor;
  final double height;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isPrimary = true,
    this.icon, // اختياري
    this.backgroundColor, // اختياري
    this.height = 55, // الارتفاع الافتراضي لباقي الشاشات
  });

  @override
  Widget build(BuildContext context) {
    if (isPrimary) {
      // تجهيز ستايل الزر
      final btnStyle = ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? const Color(0xFFB71C1C),
        minimumSize: Size(double.infinity, height),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 0,
      );

      // إذا مررنا أيقونة للزر (مثل شاشة اختيار الدور)
      if (icon != null) {
        return ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 28, color: Colors.white),
          label: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: btnStyle,
        );
      }

      // إذا كان زر عادي بدون أيقونة (مثل شاشة التسجيل)
      return ElevatedButton(
        onPressed: onPressed,
        style: btnStyle,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    } else {
      // الزر الشفاف (تخطي / تسجيل جديد)
      return TextButton(
        onPressed: onPressed,
        child: Text(
          text,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
        ),
      );
    }
  }
}
