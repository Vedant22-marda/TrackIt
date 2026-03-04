import 'package:hive/hive.dart';
import 'category_model.dart';

part 'expense_model.g.dart';

@HiveType(typeId: 2)
class Expense extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  double amount;

  @HiveField(2)
  Category category;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  String? note;

  Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });
}
