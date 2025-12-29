import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:doctorapp/auth/login_page.dart';
import 'package:doctorapp/doctor/doctor_home_page.dart';
import 'package:doctorapp/patient/patient_home_page.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    User? user = _auth.currentUser;

    if (user == null) {
      await Future.delayed(Duration(seconds: 5));
      _navigateToLogin();
    } else {
      DatabaseReference userRef = _database.child('Doctors').child(user.uid);
      DataSnapshot snapshot = await userRef.get();

      if (snapshot.exists) {
        await Future.delayed(Duration(seconds: 5));
        _navigateToDoctorHome();
      } else {
        userRef = _database.child('Patients').child(user.uid);
        snapshot = await userRef.get();
        if (snapshot.exists) {
          await Future.delayed(Duration(seconds: 5));
          _navigateToPatientHome();
        } else {
          await Future.delayed(Duration(seconds: 5));
          _navigateToLogin();
        }
      }
    }
  }

  void _navigateToLogin() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => LoginPage()));
  }

  void _navigateToDoctorHome() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => DoctorHomePage()));
  }

  void _navigateToPatientHome() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => PatientHomePage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // جعل الخلفية تغطي الشاشة بالكامل بما في ذلك منطقة الـ Status Bar
      backgroundColor: const Color(0xff0064FA),
      body: SafeArea(
        child: Stack(
          children: [
            // 1. النصوص في الزاوية العلوية اليمنى
            Positioned(
              top: 40,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'D+',
                    style: GoogleFonts.poppins(
                      fontSize: 48, // تكبير الخط قليلاً للوضوح
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Transforming\nHealthcare',
                    textAlign: TextAlign.end,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      color: Colors.white.withOpacity(0.9),
                      height: 1.2, // تقليل المسافة بين السطرين
                    ),
                  ),
                ],
              ),
            ),

            // 2. الصورة في المنتصف أو مائلة للأسفل قليلاً لتعطي توازن بصري
            Center(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: 150.0,
                ), // دفع الصورة للأسفل لتوازن النصوص
                child: Image.asset(
                  'assets/images/dna_image.png',
                  width:
                      MediaQuery.of(context).size.width *
                      0.85, // جعل العرض متجاوب
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
