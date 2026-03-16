/// Contains the string template for the generated _support.dart file.
/// These types are copied from convex_dart to avoid depending on it at runtime.
const String supportTypesTemplate = r'''
// ignore_for_file: type=lint, unused_import, unnecessary_question_mark, dead_code
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter
// AUTO-GENERATED — do not edit by hand.

import 'dart:typed_data';
import 'package:collection/collection.dart';

// ─── TableId ───────────────────────────────────────────────────────────────

abstract interface class TableId {
  String get name;
}

// ─── Literal ───────────────────────────────────────────────────────────────

abstract interface class Literal<T> {
  T get value;
}

// ─── Optional ──────────────────────────────────────────────────────────────

sealed class Optional<T> {
  const Optional();
  const factory Optional.defined(T value) = Defined<T>;
  const factory Optional.undefined() = Undefined<T>;
  static Optional<T> fromNullable<T>(T? value) =>
      value != null ? Defined(value) : const Undefined();
  T? get value;
  bool get isDefined => this is Defined;
  Defined<T> asDefined() => this as Defined<T>;
}

extension NullableToOptional<T> on T? {
  Optional<T> toOptional() =>
      this != null ? Defined(this as T) : const Undefined();
}

class Undefined<T> extends Optional<T> {
  const Undefined();
  @override
  String toString() => 'Undefined()';
  @override
  bool operator ==(Object other) => other is Undefined;
  @override
  int get hashCode => 0;
  @override
  T? get value => null;
}

class Defined<T> extends Optional<T> {
  @override
  final T value;
  const Defined(this.value);
  @override
  String toString() => 'Defined($value)';
  @override
  bool operator ==(Object other) => other is Defined && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

// ─── Uint8ListWithEquality ─────────────────────────────────────────────────

const ListEquality _bytesEquality = ListEquality();

class Uint8ListWithEquality {
  final Uint8List value;
  const Uint8ListWithEquality(this.value);
  Uint8ListWithEquality.fromList(List<int> list)
    : value = Uint8List.fromList(list);
  @override
  String toString() => value.toString();
  @override
  bool operator ==(Object other) {
    if (other is Uint8ListWithEquality) {
      return _bytesEquality.equals(value, other.value);
    }
    return false;
  }
  @override
  int get hashCode => _bytesEquality.hash(value);
}

// ─── Unions ────────────────────────────────────────────────────────────────

class InvalidUnionTypeException implements Exception {
  final String type;
  final Object? value;
  InvalidUnionTypeException(this.type, this.value);
  @override
  String toString() => '$type: value has type ${value.runtimeType}';
}

extension type Union2<X1, X2>(Object? value) {
  Union2.in1(X1 this.value);
  Union2.in2(X2 this.value);
  bool get isValid => value is X1 || value is X2;
  X1? get as1OrNull => value is X1 ? value as X1 : null;
  X2? get as2OrNull => value is X2 ? value as X2 : null;
  X1 get as1 => value as X1;
  X2 get as2 => value as X2;
  bool get is1 => value is X1;
  bool get is2 => value is X2;
  R split<R>(R Function(X1) on1, R Function(X2) on2) {
    var v = value;
    if (v is X1) return on1(v);
    if (v is X2) return on2(v);
    throw InvalidUnionTypeException("Union2<$X1, $X2>", value);
  }
  R? splitNamed<R>({R Function(X1)? on1, R Function(X2)? on2, R Function(Object?)? onOther, R Function(Object?)? onInvalid}) {
    var v = value;
    if (v is X1) return (on1 ?? onOther)?.call(v);
    if (v is X2) return (on2 ?? onOther)?.call(v);
    if (onInvalid != null) return onInvalid(v);
    throw InvalidUnionTypeException("Union2<$X1, $X2>", value);
  }
}

extension type Union3<X1, X2, X3>(Object? value) {
  Union3.in1(X1 this.value);
  Union3.in2(X2 this.value);
  Union3.in3(X3 this.value);
  bool get isValid => value is X1 || value is X2 || value is X3;
  X1? get as1OrNull => value is X1 ? value as X1 : null;
  X2? get as2OrNull => value is X2 ? value as X2 : null;
  X3? get as3OrNull => value is X3 ? value as X3 : null;
  X1 get as1 => value as X1;
  X2 get as2 => value as X2;
  X3 get as3 => value as X3;
  bool get is1 => value is X1;
  bool get is2 => value is X2;
  bool get is3 => value is X3;
  R split<R>(R Function(X1) on1, R Function(X2) on2, R Function(X3) on3) {
    var v = value;
    if (v is X1) return on1(v);
    if (v is X2) return on2(v);
    if (v is X3) return on3(v);
    throw InvalidUnionTypeException("Union3<$X1, $X2, $X3>", value);
  }
  R? splitNamed<R>({R Function(X1)? on1, R Function(X2)? on2, R Function(X3)? on3, R Function(Object?)? onOther, R Function(Object?)? onInvalid}) {
    var v = value;
    if (v is X1) return (on1 ?? onOther)?.call(v);
    if (v is X2) return (on2 ?? onOther)?.call(v);
    if (v is X3) return (on3 ?? onOther)?.call(v);
    if (onInvalid != null) return onInvalid(v);
    throw InvalidUnionTypeException("Union3<$X1, $X2, $X3>", value);
  }
}

extension type Union4<X1, X2, X3, X4>(Object? value) {
  Union4.in1(X1 this.value);
  Union4.in2(X2 this.value);
  Union4.in3(X3 this.value);
  Union4.in4(X4 this.value);
  bool get isValid => value is X1 || value is X2 || value is X3 || value is X4;
  X1? get as1OrNull => value is X1 ? value as X1 : null;
  X2? get as2OrNull => value is X2 ? value as X2 : null;
  X3? get as3OrNull => value is X3 ? value as X3 : null;
  X4? get as4OrNull => value is X4 ? value as X4 : null;
  X1 get as1 => value as X1;
  X2 get as2 => value as X2;
  X3 get as3 => value as X3;
  X4 get as4 => value as X4;
  bool get is1 => value is X1;
  bool get is2 => value is X2;
  bool get is3 => value is X3;
  bool get is4 => value is X4;
  R split<R>(R Function(X1) on1, R Function(X2) on2, R Function(X3) on3, R Function(X4) on4) {
    var v = value;
    if (v is X1) return on1(v);
    if (v is X2) return on2(v);
    if (v is X3) return on3(v);
    if (v is X4) return on4(v);
    throw InvalidUnionTypeException("Union4<$X1, $X2, $X3, $X4>", value);
  }
  R? splitNamed<R>({R Function(X1)? on1, R Function(X2)? on2, R Function(X3)? on3, R Function(X4)? on4, R Function(Object?)? onOther, R Function(Object?)? onInvalid}) {
    var v = value;
    if (v is X1) return (on1 ?? onOther)?.call(v);
    if (v is X2) return (on2 ?? onOther)?.call(v);
    if (v is X3) return (on3 ?? onOther)?.call(v);
    if (v is X4) return (on4 ?? onOther)?.call(v);
    if (onInvalid != null) return onInvalid(v);
    throw InvalidUnionTypeException("Union4<$X1, $X2, $X3, $X4>", value);
  }
}

extension type Union5<X1, X2, X3, X4, X5>(Object? value) {
  Union5.in1(X1 this.value);
  Union5.in2(X2 this.value);
  Union5.in3(X3 this.value);
  Union5.in4(X4 this.value);
  Union5.in5(X5 this.value);
  bool get isValid => value is X1 || value is X2 || value is X3 || value is X4 || value is X5;
  X1? get as1OrNull => value is X1 ? value as X1 : null;
  X2? get as2OrNull => value is X2 ? value as X2 : null;
  X3? get as3OrNull => value is X3 ? value as X3 : null;
  X4? get as4OrNull => value is X4 ? value as X4 : null;
  X5? get as5OrNull => value is X5 ? value as X5 : null;
  X1 get as1 => value as X1;
  X2 get as2 => value as X2;
  X3 get as3 => value as X3;
  X4 get as4 => value as X4;
  X5 get as5 => value as X5;
  bool get is1 => value is X1;
  bool get is2 => value is X2;
  bool get is3 => value is X3;
  bool get is4 => value is X4;
  bool get is5 => value is X5;
  R split<R>(R Function(X1) on1, R Function(X2) on2, R Function(X3) on3, R Function(X4) on4, R Function(X5) on5) {
    var v = value;
    if (v is X1) return on1(v);
    if (v is X2) return on2(v);
    if (v is X3) return on3(v);
    if (v is X4) return on4(v);
    if (v is X5) return on5(v);
    throw InvalidUnionTypeException("Union5<$X1, $X2, $X3, $X4, $X5>", value);
  }
  R? splitNamed<R>({R Function(X1)? on1, R Function(X2)? on2, R Function(X3)? on3, R Function(X4)? on4, R Function(X5)? on5, R Function(Object?)? onOther, R Function(Object?)? onInvalid}) {
    var v = value;
    if (v is X1) return (on1 ?? onOther)?.call(v);
    if (v is X2) return (on2 ?? onOther)?.call(v);
    if (v is X3) return (on3 ?? onOther)?.call(v);
    if (v is X4) return (on4 ?? onOther)?.call(v);
    if (v is X5) return (on5 ?? onOther)?.call(v);
    if (onInvalid != null) return onInvalid(v);
    throw InvalidUnionTypeException("Union5<$X1, $X2, $X3, $X4, $X5>", value);
  }
}

extension type Union6<X1, X2, X3, X4, X5, X6>(Object? value) {
  Union6.in1(X1 this.value);
  Union6.in2(X2 this.value);
  Union6.in3(X3 this.value);
  Union6.in4(X4 this.value);
  Union6.in5(X5 this.value);
  Union6.in6(X6 this.value);
  bool get isValid => value is X1 || value is X2 || value is X3 || value is X4 || value is X5 || value is X6;
  X1? get as1OrNull => value is X1 ? value as X1 : null;
  X2? get as2OrNull => value is X2 ? value as X2 : null;
  X3? get as3OrNull => value is X3 ? value as X3 : null;
  X4? get as4OrNull => value is X4 ? value as X4 : null;
  X5? get as5OrNull => value is X5 ? value as X5 : null;
  X6? get as6OrNull => value is X6 ? value as X6 : null;
  X1 get as1 => value as X1;
  X2 get as2 => value as X2;
  X3 get as3 => value as X3;
  X4 get as4 => value as X4;
  X5 get as5 => value as X5;
  X6 get as6 => value as X6;
  bool get is1 => value is X1;
  bool get is2 => value is X2;
  bool get is3 => value is X3;
  bool get is4 => value is X4;
  bool get is5 => value is X5;
  bool get is6 => value is X6;
  R split<R>(R Function(X1) on1, R Function(X2) on2, R Function(X3) on3, R Function(X4) on4, R Function(X5) on5, R Function(X6) on6) {
    var v = value;
    if (v is X1) return on1(v);
    if (v is X2) return on2(v);
    if (v is X3) return on3(v);
    if (v is X4) return on4(v);
    if (v is X5) return on5(v);
    if (v is X6) return on6(v);
    throw InvalidUnionTypeException("Union6<$X1, $X2, $X3, $X4, $X5, $X6>", value);
  }
  R? splitNamed<R>({R Function(X1)? on1, R Function(X2)? on2, R Function(X3)? on3, R Function(X4)? on4, R Function(X5)? on5, R Function(X6)? on6, R Function(Object?)? onOther, R Function(Object?)? onInvalid}) {
    var v = value;
    if (v is X1) return (on1 ?? onOther)?.call(v);
    if (v is X2) return (on2 ?? onOther)?.call(v);
    if (v is X3) return (on3 ?? onOther)?.call(v);
    if (v is X4) return (on4 ?? onOther)?.call(v);
    if (v is X5) return (on5 ?? onOther)?.call(v);
    if (v is X6) return (on6 ?? onOther)?.call(v);
    if (onInvalid != null) return onInvalid(v);
    throw InvalidUnionTypeException("Union6<$X1, $X2, $X3, $X4, $X5, $X6>", value);
  }
}

extension type Union7<X1, X2, X3, X4, X5, X6, X7>(Object? value) {
  Union7.in1(X1 this.value);
  Union7.in2(X2 this.value);
  Union7.in3(X3 this.value);
  Union7.in4(X4 this.value);
  Union7.in5(X5 this.value);
  Union7.in6(X6 this.value);
  Union7.in7(X7 this.value);
  bool get isValid => value is X1 || value is X2 || value is X3 || value is X4 || value is X5 || value is X6 || value is X7;
  X1? get as1OrNull => value is X1 ? value as X1 : null;
  X2? get as2OrNull => value is X2 ? value as X2 : null;
  X3? get as3OrNull => value is X3 ? value as X3 : null;
  X4? get as4OrNull => value is X4 ? value as X4 : null;
  X5? get as5OrNull => value is X5 ? value as X5 : null;
  X6? get as6OrNull => value is X6 ? value as X6 : null;
  X7? get as7OrNull => value is X7 ? value as X7 : null;
  X1 get as1 => value as X1;
  X2 get as2 => value as X2;
  X3 get as3 => value as X3;
  X4 get as4 => value as X4;
  X5 get as5 => value as X5;
  X6 get as6 => value as X6;
  X7 get as7 => value as X7;
  bool get is1 => value is X1;
  bool get is2 => value is X2;
  bool get is3 => value is X3;
  bool get is4 => value is X4;
  bool get is5 => value is X5;
  bool get is6 => value is X6;
  bool get is7 => value is X7;
  R split<R>(R Function(X1) on1, R Function(X2) on2, R Function(X3) on3, R Function(X4) on4, R Function(X5) on5, R Function(X6) on6, R Function(X7) on7) {
    var v = value;
    if (v is X1) return on1(v);
    if (v is X2) return on2(v);
    if (v is X3) return on3(v);
    if (v is X4) return on4(v);
    if (v is X5) return on5(v);
    if (v is X6) return on6(v);
    if (v is X7) return on7(v);
    throw InvalidUnionTypeException("Union7<$X1, $X2, $X3, $X4, $X5, $X6, $X7>", value);
  }
  R? splitNamed<R>({R Function(X1)? on1, R Function(X2)? on2, R Function(X3)? on3, R Function(X4)? on4, R Function(X5)? on5, R Function(X6)? on6, R Function(X7)? on7, R Function(Object?)? onOther, R Function(Object?)? onInvalid}) {
    var v = value;
    if (v is X1) return (on1 ?? onOther)?.call(v);
    if (v is X2) return (on2 ?? onOther)?.call(v);
    if (v is X3) return (on3 ?? onOther)?.call(v);
    if (v is X4) return (on4 ?? onOther)?.call(v);
    if (v is X5) return (on5 ?? onOther)?.call(v);
    if (v is X6) return (on6 ?? onOther)?.call(v);
    if (v is X7) return (on7 ?? onOther)?.call(v);
    if (onInvalid != null) return onInvalid(v);
    throw InvalidUnionTypeException("Union7<$X1, $X2, $X3, $X4, $X5, $X6, $X7>", value);
  }
}

extension type Union8<X1, X2, X3, X4, X5, X6, X7, X8>(Object? value) {
  Union8.in1(X1 this.value);
  Union8.in2(X2 this.value);
  Union8.in3(X3 this.value);
  Union8.in4(X4 this.value);
  Union8.in5(X5 this.value);
  Union8.in6(X6 this.value);
  Union8.in7(X7 this.value);
  Union8.in8(X8 this.value);
  bool get isValid => value is X1 || value is X2 || value is X3 || value is X4 || value is X5 || value is X6 || value is X7 || value is X8;
  X1? get as1OrNull => value is X1 ? value as X1 : null;
  X2? get as2OrNull => value is X2 ? value as X2 : null;
  X3? get as3OrNull => value is X3 ? value as X3 : null;
  X4? get as4OrNull => value is X4 ? value as X4 : null;
  X5? get as5OrNull => value is X5 ? value as X5 : null;
  X6? get as6OrNull => value is X6 ? value as X6 : null;
  X7? get as7OrNull => value is X7 ? value as X7 : null;
  X8? get as8OrNull => value is X8 ? value as X8 : null;
  X1 get as1 => value as X1;
  X2 get as2 => value as X2;
  X3 get as3 => value as X3;
  X4 get as4 => value as X4;
  X5 get as5 => value as X5;
  X6 get as6 => value as X6;
  X7 get as7 => value as X7;
  X8 get as8 => value as X8;
  bool get is1 => value is X1;
  bool get is2 => value is X2;
  bool get is3 => value is X3;
  bool get is4 => value is X4;
  bool get is5 => value is X5;
  bool get is6 => value is X6;
  bool get is7 => value is X7;
  bool get is8 => value is X8;
  R split<R>(R Function(X1) on1, R Function(X2) on2, R Function(X3) on3, R Function(X4) on4, R Function(X5) on5, R Function(X6) on6, R Function(X7) on7, R Function(X8) on8) {
    var v = value;
    if (v is X1) return on1(v);
    if (v is X2) return on2(v);
    if (v is X3) return on3(v);
    if (v is X4) return on4(v);
    if (v is X5) return on5(v);
    if (v is X6) return on6(v);
    if (v is X7) return on7(v);
    if (v is X8) return on8(v);
    throw InvalidUnionTypeException("Union8<$X1, $X2, $X3, $X4, $X5, $X6, $X7, $X8>", value);
  }
  R? splitNamed<R>({R Function(X1)? on1, R Function(X2)? on2, R Function(X3)? on3, R Function(X4)? on4, R Function(X5)? on5, R Function(X6)? on6, R Function(X7)? on7, R Function(X8)? on8, R Function(Object?)? onOther, R Function(Object?)? onInvalid}) {
    var v = value;
    if (v is X1) return (on1 ?? onOther)?.call(v);
    if (v is X2) return (on2 ?? onOther)?.call(v);
    if (v is X3) return (on3 ?? onOther)?.call(v);
    if (v is X4) return (on4 ?? onOther)?.call(v);
    if (v is X5) return (on5 ?? onOther)?.call(v);
    if (v is X6) return (on6 ?? onOther)?.call(v);
    if (v is X7) return (on7 ?? onOther)?.call(v);
    if (v is X8) return (on8 ?? onOther)?.call(v);
    if (onInvalid != null) return onInvalid(v);
    throw InvalidUnionTypeException("Union8<$X1, $X2, $X3, $X4, $X5, $X6, $X7, $X8>", value);
  }
}

extension type Union9<X1, X2, X3, X4, X5, X6, X7, X8, X9>(Object? value) {
  Union9.in1(X1 this.value);
  Union9.in2(X2 this.value);
  Union9.in3(X3 this.value);
  Union9.in4(X4 this.value);
  Union9.in5(X5 this.value);
  Union9.in6(X6 this.value);
  Union9.in7(X7 this.value);
  Union9.in8(X8 this.value);
  Union9.in9(X9 this.value);
  bool get isValid => value is X1 || value is X2 || value is X3 || value is X4 || value is X5 || value is X6 || value is X7 || value is X8 || value is X9;
  X1? get as1OrNull => value is X1 ? value as X1 : null;
  X2? get as2OrNull => value is X2 ? value as X2 : null;
  X3? get as3OrNull => value is X3 ? value as X3 : null;
  X4? get as4OrNull => value is X4 ? value as X4 : null;
  X5? get as5OrNull => value is X5 ? value as X5 : null;
  X6? get as6OrNull => value is X6 ? value as X6 : null;
  X7? get as7OrNull => value is X7 ? value as X7 : null;
  X8? get as8OrNull => value is X8 ? value as X8 : null;
  X9? get as9OrNull => value is X9 ? value as X9 : null;
  X1 get as1 => value as X1;
  X2 get as2 => value as X2;
  X3 get as3 => value as X3;
  X4 get as4 => value as X4;
  X5 get as5 => value as X5;
  X6 get as6 => value as X6;
  X7 get as7 => value as X7;
  X8 get as8 => value as X8;
  X9 get as9 => value as X9;
  bool get is1 => value is X1;
  bool get is2 => value is X2;
  bool get is3 => value is X3;
  bool get is4 => value is X4;
  bool get is5 => value is X5;
  bool get is6 => value is X6;
  bool get is7 => value is X7;
  bool get is8 => value is X8;
  bool get is9 => value is X9;
  R split<R>(R Function(X1) on1, R Function(X2) on2, R Function(X3) on3, R Function(X4) on4, R Function(X5) on5, R Function(X6) on6, R Function(X7) on7, R Function(X8) on8, R Function(X9) on9) {
    var v = value;
    if (v is X1) return on1(v);
    if (v is X2) return on2(v);
    if (v is X3) return on3(v);
    if (v is X4) return on4(v);
    if (v is X5) return on5(v);
    if (v is X6) return on6(v);
    if (v is X7) return on7(v);
    if (v is X8) return on8(v);
    if (v is X9) return on9(v);
    throw InvalidUnionTypeException("Union9<$X1, $X2, $X3, $X4, $X5, $X6, $X7, $X8, $X9>", value);
  }
  R? splitNamed<R>({R Function(X1)? on1, R Function(X2)? on2, R Function(X3)? on3, R Function(X4)? on4, R Function(X5)? on5, R Function(X6)? on6, R Function(X7)? on7, R Function(X8)? on8, R Function(X9)? on9, R Function(Object?)? onOther, R Function(Object?)? onInvalid}) {
    var v = value;
    if (v is X1) return (on1 ?? onOther)?.call(v);
    if (v is X2) return (on2 ?? onOther)?.call(v);
    if (v is X3) return (on3 ?? onOther)?.call(v);
    if (v is X4) return (on4 ?? onOther)?.call(v);
    if (v is X5) return (on5 ?? onOther)?.call(v);
    if (v is X6) return (on6 ?? onOther)?.call(v);
    if (v is X7) return (on7 ?? onOther)?.call(v);
    if (v is X8) return (on8 ?? onOther)?.call(v);
    if (v is X9) return (on9 ?? onOther)?.call(v);
    if (onInvalid != null) return onInvalid(v);
    throw InvalidUnionTypeException("Union9<$X1, $X2, $X3, $X4, $X5, $X6, $X7, $X8, $X9>", value);
  }
}
''';
