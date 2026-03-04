import 'package:hive/hive.dart';
import 'card_detail_model.dart';

part 'user_profile_model.g.dart';

@HiveType(typeId: 3)
class UserProfile extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String? profileImagePath;

  @HiveField(2)
  List<CardDetail> cards;

  UserProfile({
    required this.name,
    this.profileImagePath,
    this.cards = const [],
  });
}
