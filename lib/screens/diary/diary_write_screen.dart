import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../models/diary_entry.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';

class DiaryWriteScreen extends StatefulWidget {
  final DateTime selectedDate;
  final DiaryEntry? existingEntry; // 수정할 때 사용

  const DiaryWriteScreen({
    super.key,
    required this.selectedDate,
    this.existingEntry,
  });

  @override
  State<DiaryWriteScreen> createState() => _DiaryWriteScreenState();
}

class _DiaryWriteScreenState extends State<DiaryWriteScreen> {
  final TextEditingController _contentController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  String _selectedEmotion = 'happy'; // 기본 감정
  List<XFile> _selectedImages = [];
  bool _isLoading = false;

  final List<Map<String, dynamic>> _emotions = [
    {'code': 'happy', 'icon': '😊', 'label': '행복'},
    {'code': 'sad', 'icon': '😢', 'label': '슬픔'},
    {'code': 'angry', 'icon': '😡', 'label': '화남'},
    {'code': 'calm', 'icon': '😌', 'label': '평온'},
    {'code': 'tired', 'icon': '😫', 'label': '피곤'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingEntry != null) {
      _contentController.text = widget.existingEntry!.content;
      _selectedEmotion = widget.existingEntry!.emotion;
      // 이미지는 복잡해서 일단 패스 (기존 이미지 유지 로직 필요 시 추가)
    }
  }

  // 사진 선택
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images);
      });
    }
  }

  // 저장하기
  void _saveDiary() async {
    if (_contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('일기 내용을 작성해주세요!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser;
      if (user != null) {
        // TODO: 이미지 Storage 업로드 로직은 나중에 추가 (지금은 빈 리스트)

        final newEntry = DiaryEntry(
          id: widget.existingEntry?.id ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          userId: user.uid,
          date: widget.selectedDate,
          content: _contentController.text,
          imageUrls: [], // 이미지 URL은 Storage 구현 후 연결
          emotion: _selectedEmotion,
          metaData: {},
        );

        await _firestoreService.saveDiary(newEntry);

        if (mounted) {
          Navigator.pop(context); // 저장 후 뒤로가기
        }
      }
    } catch (e) {
      print('저장 실패: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('저장 중 오류가 발생했습니다.')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat('yyyy년 M월 d일 일기').format(widget.selectedDate)),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveDiary,
            child:
                const Text('저장', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 감정 선택
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _emotions.length,
                separatorBuilder: (ctx, i) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final emotion = _emotions[index];
                  final isSelected = _selectedEmotion == emotion['code'];
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedEmotion = emotion['code']),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.blueAccent.withOpacity(0.2)
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                        border: isSelected
                            ? Border.all(color: Colors.blueAccent)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(emotion['icon'],
                              style: const TextStyle(fontSize: 24)),
                          Text(emotion['label'],
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // 사진 추가 버튼
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.photo_camera),
              label: Text('사진 추가 (${_selectedImages.length})'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                elevation: 0,
                side: const BorderSide(color: Colors.grey),
              ),
            ),

            // 선택된 사진 미리보기
            if (_selectedImages.isNotEmpty)
              Container(
                height: 100,
                margin: const EdgeInsets.only(top: 8),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedImages.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Image.file(
                        File(_selectedImages[index].path),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 24),

            // 일기 내용 입력
            TextField(
              controller: _contentController,
              maxLines: 10,
              decoration: const InputDecoration(
                hintText: '오늘 하루는 어땠나요?',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
