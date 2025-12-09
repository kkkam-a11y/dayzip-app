import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // 사진
import 'package:geolocator/geolocator.dart'; // 위치
import 'package:flutter_contacts/flutter_contacts.dart'; // 연락처
import 'package:url_launcher/url_launcher.dart'; // 전화/문자

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  String _logText = "버튼을 눌러 기능을 테스트해보세요."; // 결과 보여줄 텍스트
  File? _selectedImage; // 사진 찍은 거 보여줄 변수

  // 1. 📍 위치 가져오기 테스트
  Future<void> _testLocation() async {
    try {
      setState(() => _logText = "위치 불러오는 중...");
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _logText =
            "✅ 위치 성공!\n위도: ${position.latitude}\n경도: ${position.longitude}";
      });
    } catch (e) {
      setState(() => _logText = "❌ 위치 실패: $e");
    }
  }

  // 2. 📷 카메라 촬영 테스트
  Future<void> _testCamera() async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.camera);

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _logText = "✅ 촬영 성공!\n경로: ${image.path}";
        });
      }
    } catch (e) {
      setState(() => _logText = "❌ 카메라 실패: $e");
    }
  }

  // 3. 📒 주소록 가져오기 테스트
  Future<void> _testContacts() async {
    try {
      setState(() => _logText = "연락처 불러오는 중...");
      // 연락처 권한 확인 (라이브러리 자체 체크)
      if (await FlutterContacts.requestPermission()) {
        List<Contact> contacts = await FlutterContacts.getContacts(
            withProperties: true, withPhoto: false);

        // 5명만 뽑아서 보여주기
        String result = contacts.take(5).map((c) => c.displayName).join(", ");
        setState(() {
          _logText = "✅ 주소록 연동 성공!\n총 ${contacts.length}명\n일부: $result ...";
        });
      } else {
        setState(() => _logText = "❌ 주소록 권한 거부됨");
      }
    } catch (e) {
      setState(() => _logText = "❌ 주소록 실패: $e");
    }
  }

  // 4. 📞 전화 걸기 화면 띄우기
  Future<void> _testPhone() async {
    final Uri launchUri = Uri(scheme: 'tel', path: '01012345678');
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
      setState(() => _logText = "✅ 전화 앱 띄우기 성공!");
    } else {
      setState(() => _logText = "❌ 전화 앱을 열 수 없습니다.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("기능 테스트 실험실")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 👇 결과 로그 창
            Container(
              padding: const EdgeInsets.all(15),
              color: Colors.black12,
              height: 150,
              child: SingleChildScrollView(
                child: Text(_logText, style: const TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 20),

            // 👇 사진 찍히면 여기 나옴
            if (_selectedImage != null)
              SizedBox(
                height: 100,
                child: Image.file(_selectedImage!),
              ),
            const SizedBox(height: 20),

            // 👇 테스트 버튼들
            ElevatedButton.icon(
              onPressed: _testLocation,
              icon: const Icon(Icons.location_on),
              label: const Text("📍 내 위치 좌표 따오기"),
            ),
            ElevatedButton.icon(
              onPressed: _testCamera,
              icon: const Icon(Icons.camera_alt),
              label: const Text("📷 카메라 촬영하기"),
            ),
            ElevatedButton.icon(
              onPressed: _testContacts,
              icon: const Icon(Icons.contacts),
              label: const Text("📒 주소록 훔쳐보기 (상위 5명)"),
            ),
            ElevatedButton.icon(
              onPressed: _testPhone,
              icon: const Icon(Icons.phone),
              label: const Text("📞 전화 걸기 (010-1234-5678)"),
            ),
          ],
        ),
      ),
    );
  }
}
