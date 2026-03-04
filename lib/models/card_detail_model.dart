import 'package:hive/hive.dart';

part 'card_detail_model.g.dart';

@HiveType(typeId: 1)
class CardDetail extends HiveObject {
  @HiveField(0)
  String cardName;

  @HiveField(1)
  String cardNumber;

  @HiveField(2)
  String expiryDate;

  @HiveField(3)
  String cvv;

  CardDetail({
    required this.cardName,
    required this.cardNumber,
    required this.expiryDate,
    required this.cvv,
  });
}
