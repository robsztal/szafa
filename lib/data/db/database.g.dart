// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ItemsTable extends Items with TableInfo<$ItemsTable, Item> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Set<Slot>, String> slots =
      GeneratedColumn<String>(
        'slots',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Set<Slot>>($ItemsTable.$converterslots);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Set<Style>, String> styles =
      GeneratedColumn<String>(
        'styles',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Set<Style>>($ItemsTable.$converterstyles);
  @override
  late final GeneratedColumnWithTypeConverter<Set<Season>, String> seasons =
      GeneratedColumn<String>(
        'seasons',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Set<Season>>($ItemsTable.$converterseasons);
  @override
  late final GeneratedColumnWithTypeConverter<Set<ItemColor>, String> colors =
      GeneratedColumn<String>(
        'colors',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Set<ItemColor>>($ItemsTable.$convertercolors);
  static const VerificationMeta _dominantColorMeta = const VerificationMeta(
    'dominantColor',
  );
  @override
  late final GeneratedColumn<int> dominantColor = GeneratedColumn<int>(
    'dominant_color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cutoutPathMeta = const VerificationMeta(
    'cutoutPath',
  );
  @override
  late final GeneratedColumn<String> cutoutPath = GeneratedColumn<String>(
    'cutout_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cropTopMeta = const VerificationMeta(
    'cropTop',
  );
  @override
  late final GeneratedColumn<double> cropTop = GeneratedColumn<double>(
    'crop_top',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cropBottomMeta = const VerificationMeta(
    'cropBottom',
  );
  @override
  late final GeneratedColumn<double> cropBottom = GeneratedColumn<double>(
    'crop_bottom',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    slots,
    type,
    styles,
    seasons,
    colors,
    dominantColor,
    photoPath,
    cutoutPath,
    cropTop,
    cropBottom,
    favorite,
    archived,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(
    Insertable<Item> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('dominant_color')) {
      context.handle(
        _dominantColorMeta,
        dominantColor.isAcceptableOrUnknown(
          data['dominant_color']!,
          _dominantColorMeta,
        ),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_photoPathMeta);
    }
    if (data.containsKey('cutout_path')) {
      context.handle(
        _cutoutPathMeta,
        cutoutPath.isAcceptableOrUnknown(data['cutout_path']!, _cutoutPathMeta),
      );
    }
    if (data.containsKey('crop_top')) {
      context.handle(
        _cropTopMeta,
        cropTop.isAcceptableOrUnknown(data['crop_top']!, _cropTopMeta),
      );
    }
    if (data.containsKey('crop_bottom')) {
      context.handle(
        _cropBottomMeta,
        cropBottom.isAcceptableOrUnknown(data['crop_bottom']!, _cropBottomMeta),
      );
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Item map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Item(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      slots: $ItemsTable.$converterslots.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}slots'],
        )!,
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      ),
      styles: $ItemsTable.$converterstyles.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}styles'],
        )!,
      ),
      seasons: $ItemsTable.$converterseasons.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}seasons'],
        )!,
      ),
      colors: $ItemsTable.$convertercolors.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}colors'],
        )!,
      ),
      dominantColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dominant_color'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      )!,
      cutoutPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cutout_path'],
      ),
      cropTop: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}crop_top'],
      ),
      cropBottom: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}crop_bottom'],
      ),
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<Set<Slot>, String> $converterslots =
      const EnumSetConverter(Slot.values);
  static TypeConverter<Set<Style>, String> $converterstyles =
      const EnumSetConverter(Style.values);
  static TypeConverter<Set<Season>, String> $converterseasons =
      const EnumSetConverter(Season.values);
  static TypeConverter<Set<ItemColor>, String> $convertercolors =
      const EnumSetConverter(ItemColor.values);
}

class Item extends DataClass implements Insertable<Item> {
  final String id;
  final String? name;
  final Set<Slot> slots;

  /// Podkategoria, np. t-shirt, jeansy, sukienka.
  final String? type;
  final Set<Style> styles;
  final Set<Season> seasons;
  final Set<ItemColor> colors;

  /// ARGB z automatycznej sugestii koloru.
  final int? dominantColor;

  /// Ścieżki zdjęć są względne: iOS zmienia katalog aplikacji po aktualizacji.
  final String photoPath;
  final String? cutoutPath;

  /// Pasek zdjęcia sylwetki zajęty przez rzecz (ułamki wysokości kadru).
  /// Null: zwykłe zdjęcie, którego nie da się założyć na sylwetkę.
  final double? cropTop;
  final double? cropBottom;
  final bool favorite;

  /// Rzeczy archiwizujemy zamiast kasować.
  final bool archived;
  final DateTime createdAt;
  const Item({
    required this.id,
    this.name,
    required this.slots,
    this.type,
    required this.styles,
    required this.seasons,
    required this.colors,
    this.dominantColor,
    required this.photoPath,
    this.cutoutPath,
    this.cropTop,
    this.cropBottom,
    required this.favorite,
    required this.archived,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    {
      map['slots'] = Variable<String>($ItemsTable.$converterslots.toSql(slots));
    }
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    {
      map['styles'] = Variable<String>(
        $ItemsTable.$converterstyles.toSql(styles),
      );
    }
    {
      map['seasons'] = Variable<String>(
        $ItemsTable.$converterseasons.toSql(seasons),
      );
    }
    {
      map['colors'] = Variable<String>(
        $ItemsTable.$convertercolors.toSql(colors),
      );
    }
    if (!nullToAbsent || dominantColor != null) {
      map['dominant_color'] = Variable<int>(dominantColor);
    }
    map['photo_path'] = Variable<String>(photoPath);
    if (!nullToAbsent || cutoutPath != null) {
      map['cutout_path'] = Variable<String>(cutoutPath);
    }
    if (!nullToAbsent || cropTop != null) {
      map['crop_top'] = Variable<double>(cropTop);
    }
    if (!nullToAbsent || cropBottom != null) {
      map['crop_bottom'] = Variable<double>(cropBottom);
    }
    map['favorite'] = Variable<bool>(favorite);
    map['archived'] = Variable<bool>(archived);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      slots: Value(slots),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      styles: Value(styles),
      seasons: Value(seasons),
      colors: Value(colors),
      dominantColor: dominantColor == null && nullToAbsent
          ? const Value.absent()
          : Value(dominantColor),
      photoPath: Value(photoPath),
      cutoutPath: cutoutPath == null && nullToAbsent
          ? const Value.absent()
          : Value(cutoutPath),
      cropTop: cropTop == null && nullToAbsent
          ? const Value.absent()
          : Value(cropTop),
      cropBottom: cropBottom == null && nullToAbsent
          ? const Value.absent()
          : Value(cropBottom),
      favorite: Value(favorite),
      archived: Value(archived),
      createdAt: Value(createdAt),
    );
  }

  factory Item.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Item(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String?>(json['name']),
      slots: serializer.fromJson<Set<Slot>>(json['slots']),
      type: serializer.fromJson<String?>(json['type']),
      styles: serializer.fromJson<Set<Style>>(json['styles']),
      seasons: serializer.fromJson<Set<Season>>(json['seasons']),
      colors: serializer.fromJson<Set<ItemColor>>(json['colors']),
      dominantColor: serializer.fromJson<int?>(json['dominantColor']),
      photoPath: serializer.fromJson<String>(json['photoPath']),
      cutoutPath: serializer.fromJson<String?>(json['cutoutPath']),
      cropTop: serializer.fromJson<double?>(json['cropTop']),
      cropBottom: serializer.fromJson<double?>(json['cropBottom']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      archived: serializer.fromJson<bool>(json['archived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String?>(name),
      'slots': serializer.toJson<Set<Slot>>(slots),
      'type': serializer.toJson<String?>(type),
      'styles': serializer.toJson<Set<Style>>(styles),
      'seasons': serializer.toJson<Set<Season>>(seasons),
      'colors': serializer.toJson<Set<ItemColor>>(colors),
      'dominantColor': serializer.toJson<int?>(dominantColor),
      'photoPath': serializer.toJson<String>(photoPath),
      'cutoutPath': serializer.toJson<String?>(cutoutPath),
      'cropTop': serializer.toJson<double?>(cropTop),
      'cropBottom': serializer.toJson<double?>(cropBottom),
      'favorite': serializer.toJson<bool>(favorite),
      'archived': serializer.toJson<bool>(archived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Item copyWith({
    String? id,
    Value<String?> name = const Value.absent(),
    Set<Slot>? slots,
    Value<String?> type = const Value.absent(),
    Set<Style>? styles,
    Set<Season>? seasons,
    Set<ItemColor>? colors,
    Value<int?> dominantColor = const Value.absent(),
    String? photoPath,
    Value<String?> cutoutPath = const Value.absent(),
    Value<double?> cropTop = const Value.absent(),
    Value<double?> cropBottom = const Value.absent(),
    bool? favorite,
    bool? archived,
    DateTime? createdAt,
  }) => Item(
    id: id ?? this.id,
    name: name.present ? name.value : this.name,
    slots: slots ?? this.slots,
    type: type.present ? type.value : this.type,
    styles: styles ?? this.styles,
    seasons: seasons ?? this.seasons,
    colors: colors ?? this.colors,
    dominantColor: dominantColor.present
        ? dominantColor.value
        : this.dominantColor,
    photoPath: photoPath ?? this.photoPath,
    cutoutPath: cutoutPath.present ? cutoutPath.value : this.cutoutPath,
    cropTop: cropTop.present ? cropTop.value : this.cropTop,
    cropBottom: cropBottom.present ? cropBottom.value : this.cropBottom,
    favorite: favorite ?? this.favorite,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
  );
  Item copyWithCompanion(ItemsCompanion data) {
    return Item(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      slots: data.slots.present ? data.slots.value : this.slots,
      type: data.type.present ? data.type.value : this.type,
      styles: data.styles.present ? data.styles.value : this.styles,
      seasons: data.seasons.present ? data.seasons.value : this.seasons,
      colors: data.colors.present ? data.colors.value : this.colors,
      dominantColor: data.dominantColor.present
          ? data.dominantColor.value
          : this.dominantColor,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      cutoutPath: data.cutoutPath.present
          ? data.cutoutPath.value
          : this.cutoutPath,
      cropTop: data.cropTop.present ? data.cropTop.value : this.cropTop,
      cropBottom: data.cropBottom.present
          ? data.cropBottom.value
          : this.cropBottom,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Item(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('slots: $slots, ')
          ..write('type: $type, ')
          ..write('styles: $styles, ')
          ..write('seasons: $seasons, ')
          ..write('colors: $colors, ')
          ..write('dominantColor: $dominantColor, ')
          ..write('photoPath: $photoPath, ')
          ..write('cutoutPath: $cutoutPath, ')
          ..write('cropTop: $cropTop, ')
          ..write('cropBottom: $cropBottom, ')
          ..write('favorite: $favorite, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    slots,
    type,
    styles,
    seasons,
    colors,
    dominantColor,
    photoPath,
    cutoutPath,
    cropTop,
    cropBottom,
    favorite,
    archived,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Item &&
          other.id == this.id &&
          other.name == this.name &&
          other.slots == this.slots &&
          other.type == this.type &&
          other.styles == this.styles &&
          other.seasons == this.seasons &&
          other.colors == this.colors &&
          other.dominantColor == this.dominantColor &&
          other.photoPath == this.photoPath &&
          other.cutoutPath == this.cutoutPath &&
          other.cropTop == this.cropTop &&
          other.cropBottom == this.cropBottom &&
          other.favorite == this.favorite &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt);
}

class ItemsCompanion extends UpdateCompanion<Item> {
  final Value<String> id;
  final Value<String?> name;
  final Value<Set<Slot>> slots;
  final Value<String?> type;
  final Value<Set<Style>> styles;
  final Value<Set<Season>> seasons;
  final Value<Set<ItemColor>> colors;
  final Value<int?> dominantColor;
  final Value<String> photoPath;
  final Value<String?> cutoutPath;
  final Value<double?> cropTop;
  final Value<double?> cropBottom;
  final Value<bool> favorite;
  final Value<bool> archived;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.slots = const Value.absent(),
    this.type = const Value.absent(),
    this.styles = const Value.absent(),
    this.seasons = const Value.absent(),
    this.colors = const Value.absent(),
    this.dominantColor = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.cutoutPath = const Value.absent(),
    this.cropTop = const Value.absent(),
    this.cropBottom = const Value.absent(),
    this.favorite = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemsCompanion.insert({
    required String id,
    this.name = const Value.absent(),
    required Set<Slot> slots,
    this.type = const Value.absent(),
    required Set<Style> styles,
    required Set<Season> seasons,
    required Set<ItemColor> colors,
    this.dominantColor = const Value.absent(),
    required String photoPath,
    this.cutoutPath = const Value.absent(),
    this.cropTop = const Value.absent(),
    this.cropBottom = const Value.absent(),
    this.favorite = const Value.absent(),
    this.archived = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       slots = Value(slots),
       styles = Value(styles),
       seasons = Value(seasons),
       colors = Value(colors),
       photoPath = Value(photoPath),
       createdAt = Value(createdAt);
  static Insertable<Item> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? slots,
    Expression<String>? type,
    Expression<String>? styles,
    Expression<String>? seasons,
    Expression<String>? colors,
    Expression<int>? dominantColor,
    Expression<String>? photoPath,
    Expression<String>? cutoutPath,
    Expression<double>? cropTop,
    Expression<double>? cropBottom,
    Expression<bool>? favorite,
    Expression<bool>? archived,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (slots != null) 'slots': slots,
      if (type != null) 'type': type,
      if (styles != null) 'styles': styles,
      if (seasons != null) 'seasons': seasons,
      if (colors != null) 'colors': colors,
      if (dominantColor != null) 'dominant_color': dominantColor,
      if (photoPath != null) 'photo_path': photoPath,
      if (cutoutPath != null) 'cutout_path': cutoutPath,
      if (cropTop != null) 'crop_top': cropTop,
      if (cropBottom != null) 'crop_bottom': cropBottom,
      if (favorite != null) 'favorite': favorite,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemsCompanion copyWith({
    Value<String>? id,
    Value<String?>? name,
    Value<Set<Slot>>? slots,
    Value<String?>? type,
    Value<Set<Style>>? styles,
    Value<Set<Season>>? seasons,
    Value<Set<ItemColor>>? colors,
    Value<int?>? dominantColor,
    Value<String>? photoPath,
    Value<String?>? cutoutPath,
    Value<double?>? cropTop,
    Value<double?>? cropBottom,
    Value<bool>? favorite,
    Value<bool>? archived,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      slots: slots ?? this.slots,
      type: type ?? this.type,
      styles: styles ?? this.styles,
      seasons: seasons ?? this.seasons,
      colors: colors ?? this.colors,
      dominantColor: dominantColor ?? this.dominantColor,
      photoPath: photoPath ?? this.photoPath,
      cutoutPath: cutoutPath ?? this.cutoutPath,
      cropTop: cropTop ?? this.cropTop,
      cropBottom: cropBottom ?? this.cropBottom,
      favorite: favorite ?? this.favorite,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (slots.present) {
      map['slots'] = Variable<String>(
        $ItemsTable.$converterslots.toSql(slots.value),
      );
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (styles.present) {
      map['styles'] = Variable<String>(
        $ItemsTable.$converterstyles.toSql(styles.value),
      );
    }
    if (seasons.present) {
      map['seasons'] = Variable<String>(
        $ItemsTable.$converterseasons.toSql(seasons.value),
      );
    }
    if (colors.present) {
      map['colors'] = Variable<String>(
        $ItemsTable.$convertercolors.toSql(colors.value),
      );
    }
    if (dominantColor.present) {
      map['dominant_color'] = Variable<int>(dominantColor.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (cutoutPath.present) {
      map['cutout_path'] = Variable<String>(cutoutPath.value);
    }
    if (cropTop.present) {
      map['crop_top'] = Variable<double>(cropTop.value);
    }
    if (cropBottom.present) {
      map['crop_bottom'] = Variable<double>(cropBottom.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('slots: $slots, ')
          ..write('type: $type, ')
          ..write('styles: $styles, ')
          ..write('seasons: $seasons, ')
          ..write('colors: $colors, ')
          ..write('dominantColor: $dominantColor, ')
          ..write('photoPath: $photoPath, ')
          ..write('cutoutPath: $cutoutPath, ')
          ..write('cropTop: $cropTop, ')
          ..write('cropBottom: $cropBottom, ')
          ..write('favorite: $favorite, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutfitsTable extends Outfits with TableInfo<$OutfitsTable, Outfit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, photoPath, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Outfit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Outfit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Outfit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OutfitsTable createAlias(String alias) {
    return $OutfitsTable(attachedDatabase, alias);
  }
}

class Outfit extends DataClass implements Insertable<Outfit> {
  final String id;
  final String? name;
  final String? photoPath;
  final DateTime createdAt;
  const Outfit({
    required this.id,
    this.name,
    this.photoPath,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutfitsCompanion toCompanion(bool nullToAbsent) {
    return OutfitsCompanion(
      id: Value(id),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      createdAt: Value(createdAt),
    );
  }

  factory Outfit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Outfit(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String?>(json['name']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String?>(name),
      'photoPath': serializer.toJson<String?>(photoPath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Outfit copyWith({
    String? id,
    Value<String?> name = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    DateTime? createdAt,
  }) => Outfit(
    id: id ?? this.id,
    name: name.present ? name.value : this.name,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    createdAt: createdAt ?? this.createdAt,
  );
  Outfit copyWithCompanion(OutfitsCompanion data) {
    return Outfit(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Outfit(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('photoPath: $photoPath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, photoPath, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Outfit &&
          other.id == this.id &&
          other.name == this.name &&
          other.photoPath == this.photoPath &&
          other.createdAt == this.createdAt);
}

class OutfitsCompanion extends UpdateCompanion<Outfit> {
  final Value<String> id;
  final Value<String?> name;
  final Value<String?> photoPath;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const OutfitsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitsCompanion.insert({
    required String id,
    this.name = const Value.absent(),
    this.photoPath = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt);
  static Insertable<Outfit> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? photoPath,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (photoPath != null) 'photo_path': photoPath,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitsCompanion copyWith({
    Value<String>? id,
    Value<String?>? name,
    Value<String?>? photoPath,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return OutfitsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('photoPath: $photoPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutfitItemsTable extends OutfitItems
    with TableInfo<$OutfitItemsTable, OutfitItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _outfitIdMeta = const VerificationMeta(
    'outfitId',
  );
  @override
  late final GeneratedColumn<String> outfitId = GeneratedColumn<String>(
    'outfit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outfits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Slot, String> slot =
      GeneratedColumn<String>(
        'slot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Slot>($OutfitItemsTable.$converterslot);
  @override
  List<GeneratedColumn> get $columns => [outfitId, itemId, slot];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfit_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutfitItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('outfit_id')) {
      context.handle(
        _outfitIdMeta,
        outfitId.isAcceptableOrUnknown(data['outfit_id']!, _outfitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outfitIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {outfitId, slot};
  @override
  OutfitItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutfitItem(
      outfitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outfit_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      slot: $OutfitItemsTable.$converterslot.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}slot'],
        )!,
      ),
    );
  }

  @override
  $OutfitItemsTable createAlias(String alias) {
    return $OutfitItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Slot, String, String> $converterslot =
      const EnumNameConverter<Slot>(Slot.values);
}

class OutfitItem extends DataClass implements Insertable<OutfitItem> {
  final String outfitId;
  final String itemId;
  final Slot slot;
  const OutfitItem({
    required this.outfitId,
    required this.itemId,
    required this.slot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['outfit_id'] = Variable<String>(outfitId);
    map['item_id'] = Variable<String>(itemId);
    {
      map['slot'] = Variable<String>(
        $OutfitItemsTable.$converterslot.toSql(slot),
      );
    }
    return map;
  }

  OutfitItemsCompanion toCompanion(bool nullToAbsent) {
    return OutfitItemsCompanion(
      outfitId: Value(outfitId),
      itemId: Value(itemId),
      slot: Value(slot),
    );
  }

  factory OutfitItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutfitItem(
      outfitId: serializer.fromJson<String>(json['outfitId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      slot: $OutfitItemsTable.$converterslot.fromJson(
        serializer.fromJson<String>(json['slot']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'outfitId': serializer.toJson<String>(outfitId),
      'itemId': serializer.toJson<String>(itemId),
      'slot': serializer.toJson<String>(
        $OutfitItemsTable.$converterslot.toJson(slot),
      ),
    };
  }

  OutfitItem copyWith({String? outfitId, String? itemId, Slot? slot}) =>
      OutfitItem(
        outfitId: outfitId ?? this.outfitId,
        itemId: itemId ?? this.itemId,
        slot: slot ?? this.slot,
      );
  OutfitItem copyWithCompanion(OutfitItemsCompanion data) {
    return OutfitItem(
      outfitId: data.outfitId.present ? data.outfitId.value : this.outfitId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      slot: data.slot.present ? data.slot.value : this.slot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutfitItem(')
          ..write('outfitId: $outfitId, ')
          ..write('itemId: $itemId, ')
          ..write('slot: $slot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(outfitId, itemId, slot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutfitItem &&
          other.outfitId == this.outfitId &&
          other.itemId == this.itemId &&
          other.slot == this.slot);
}

class OutfitItemsCompanion extends UpdateCompanion<OutfitItem> {
  final Value<String> outfitId;
  final Value<String> itemId;
  final Value<Slot> slot;
  final Value<int> rowid;
  const OutfitItemsCompanion({
    this.outfitId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.slot = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitItemsCompanion.insert({
    required String outfitId,
    required String itemId,
    required Slot slot,
    this.rowid = const Value.absent(),
  }) : outfitId = Value(outfitId),
       itemId = Value(itemId),
       slot = Value(slot);
  static Insertable<OutfitItem> custom({
    Expression<String>? outfitId,
    Expression<String>? itemId,
    Expression<String>? slot,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (outfitId != null) 'outfit_id': outfitId,
      if (itemId != null) 'item_id': itemId,
      if (slot != null) 'slot': slot,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitItemsCompanion copyWith({
    Value<String>? outfitId,
    Value<String>? itemId,
    Value<Slot>? slot,
    Value<int>? rowid,
  }) {
    return OutfitItemsCompanion(
      outfitId: outfitId ?? this.outfitId,
      itemId: itemId ?? this.itemId,
      slot: slot ?? this.slot,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (outfitId.present) {
      map['outfit_id'] = Variable<String>(outfitId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (slot.present) {
      map['slot'] = Variable<String>(
        $OutfitItemsTable.$converterslot.toSql(slot.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitItemsCompanion(')
          ..write('outfitId: $outfitId, ')
          ..write('itemId: $itemId, ')
          ..write('slot: $slot, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PoseTemplatesTable extends PoseTemplates
    with TableInfo<$PoseTemplatesTable, PoseTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PoseTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _neckMeta = const VerificationMeta('neck');
  @override
  late final GeneratedColumn<double> neck = GeneratedColumn<double>(
    'neck',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _waistMeta = const VerificationMeta('waist');
  @override
  late final GeneratedColumn<double> waist = GeneratedColumn<double>(
    'waist',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anklesMeta = const VerificationMeta('ankles');
  @override
  late final GeneratedColumn<double> ankles = GeneratedColumn<double>(
    'ankles',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    photoPath,
    neck,
    waist,
    ankles,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pose_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<PoseTemplate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_photoPathMeta);
    }
    if (data.containsKey('neck')) {
      context.handle(
        _neckMeta,
        neck.isAcceptableOrUnknown(data['neck']!, _neckMeta),
      );
    } else if (isInserting) {
      context.missing(_neckMeta);
    }
    if (data.containsKey('waist')) {
      context.handle(
        _waistMeta,
        waist.isAcceptableOrUnknown(data['waist']!, _waistMeta),
      );
    } else if (isInserting) {
      context.missing(_waistMeta);
    }
    if (data.containsKey('ankles')) {
      context.handle(
        _anklesMeta,
        ankles.isAcceptableOrUnknown(data['ankles']!, _anklesMeta),
      );
    } else if (isInserting) {
      context.missing(_anklesMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PoseTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PoseTemplate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      )!,
      neck: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}neck'],
      )!,
      waist: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waist'],
      )!,
      ankles: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ankles'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PoseTemplatesTable createAlias(String alias) {
    return $PoseTemplatesTable(attachedDatabase, alias);
  }
}

class PoseTemplate extends DataClass implements Insertable<PoseTemplate> {
  final String id;
  final String photoPath;
  final double neck;
  final double waist;
  final double ankles;
  final DateTime createdAt;
  const PoseTemplate({
    required this.id,
    required this.photoPath,
    required this.neck,
    required this.waist,
    required this.ankles,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['photo_path'] = Variable<String>(photoPath);
    map['neck'] = Variable<double>(neck);
    map['waist'] = Variable<double>(waist);
    map['ankles'] = Variable<double>(ankles);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PoseTemplatesCompanion toCompanion(bool nullToAbsent) {
    return PoseTemplatesCompanion(
      id: Value(id),
      photoPath: Value(photoPath),
      neck: Value(neck),
      waist: Value(waist),
      ankles: Value(ankles),
      createdAt: Value(createdAt),
    );
  }

  factory PoseTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PoseTemplate(
      id: serializer.fromJson<String>(json['id']),
      photoPath: serializer.fromJson<String>(json['photoPath']),
      neck: serializer.fromJson<double>(json['neck']),
      waist: serializer.fromJson<double>(json['waist']),
      ankles: serializer.fromJson<double>(json['ankles']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'photoPath': serializer.toJson<String>(photoPath),
      'neck': serializer.toJson<double>(neck),
      'waist': serializer.toJson<double>(waist),
      'ankles': serializer.toJson<double>(ankles),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PoseTemplate copyWith({
    String? id,
    String? photoPath,
    double? neck,
    double? waist,
    double? ankles,
    DateTime? createdAt,
  }) => PoseTemplate(
    id: id ?? this.id,
    photoPath: photoPath ?? this.photoPath,
    neck: neck ?? this.neck,
    waist: waist ?? this.waist,
    ankles: ankles ?? this.ankles,
    createdAt: createdAt ?? this.createdAt,
  );
  PoseTemplate copyWithCompanion(PoseTemplatesCompanion data) {
    return PoseTemplate(
      id: data.id.present ? data.id.value : this.id,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      neck: data.neck.present ? data.neck.value : this.neck,
      waist: data.waist.present ? data.waist.value : this.waist,
      ankles: data.ankles.present ? data.ankles.value : this.ankles,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PoseTemplate(')
          ..write('id: $id, ')
          ..write('photoPath: $photoPath, ')
          ..write('neck: $neck, ')
          ..write('waist: $waist, ')
          ..write('ankles: $ankles, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, photoPath, neck, waist, ankles, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PoseTemplate &&
          other.id == this.id &&
          other.photoPath == this.photoPath &&
          other.neck == this.neck &&
          other.waist == this.waist &&
          other.ankles == this.ankles &&
          other.createdAt == this.createdAt);
}

class PoseTemplatesCompanion extends UpdateCompanion<PoseTemplate> {
  final Value<String> id;
  final Value<String> photoPath;
  final Value<double> neck;
  final Value<double> waist;
  final Value<double> ankles;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PoseTemplatesCompanion({
    this.id = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.neck = const Value.absent(),
    this.waist = const Value.absent(),
    this.ankles = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PoseTemplatesCompanion.insert({
    required String id,
    required String photoPath,
    required double neck,
    required double waist,
    required double ankles,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       photoPath = Value(photoPath),
       neck = Value(neck),
       waist = Value(waist),
       ankles = Value(ankles),
       createdAt = Value(createdAt);
  static Insertable<PoseTemplate> custom({
    Expression<String>? id,
    Expression<String>? photoPath,
    Expression<double>? neck,
    Expression<double>? waist,
    Expression<double>? ankles,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (photoPath != null) 'photo_path': photoPath,
      if (neck != null) 'neck': neck,
      if (waist != null) 'waist': waist,
      if (ankles != null) 'ankles': ankles,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PoseTemplatesCompanion copyWith({
    Value<String>? id,
    Value<String>? photoPath,
    Value<double>? neck,
    Value<double>? waist,
    Value<double>? ankles,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PoseTemplatesCompanion(
      id: id ?? this.id,
      photoPath: photoPath ?? this.photoPath,
      neck: neck ?? this.neck,
      waist: waist ?? this.waist,
      ankles: ankles ?? this.ankles,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (neck.present) {
      map['neck'] = Variable<double>(neck.value);
    }
    if (waist.present) {
      map['waist'] = Variable<double>(waist.value);
    }
    if (ankles.present) {
      map['ankles'] = Variable<double>(ankles.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PoseTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('photoPath: $photoPath, ')
          ..write('neck: $neck, ')
          ..write('waist: $waist, ')
          ..write('ankles: $ankles, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PosePhotosTable extends PosePhotos
    with TableInfo<$PosePhotosTable, PosePhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PosePhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _analyzedMeta = const VerificationMeta(
    'analyzed',
  );
  @override
  late final GeneratedColumn<bool> analyzed = GeneratedColumn<bool>(
    'analyzed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("analyzed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _maskPathMeta = const VerificationMeta(
    'maskPath',
  );
  @override
  late final GeneratedColumn<String> maskPath = GeneratedColumn<String>(
    'mask_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jointsMeta = const VerificationMeta('joints');
  @override
  late final GeneratedColumn<String> joints = GeneratedColumn<String>(
    'joints',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _scaleMeta = const VerificationMeta('scale');
  @override
  late final GeneratedColumn<double> scale = GeneratedColumn<double>(
    'scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _dxMeta = const VerificationMeta('dx');
  @override
  late final GeneratedColumn<double> dx = GeneratedColumn<double>(
    'dx',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dyMeta = const VerificationMeta('dy');
  @override
  late final GeneratedColumn<double> dy = GeneratedColumn<double>(
    'dy',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    path,
    analyzed,
    maskPath,
    joints,
    scale,
    dx,
    dy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pose_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<PosePhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('analyzed')) {
      context.handle(
        _analyzedMeta,
        analyzed.isAcceptableOrUnknown(data['analyzed']!, _analyzedMeta),
      );
    } else if (isInserting) {
      context.missing(_analyzedMeta);
    }
    if (data.containsKey('mask_path')) {
      context.handle(
        _maskPathMeta,
        maskPath.isAcceptableOrUnknown(data['mask_path']!, _maskPathMeta),
      );
    }
    if (data.containsKey('joints')) {
      context.handle(
        _jointsMeta,
        joints.isAcceptableOrUnknown(data['joints']!, _jointsMeta),
      );
    }
    if (data.containsKey('scale')) {
      context.handle(
        _scaleMeta,
        scale.isAcceptableOrUnknown(data['scale']!, _scaleMeta),
      );
    }
    if (data.containsKey('dx')) {
      context.handle(_dxMeta, dx.isAcceptableOrUnknown(data['dx']!, _dxMeta));
    }
    if (data.containsKey('dy')) {
      context.handle(_dyMeta, dy.isAcceptableOrUnknown(data['dy']!, _dyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {path};
  @override
  PosePhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PosePhoto(
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      analyzed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}analyzed'],
      )!,
      maskPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mask_path'],
      ),
      joints: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}joints'],
      )!,
      scale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}scale'],
      )!,
      dx: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dx'],
      )!,
      dy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dy'],
      )!,
    );
  }

  @override
  $PosePhotosTable createAlias(String alias) {
    return $PosePhotosTable(attachedDatabase, alias);
  }
}

class PosePhoto extends DataClass implements Insertable<PosePhoto> {
  /// Ścieżka zdjęcia, taka jak w rzeczach i zdjęciach bazowych.
  final String path;

  /// False: analiza jeszcze się nie udała, trzeba ją powtórzyć.
  final bool analyzed;
  final String? maskPath;

  /// Punkty ciała, zob. `encodeJoints`.
  final String joints;

  /// Ręczna poprawka nakładana po dopasowaniu automatycznym.
  final double scale;
  final double dx;
  final double dy;
  const PosePhoto({
    required this.path,
    required this.analyzed,
    this.maskPath,
    required this.joints,
    required this.scale,
    required this.dx,
    required this.dy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['path'] = Variable<String>(path);
    map['analyzed'] = Variable<bool>(analyzed);
    if (!nullToAbsent || maskPath != null) {
      map['mask_path'] = Variable<String>(maskPath);
    }
    map['joints'] = Variable<String>(joints);
    map['scale'] = Variable<double>(scale);
    map['dx'] = Variable<double>(dx);
    map['dy'] = Variable<double>(dy);
    return map;
  }

  PosePhotosCompanion toCompanion(bool nullToAbsent) {
    return PosePhotosCompanion(
      path: Value(path),
      analyzed: Value(analyzed),
      maskPath: maskPath == null && nullToAbsent
          ? const Value.absent()
          : Value(maskPath),
      joints: Value(joints),
      scale: Value(scale),
      dx: Value(dx),
      dy: Value(dy),
    );
  }

  factory PosePhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PosePhoto(
      path: serializer.fromJson<String>(json['path']),
      analyzed: serializer.fromJson<bool>(json['analyzed']),
      maskPath: serializer.fromJson<String?>(json['maskPath']),
      joints: serializer.fromJson<String>(json['joints']),
      scale: serializer.fromJson<double>(json['scale']),
      dx: serializer.fromJson<double>(json['dx']),
      dy: serializer.fromJson<double>(json['dy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'path': serializer.toJson<String>(path),
      'analyzed': serializer.toJson<bool>(analyzed),
      'maskPath': serializer.toJson<String?>(maskPath),
      'joints': serializer.toJson<String>(joints),
      'scale': serializer.toJson<double>(scale),
      'dx': serializer.toJson<double>(dx),
      'dy': serializer.toJson<double>(dy),
    };
  }

  PosePhoto copyWith({
    String? path,
    bool? analyzed,
    Value<String?> maskPath = const Value.absent(),
    String? joints,
    double? scale,
    double? dx,
    double? dy,
  }) => PosePhoto(
    path: path ?? this.path,
    analyzed: analyzed ?? this.analyzed,
    maskPath: maskPath.present ? maskPath.value : this.maskPath,
    joints: joints ?? this.joints,
    scale: scale ?? this.scale,
    dx: dx ?? this.dx,
    dy: dy ?? this.dy,
  );
  PosePhoto copyWithCompanion(PosePhotosCompanion data) {
    return PosePhoto(
      path: data.path.present ? data.path.value : this.path,
      analyzed: data.analyzed.present ? data.analyzed.value : this.analyzed,
      maskPath: data.maskPath.present ? data.maskPath.value : this.maskPath,
      joints: data.joints.present ? data.joints.value : this.joints,
      scale: data.scale.present ? data.scale.value : this.scale,
      dx: data.dx.present ? data.dx.value : this.dx,
      dy: data.dy.present ? data.dy.value : this.dy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PosePhoto(')
          ..write('path: $path, ')
          ..write('analyzed: $analyzed, ')
          ..write('maskPath: $maskPath, ')
          ..write('joints: $joints, ')
          ..write('scale: $scale, ')
          ..write('dx: $dx, ')
          ..write('dy: $dy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(path, analyzed, maskPath, joints, scale, dx, dy);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PosePhoto &&
          other.path == this.path &&
          other.analyzed == this.analyzed &&
          other.maskPath == this.maskPath &&
          other.joints == this.joints &&
          other.scale == this.scale &&
          other.dx == this.dx &&
          other.dy == this.dy);
}

class PosePhotosCompanion extends UpdateCompanion<PosePhoto> {
  final Value<String> path;
  final Value<bool> analyzed;
  final Value<String?> maskPath;
  final Value<String> joints;
  final Value<double> scale;
  final Value<double> dx;
  final Value<double> dy;
  final Value<int> rowid;
  const PosePhotosCompanion({
    this.path = const Value.absent(),
    this.analyzed = const Value.absent(),
    this.maskPath = const Value.absent(),
    this.joints = const Value.absent(),
    this.scale = const Value.absent(),
    this.dx = const Value.absent(),
    this.dy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PosePhotosCompanion.insert({
    required String path,
    required bool analyzed,
    this.maskPath = const Value.absent(),
    this.joints = const Value.absent(),
    this.scale = const Value.absent(),
    this.dx = const Value.absent(),
    this.dy = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : path = Value(path),
       analyzed = Value(analyzed);
  static Insertable<PosePhoto> custom({
    Expression<String>? path,
    Expression<bool>? analyzed,
    Expression<String>? maskPath,
    Expression<String>? joints,
    Expression<double>? scale,
    Expression<double>? dx,
    Expression<double>? dy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (path != null) 'path': path,
      if (analyzed != null) 'analyzed': analyzed,
      if (maskPath != null) 'mask_path': maskPath,
      if (joints != null) 'joints': joints,
      if (scale != null) 'scale': scale,
      if (dx != null) 'dx': dx,
      if (dy != null) 'dy': dy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PosePhotosCompanion copyWith({
    Value<String>? path,
    Value<bool>? analyzed,
    Value<String?>? maskPath,
    Value<String>? joints,
    Value<double>? scale,
    Value<double>? dx,
    Value<double>? dy,
    Value<int>? rowid,
  }) {
    return PosePhotosCompanion(
      path: path ?? this.path,
      analyzed: analyzed ?? this.analyzed,
      maskPath: maskPath ?? this.maskPath,
      joints: joints ?? this.joints,
      scale: scale ?? this.scale,
      dx: dx ?? this.dx,
      dy: dy ?? this.dy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (analyzed.present) {
      map['analyzed'] = Variable<bool>(analyzed.value);
    }
    if (maskPath.present) {
      map['mask_path'] = Variable<String>(maskPath.value);
    }
    if (joints.present) {
      map['joints'] = Variable<String>(joints.value);
    }
    if (scale.present) {
      map['scale'] = Variable<double>(scale.value);
    }
    if (dx.present) {
      map['dx'] = Variable<double>(dx.value);
    }
    if (dy.present) {
      map['dy'] = Variable<double>(dy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PosePhotosCompanion(')
          ..write('path: $path, ')
          ..write('analyzed: $analyzed, ')
          ..write('maskPath: $maskPath, ')
          ..write('joints: $joints, ')
          ..write('scale: $scale, ')
          ..write('dx: $dx, ')
          ..write('dy: $dy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $OutfitsTable outfits = $OutfitsTable(this);
  late final $OutfitItemsTable outfitItems = $OutfitItemsTable(this);
  late final $PoseTemplatesTable poseTemplates = $PoseTemplatesTable(this);
  late final $PosePhotosTable posePhotos = $PosePhotosTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    items,
    outfits,
    outfitItems,
    poseTemplates,
    posePhotos,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('outfit_items', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ItemsTableCreateCompanionBuilder = ItemsCompanion Function({
  required String id,
  Value<String?> name,
  required Set<Slot> slots,
  Value<String?> type,
  required Set<Style> styles,
  required Set<Season> seasons,
  required Set<ItemColor> colors,
  Value<int?> dominantColor,
  required String photoPath,
  Value<String?> cutoutPath,
  Value<double?> cropTop,
  Value<double?> cropBottom,
  Value<bool> favorite,
  Value<bool> archived,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$ItemsTableUpdateCompanionBuilder = ItemsCompanion Function({
  Value<String> id,
  Value<String?> name,
  Value<Set<Slot>> slots,
  Value<String?> type,
  Value<Set<Style>> styles,
  Value<Set<Season>> seasons,
  Value<Set<ItemColor>> colors,
  Value<int?> dominantColor,
  Value<String> photoPath,
  Value<String?> cutoutPath,
  Value<double?> cropTop,
  Value<double?> cropBottom,
  Value<bool> favorite,
  Value<bool> archived,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$ItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ItemsTable, Item> {
  $$ItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OutfitItemsTable, List<OutfitItem>>
  _outfitItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outfitItems,
    aliasName: 'items__id__outfit_items__item_id',
  );

  $$OutfitItemsTableProcessedTableManager get outfitItemsRefs {
    final manager = $$OutfitItemsTableTableManager(
      $_db,
      $_db.outfitItems,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outfitItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Set<Slot>, Set<Slot>, String> get slots =>
      $composableBuilder(
        column: $table.slots,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Set<Style>, Set<Style>, String> get styles =>
      $composableBuilder(
        column: $table.styles,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Set<Season>, Set<Season>, String>
  get seasons => $composableBuilder(
    column: $table.seasons,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Set<ItemColor>, Set<ItemColor>, String>
  get colors => $composableBuilder(
    column: $table.colors,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get dominantColor => $composableBuilder(
    column: $table.dominantColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cutoutPath => $composableBuilder(
    column: $table.cutoutPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cropTop => $composableBuilder(
    column: $table.cropTop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cropBottom => $composableBuilder(
    column: $table.cropBottom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> outfitItemsRefs(
    Expression<bool> Function($$OutfitItemsTableFilterComposer f) f,
  ) {
    final $$OutfitItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitItems,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitItemsTableFilterComposer(
            $db: $db,
            $table: $db.outfitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slots => $composableBuilder(
    column: $table.slots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get styles => $composableBuilder(
    column: $table.styles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seasons => $composableBuilder(
    column: $table.seasons,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colors => $composableBuilder(
    column: $table.colors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dominantColor => $composableBuilder(
    column: $table.dominantColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cutoutPath => $composableBuilder(
    column: $table.cutoutPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cropTop => $composableBuilder(
    column: $table.cropTop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cropBottom => $composableBuilder(
    column: $table.cropBottom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<Slot>, String> get slots =>
      $composableBuilder(column: $table.slots, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<Style>, String> get styles =>
      $composableBuilder(column: $table.styles, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<Season>, String> get seasons =>
      $composableBuilder(column: $table.seasons, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<ItemColor>, String> get colors =>
      $composableBuilder(column: $table.colors, builder: (column) => column);

  GeneratedColumn<int> get dominantColor => $composableBuilder(
    column: $table.dominantColor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get cutoutPath => $composableBuilder(
    column: $table.cutoutPath,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cropTop =>
      $composableBuilder(column: $table.cropTop, builder: (column) => column);

  GeneratedColumn<double> get cropBottom => $composableBuilder(
    column: $table.cropBottom,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> outfitItemsRefs<T extends Object>(
    Expression<T> Function($$OutfitItemsTableAnnotationComposer a) f,
  ) {
    final $$OutfitItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitItems,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemsTable,
          Item,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (Item, $$ItemsTableReferences),
          Item,
          PrefetchHooks Function({bool outfitItemsRefs})
        > {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<Set<Slot>> slots = const Value.absent(),
                Value<String?> type = const Value.absent(),
                Value<Set<Style>> styles = const Value.absent(),
                Value<Set<Season>> seasons = const Value.absent(),
                Value<Set<ItemColor>> colors = const Value.absent(),
                Value<int?> dominantColor = const Value.absent(),
                Value<String> photoPath = const Value.absent(),
                Value<String?> cutoutPath = const Value.absent(),
                Value<double?> cropTop = const Value.absent(),
                Value<double?> cropBottom = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion(
                id: id,
                name: name,
                slots: slots,
                type: type,
                styles: styles,
                seasons: seasons,
                colors: colors,
                dominantColor: dominantColor,
                photoPath: photoPath,
                cutoutPath: cutoutPath,
                cropTop: cropTop,
                cropBottom: cropBottom,
                favorite: favorite,
                archived: archived,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> name = const Value.absent(),
                required Set<Slot> slots,
                Value<String?> type = const Value.absent(),
                required Set<Style> styles,
                required Set<Season> seasons,
                required Set<ItemColor> colors,
                Value<int?> dominantColor = const Value.absent(),
                required String photoPath,
                Value<String?> cutoutPath = const Value.absent(),
                Value<double?> cropTop = const Value.absent(),
                Value<double?> cropBottom = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion.insert(
                id: id,
                name: name,
                slots: slots,
                type: type,
                styles: styles,
                seasons: seasons,
                colors: colors,
                dominantColor: dominantColor,
                photoPath: photoPath,
                cutoutPath: cutoutPath,
                cropTop: cropTop,
                cropBottom: cropBottom,
                favorite: favorite,
                archived: archived,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemsTable, Item>(table),
                  $$ItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({outfitItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (outfitItemsRefs) db.outfitItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (outfitItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      Item,
                      $ItemsTable,
                      OutfitItem,
                      $OutfitItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ItemsTableReferences
                          ._outfitItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ItemsTableReferences(db, table, p0).outfitItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'item_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemsTable,
      Item,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (Item, $$ItemsTableReferences),
      Item,
      PrefetchHooks Function({bool outfitItemsRefs})
    >;
typedef $$OutfitsTableCreateCompanionBuilder = OutfitsCompanion Function({
  required String id,
  Value<String?> name,
  Value<String?> photoPath,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$OutfitsTableUpdateCompanionBuilder = OutfitsCompanion Function({
  Value<String> id,
  Value<String?> name,
  Value<String?> photoPath,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$OutfitsTableReferences
    extends BaseReferences<_$AppDatabase, $OutfitsTable, Outfit> {
  $$OutfitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OutfitItemsTable, List<OutfitItem>>
  _outfitItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outfitItems,
    aliasName: 'outfits__id__outfit_items__outfit_id',
  );

  $$OutfitItemsTableProcessedTableManager get outfitItemsRefs {
    final manager = $$OutfitItemsTableTableManager(
      $_db,
      $_db.outfitItems,
    ).filter((f) => f.outfitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outfitItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OutfitsTableFilterComposer
    extends Composer<_$AppDatabase, $OutfitsTable> {
  $$OutfitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> outfitItemsRefs(
    Expression<bool> Function($$OutfitItemsTableFilterComposer f) f,
  ) {
    final $$OutfitItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitItems,
      getReferencedColumn: (t) => t.outfitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitItemsTableFilterComposer(
            $db: $db,
            $table: $db.outfitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutfitsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutfitsTable> {
  $$OutfitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutfitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutfitsTable> {
  $$OutfitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> outfitItemsRefs<T extends Object>(
    Expression<T> Function($$OutfitItemsTableAnnotationComposer a) f,
  ) {
    final $$OutfitItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitItems,
      getReferencedColumn: (t) => t.outfitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutfitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutfitsTable,
          Outfit,
          $$OutfitsTableFilterComposer,
          $$OutfitsTableOrderingComposer,
          $$OutfitsTableAnnotationComposer,
          $$OutfitsTableCreateCompanionBuilder,
          $$OutfitsTableUpdateCompanionBuilder,
          (Outfit, $$OutfitsTableReferences),
          Outfit,
          PrefetchHooks Function({bool outfitItemsRefs})
        > {
  $$OutfitsTableTableManager(_$AppDatabase db, $OutfitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitsCompanion(
                id: id,
                name: name,
                photoPath: photoPath,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> name = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => OutfitsCompanion.insert(
                id: id,
                name: name,
                photoPath: photoPath,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutfitsTable, Outfit>(table),
                  $$OutfitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({outfitItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (outfitItemsRefs) db.outfitItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (outfitItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      Outfit,
                      $OutfitsTable,
                      OutfitItem,
                      $OutfitItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$OutfitsTableReferences
                          ._outfitItemsRefsTable(db),
                      managerFromTypedResult: (p0) => $$OutfitsTableReferences(
                        db,
                        table,
                        p0,
                      ).outfitItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'outfit_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OutfitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutfitsTable,
      Outfit,
      $$OutfitsTableFilterComposer,
      $$OutfitsTableOrderingComposer,
      $$OutfitsTableAnnotationComposer,
      $$OutfitsTableCreateCompanionBuilder,
      $$OutfitsTableUpdateCompanionBuilder,
      (Outfit, $$OutfitsTableReferences),
      Outfit,
      PrefetchHooks Function({bool outfitItemsRefs})
    >;
typedef $$OutfitItemsTableCreateCompanionBuilder =
    OutfitItemsCompanion Function({
      required String outfitId,
      required String itemId,
      required Slot slot,
      Value<int> rowid,
    });
typedef $$OutfitItemsTableUpdateCompanionBuilder =
    OutfitItemsCompanion Function({
      Value<String> outfitId,
      Value<String> itemId,
      Value<Slot> slot,
      Value<int> rowid,
    });

final class $$OutfitItemsTableReferences
    extends BaseReferences<_$AppDatabase, $OutfitItemsTable, OutfitItem> {
  $$OutfitItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OutfitsTable _outfitIdTable(_$AppDatabase db) =>
      db.outfits.createAlias('outfit_items__outfit_id__outfits__id');

  $$OutfitsTableProcessedTableManager get outfitId {
    final $_column = $_itemColumn<String>('outfit_id')!;

    final manager = $$OutfitsTableTableManager(
      $_db,
      $_db.outfits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_outfitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ItemsTable _itemIdTable(_$AppDatabase db) =>
      db.items.createAlias('outfit_items__item_id__items__id');

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<String>('item_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OutfitItemsTableFilterComposer
    extends Composer<_$AppDatabase, $OutfitItemsTable> {
  $$OutfitItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Slot, Slot, String> get slot =>
      $composableBuilder(
        column: $table.slot,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$OutfitsTableFilterComposer get outfitId {
    final $$OutfitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableFilterComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutfitItemsTable> {
  $$OutfitItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  $$OutfitsTableOrderingComposer get outfitId {
    final $$OutfitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableOrderingComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutfitItemsTable> {
  $$OutfitItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Slot, String> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  $$OutfitsTableAnnotationComposer get outfitId {
    final $$OutfitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutfitItemsTable,
          OutfitItem,
          $$OutfitItemsTableFilterComposer,
          $$OutfitItemsTableOrderingComposer,
          $$OutfitItemsTableAnnotationComposer,
          $$OutfitItemsTableCreateCompanionBuilder,
          $$OutfitItemsTableUpdateCompanionBuilder,
          (OutfitItem, $$OutfitItemsTableReferences),
          OutfitItem,
          PrefetchHooks Function({bool outfitId, bool itemId})
        > {
  $$OutfitItemsTableTableManager(_$AppDatabase db, $OutfitItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> outfitId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<Slot> slot = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitItemsCompanion(
                outfitId: outfitId,
                itemId: itemId,
                slot: slot,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String outfitId,
                required String itemId,
                required Slot slot,
                Value<int> rowid = const Value.absent(),
              }) => OutfitItemsCompanion.insert(
                outfitId: outfitId,
                itemId: itemId,
                slot: slot,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutfitItemsTable, OutfitItem>(table),
                  $$OutfitItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({outfitId = false, itemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (outfitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.outfitId,
                        referencedTable: $$OutfitItemsTableReferences
                            ._outfitIdTable(db),
                        referencedColumn: $$OutfitItemsTableReferences
                            ._outfitIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (itemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.itemId,
                        referencedTable: $$OutfitItemsTableReferences
                            ._itemIdTable(db),
                        referencedColumn: $$OutfitItemsTableReferences
                            ._itemIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OutfitItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutfitItemsTable,
      OutfitItem,
      $$OutfitItemsTableFilterComposer,
      $$OutfitItemsTableOrderingComposer,
      $$OutfitItemsTableAnnotationComposer,
      $$OutfitItemsTableCreateCompanionBuilder,
      $$OutfitItemsTableUpdateCompanionBuilder,
      (OutfitItem, $$OutfitItemsTableReferences),
      OutfitItem,
      PrefetchHooks Function({bool outfitId, bool itemId})
    >;
typedef $$PoseTemplatesTableCreateCompanionBuilder =
    PoseTemplatesCompanion Function({
      required String id,
      required String photoPath,
      required double neck,
      required double waist,
      required double ankles,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PoseTemplatesTableUpdateCompanionBuilder =
    PoseTemplatesCompanion Function({
      Value<String> id,
      Value<String> photoPath,
      Value<double> neck,
      Value<double> waist,
      Value<double> ankles,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PoseTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $PoseTemplatesTable> {
  $$PoseTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get neck => $composableBuilder(
    column: $table.neck,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waist => $composableBuilder(
    column: $table.waist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ankles => $composableBuilder(
    column: $table.ankles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PoseTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $PoseTemplatesTable> {
  $$PoseTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get neck => $composableBuilder(
    column: $table.neck,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waist => $composableBuilder(
    column: $table.waist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ankles => $composableBuilder(
    column: $table.ankles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PoseTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PoseTemplatesTable> {
  $$PoseTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<double> get neck =>
      $composableBuilder(column: $table.neck, builder: (column) => column);

  GeneratedColumn<double> get waist =>
      $composableBuilder(column: $table.waist, builder: (column) => column);

  GeneratedColumn<double> get ankles =>
      $composableBuilder(column: $table.ankles, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PoseTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PoseTemplatesTable,
          PoseTemplate,
          $$PoseTemplatesTableFilterComposer,
          $$PoseTemplatesTableOrderingComposer,
          $$PoseTemplatesTableAnnotationComposer,
          $$PoseTemplatesTableCreateCompanionBuilder,
          $$PoseTemplatesTableUpdateCompanionBuilder,
          (
            PoseTemplate,
            BaseReferences<_$AppDatabase, $PoseTemplatesTable, PoseTemplate>,
          ),
          PoseTemplate,
          PrefetchHooks Function()
        > {
  $$PoseTemplatesTableTableManager(_$AppDatabase db, $PoseTemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PoseTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PoseTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PoseTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> photoPath = const Value.absent(),
                Value<double> neck = const Value.absent(),
                Value<double> waist = const Value.absent(),
                Value<double> ankles = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PoseTemplatesCompanion(
                id: id,
                photoPath: photoPath,
                neck: neck,
                waist: waist,
                ankles: ankles,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String photoPath,
                required double neck,
                required double waist,
                required double ankles,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PoseTemplatesCompanion.insert(
                id: id,
                photoPath: photoPath,
                neck: neck,
                waist: waist,
                ankles: ankles,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PoseTemplatesTable, PoseTemplate>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PoseTemplatesTable,
                    PoseTemplate
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PoseTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PoseTemplatesTable,
      PoseTemplate,
      $$PoseTemplatesTableFilterComposer,
      $$PoseTemplatesTableOrderingComposer,
      $$PoseTemplatesTableAnnotationComposer,
      $$PoseTemplatesTableCreateCompanionBuilder,
      $$PoseTemplatesTableUpdateCompanionBuilder,
      (
        PoseTemplate,
        BaseReferences<_$AppDatabase, $PoseTemplatesTable, PoseTemplate>,
      ),
      PoseTemplate,
      PrefetchHooks Function()
    >;
typedef $$PosePhotosTableCreateCompanionBuilder = PosePhotosCompanion Function({
  required String path,
  required bool analyzed,
  Value<String?> maskPath,
  Value<String> joints,
  Value<double> scale,
  Value<double> dx,
  Value<double> dy,
  Value<int> rowid,
});
typedef $$PosePhotosTableUpdateCompanionBuilder = PosePhotosCompanion Function({
  Value<String> path,
  Value<bool> analyzed,
  Value<String?> maskPath,
  Value<String> joints,
  Value<double> scale,
  Value<double> dx,
  Value<double> dy,
  Value<int> rowid,
});

class $$PosePhotosTableFilterComposer
    extends Composer<_$AppDatabase, $PosePhotosTable> {
  $$PosePhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get analyzed => $composableBuilder(
    column: $table.analyzed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get maskPath => $composableBuilder(
    column: $table.maskPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get joints => $composableBuilder(
    column: $table.joints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scale => $composableBuilder(
    column: $table.scale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dx => $composableBuilder(
    column: $table.dx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dy => $composableBuilder(
    column: $table.dy,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PosePhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $PosePhotosTable> {
  $$PosePhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get analyzed => $composableBuilder(
    column: $table.analyzed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get maskPath => $composableBuilder(
    column: $table.maskPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get joints => $composableBuilder(
    column: $table.joints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scale => $composableBuilder(
    column: $table.scale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dx => $composableBuilder(
    column: $table.dx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dy => $composableBuilder(
    column: $table.dy,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PosePhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PosePhotosTable> {
  $$PosePhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<bool> get analyzed =>
      $composableBuilder(column: $table.analyzed, builder: (column) => column);

  GeneratedColumn<String> get maskPath =>
      $composableBuilder(column: $table.maskPath, builder: (column) => column);

  GeneratedColumn<String> get joints =>
      $composableBuilder(column: $table.joints, builder: (column) => column);

  GeneratedColumn<double> get scale =>
      $composableBuilder(column: $table.scale, builder: (column) => column);

  GeneratedColumn<double> get dx =>
      $composableBuilder(column: $table.dx, builder: (column) => column);

  GeneratedColumn<double> get dy =>
      $composableBuilder(column: $table.dy, builder: (column) => column);
}

class $$PosePhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PosePhotosTable,
          PosePhoto,
          $$PosePhotosTableFilterComposer,
          $$PosePhotosTableOrderingComposer,
          $$PosePhotosTableAnnotationComposer,
          $$PosePhotosTableCreateCompanionBuilder,
          $$PosePhotosTableUpdateCompanionBuilder,
          (
            PosePhoto,
            BaseReferences<_$AppDatabase, $PosePhotosTable, PosePhoto>,
          ),
          PosePhoto,
          PrefetchHooks Function()
        > {
  $$PosePhotosTableTableManager(_$AppDatabase db, $PosePhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PosePhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PosePhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PosePhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> path = const Value.absent(),
                Value<bool> analyzed = const Value.absent(),
                Value<String?> maskPath = const Value.absent(),
                Value<String> joints = const Value.absent(),
                Value<double> scale = const Value.absent(),
                Value<double> dx = const Value.absent(),
                Value<double> dy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PosePhotosCompanion(
                path: path,
                analyzed: analyzed,
                maskPath: maskPath,
                joints: joints,
                scale: scale,
                dx: dx,
                dy: dy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String path,
                required bool analyzed,
                Value<String?> maskPath = const Value.absent(),
                Value<String> joints = const Value.absent(),
                Value<double> scale = const Value.absent(),
                Value<double> dx = const Value.absent(),
                Value<double> dy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PosePhotosCompanion.insert(
                path: path,
                analyzed: analyzed,
                maskPath: maskPath,
                joints: joints,
                scale: scale,
                dx: dx,
                dy: dy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PosePhotosTable, PosePhoto>(table),
                  BaseReferences<_$AppDatabase, $PosePhotosTable, PosePhoto>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PosePhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PosePhotosTable,
      PosePhoto,
      $$PosePhotosTableFilterComposer,
      $$PosePhotosTableOrderingComposer,
      $$PosePhotosTableAnnotationComposer,
      $$PosePhotosTableCreateCompanionBuilder,
      $$PosePhotosTableUpdateCompanionBuilder,
      (PosePhoto, BaseReferences<_$AppDatabase, $PosePhotosTable, PosePhoto>),
      PosePhoto,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$OutfitsTableTableManager get outfits =>
      $$OutfitsTableTableManager(_db, _db.outfits);
  $$OutfitItemsTableTableManager get outfitItems =>
      $$OutfitItemsTableTableManager(_db, _db.outfitItems);
  $$PoseTemplatesTableTableManager get poseTemplates =>
      $$PoseTemplatesTableTableManager(_db, _db.poseTemplates);
  $$PosePhotosTableTableManager get posePhotos =>
      $$PosePhotosTableTableManager(_db, _db.posePhotos);
}
