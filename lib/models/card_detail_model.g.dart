// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_detail_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CardDetailAdapter extends TypeAdapter<CardDetail> {
  @override
  final int typeId = 1;

  @override
  CardDetail read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CardDetail(
      cardName: fields[0] as String,
      cardNumber: fields[1] as String? ?? '',
      expiryDate: fields[2] as String,
      cvv: fields[3] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, CardDetail obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.cardName)
      ..writeByte(1)
      ..write(obj.cardNumber)
      ..writeByte(2)
      ..write(obj.expiryDate)
      ..writeByte(3)
      ..write(obj.cvv);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CardDetailAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
