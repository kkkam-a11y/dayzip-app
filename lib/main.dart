import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:permission_handler/permission_handler.dart'; // 🔥 권한 패키지 추가
import 'services/auth_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main/calendar_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 날짜 포맷팅 초기화 (한국어 달력용)
  await initializeDateFormatting();
  // Firebase 초기화
  await Firebase.initializeApp();

  runApp(const DayZipApp());
}

class DayZipApp extends StatelessWidget {
  const DayZipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DayZip',
      debugShowCheckedModeBanner: false, // 디버그 띠 제거
      theme: ThemeData(
        brightness: Brightness.dark, // 다크 모드
        scaffoldBackgroundColor: const Color(0xFF121212), // 배경: 검정색
        primaryColor: const Color(0xFF81C784), // 포인트: 민트색
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121212),
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF81C784),
          foregroundColor: Colors.black,
        ),
        useMaterial3: true,
      ),
      // 앱 시작 시 로그인 상태 확인 및 권한 요청
      home: const AuthWrapper(),
    );
  }
}

// 🔄 로그인 상태에 따라 화면 전환 + 권한 요청하는 문지기 위젯
// (StatefulWidget으로 변경함: 시작하자마자 권한 물어보려고)
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // 🚀 앱 켜지자마자 권한 싹 다 요청하기
    _requestAllPermissions();
  }

  // 🛡️ 권한 요청 함수
  Future<void> _requestAllPermissions() async {
    await [
      // 📍 위치
      Permission.location,
      // 📷 카메라/마이크
      Permission.camera,
      Permission.microphone,
      // 💾 저장소 (안드로이드 버전에 따라 다르게 동작하므로 다 넣음)
      Permission.storage,
      Permission.photos,
      Permission.videos,
      Permission.audio,
      // 📞 전화/주소록
      Permission.contacts,
      Permission.phone,
      // 📩 문자
      Permission.sms,
    ].request();
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // 1. 연결 중일 때 (로딩)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. 로그인 되어 있으면 -> 달력 화면
        if (snapshot.hasData) {
          return const CalendarScreen();
        }

        // 3. 아니면 -> 로그인 화면
        return const LoginScreen();
      },
    );
  }
}
