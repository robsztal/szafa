import 'package:drift/drift.dart';

/// Zapisuje zbiór enumów jako tekst, np. `top,bottom`, w kolejności enuma.
class EnumSetConverter<T extends Enum> extends TypeConverter<Set<T>, String> {
  const EnumSetConverter(this.values);

  final List<T> values;

  @override
  Set<T> fromSql(String fromDb) {
    final names = fromDb.split(',').toSet();
    return {
      for (final value in values)
        if (names.contains(value.name)) value,
    };
  }

  @override
  String toSql(Set<T> value) => [
    for (final v in values)
      if (value.contains(v)) v.name,
  ].join(',');
}
