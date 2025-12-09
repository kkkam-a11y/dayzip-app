import 'package:firebase_auth/firebase_auth.dart';
// 충돌 방지를 위해 'as google_pkg'로 별명 붙임
import 'package:google_sign_in/google_sign_in.dart' as google_pkg;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // 수정: 별명(google_pkg)을 사용해서 명확하게 지정
  final google_pkg.GoogleSignIn _googleSignIn = google_pkg.GoogleSignIn();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 현재 유저 가져오기
  User? get currentUser => _auth.currentUser;

  // 스트림 (로그인 상태 변화 감지)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // 이메일/비번 회원가입
  Future<UserCredential?> signUpWithEmail(
      String email, String password, String name, String mode) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);

      // Firestore에 유저 정보 저장
      if (result.user != null) {
        UserModel newUser = UserModel(
          uid: result.user!.uid,
          email: email,
          name: name,
          photoUrl: '',
          userMode: mode,
          connectedProtectorId: null,
          createdAt: DateTime.now(),
        );

        await _db
            .collection('users')
            .doc(result.user!.uid)
            .set(newUser.toMap());
      }
      return result;
    } catch (e) {
      print('회원가입 에러: $e');
      return null;
    }
  }

  // 이메일/비번 로그인
  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
          email: email, password: password);
    } catch (e) {
      print('로그인 에러: $e');
      return null;
    }
  }

  // 구글 로그인
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // 수정: 별명 사용
      final google_pkg.GoogleSignInAccount? googleUser =
          await _googleSignIn.signIn();
      if (googleUser == null) return null;

      // 수정: 별명 사용
      final google_pkg.GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential result = await _auth.signInWithCredential(credential);

      // 구글 로그인 시, Firestore에 정보 없으면 저장 (기본 모드: 일반)
      if (result.user != null) {
        final userDoc =
            await _db.collection('users').doc(result.user!.uid).get();
        if (!userDoc.exists) {
          UserModel newUser = UserModel(
            uid: result.user!.uid,
            email: result.user!.email ?? '',
            name: result.user!.displayName ?? '사용자',
            photoUrl: result.user!.photoURL ?? '',
            userMode: 'general', // 기본값
            connectedProtectorId: null,
            createdAt: DateTime.now(),
          );
          await _db
              .collection('users')
              .doc(result.user!.uid)
              .set(newUser.toMap());
        }
      }
      return result;
    } catch (e) {
      print('구글 로그인 에러: $e');
      return null;
    }
  }

  // 로그아웃
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
