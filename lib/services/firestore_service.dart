import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/diary_entry.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 유저 정보 가져오기
  Future<UserModel?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        // 수정됨: doc.id 추가
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('유저 정보 가져오기 실패: $e');
      return null;
    }
  }

  // 일기 저장 (추가/수정)
  Future<void> saveDiary(DiaryEntry diary) async {
    try {
      await _db.collection('diaries').doc(diary.id).set(diary.toMap());
    } catch (e) {
      print('일기 저장 실패: $e');
      throw e;
    }
  }

  // 특정 유저의 일기 목록 가져오기 (실시간)
  Stream<List<DiaryEntry>> getDiariesStream(String uid) {
    return _db
        .collection('diaries')
        .where('userId', isEqualTo: uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              // 수정됨: doc.data()와 doc.id 둘 다 전달
              .map((doc) => DiaryEntry.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // 특정 날짜의 일기 가져오기
  Future<DiaryEntry?> getDiaryByDate(String uid, DateTime date) async {
    try {
      // 날짜 범위 설정 (해당 일의 00:00:00 ~ 23:59:59)
      DateTime start = DateTime(date.year, date.month, date.day);
      DateTime end = DateTime(date.year, date.month, date.day, 23, 59, 59);

      QuerySnapshot snapshot = await _db
          .collection('diaries')
          .where('userId', isEqualTo: uid)
          .where('date', isGreaterThanOrEqualTo: start)
          .where('date', isLessThanOrEqualTo: end)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        var doc = snapshot.docs.first;
        // 수정됨: doc.id 추가
        return DiaryEntry.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('날짜별 일기 조회 실패: $e');
      return null;
    }
  }
}
