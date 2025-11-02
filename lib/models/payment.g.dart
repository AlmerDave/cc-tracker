// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PaymentAdapter extends TypeAdapter<Payment> {
  @override
  final int typeId = 3;

  @override
  Payment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Payment(
      id: fields[0] as String,
      cutoffStart: fields[1] as DateTime,
      cutoffEnd: fields[2] as DateTime,
      totalAmount: fields[3] as double,
      transactionIds: (fields[4] as List).cast<String>(),
      paidDate: fields[5] as DateTime,
      createdAt: fields[6] as DateTime,
      transactionCount: fields[7] as int,
      postedAmount: fields[8] as double,
      unpostedAmount: fields[9] as double,
    );
  }

  @override
  void write(BinaryWriter writer, Payment obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.cutoffStart)
      ..writeByte(2)
      ..write(obj.cutoffEnd)
      ..writeByte(3)
      ..write(obj.totalAmount)
      ..writeByte(4)
      ..write(obj.transactionIds)
      ..writeByte(5)
      ..write(obj.paidDate)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.transactionCount)
      ..writeByte(8)
      ..write(obj.postedAmount)
      ..writeByte(9)
      ..write(obj.unpostedAmount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
