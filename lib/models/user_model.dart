
class UserModel {
  final String id;
  final String name;
  final String email;
  final String regId;
  final bool isAdmin;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.regId,
    this.isAdmin = false,
  });
}
