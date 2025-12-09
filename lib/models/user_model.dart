// 👇 [핵심] 이 부분이 없어서 에러가 났던 겁니다! 추가했습니다.
enum UserMode {
  normal, // 일반 사용자
  special, // 케어 대상자
}

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String photoUrl;
  final UserMode userMode; // ⚠️ String -> UserMode (Enum)으로 변경
  final String? connectedProtectorId;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.photoUrl,
    required this.userMode,
    this.connectedProtectorId,
    required this.createdAt,
  });

  // DB에 저장할 때 (Enum -> String 변환)
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      // 'normal' 또는 'special' 글자로 저장됨
      'userMode': userMode == UserMode.special ? 'special' : 'normal',
      'connectedProtectorId': connectedProtectorId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // DB에서 가져올 때 (String -> Enum 변환)
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      // 글자를 보고 다시 딱지(Enum)로 변환
      userMode:
          map['userMode'] == 'special' ? UserMode.special : UserMode.normal,
      connectedProtectorId: map['connectedProtectorId'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }
}
