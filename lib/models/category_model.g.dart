// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CategoryAdapter extends TypeAdapter<Category> {
  @override
  final int typeId = 0;

  @override
  Category read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return Category.food;
      case 1:
        return Category.travel;
      case 2:
        return Category.bills;
      case 3:
        return Category.shopping;
      case 4:
        return Category.entertainment;
      case 5:
        return Category.health;
      case 6:
        return Category.others;
      default:
        return Category.food;
    }
  }

  @override
  void write(BinaryWriter writer, Category obj) {
    switch (obj) {
      case Category.food:
        writer.writeByte(0);
        break;
      case Category.travel:
        writer.writeByte(1);
        break;
      case Category.bills:
        writer.writeByte(2);
        break;
      case Category.shopping:
        writer.writeByte(3);
        break;
      case Category.entertainment:
        writer.writeByte(4);
        break;
      case Category.health:
        writer.writeByte(5);
        break;
      case Category.others:
        writer.writeByte(6);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
