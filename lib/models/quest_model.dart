class QuestModel {
  final String id;
  final String title;
  final String description;
  final int xpReward;
  final bool isCompleted;
  final String difficulty;
  final String category;

  QuestModel({
    required this.id,
    required this.title,
    required this.description,
    required this.xpReward,
    required this.isCompleted,
    required this.difficulty,
    required this.category,
  });

  factory QuestModel.fromJson(Map<String, dynamic> j) => QuestModel(
    id: j["id"]?.toString() ?? "",
    title: j["title"] ?? j["name"] ?? "Quest",
    description: j["description"] ?? "",
    xpReward: j["xp_reward"] ?? j["xp"] ?? 0,
    isCompleted: j["is_completed"] ?? j["completed"] ?? false,
    difficulty: j["difficulty"] ?? "easy",
    category: j["category"] ?? "general",
  );
}
