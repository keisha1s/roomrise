class UserModel {
  final int id;
  final String username;
  final String email;
  final int xp;
  final int level;
  final int streak;
  final String companionStage;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.xp,
    required this.level,
    required this.streak,
    required this.companionStage,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id: j["id"] ?? 0,
    username: j["username"] ?? "",
    email: j["email"] ?? "",
    xp: j["xp"] ?? 0,
    level: j["level"] ?? 1,
    streak: j["streak"] ?? 0,
    companionStage: j["companion_stage"] ?? "seed",
  );
}
