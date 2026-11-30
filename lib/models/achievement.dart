import 'package:json_annotation/json_annotation.dart';

part 'achievement.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Achievement {
  const Achievement({
    this.id,
    required this.title,
    required this.category,
    required this.year,
    required this.description,
    this.issuer,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) =>
      _$AchievementFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String category;
  final String year;
  final String description;
  final String? issuer;

  Map<String, dynamic> toJson() => _$AchievementToJson(this);
}
