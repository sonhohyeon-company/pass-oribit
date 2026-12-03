// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ExamTypesTable extends ExamTypes
    with TableInfo<$ExamTypesTable, ExamType> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, code, name, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamType> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExamType map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamType(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ExamTypesTable createAlias(String alias) {
    return $ExamTypesTable(attachedDatabase, alias);
  }
}

class ExamType extends DataClass implements Insertable<ExamType> {
  final String id;
  final String code;
  final String name;
  final int sortOrder;
  const ExamType({
    required this.id,
    required this.code,
    required this.name,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ExamTypesCompanion toCompanion(bool nullToAbsent) {
    return ExamTypesCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      sortOrder: Value(sortOrder),
    );
  }

  factory ExamType.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamType(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  ExamType copyWith({String? id, String? code, String? name, int? sortOrder}) =>
      ExamType(
        id: id ?? this.id,
        code: code ?? this.code,
        name: name ?? this.name,
        sortOrder: sortOrder ?? this.sortOrder,
      );
  ExamType copyWithCompanion(ExamTypesCompanion data) {
    return ExamType(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamType(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, code, name, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamType &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder);
}

class ExamTypesCompanion extends UpdateCompanion<ExamType> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const ExamTypesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamTypesCompanion.insert({
    required String id,
    required String code,
    required String name,
    required int sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       name = Value(name),
       sortOrder = Value(sortOrder);
  static Insertable<ExamType> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamTypesCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return ExamTypesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamTypesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamVersionsTable extends ExamVersions
    with TableInfo<$ExamVersionsTable, ExamVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examTypeIdMeta = const VerificationMeta(
    'examTypeId',
  );
  @override
  late final GeneratedColumn<String> examTypeId = GeneratedColumn<String>(
    'exam_type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _validFromYearMeta = const VerificationMeta(
    'validFromYear',
  );
  @override
  late final GeneratedColumn<int> validFromYear = GeneratedColumn<int>(
    'valid_from_year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _validToYearMeta = const VerificationMeta(
    'validToYear',
  );
  @override
  late final GeneratedColumn<int> validToYear = GeneratedColumn<int>(
    'valid_to_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMinutesMeta = const VerificationMeta(
    'totalMinutes',
  );
  @override
  late final GeneratedColumn<int> totalMinutes = GeneratedColumn<int>(
    'total_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _choicesPerQuestionMeta =
      const VerificationMeta('choicesPerQuestion');
  @override
  late final GeneratedColumn<int> choicesPerQuestion = GeneratedColumn<int>(
    'choices_per_question',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _structureJsonMeta = const VerificationMeta(
    'structureJson',
  );
  @override
  late final GeneratedColumn<String> structureJson = GeneratedColumn<String>(
    'structure_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceNoteMeta = const VerificationMeta(
    'sourceNote',
  );
  @override
  late final GeneratedColumn<String> sourceNote = GeneratedColumn<String>(
    'source_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verifiedMeta = const VerificationMeta(
    'verified',
  );
  @override
  late final GeneratedColumn<bool> verified = GeneratedColumn<bool>(
    'verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("verified" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    examTypeId,
    code,
    validFromYear,
    validToYear,
    totalMinutes,
    choicesPerQuestion,
    structureJson,
    sourceUrl,
    sourceNote,
    verified,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamVersion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('exam_type_id')) {
      context.handle(
        _examTypeIdMeta,
        examTypeId.isAcceptableOrUnknown(
          data['exam_type_id']!,
          _examTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_examTypeIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('valid_from_year')) {
      context.handle(
        _validFromYearMeta,
        validFromYear.isAcceptableOrUnknown(
          data['valid_from_year']!,
          _validFromYearMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_validFromYearMeta);
    }
    if (data.containsKey('valid_to_year')) {
      context.handle(
        _validToYearMeta,
        validToYear.isAcceptableOrUnknown(
          data['valid_to_year']!,
          _validToYearMeta,
        ),
      );
    }
    if (data.containsKey('total_minutes')) {
      context.handle(
        _totalMinutesMeta,
        totalMinutes.isAcceptableOrUnknown(
          data['total_minutes']!,
          _totalMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalMinutesMeta);
    }
    if (data.containsKey('choices_per_question')) {
      context.handle(
        _choicesPerQuestionMeta,
        choicesPerQuestion.isAcceptableOrUnknown(
          data['choices_per_question']!,
          _choicesPerQuestionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_choicesPerQuestionMeta);
    }
    if (data.containsKey('structure_json')) {
      context.handle(
        _structureJsonMeta,
        structureJson.isAcceptableOrUnknown(
          data['structure_json']!,
          _structureJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_structureJsonMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('source_note')) {
      context.handle(
        _sourceNoteMeta,
        sourceNote.isAcceptableOrUnknown(data['source_note']!, _sourceNoteMeta),
      );
    }
    if (data.containsKey('verified')) {
      context.handle(
        _verifiedMeta,
        verified.isAcceptableOrUnknown(data['verified']!, _verifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_verifiedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExamVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamVersion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      examTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_type_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      validFromYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valid_from_year'],
      )!,
      validToYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valid_to_year'],
      ),
      totalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_minutes'],
      )!,
      choicesPerQuestion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}choices_per_question'],
      )!,
      structureJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}structure_json'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      sourceNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_note'],
      ),
      verified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}verified'],
      )!,
    );
  }

  @override
  $ExamVersionsTable createAlias(String alias) {
    return $ExamVersionsTable(attachedDatabase, alias);
  }
}

class ExamVersion extends DataClass implements Insertable<ExamVersion> {
  final String id;
  final String examTypeId;
  final String code;
  final int validFromYear;
  final int? validToYear;
  final int totalMinutes;
  final int choicesPerQuestion;

  /// `[{subject_code, subject_name, question_count, kind}]`
  final String structureJson;
  final String? sourceUrl;
  final String? sourceNote;
  final bool verified;
  const ExamVersion({
    required this.id,
    required this.examTypeId,
    required this.code,
    required this.validFromYear,
    this.validToYear,
    required this.totalMinutes,
    required this.choicesPerQuestion,
    required this.structureJson,
    this.sourceUrl,
    this.sourceNote,
    required this.verified,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['exam_type_id'] = Variable<String>(examTypeId);
    map['code'] = Variable<String>(code);
    map['valid_from_year'] = Variable<int>(validFromYear);
    if (!nullToAbsent || validToYear != null) {
      map['valid_to_year'] = Variable<int>(validToYear);
    }
    map['total_minutes'] = Variable<int>(totalMinutes);
    map['choices_per_question'] = Variable<int>(choicesPerQuestion);
    map['structure_json'] = Variable<String>(structureJson);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || sourceNote != null) {
      map['source_note'] = Variable<String>(sourceNote);
    }
    map['verified'] = Variable<bool>(verified);
    return map;
  }

  ExamVersionsCompanion toCompanion(bool nullToAbsent) {
    return ExamVersionsCompanion(
      id: Value(id),
      examTypeId: Value(examTypeId),
      code: Value(code),
      validFromYear: Value(validFromYear),
      validToYear: validToYear == null && nullToAbsent
          ? const Value.absent()
          : Value(validToYear),
      totalMinutes: Value(totalMinutes),
      choicesPerQuestion: Value(choicesPerQuestion),
      structureJson: Value(structureJson),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      sourceNote: sourceNote == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceNote),
      verified: Value(verified),
    );
  }

  factory ExamVersion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamVersion(
      id: serializer.fromJson<String>(json['id']),
      examTypeId: serializer.fromJson<String>(json['examTypeId']),
      code: serializer.fromJson<String>(json['code']),
      validFromYear: serializer.fromJson<int>(json['validFromYear']),
      validToYear: serializer.fromJson<int?>(json['validToYear']),
      totalMinutes: serializer.fromJson<int>(json['totalMinutes']),
      choicesPerQuestion: serializer.fromJson<int>(json['choicesPerQuestion']),
      structureJson: serializer.fromJson<String>(json['structureJson']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      sourceNote: serializer.fromJson<String?>(json['sourceNote']),
      verified: serializer.fromJson<bool>(json['verified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'examTypeId': serializer.toJson<String>(examTypeId),
      'code': serializer.toJson<String>(code),
      'validFromYear': serializer.toJson<int>(validFromYear),
      'validToYear': serializer.toJson<int?>(validToYear),
      'totalMinutes': serializer.toJson<int>(totalMinutes),
      'choicesPerQuestion': serializer.toJson<int>(choicesPerQuestion),
      'structureJson': serializer.toJson<String>(structureJson),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'sourceNote': serializer.toJson<String?>(sourceNote),
      'verified': serializer.toJson<bool>(verified),
    };
  }

  ExamVersion copyWith({
    String? id,
    String? examTypeId,
    String? code,
    int? validFromYear,
    Value<int?> validToYear = const Value.absent(),
    int? totalMinutes,
    int? choicesPerQuestion,
    String? structureJson,
    Value<String?> sourceUrl = const Value.absent(),
    Value<String?> sourceNote = const Value.absent(),
    bool? verified,
  }) => ExamVersion(
    id: id ?? this.id,
    examTypeId: examTypeId ?? this.examTypeId,
    code: code ?? this.code,
    validFromYear: validFromYear ?? this.validFromYear,
    validToYear: validToYear.present ? validToYear.value : this.validToYear,
    totalMinutes: totalMinutes ?? this.totalMinutes,
    choicesPerQuestion: choicesPerQuestion ?? this.choicesPerQuestion,
    structureJson: structureJson ?? this.structureJson,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    sourceNote: sourceNote.present ? sourceNote.value : this.sourceNote,
    verified: verified ?? this.verified,
  );
  ExamVersion copyWithCompanion(ExamVersionsCompanion data) {
    return ExamVersion(
      id: data.id.present ? data.id.value : this.id,
      examTypeId: data.examTypeId.present
          ? data.examTypeId.value
          : this.examTypeId,
      code: data.code.present ? data.code.value : this.code,
      validFromYear: data.validFromYear.present
          ? data.validFromYear.value
          : this.validFromYear,
      validToYear: data.validToYear.present
          ? data.validToYear.value
          : this.validToYear,
      totalMinutes: data.totalMinutes.present
          ? data.totalMinutes.value
          : this.totalMinutes,
      choicesPerQuestion: data.choicesPerQuestion.present
          ? data.choicesPerQuestion.value
          : this.choicesPerQuestion,
      structureJson: data.structureJson.present
          ? data.structureJson.value
          : this.structureJson,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      sourceNote: data.sourceNote.present
          ? data.sourceNote.value
          : this.sourceNote,
      verified: data.verified.present ? data.verified.value : this.verified,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamVersion(')
          ..write('id: $id, ')
          ..write('examTypeId: $examTypeId, ')
          ..write('code: $code, ')
          ..write('validFromYear: $validFromYear, ')
          ..write('validToYear: $validToYear, ')
          ..write('totalMinutes: $totalMinutes, ')
          ..write('choicesPerQuestion: $choicesPerQuestion, ')
          ..write('structureJson: $structureJson, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceNote: $sourceNote, ')
          ..write('verified: $verified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    examTypeId,
    code,
    validFromYear,
    validToYear,
    totalMinutes,
    choicesPerQuestion,
    structureJson,
    sourceUrl,
    sourceNote,
    verified,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamVersion &&
          other.id == this.id &&
          other.examTypeId == this.examTypeId &&
          other.code == this.code &&
          other.validFromYear == this.validFromYear &&
          other.validToYear == this.validToYear &&
          other.totalMinutes == this.totalMinutes &&
          other.choicesPerQuestion == this.choicesPerQuestion &&
          other.structureJson == this.structureJson &&
          other.sourceUrl == this.sourceUrl &&
          other.sourceNote == this.sourceNote &&
          other.verified == this.verified);
}

class ExamVersionsCompanion extends UpdateCompanion<ExamVersion> {
  final Value<String> id;
  final Value<String> examTypeId;
  final Value<String> code;
  final Value<int> validFromYear;
  final Value<int?> validToYear;
  final Value<int> totalMinutes;
  final Value<int> choicesPerQuestion;
  final Value<String> structureJson;
  final Value<String?> sourceUrl;
  final Value<String?> sourceNote;
  final Value<bool> verified;
  final Value<int> rowid;
  const ExamVersionsCompanion({
    this.id = const Value.absent(),
    this.examTypeId = const Value.absent(),
    this.code = const Value.absent(),
    this.validFromYear = const Value.absent(),
    this.validToYear = const Value.absent(),
    this.totalMinutes = const Value.absent(),
    this.choicesPerQuestion = const Value.absent(),
    this.structureJson = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.sourceNote = const Value.absent(),
    this.verified = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamVersionsCompanion.insert({
    required String id,
    required String examTypeId,
    required String code,
    required int validFromYear,
    this.validToYear = const Value.absent(),
    required int totalMinutes,
    required int choicesPerQuestion,
    required String structureJson,
    this.sourceUrl = const Value.absent(),
    this.sourceNote = const Value.absent(),
    required bool verified,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       examTypeId = Value(examTypeId),
       code = Value(code),
       validFromYear = Value(validFromYear),
       totalMinutes = Value(totalMinutes),
       choicesPerQuestion = Value(choicesPerQuestion),
       structureJson = Value(structureJson),
       verified = Value(verified);
  static Insertable<ExamVersion> custom({
    Expression<String>? id,
    Expression<String>? examTypeId,
    Expression<String>? code,
    Expression<int>? validFromYear,
    Expression<int>? validToYear,
    Expression<int>? totalMinutes,
    Expression<int>? choicesPerQuestion,
    Expression<String>? structureJson,
    Expression<String>? sourceUrl,
    Expression<String>? sourceNote,
    Expression<bool>? verified,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examTypeId != null) 'exam_type_id': examTypeId,
      if (code != null) 'code': code,
      if (validFromYear != null) 'valid_from_year': validFromYear,
      if (validToYear != null) 'valid_to_year': validToYear,
      if (totalMinutes != null) 'total_minutes': totalMinutes,
      if (choicesPerQuestion != null)
        'choices_per_question': choicesPerQuestion,
      if (structureJson != null) 'structure_json': structureJson,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (sourceNote != null) 'source_note': sourceNote,
      if (verified != null) 'verified': verified,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamVersionsCompanion copyWith({
    Value<String>? id,
    Value<String>? examTypeId,
    Value<String>? code,
    Value<int>? validFromYear,
    Value<int?>? validToYear,
    Value<int>? totalMinutes,
    Value<int>? choicesPerQuestion,
    Value<String>? structureJson,
    Value<String?>? sourceUrl,
    Value<String?>? sourceNote,
    Value<bool>? verified,
    Value<int>? rowid,
  }) {
    return ExamVersionsCompanion(
      id: id ?? this.id,
      examTypeId: examTypeId ?? this.examTypeId,
      code: code ?? this.code,
      validFromYear: validFromYear ?? this.validFromYear,
      validToYear: validToYear ?? this.validToYear,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      choicesPerQuestion: choicesPerQuestion ?? this.choicesPerQuestion,
      structureJson: structureJson ?? this.structureJson,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceNote: sourceNote ?? this.sourceNote,
      verified: verified ?? this.verified,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (examTypeId.present) {
      map['exam_type_id'] = Variable<String>(examTypeId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (validFromYear.present) {
      map['valid_from_year'] = Variable<int>(validFromYear.value);
    }
    if (validToYear.present) {
      map['valid_to_year'] = Variable<int>(validToYear.value);
    }
    if (totalMinutes.present) {
      map['total_minutes'] = Variable<int>(totalMinutes.value);
    }
    if (choicesPerQuestion.present) {
      map['choices_per_question'] = Variable<int>(choicesPerQuestion.value);
    }
    if (structureJson.present) {
      map['structure_json'] = Variable<String>(structureJson.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (sourceNote.present) {
      map['source_note'] = Variable<String>(sourceNote.value);
    }
    if (verified.present) {
      map['verified'] = Variable<bool>(verified.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamVersionsCompanion(')
          ..write('id: $id, ')
          ..write('examTypeId: $examTypeId, ')
          ..write('code: $code, ')
          ..write('validFromYear: $validFromYear, ')
          ..write('validToYear: $validToYear, ')
          ..write('totalMinutes: $totalMinutes, ')
          ..write('choicesPerQuestion: $choicesPerQuestion, ')
          ..write('structureJson: $structureJson, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceNote: $sourceNote, ')
          ..write('verified: $verified, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamSessionsTable extends ExamSessions
    with TableInfo<$ExamSessionsTable, ExamSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examTypeIdMeta = const VerificationMeta(
    'examTypeId',
  );
  @override
  late final GeneratedColumn<String> examTypeId = GeneratedColumn<String>(
    'exam_type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writtenExamDateMeta = const VerificationMeta(
    'writtenExamDate',
  );
  @override
  late final GeneratedColumn<String> writtenExamDate = GeneratedColumn<String>(
    'written_exam_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateStatusMeta = const VerificationMeta(
    'dateStatus',
  );
  @override
  late final GeneratedColumn<String> dateStatus = GeneratedColumn<String>(
    'date_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    examTypeId,
    year,
    name,
    writtenExamDate,
    dateStatus,
    sourceUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('exam_type_id')) {
      context.handle(
        _examTypeIdMeta,
        examTypeId.isAcceptableOrUnknown(
          data['exam_type_id']!,
          _examTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_examTypeIdMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('written_exam_date')) {
      context.handle(
        _writtenExamDateMeta,
        writtenExamDate.isAcceptableOrUnknown(
          data['written_exam_date']!,
          _writtenExamDateMeta,
        ),
      );
    }
    if (data.containsKey('date_status')) {
      context.handle(
        _dateStatusMeta,
        dateStatus.isAcceptableOrUnknown(data['date_status']!, _dateStatusMeta),
      );
    } else if (isInserting) {
      context.missing(_dateStatusMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExamSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      examTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_type_id'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      writtenExamDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}written_exam_date'],
      ),
      dateStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_status'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
    );
  }

  @override
  $ExamSessionsTable createAlias(String alias) {
    return $ExamSessionsTable(attachedDatabase, alias);
  }
}

class ExamSession extends DataClass implements Insertable<ExamSession> {
  final String id;
  final String examTypeId;
  final int year;
  final String name;

  /// `YYYY-MM-DD`
  final String? writtenExamDate;
  final String dateStatus;
  final String? sourceUrl;
  const ExamSession({
    required this.id,
    required this.examTypeId,
    required this.year,
    required this.name,
    this.writtenExamDate,
    required this.dateStatus,
    this.sourceUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['exam_type_id'] = Variable<String>(examTypeId);
    map['year'] = Variable<int>(year);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || writtenExamDate != null) {
      map['written_exam_date'] = Variable<String>(writtenExamDate);
    }
    map['date_status'] = Variable<String>(dateStatus);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    return map;
  }

  ExamSessionsCompanion toCompanion(bool nullToAbsent) {
    return ExamSessionsCompanion(
      id: Value(id),
      examTypeId: Value(examTypeId),
      year: Value(year),
      name: Value(name),
      writtenExamDate: writtenExamDate == null && nullToAbsent
          ? const Value.absent()
          : Value(writtenExamDate),
      dateStatus: Value(dateStatus),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
    );
  }

  factory ExamSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamSession(
      id: serializer.fromJson<String>(json['id']),
      examTypeId: serializer.fromJson<String>(json['examTypeId']),
      year: serializer.fromJson<int>(json['year']),
      name: serializer.fromJson<String>(json['name']),
      writtenExamDate: serializer.fromJson<String?>(json['writtenExamDate']),
      dateStatus: serializer.fromJson<String>(json['dateStatus']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'examTypeId': serializer.toJson<String>(examTypeId),
      'year': serializer.toJson<int>(year),
      'name': serializer.toJson<String>(name),
      'writtenExamDate': serializer.toJson<String?>(writtenExamDate),
      'dateStatus': serializer.toJson<String>(dateStatus),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
    };
  }

  ExamSession copyWith({
    String? id,
    String? examTypeId,
    int? year,
    String? name,
    Value<String?> writtenExamDate = const Value.absent(),
    String? dateStatus,
    Value<String?> sourceUrl = const Value.absent(),
  }) => ExamSession(
    id: id ?? this.id,
    examTypeId: examTypeId ?? this.examTypeId,
    year: year ?? this.year,
    name: name ?? this.name,
    writtenExamDate: writtenExamDate.present
        ? writtenExamDate.value
        : this.writtenExamDate,
    dateStatus: dateStatus ?? this.dateStatus,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
  );
  ExamSession copyWithCompanion(ExamSessionsCompanion data) {
    return ExamSession(
      id: data.id.present ? data.id.value : this.id,
      examTypeId: data.examTypeId.present
          ? data.examTypeId.value
          : this.examTypeId,
      year: data.year.present ? data.year.value : this.year,
      name: data.name.present ? data.name.value : this.name,
      writtenExamDate: data.writtenExamDate.present
          ? data.writtenExamDate.value
          : this.writtenExamDate,
      dateStatus: data.dateStatus.present
          ? data.dateStatus.value
          : this.dateStatus,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamSession(')
          ..write('id: $id, ')
          ..write('examTypeId: $examTypeId, ')
          ..write('year: $year, ')
          ..write('name: $name, ')
          ..write('writtenExamDate: $writtenExamDate, ')
          ..write('dateStatus: $dateStatus, ')
          ..write('sourceUrl: $sourceUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    examTypeId,
    year,
    name,
    writtenExamDate,
    dateStatus,
    sourceUrl,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamSession &&
          other.id == this.id &&
          other.examTypeId == this.examTypeId &&
          other.year == this.year &&
          other.name == this.name &&
          other.writtenExamDate == this.writtenExamDate &&
          other.dateStatus == this.dateStatus &&
          other.sourceUrl == this.sourceUrl);
}

class ExamSessionsCompanion extends UpdateCompanion<ExamSession> {
  final Value<String> id;
  final Value<String> examTypeId;
  final Value<int> year;
  final Value<String> name;
  final Value<String?> writtenExamDate;
  final Value<String> dateStatus;
  final Value<String?> sourceUrl;
  final Value<int> rowid;
  const ExamSessionsCompanion({
    this.id = const Value.absent(),
    this.examTypeId = const Value.absent(),
    this.year = const Value.absent(),
    this.name = const Value.absent(),
    this.writtenExamDate = const Value.absent(),
    this.dateStatus = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamSessionsCompanion.insert({
    required String id,
    required String examTypeId,
    required int year,
    required String name,
    this.writtenExamDate = const Value.absent(),
    required String dateStatus,
    this.sourceUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       examTypeId = Value(examTypeId),
       year = Value(year),
       name = Value(name),
       dateStatus = Value(dateStatus);
  static Insertable<ExamSession> custom({
    Expression<String>? id,
    Expression<String>? examTypeId,
    Expression<int>? year,
    Expression<String>? name,
    Expression<String>? writtenExamDate,
    Expression<String>? dateStatus,
    Expression<String>? sourceUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examTypeId != null) 'exam_type_id': examTypeId,
      if (year != null) 'year': year,
      if (name != null) 'name': name,
      if (writtenExamDate != null) 'written_exam_date': writtenExamDate,
      if (dateStatus != null) 'date_status': dateStatus,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? examTypeId,
    Value<int>? year,
    Value<String>? name,
    Value<String?>? writtenExamDate,
    Value<String>? dateStatus,
    Value<String?>? sourceUrl,
    Value<int>? rowid,
  }) {
    return ExamSessionsCompanion(
      id: id ?? this.id,
      examTypeId: examTypeId ?? this.examTypeId,
      year: year ?? this.year,
      name: name ?? this.name,
      writtenExamDate: writtenExamDate ?? this.writtenExamDate,
      dateStatus: dateStatus ?? this.dateStatus,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (examTypeId.present) {
      map['exam_type_id'] = Variable<String>(examTypeId.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (writtenExamDate.present) {
      map['written_exam_date'] = Variable<String>(writtenExamDate.value);
    }
    if (dateStatus.present) {
      map['date_status'] = Variable<String>(dateStatus.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamSessionsCompanion(')
          ..write('id: $id, ')
          ..write('examTypeId: $examTypeId, ')
          ..write('year: $year, ')
          ..write('name: $name, ')
          ..write('writtenExamDate: $writtenExamDate, ')
          ..write('dateStatus: $dateStatus, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubjectsTable extends Subjects with TableInfo<$SubjectsTable, Subject> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, code, name, sortOrder, isActive];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subjects';
  @override
  VerificationContext validateIntegrity(
    Insertable<Subject> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    } else if (isInserting) {
      context.missing(_isActiveMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Subject map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Subject(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $SubjectsTable createAlias(String alias) {
    return $SubjectsTable(attachedDatabase, alias);
  }
}

class Subject extends DataClass implements Insertable<Subject> {
  final String id;
  final String code;
  final String name;
  final int sortOrder;
  final bool isActive;
  const Subject({
    required this.id,
    required this.code,
    required this.name,
    required this.sortOrder,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  SubjectsCompanion toCompanion(bool nullToAbsent) {
    return SubjectsCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      sortOrder: Value(sortOrder),
      isActive: Value(isActive),
    );
  }

  factory Subject.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Subject(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  Subject copyWith({
    String? id,
    String? code,
    String? name,
    int? sortOrder,
    bool? isActive,
  }) => Subject(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    isActive: isActive ?? this.isActive,
  );
  Subject copyWithCompanion(SubjectsCompanion data) {
    return Subject(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Subject(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, code, name, sortOrder, isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Subject &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.isActive == this.isActive);
}

class SubjectsCompanion extends UpdateCompanion<Subject> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<bool> isActive;
  final Value<int> rowid;
  const SubjectsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubjectsCompanion.insert({
    required String id,
    required String code,
    required String name,
    required int sortOrder,
    required bool isActive,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       name = Value(name),
       sortOrder = Value(sortOrder),
       isActive = Value(isActive);
  static Insertable<Subject> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return SubjectsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubjectsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChaptersTable extends Chapters with TableInfo<$ChaptersTable, Chapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
    'subject_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, subjectId, code, name, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<Chapter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Chapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Chapter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ChaptersTable createAlias(String alias) {
    return $ChaptersTable(attachedDatabase, alias);
  }
}

class Chapter extends DataClass implements Insertable<Chapter> {
  final String id;
  final String subjectId;
  final String code;
  final String name;
  final int sortOrder;
  const Chapter({
    required this.id,
    required this.subjectId,
    required this.code,
    required this.name,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['subject_id'] = Variable<String>(subjectId);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ChaptersCompanion toCompanion(bool nullToAbsent) {
    return ChaptersCompanion(
      id: Value(id),
      subjectId: Value(subjectId),
      code: Value(code),
      name: Value(name),
      sortOrder: Value(sortOrder),
    );
  }

  factory Chapter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Chapter(
      id: serializer.fromJson<String>(json['id']),
      subjectId: serializer.fromJson<String>(json['subjectId']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subjectId': serializer.toJson<String>(subjectId),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Chapter copyWith({
    String? id,
    String? subjectId,
    String? code,
    String? name,
    int? sortOrder,
  }) => Chapter(
    id: id ?? this.id,
    subjectId: subjectId ?? this.subjectId,
    code: code ?? this.code,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Chapter copyWithCompanion(ChaptersCompanion data) {
    return Chapter(
      id: data.id.present ? data.id.value : this.id,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Chapter(')
          ..write('id: $id, ')
          ..write('subjectId: $subjectId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, subjectId, code, name, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Chapter &&
          other.id == this.id &&
          other.subjectId == this.subjectId &&
          other.code == this.code &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder);
}

class ChaptersCompanion extends UpdateCompanion<Chapter> {
  final Value<String> id;
  final Value<String> subjectId;
  final Value<String> code;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const ChaptersCompanion({
    this.id = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChaptersCompanion.insert({
    required String id,
    required String subjectId,
    required String code,
    required String name,
    required int sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subjectId = Value(subjectId),
       code = Value(code),
       name = Value(name),
       sortOrder = Value(sortOrder);
  static Insertable<Chapter> custom({
    Expression<String>? id,
    Expression<String>? subjectId,
    Expression<String>? code,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subjectId != null) 'subject_id': subjectId,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChaptersCompanion copyWith({
    Value<String>? id,
    Value<String>? subjectId,
    Value<String>? code,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return ChaptersCompanion(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      code: code ?? this.code,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersCompanion(')
          ..write('id: $id, ')
          ..write('subjectId: $subjectId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SourcesTable extends Sources with TableInfo<$SourcesTable, Source> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationMeta = const VerificationMeta(
    'organization',
  );
  @override
  late final GeneratedColumn<String> organization = GeneratedColumn<String>(
    'organization',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _licenseMeta = const VerificationMeta(
    'license',
  );
  @override
  late final GeneratedColumn<String> license = GeneratedColumn<String>(
    'license',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSampleMeta = const VerificationMeta(
    'isSample',
  );
  @override
  late final GeneratedColumn<bool> isSample = GeneratedColumn<bool>(
    'is_sample',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_sample" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    sourceType,
    title,
    organization,
    year,
    license,
    sourceUrl,
    isSample,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<Source> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('organization')) {
      context.handle(
        _organizationMeta,
        organization.isAcceptableOrUnknown(
          data['organization']!,
          _organizationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('license')) {
      context.handle(
        _licenseMeta,
        license.isAcceptableOrUnknown(data['license']!, _licenseMeta),
      );
    } else if (isInserting) {
      context.missing(_licenseMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('is_sample')) {
      context.handle(
        _isSampleMeta,
        isSample.isAcceptableOrUnknown(data['is_sample']!, _isSampleMeta),
      );
    } else if (isInserting) {
      context.missing(_isSampleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Source map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Source(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      organization: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organization'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      license: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      isSample: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_sample'],
      )!,
    );
  }

  @override
  $SourcesTable createAlias(String alias) {
    return $SourcesTable(attachedDatabase, alias);
  }
}

class Source extends DataClass implements Insertable<Source> {
  final String id;
  final String code;

  /// `official_exam` | `mock_composed` | `sample`
  final String sourceType;
  final String title;
  final String organization;
  final int year;
  final String license;
  final String? sourceUrl;
  final bool isSample;
  const Source({
    required this.id,
    required this.code,
    required this.sourceType,
    required this.title,
    required this.organization,
    required this.year,
    required this.license,
    this.sourceUrl,
    required this.isSample,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['source_type'] = Variable<String>(sourceType);
    map['title'] = Variable<String>(title);
    map['organization'] = Variable<String>(organization);
    map['year'] = Variable<int>(year);
    map['license'] = Variable<String>(license);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    map['is_sample'] = Variable<bool>(isSample);
    return map;
  }

  SourcesCompanion toCompanion(bool nullToAbsent) {
    return SourcesCompanion(
      id: Value(id),
      code: Value(code),
      sourceType: Value(sourceType),
      title: Value(title),
      organization: Value(organization),
      year: Value(year),
      license: Value(license),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      isSample: Value(isSample),
    );
  }

  factory Source.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Source(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      title: serializer.fromJson<String>(json['title']),
      organization: serializer.fromJson<String>(json['organization']),
      year: serializer.fromJson<int>(json['year']),
      license: serializer.fromJson<String>(json['license']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      isSample: serializer.fromJson<bool>(json['isSample']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'sourceType': serializer.toJson<String>(sourceType),
      'title': serializer.toJson<String>(title),
      'organization': serializer.toJson<String>(organization),
      'year': serializer.toJson<int>(year),
      'license': serializer.toJson<String>(license),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'isSample': serializer.toJson<bool>(isSample),
    };
  }

  Source copyWith({
    String? id,
    String? code,
    String? sourceType,
    String? title,
    String? organization,
    int? year,
    String? license,
    Value<String?> sourceUrl = const Value.absent(),
    bool? isSample,
  }) => Source(
    id: id ?? this.id,
    code: code ?? this.code,
    sourceType: sourceType ?? this.sourceType,
    title: title ?? this.title,
    organization: organization ?? this.organization,
    year: year ?? this.year,
    license: license ?? this.license,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    isSample: isSample ?? this.isSample,
  );
  Source copyWithCompanion(SourcesCompanion data) {
    return Source(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      title: data.title.present ? data.title.value : this.title,
      organization: data.organization.present
          ? data.organization.value
          : this.organization,
      year: data.year.present ? data.year.value : this.year,
      license: data.license.present ? data.license.value : this.license,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      isSample: data.isSample.present ? data.isSample.value : this.isSample,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Source(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('sourceType: $sourceType, ')
          ..write('title: $title, ')
          ..write('organization: $organization, ')
          ..write('year: $year, ')
          ..write('license: $license, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('isSample: $isSample')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    sourceType,
    title,
    organization,
    year,
    license,
    sourceUrl,
    isSample,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Source &&
          other.id == this.id &&
          other.code == this.code &&
          other.sourceType == this.sourceType &&
          other.title == this.title &&
          other.organization == this.organization &&
          other.year == this.year &&
          other.license == this.license &&
          other.sourceUrl == this.sourceUrl &&
          other.isSample == this.isSample);
}

class SourcesCompanion extends UpdateCompanion<Source> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> sourceType;
  final Value<String> title;
  final Value<String> organization;
  final Value<int> year;
  final Value<String> license;
  final Value<String?> sourceUrl;
  final Value<bool> isSample;
  final Value<int> rowid;
  const SourcesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.title = const Value.absent(),
    this.organization = const Value.absent(),
    this.year = const Value.absent(),
    this.license = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.isSample = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourcesCompanion.insert({
    required String id,
    required String code,
    required String sourceType,
    required String title,
    required String organization,
    required int year,
    required String license,
    this.sourceUrl = const Value.absent(),
    required bool isSample,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       sourceType = Value(sourceType),
       title = Value(title),
       organization = Value(organization),
       year = Value(year),
       license = Value(license),
       isSample = Value(isSample);
  static Insertable<Source> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? sourceType,
    Expression<String>? title,
    Expression<String>? organization,
    Expression<int>? year,
    Expression<String>? license,
    Expression<String>? sourceUrl,
    Expression<bool>? isSample,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (sourceType != null) 'source_type': sourceType,
      if (title != null) 'title': title,
      if (organization != null) 'organization': organization,
      if (year != null) 'year': year,
      if (license != null) 'license': license,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (isSample != null) 'is_sample': isSample,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourcesCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? sourceType,
    Value<String>? title,
    Value<String>? organization,
    Value<int>? year,
    Value<String>? license,
    Value<String?>? sourceUrl,
    Value<bool>? isSample,
    Value<int>? rowid,
  }) {
    return SourcesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      sourceType: sourceType ?? this.sourceType,
      title: title ?? this.title,
      organization: organization ?? this.organization,
      year: year ?? this.year,
      license: license ?? this.license,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      isSample: isSample ?? this.isSample,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (organization.present) {
      map['organization'] = Variable<String>(organization.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (license.present) {
      map['license'] = Variable<String>(license.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (isSample.present) {
      map['is_sample'] = Variable<bool>(isSample.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourcesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('sourceType: $sourceType, ')
          ..write('title: $title, ')
          ..write('organization: $organization, ')
          ..write('year: $year, ')
          ..write('license: $license, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('isSample: $isSample, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestionsTable extends Questions
    with TableInfo<$QuestionsTable, Question> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
    'subject_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stemMeta = const VerificationMeta('stem');
  @override
  late final GeneratedColumn<String> stem = GeneratedColumn<String>(
    'stem',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerIdxMeta = const VerificationMeta(
    'answerIdx',
  );
  @override
  late final GeneratedColumn<int> answerIdx = GeneratedColumn<int>(
    'answer_idx',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _choiceCountMeta = const VerificationMeta(
    'choiceCount',
  );
  @override
  late final GeneratedColumn<int> choiceCount = GeneratedColumn<int>(
    'choice_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSampleMeta = const VerificationMeta(
    'isSample',
  );
  @override
  late final GeneratedColumn<bool> isSample = GeneratedColumn<bool>(
    'is_sample',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_sample" IN (0, 1))',
    ),
  );
  static const VerificationMeta _lawBasisDateMeta = const VerificationMeta(
    'lawBasisDate',
  );
  @override
  late final GeneratedColumn<String> lawBasisDate = GeneratedColumn<String>(
    'law_basis_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lawReviewStatusMeta = const VerificationMeta(
    'lawReviewStatus',
  );
  @override
  late final GeneratedColumn<String> lawReviewStatus = GeneratedColumn<String>(
    'law_review_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    subjectId,
    chapterId,
    year,
    number,
    stem,
    answerIdx,
    choiceCount,
    isSample,
    lawBasisDate,
    lawReviewStatus,
    contentHash,
    version,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Question> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('stem')) {
      context.handle(
        _stemMeta,
        stem.isAcceptableOrUnknown(data['stem']!, _stemMeta),
      );
    } else if (isInserting) {
      context.missing(_stemMeta);
    }
    if (data.containsKey('answer_idx')) {
      context.handle(
        _answerIdxMeta,
        answerIdx.isAcceptableOrUnknown(data['answer_idx']!, _answerIdxMeta),
      );
    } else if (isInserting) {
      context.missing(_answerIdxMeta);
    }
    if (data.containsKey('choice_count')) {
      context.handle(
        _choiceCountMeta,
        choiceCount.isAcceptableOrUnknown(
          data['choice_count']!,
          _choiceCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_choiceCountMeta);
    }
    if (data.containsKey('is_sample')) {
      context.handle(
        _isSampleMeta,
        isSample.isAcceptableOrUnknown(data['is_sample']!, _isSampleMeta),
      );
    } else if (isInserting) {
      context.missing(_isSampleMeta);
    }
    if (data.containsKey('law_basis_date')) {
      context.handle(
        _lawBasisDateMeta,
        lawBasisDate.isAcceptableOrUnknown(
          data['law_basis_date']!,
          _lawBasisDateMeta,
        ),
      );
    }
    if (data.containsKey('law_review_status')) {
      context.handle(
        _lawReviewStatusMeta,
        lawReviewStatus.isAcceptableOrUnknown(
          data['law_review_status']!,
          _lawReviewStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lawReviewStatusMeta);
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentHashMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Question map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Question(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      stem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stem'],
      )!,
      answerIdx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answer_idx'],
      )!,
      choiceCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}choice_count'],
      )!,
      isSample: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_sample'],
      )!,
      lawBasisDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}law_basis_date'],
      ),
      lawReviewStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}law_review_status'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $QuestionsTable createAlias(String alias) {
    return $QuestionsTable(attachedDatabase, alias);
  }
}

class Question extends DataClass implements Insertable<Question> {
  final String id;
  final String sourceId;
  final String subjectId;
  final String? chapterId;
  final int year;
  final int number;
  final String stem;

  /// 정답 선지 번호(1부터).
  final int answerIdx;
  final int choiceCount;

  /// 실제 기출이 아닌 테스트용 샘플 문항.
  final bool isSample;

  /// 출제 당시 법령 기준일 `YYYY-MM-DD`.
  final String? lawBasisDate;
  final String lawReviewStatus;
  final String contentHash;
  final int version;

  /// 새 번들에서 빠진 문항은 지우지 않고 비활성화한다(풀이 기록 보존).
  final bool isActive;
  const Question({
    required this.id,
    required this.sourceId,
    required this.subjectId,
    this.chapterId,
    required this.year,
    required this.number,
    required this.stem,
    required this.answerIdx,
    required this.choiceCount,
    required this.isSample,
    this.lawBasisDate,
    required this.lawReviewStatus,
    required this.contentHash,
    required this.version,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source_id'] = Variable<String>(sourceId);
    map['subject_id'] = Variable<String>(subjectId);
    if (!nullToAbsent || chapterId != null) {
      map['chapter_id'] = Variable<String>(chapterId);
    }
    map['year'] = Variable<int>(year);
    map['number'] = Variable<int>(number);
    map['stem'] = Variable<String>(stem);
    map['answer_idx'] = Variable<int>(answerIdx);
    map['choice_count'] = Variable<int>(choiceCount);
    map['is_sample'] = Variable<bool>(isSample);
    if (!nullToAbsent || lawBasisDate != null) {
      map['law_basis_date'] = Variable<String>(lawBasisDate);
    }
    map['law_review_status'] = Variable<String>(lawReviewStatus);
    map['content_hash'] = Variable<String>(contentHash);
    map['version'] = Variable<int>(version);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  QuestionsCompanion toCompanion(bool nullToAbsent) {
    return QuestionsCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      subjectId: Value(subjectId),
      chapterId: chapterId == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterId),
      year: Value(year),
      number: Value(number),
      stem: Value(stem),
      answerIdx: Value(answerIdx),
      choiceCount: Value(choiceCount),
      isSample: Value(isSample),
      lawBasisDate: lawBasisDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lawBasisDate),
      lawReviewStatus: Value(lawReviewStatus),
      contentHash: Value(contentHash),
      version: Value(version),
      isActive: Value(isActive),
    );
  }

  factory Question.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Question(
      id: serializer.fromJson<String>(json['id']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      subjectId: serializer.fromJson<String>(json['subjectId']),
      chapterId: serializer.fromJson<String?>(json['chapterId']),
      year: serializer.fromJson<int>(json['year']),
      number: serializer.fromJson<int>(json['number']),
      stem: serializer.fromJson<String>(json['stem']),
      answerIdx: serializer.fromJson<int>(json['answerIdx']),
      choiceCount: serializer.fromJson<int>(json['choiceCount']),
      isSample: serializer.fromJson<bool>(json['isSample']),
      lawBasisDate: serializer.fromJson<String?>(json['lawBasisDate']),
      lawReviewStatus: serializer.fromJson<String>(json['lawReviewStatus']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      version: serializer.fromJson<int>(json['version']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sourceId': serializer.toJson<String>(sourceId),
      'subjectId': serializer.toJson<String>(subjectId),
      'chapterId': serializer.toJson<String?>(chapterId),
      'year': serializer.toJson<int>(year),
      'number': serializer.toJson<int>(number),
      'stem': serializer.toJson<String>(stem),
      'answerIdx': serializer.toJson<int>(answerIdx),
      'choiceCount': serializer.toJson<int>(choiceCount),
      'isSample': serializer.toJson<bool>(isSample),
      'lawBasisDate': serializer.toJson<String?>(lawBasisDate),
      'lawReviewStatus': serializer.toJson<String>(lawReviewStatus),
      'contentHash': serializer.toJson<String>(contentHash),
      'version': serializer.toJson<int>(version),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  Question copyWith({
    String? id,
    String? sourceId,
    String? subjectId,
    Value<String?> chapterId = const Value.absent(),
    int? year,
    int? number,
    String? stem,
    int? answerIdx,
    int? choiceCount,
    bool? isSample,
    Value<String?> lawBasisDate = const Value.absent(),
    String? lawReviewStatus,
    String? contentHash,
    int? version,
    bool? isActive,
  }) => Question(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    subjectId: subjectId ?? this.subjectId,
    chapterId: chapterId.present ? chapterId.value : this.chapterId,
    year: year ?? this.year,
    number: number ?? this.number,
    stem: stem ?? this.stem,
    answerIdx: answerIdx ?? this.answerIdx,
    choiceCount: choiceCount ?? this.choiceCount,
    isSample: isSample ?? this.isSample,
    lawBasisDate: lawBasisDate.present ? lawBasisDate.value : this.lawBasisDate,
    lawReviewStatus: lawReviewStatus ?? this.lawReviewStatus,
    contentHash: contentHash ?? this.contentHash,
    version: version ?? this.version,
    isActive: isActive ?? this.isActive,
  );
  Question copyWithCompanion(QuestionsCompanion data) {
    return Question(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      year: data.year.present ? data.year.value : this.year,
      number: data.number.present ? data.number.value : this.number,
      stem: data.stem.present ? data.stem.value : this.stem,
      answerIdx: data.answerIdx.present ? data.answerIdx.value : this.answerIdx,
      choiceCount: data.choiceCount.present
          ? data.choiceCount.value
          : this.choiceCount,
      isSample: data.isSample.present ? data.isSample.value : this.isSample,
      lawBasisDate: data.lawBasisDate.present
          ? data.lawBasisDate.value
          : this.lawBasisDate,
      lawReviewStatus: data.lawReviewStatus.present
          ? data.lawReviewStatus.value
          : this.lawReviewStatus,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      version: data.version.present ? data.version.value : this.version,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Question(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('subjectId: $subjectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('year: $year, ')
          ..write('number: $number, ')
          ..write('stem: $stem, ')
          ..write('answerIdx: $answerIdx, ')
          ..write('choiceCount: $choiceCount, ')
          ..write('isSample: $isSample, ')
          ..write('lawBasisDate: $lawBasisDate, ')
          ..write('lawReviewStatus: $lawReviewStatus, ')
          ..write('contentHash: $contentHash, ')
          ..write('version: $version, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    subjectId,
    chapterId,
    year,
    number,
    stem,
    answerIdx,
    choiceCount,
    isSample,
    lawBasisDate,
    lawReviewStatus,
    contentHash,
    version,
    isActive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Question &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.subjectId == this.subjectId &&
          other.chapterId == this.chapterId &&
          other.year == this.year &&
          other.number == this.number &&
          other.stem == this.stem &&
          other.answerIdx == this.answerIdx &&
          other.choiceCount == this.choiceCount &&
          other.isSample == this.isSample &&
          other.lawBasisDate == this.lawBasisDate &&
          other.lawReviewStatus == this.lawReviewStatus &&
          other.contentHash == this.contentHash &&
          other.version == this.version &&
          other.isActive == this.isActive);
}

class QuestionsCompanion extends UpdateCompanion<Question> {
  final Value<String> id;
  final Value<String> sourceId;
  final Value<String> subjectId;
  final Value<String?> chapterId;
  final Value<int> year;
  final Value<int> number;
  final Value<String> stem;
  final Value<int> answerIdx;
  final Value<int> choiceCount;
  final Value<bool> isSample;
  final Value<String?> lawBasisDate;
  final Value<String> lawReviewStatus;
  final Value<String> contentHash;
  final Value<int> version;
  final Value<bool> isActive;
  final Value<int> rowid;
  const QuestionsCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.year = const Value.absent(),
    this.number = const Value.absent(),
    this.stem = const Value.absent(),
    this.answerIdx = const Value.absent(),
    this.choiceCount = const Value.absent(),
    this.isSample = const Value.absent(),
    this.lawBasisDate = const Value.absent(),
    this.lawReviewStatus = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.version = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionsCompanion.insert({
    required String id,
    required String sourceId,
    required String subjectId,
    this.chapterId = const Value.absent(),
    required int year,
    required int number,
    required String stem,
    required int answerIdx,
    required int choiceCount,
    required bool isSample,
    this.lawBasisDate = const Value.absent(),
    required String lawReviewStatus,
    required String contentHash,
    required int version,
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sourceId = Value(sourceId),
       subjectId = Value(subjectId),
       year = Value(year),
       number = Value(number),
       stem = Value(stem),
       answerIdx = Value(answerIdx),
       choiceCount = Value(choiceCount),
       isSample = Value(isSample),
       lawReviewStatus = Value(lawReviewStatus),
       contentHash = Value(contentHash),
       version = Value(version);
  static Insertable<Question> custom({
    Expression<String>? id,
    Expression<String>? sourceId,
    Expression<String>? subjectId,
    Expression<String>? chapterId,
    Expression<int>? year,
    Expression<int>? number,
    Expression<String>? stem,
    Expression<int>? answerIdx,
    Expression<int>? choiceCount,
    Expression<bool>? isSample,
    Expression<String>? lawBasisDate,
    Expression<String>? lawReviewStatus,
    Expression<String>? contentHash,
    Expression<int>? version,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (subjectId != null) 'subject_id': subjectId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (year != null) 'year': year,
      if (number != null) 'number': number,
      if (stem != null) 'stem': stem,
      if (answerIdx != null) 'answer_idx': answerIdx,
      if (choiceCount != null) 'choice_count': choiceCount,
      if (isSample != null) 'is_sample': isSample,
      if (lawBasisDate != null) 'law_basis_date': lawBasisDate,
      if (lawReviewStatus != null) 'law_review_status': lawReviewStatus,
      if (contentHash != null) 'content_hash': contentHash,
      if (version != null) 'version': version,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionsCompanion copyWith({
    Value<String>? id,
    Value<String>? sourceId,
    Value<String>? subjectId,
    Value<String?>? chapterId,
    Value<int>? year,
    Value<int>? number,
    Value<String>? stem,
    Value<int>? answerIdx,
    Value<int>? choiceCount,
    Value<bool>? isSample,
    Value<String?>? lawBasisDate,
    Value<String>? lawReviewStatus,
    Value<String>? contentHash,
    Value<int>? version,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return QuestionsCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      subjectId: subjectId ?? this.subjectId,
      chapterId: chapterId ?? this.chapterId,
      year: year ?? this.year,
      number: number ?? this.number,
      stem: stem ?? this.stem,
      answerIdx: answerIdx ?? this.answerIdx,
      choiceCount: choiceCount ?? this.choiceCount,
      isSample: isSample ?? this.isSample,
      lawBasisDate: lawBasisDate ?? this.lawBasisDate,
      lawReviewStatus: lawReviewStatus ?? this.lawReviewStatus,
      contentHash: contentHash ?? this.contentHash,
      version: version ?? this.version,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (stem.present) {
      map['stem'] = Variable<String>(stem.value);
    }
    if (answerIdx.present) {
      map['answer_idx'] = Variable<int>(answerIdx.value);
    }
    if (choiceCount.present) {
      map['choice_count'] = Variable<int>(choiceCount.value);
    }
    if (isSample.present) {
      map['is_sample'] = Variable<bool>(isSample.value);
    }
    if (lawBasisDate.present) {
      map['law_basis_date'] = Variable<String>(lawBasisDate.value);
    }
    if (lawReviewStatus.present) {
      map['law_review_status'] = Variable<String>(lawReviewStatus.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionsCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('subjectId: $subjectId, ')
          ..write('chapterId: $chapterId, ')
          ..write('year: $year, ')
          ..write('number: $number, ')
          ..write('stem: $stem, ')
          ..write('answerIdx: $answerIdx, ')
          ..write('choiceCount: $choiceCount, ')
          ..write('isSample: $isSample, ')
          ..write('lawBasisDate: $lawBasisDate, ')
          ..write('lawReviewStatus: $lawReviewStatus, ')
          ..write('contentHash: $contentHash, ')
          ..write('version: $version, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestionChoicesTable extends QuestionChoices
    with TableInfo<$QuestionChoicesTable, QuestionChoice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionChoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idxMeta = const VerificationMeta('idx');
  @override
  late final GeneratedColumn<int> idx = GeneratedColumn<int>(
    'idx',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, questionId, idx, body];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_choices';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionChoice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('idx')) {
      context.handle(
        _idxMeta,
        idx.isAcceptableOrUnknown(data['idx']!, _idxMeta),
      );
    } else if (isInserting) {
      context.missing(_idxMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuestionChoice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionChoice(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      idx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}idx'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
    );
  }

  @override
  $QuestionChoicesTable createAlias(String alias) {
    return $QuestionChoicesTable(attachedDatabase, alias);
  }
}

class QuestionChoice extends DataClass implements Insertable<QuestionChoice> {
  final String id;
  final String questionId;
  final int idx;
  final String body;
  const QuestionChoice({
    required this.id,
    required this.questionId,
    required this.idx,
    required this.body,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['question_id'] = Variable<String>(questionId);
    map['idx'] = Variable<int>(idx);
    map['body'] = Variable<String>(body);
    return map;
  }

  QuestionChoicesCompanion toCompanion(bool nullToAbsent) {
    return QuestionChoicesCompanion(
      id: Value(id),
      questionId: Value(questionId),
      idx: Value(idx),
      body: Value(body),
    );
  }

  factory QuestionChoice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionChoice(
      id: serializer.fromJson<String>(json['id']),
      questionId: serializer.fromJson<String>(json['questionId']),
      idx: serializer.fromJson<int>(json['idx']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'questionId': serializer.toJson<String>(questionId),
      'idx': serializer.toJson<int>(idx),
      'body': serializer.toJson<String>(body),
    };
  }

  QuestionChoice copyWith({
    String? id,
    String? questionId,
    int? idx,
    String? body,
  }) => QuestionChoice(
    id: id ?? this.id,
    questionId: questionId ?? this.questionId,
    idx: idx ?? this.idx,
    body: body ?? this.body,
  );
  QuestionChoice copyWithCompanion(QuestionChoicesCompanion data) {
    return QuestionChoice(
      id: data.id.present ? data.id.value : this.id,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      idx: data.idx.present ? data.idx.value : this.idx,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionChoice(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('idx: $idx, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, questionId, idx, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionChoice &&
          other.id == this.id &&
          other.questionId == this.questionId &&
          other.idx == this.idx &&
          other.body == this.body);
}

class QuestionChoicesCompanion extends UpdateCompanion<QuestionChoice> {
  final Value<String> id;
  final Value<String> questionId;
  final Value<int> idx;
  final Value<String> body;
  final Value<int> rowid;
  const QuestionChoicesCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.idx = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionChoicesCompanion.insert({
    required String id,
    required String questionId,
    required int idx,
    required String body,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       questionId = Value(questionId),
       idx = Value(idx),
       body = Value(body);
  static Insertable<QuestionChoice> custom({
    Expression<String>? id,
    Expression<String>? questionId,
    Expression<int>? idx,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (idx != null) 'idx': idx,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionChoicesCompanion copyWith({
    Value<String>? id,
    Value<String>? questionId,
    Value<int>? idx,
    Value<String>? body,
    Value<int>? rowid,
  }) {
    return QuestionChoicesCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      idx: idx ?? this.idx,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (idx.present) {
      map['idx'] = Variable<int>(idx.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionChoicesCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('idx: $idx, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExplanationsTable extends Explanations
    with TableInfo<$ExplanationsTable, Explanation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExplanationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewStatusMeta = const VerificationMeta(
    'reviewStatus',
  );
  @override
  late final GeneratedColumn<String> reviewStatus = GeneratedColumn<String>(
    'review_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    questionId,
    body,
    origin,
    reviewStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'explanations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Explanation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('review_status')) {
      context.handle(
        _reviewStatusMeta,
        reviewStatus.isAcceptableOrUnknown(
          data['review_status']!,
          _reviewStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reviewStatusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Explanation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Explanation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      reviewStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_status'],
      )!,
    );
  }

  @override
  $ExplanationsTable createAlias(String alias) {
    return $ExplanationsTable(attachedDatabase, alias);
  }
}

class Explanation extends DataClass implements Insertable<Explanation> {
  final String id;
  final String questionId;
  final String body;

  /// `official` | `editor` | `ai_draft` | `sample`
  final String origin;

  /// `unreviewed` | `reviewed`
  final String reviewStatus;
  const Explanation({
    required this.id,
    required this.questionId,
    required this.body,
    required this.origin,
    required this.reviewStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['question_id'] = Variable<String>(questionId);
    map['body'] = Variable<String>(body);
    map['origin'] = Variable<String>(origin);
    map['review_status'] = Variable<String>(reviewStatus);
    return map;
  }

  ExplanationsCompanion toCompanion(bool nullToAbsent) {
    return ExplanationsCompanion(
      id: Value(id),
      questionId: Value(questionId),
      body: Value(body),
      origin: Value(origin),
      reviewStatus: Value(reviewStatus),
    );
  }

  factory Explanation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Explanation(
      id: serializer.fromJson<String>(json['id']),
      questionId: serializer.fromJson<String>(json['questionId']),
      body: serializer.fromJson<String>(json['body']),
      origin: serializer.fromJson<String>(json['origin']),
      reviewStatus: serializer.fromJson<String>(json['reviewStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'questionId': serializer.toJson<String>(questionId),
      'body': serializer.toJson<String>(body),
      'origin': serializer.toJson<String>(origin),
      'reviewStatus': serializer.toJson<String>(reviewStatus),
    };
  }

  Explanation copyWith({
    String? id,
    String? questionId,
    String? body,
    String? origin,
    String? reviewStatus,
  }) => Explanation(
    id: id ?? this.id,
    questionId: questionId ?? this.questionId,
    body: body ?? this.body,
    origin: origin ?? this.origin,
    reviewStatus: reviewStatus ?? this.reviewStatus,
  );
  Explanation copyWithCompanion(ExplanationsCompanion data) {
    return Explanation(
      id: data.id.present ? data.id.value : this.id,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      body: data.body.present ? data.body.value : this.body,
      origin: data.origin.present ? data.origin.value : this.origin,
      reviewStatus: data.reviewStatus.present
          ? data.reviewStatus.value
          : this.reviewStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Explanation(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('body: $body, ')
          ..write('origin: $origin, ')
          ..write('reviewStatus: $reviewStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, questionId, body, origin, reviewStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Explanation &&
          other.id == this.id &&
          other.questionId == this.questionId &&
          other.body == this.body &&
          other.origin == this.origin &&
          other.reviewStatus == this.reviewStatus);
}

class ExplanationsCompanion extends UpdateCompanion<Explanation> {
  final Value<String> id;
  final Value<String> questionId;
  final Value<String> body;
  final Value<String> origin;
  final Value<String> reviewStatus;
  final Value<int> rowid;
  const ExplanationsCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.body = const Value.absent(),
    this.origin = const Value.absent(),
    this.reviewStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExplanationsCompanion.insert({
    required String id,
    required String questionId,
    required String body,
    required String origin,
    required String reviewStatus,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       questionId = Value(questionId),
       body = Value(body),
       origin = Value(origin),
       reviewStatus = Value(reviewStatus);
  static Insertable<Explanation> custom({
    Expression<String>? id,
    Expression<String>? questionId,
    Expression<String>? body,
    Expression<String>? origin,
    Expression<String>? reviewStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (body != null) 'body': body,
      if (origin != null) 'origin': origin,
      if (reviewStatus != null) 'review_status': reviewStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExplanationsCompanion copyWith({
    Value<String>? id,
    Value<String>? questionId,
    Value<String>? body,
    Value<String>? origin,
    Value<String>? reviewStatus,
    Value<int>? rowid,
  }) {
    return ExplanationsCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      body: body ?? this.body,
      origin: origin ?? this.origin,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (reviewStatus.present) {
      map['review_status'] = Variable<String>(reviewStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExplanationsCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('body: $body, ')
          ..write('origin: $origin, ')
          ..write('reviewStatus: $reviewStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserGoalsTable extends UserGoals
    with TableInfo<$UserGoalsTable, UserGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examTypeIdMeta = const VerificationMeta(
    'examTypeId',
  );
  @override
  late final GeneratedColumn<String> examTypeId = GeneratedColumn<String>(
    'exam_type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examDayMeta = const VerificationMeta(
    'examDay',
  );
  @override
  late final GeneratedColumn<int> examDay = GeneratedColumn<int>(
    'exam_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectIdsJsonMeta = const VerificationMeta(
    'subjectIdsJson',
  );
  @override
  late final GeneratedColumn<String> subjectIdsJson = GeneratedColumn<String>(
    'subject_ids_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyMinutesMeta = const VerificationMeta(
    'dailyMinutes',
  );
  @override
  late final GeneratedColumn<int> dailyMinutes = GeneratedColumn<int>(
    'daily_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetScoreMeta = const VerificationMeta(
    'targetScore',
  );
  @override
  late final GeneratedColumn<int> targetScore = GeneratedColumn<int>(
    'target_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _onboardedAtMeta = const VerificationMeta(
    'onboardedAt',
  );
  @override
  late final GeneratedColumn<int> onboardedAt = GeneratedColumn<int>(
    'onboarded_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    examTypeId,
    examDay,
    subjectIdsJson,
    dailyMinutes,
    targetScore,
    level,
    onboardedAt,
    updatedAt,
    dirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('exam_type_id')) {
      context.handle(
        _examTypeIdMeta,
        examTypeId.isAcceptableOrUnknown(
          data['exam_type_id']!,
          _examTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_examTypeIdMeta);
    }
    if (data.containsKey('exam_day')) {
      context.handle(
        _examDayMeta,
        examDay.isAcceptableOrUnknown(data['exam_day']!, _examDayMeta),
      );
    }
    if (data.containsKey('subject_ids_json')) {
      context.handle(
        _subjectIdsJsonMeta,
        subjectIdsJson.isAcceptableOrUnknown(
          data['subject_ids_json']!,
          _subjectIdsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subjectIdsJsonMeta);
    }
    if (data.containsKey('daily_minutes')) {
      context.handle(
        _dailyMinutesMeta,
        dailyMinutes.isAcceptableOrUnknown(
          data['daily_minutes']!,
          _dailyMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyMinutesMeta);
    }
    if (data.containsKey('target_score')) {
      context.handle(
        _targetScoreMeta,
        targetScore.isAcceptableOrUnknown(
          data['target_score']!,
          _targetScoreMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetScoreMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('onboarded_at')) {
      context.handle(
        _onboardedAtMeta,
        onboardedAt.isAcceptableOrUnknown(
          data['onboarded_at']!,
          _onboardedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      examTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_type_id'],
      )!,
      examDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_day'],
      ),
      subjectIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_ids_json'],
      )!,
      dailyMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_minutes'],
      )!,
      targetScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_score'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      onboardedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}onboarded_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
    );
  }

  @override
  $UserGoalsTable createAlias(String alias) {
    return $UserGoalsTable(attachedDatabase, alias);
  }
}

class UserGoal extends DataClass implements Insertable<UserGoal> {
  final String id;
  final String examTypeId;

  /// 응시 예정 시험일(epoch day).
  final int? examDay;

  /// 선택 과목 id 의 JSON 배열.
  final String subjectIdsJson;
  final int dailyMinutes;
  final int targetScore;
  final String level;
  final int? onboardedAt;
  final int updatedAt;
  final bool dirty;
  const UserGoal({
    required this.id,
    required this.examTypeId,
    this.examDay,
    required this.subjectIdsJson,
    required this.dailyMinutes,
    required this.targetScore,
    required this.level,
    this.onboardedAt,
    required this.updatedAt,
    required this.dirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['exam_type_id'] = Variable<String>(examTypeId);
    if (!nullToAbsent || examDay != null) {
      map['exam_day'] = Variable<int>(examDay);
    }
    map['subject_ids_json'] = Variable<String>(subjectIdsJson);
    map['daily_minutes'] = Variable<int>(dailyMinutes);
    map['target_score'] = Variable<int>(targetScore);
    map['level'] = Variable<String>(level);
    if (!nullToAbsent || onboardedAt != null) {
      map['onboarded_at'] = Variable<int>(onboardedAt);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  UserGoalsCompanion toCompanion(bool nullToAbsent) {
    return UserGoalsCompanion(
      id: Value(id),
      examTypeId: Value(examTypeId),
      examDay: examDay == null && nullToAbsent
          ? const Value.absent()
          : Value(examDay),
      subjectIdsJson: Value(subjectIdsJson),
      dailyMinutes: Value(dailyMinutes),
      targetScore: Value(targetScore),
      level: Value(level),
      onboardedAt: onboardedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(onboardedAt),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
    );
  }

  factory UserGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserGoal(
      id: serializer.fromJson<String>(json['id']),
      examTypeId: serializer.fromJson<String>(json['examTypeId']),
      examDay: serializer.fromJson<int?>(json['examDay']),
      subjectIdsJson: serializer.fromJson<String>(json['subjectIdsJson']),
      dailyMinutes: serializer.fromJson<int>(json['dailyMinutes']),
      targetScore: serializer.fromJson<int>(json['targetScore']),
      level: serializer.fromJson<String>(json['level']),
      onboardedAt: serializer.fromJson<int?>(json['onboardedAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'examTypeId': serializer.toJson<String>(examTypeId),
      'examDay': serializer.toJson<int?>(examDay),
      'subjectIdsJson': serializer.toJson<String>(subjectIdsJson),
      'dailyMinutes': serializer.toJson<int>(dailyMinutes),
      'targetScore': serializer.toJson<int>(targetScore),
      'level': serializer.toJson<String>(level),
      'onboardedAt': serializer.toJson<int?>(onboardedAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  UserGoal copyWith({
    String? id,
    String? examTypeId,
    Value<int?> examDay = const Value.absent(),
    String? subjectIdsJson,
    int? dailyMinutes,
    int? targetScore,
    String? level,
    Value<int?> onboardedAt = const Value.absent(),
    int? updatedAt,
    bool? dirty,
  }) => UserGoal(
    id: id ?? this.id,
    examTypeId: examTypeId ?? this.examTypeId,
    examDay: examDay.present ? examDay.value : this.examDay,
    subjectIdsJson: subjectIdsJson ?? this.subjectIdsJson,
    dailyMinutes: dailyMinutes ?? this.dailyMinutes,
    targetScore: targetScore ?? this.targetScore,
    level: level ?? this.level,
    onboardedAt: onboardedAt.present ? onboardedAt.value : this.onboardedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    dirty: dirty ?? this.dirty,
  );
  UserGoal copyWithCompanion(UserGoalsCompanion data) {
    return UserGoal(
      id: data.id.present ? data.id.value : this.id,
      examTypeId: data.examTypeId.present
          ? data.examTypeId.value
          : this.examTypeId,
      examDay: data.examDay.present ? data.examDay.value : this.examDay,
      subjectIdsJson: data.subjectIdsJson.present
          ? data.subjectIdsJson.value
          : this.subjectIdsJson,
      dailyMinutes: data.dailyMinutes.present
          ? data.dailyMinutes.value
          : this.dailyMinutes,
      targetScore: data.targetScore.present
          ? data.targetScore.value
          : this.targetScore,
      level: data.level.present ? data.level.value : this.level,
      onboardedAt: data.onboardedAt.present
          ? data.onboardedAt.value
          : this.onboardedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserGoal(')
          ..write('id: $id, ')
          ..write('examTypeId: $examTypeId, ')
          ..write('examDay: $examDay, ')
          ..write('subjectIdsJson: $subjectIdsJson, ')
          ..write('dailyMinutes: $dailyMinutes, ')
          ..write('targetScore: $targetScore, ')
          ..write('level: $level, ')
          ..write('onboardedAt: $onboardedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    examTypeId,
    examDay,
    subjectIdsJson,
    dailyMinutes,
    targetScore,
    level,
    onboardedAt,
    updatedAt,
    dirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserGoal &&
          other.id == this.id &&
          other.examTypeId == this.examTypeId &&
          other.examDay == this.examDay &&
          other.subjectIdsJson == this.subjectIdsJson &&
          other.dailyMinutes == this.dailyMinutes &&
          other.targetScore == this.targetScore &&
          other.level == this.level &&
          other.onboardedAt == this.onboardedAt &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty);
}

class UserGoalsCompanion extends UpdateCompanion<UserGoal> {
  final Value<String> id;
  final Value<String> examTypeId;
  final Value<int?> examDay;
  final Value<String> subjectIdsJson;
  final Value<int> dailyMinutes;
  final Value<int> targetScore;
  final Value<String> level;
  final Value<int?> onboardedAt;
  final Value<int> updatedAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const UserGoalsCompanion({
    this.id = const Value.absent(),
    this.examTypeId = const Value.absent(),
    this.examDay = const Value.absent(),
    this.subjectIdsJson = const Value.absent(),
    this.dailyMinutes = const Value.absent(),
    this.targetScore = const Value.absent(),
    this.level = const Value.absent(),
    this.onboardedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserGoalsCompanion.insert({
    required String id,
    required String examTypeId,
    this.examDay = const Value.absent(),
    required String subjectIdsJson,
    required int dailyMinutes,
    required int targetScore,
    required String level,
    this.onboardedAt = const Value.absent(),
    required int updatedAt,
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       examTypeId = Value(examTypeId),
       subjectIdsJson = Value(subjectIdsJson),
       dailyMinutes = Value(dailyMinutes),
       targetScore = Value(targetScore),
       level = Value(level),
       updatedAt = Value(updatedAt);
  static Insertable<UserGoal> custom({
    Expression<String>? id,
    Expression<String>? examTypeId,
    Expression<int>? examDay,
    Expression<String>? subjectIdsJson,
    Expression<int>? dailyMinutes,
    Expression<int>? targetScore,
    Expression<String>? level,
    Expression<int>? onboardedAt,
    Expression<int>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examTypeId != null) 'exam_type_id': examTypeId,
      if (examDay != null) 'exam_day': examDay,
      if (subjectIdsJson != null) 'subject_ids_json': subjectIdsJson,
      if (dailyMinutes != null) 'daily_minutes': dailyMinutes,
      if (targetScore != null) 'target_score': targetScore,
      if (level != null) 'level': level,
      if (onboardedAt != null) 'onboarded_at': onboardedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserGoalsCompanion copyWith({
    Value<String>? id,
    Value<String>? examTypeId,
    Value<int?>? examDay,
    Value<String>? subjectIdsJson,
    Value<int>? dailyMinutes,
    Value<int>? targetScore,
    Value<String>? level,
    Value<int?>? onboardedAt,
    Value<int>? updatedAt,
    Value<bool>? dirty,
    Value<int>? rowid,
  }) {
    return UserGoalsCompanion(
      id: id ?? this.id,
      examTypeId: examTypeId ?? this.examTypeId,
      examDay: examDay ?? this.examDay,
      subjectIdsJson: subjectIdsJson ?? this.subjectIdsJson,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      targetScore: targetScore ?? this.targetScore,
      level: level ?? this.level,
      onboardedAt: onboardedAt ?? this.onboardedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (examTypeId.present) {
      map['exam_type_id'] = Variable<String>(examTypeId.value);
    }
    if (examDay.present) {
      map['exam_day'] = Variable<int>(examDay.value);
    }
    if (subjectIdsJson.present) {
      map['subject_ids_json'] = Variable<String>(subjectIdsJson.value);
    }
    if (dailyMinutes.present) {
      map['daily_minutes'] = Variable<int>(dailyMinutes.value);
    }
    if (targetScore.present) {
      map['target_score'] = Variable<int>(targetScore.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (onboardedAt.present) {
      map['onboarded_at'] = Variable<int>(onboardedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserGoalsCompanion(')
          ..write('id: $id, ')
          ..write('examTypeId: $examTypeId, ')
          ..write('examDay: $examDay, ')
          ..write('subjectIdsJson: $subjectIdsJson, ')
          ..write('dailyMinutes: $dailyMinutes, ')
          ..write('targetScore: $targetScore, ')
          ..write('level: $level, ')
          ..write('onboardedAt: $onboardedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StudySessionsTable extends StudySessions
    with TableInfo<$StudySessionsTable, StudySession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudySessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _questionCountMeta = const VerificationMeta(
    'questionCount',
  );
  @override
  late final GeneratedColumn<int> questionCount = GeneratedColumn<int>(
    'question_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answeredCountMeta = const VerificationMeta(
    'answeredCount',
  );
  @override
  late final GeneratedColumn<int> answeredCount = GeneratedColumn<int>(
    'answered_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctCountMeta = const VerificationMeta(
    'correctCount',
  );
  @override
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
    'correct_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalElapsedMsMeta = const VerificationMeta(
    'totalElapsedMs',
  );
  @override
  late final GeneratedColumn<int> totalElapsedMs = GeneratedColumn<int>(
    'total_elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mode,
    title,
    startedAt,
    endedAt,
    questionCount,
    answeredCount,
    correctCount,
    totalElapsedMs,
    updatedAt,
    dirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudySession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('question_count')) {
      context.handle(
        _questionCountMeta,
        questionCount.isAcceptableOrUnknown(
          data['question_count']!,
          _questionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCountMeta);
    }
    if (data.containsKey('answered_count')) {
      context.handle(
        _answeredCountMeta,
        answeredCount.isAcceptableOrUnknown(
          data['answered_count']!,
          _answeredCountMeta,
        ),
      );
    }
    if (data.containsKey('correct_count')) {
      context.handle(
        _correctCountMeta,
        correctCount.isAcceptableOrUnknown(
          data['correct_count']!,
          _correctCountMeta,
        ),
      );
    }
    if (data.containsKey('total_elapsed_ms')) {
      context.handle(
        _totalElapsedMsMeta,
        totalElapsedMs.isAcceptableOrUnknown(
          data['total_elapsed_ms']!,
          _totalElapsedMsMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudySession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudySession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at'],
      ),
      questionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_count'],
      )!,
      answeredCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answered_count'],
      )!,
      correctCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_count'],
      )!,
      totalElapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_elapsed_ms'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
    );
  }

  @override
  $StudySessionsTable createAlias(String alias) {
    return $StudySessionsTable(attachedDatabase, alias);
  }
}

class StudySession extends DataClass implements Insertable<StudySession> {
  final String id;
  final String mode;
  final String title;
  final int startedAt;
  final int? endedAt;
  final int questionCount;
  final int answeredCount;
  final int correctCount;
  final int totalElapsedMs;
  final int updatedAt;
  final bool dirty;
  const StudySession({
    required this.id,
    required this.mode,
    required this.title,
    required this.startedAt,
    this.endedAt,
    required this.questionCount,
    required this.answeredCount,
    required this.correctCount,
    required this.totalElapsedMs,
    required this.updatedAt,
    required this.dirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['mode'] = Variable<String>(mode);
    map['title'] = Variable<String>(title);
    map['started_at'] = Variable<int>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<int>(endedAt);
    }
    map['question_count'] = Variable<int>(questionCount);
    map['answered_count'] = Variable<int>(answeredCount);
    map['correct_count'] = Variable<int>(correctCount);
    map['total_elapsed_ms'] = Variable<int>(totalElapsedMs);
    map['updated_at'] = Variable<int>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  StudySessionsCompanion toCompanion(bool nullToAbsent) {
    return StudySessionsCompanion(
      id: Value(id),
      mode: Value(mode),
      title: Value(title),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      questionCount: Value(questionCount),
      answeredCount: Value(answeredCount),
      correctCount: Value(correctCount),
      totalElapsedMs: Value(totalElapsedMs),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
    );
  }

  factory StudySession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudySession(
      id: serializer.fromJson<String>(json['id']),
      mode: serializer.fromJson<String>(json['mode']),
      title: serializer.fromJson<String>(json['title']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      endedAt: serializer.fromJson<int?>(json['endedAt']),
      questionCount: serializer.fromJson<int>(json['questionCount']),
      answeredCount: serializer.fromJson<int>(json['answeredCount']),
      correctCount: serializer.fromJson<int>(json['correctCount']),
      totalElapsedMs: serializer.fromJson<int>(json['totalElapsedMs']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mode': serializer.toJson<String>(mode),
      'title': serializer.toJson<String>(title),
      'startedAt': serializer.toJson<int>(startedAt),
      'endedAt': serializer.toJson<int?>(endedAt),
      'questionCount': serializer.toJson<int>(questionCount),
      'answeredCount': serializer.toJson<int>(answeredCount),
      'correctCount': serializer.toJson<int>(correctCount),
      'totalElapsedMs': serializer.toJson<int>(totalElapsedMs),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  StudySession copyWith({
    String? id,
    String? mode,
    String? title,
    int? startedAt,
    Value<int?> endedAt = const Value.absent(),
    int? questionCount,
    int? answeredCount,
    int? correctCount,
    int? totalElapsedMs,
    int? updatedAt,
    bool? dirty,
  }) => StudySession(
    id: id ?? this.id,
    mode: mode ?? this.mode,
    title: title ?? this.title,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    questionCount: questionCount ?? this.questionCount,
    answeredCount: answeredCount ?? this.answeredCount,
    correctCount: correctCount ?? this.correctCount,
    totalElapsedMs: totalElapsedMs ?? this.totalElapsedMs,
    updatedAt: updatedAt ?? this.updatedAt,
    dirty: dirty ?? this.dirty,
  );
  StudySession copyWithCompanion(StudySessionsCompanion data) {
    return StudySession(
      id: data.id.present ? data.id.value : this.id,
      mode: data.mode.present ? data.mode.value : this.mode,
      title: data.title.present ? data.title.value : this.title,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      questionCount: data.questionCount.present
          ? data.questionCount.value
          : this.questionCount,
      answeredCount: data.answeredCount.present
          ? data.answeredCount.value
          : this.answeredCount,
      correctCount: data.correctCount.present
          ? data.correctCount.value
          : this.correctCount,
      totalElapsedMs: data.totalElapsedMs.present
          ? data.totalElapsedMs.value
          : this.totalElapsedMs,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudySession(')
          ..write('id: $id, ')
          ..write('mode: $mode, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('questionCount: $questionCount, ')
          ..write('answeredCount: $answeredCount, ')
          ..write('correctCount: $correctCount, ')
          ..write('totalElapsedMs: $totalElapsedMs, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mode,
    title,
    startedAt,
    endedAt,
    questionCount,
    answeredCount,
    correctCount,
    totalElapsedMs,
    updatedAt,
    dirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudySession &&
          other.id == this.id &&
          other.mode == this.mode &&
          other.title == this.title &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.questionCount == this.questionCount &&
          other.answeredCount == this.answeredCount &&
          other.correctCount == this.correctCount &&
          other.totalElapsedMs == this.totalElapsedMs &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty);
}

class StudySessionsCompanion extends UpdateCompanion<StudySession> {
  final Value<String> id;
  final Value<String> mode;
  final Value<String> title;
  final Value<int> startedAt;
  final Value<int?> endedAt;
  final Value<int> questionCount;
  final Value<int> answeredCount;
  final Value<int> correctCount;
  final Value<int> totalElapsedMs;
  final Value<int> updatedAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const StudySessionsCompanion({
    this.id = const Value.absent(),
    this.mode = const Value.absent(),
    this.title = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.questionCount = const Value.absent(),
    this.answeredCount = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.totalElapsedMs = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudySessionsCompanion.insert({
    required String id,
    required String mode,
    required String title,
    required int startedAt,
    this.endedAt = const Value.absent(),
    required int questionCount,
    this.answeredCount = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.totalElapsedMs = const Value.absent(),
    required int updatedAt,
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       mode = Value(mode),
       title = Value(title),
       startedAt = Value(startedAt),
       questionCount = Value(questionCount),
       updatedAt = Value(updatedAt);
  static Insertable<StudySession> custom({
    Expression<String>? id,
    Expression<String>? mode,
    Expression<String>? title,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<int>? questionCount,
    Expression<int>? answeredCount,
    Expression<int>? correctCount,
    Expression<int>? totalElapsedMs,
    Expression<int>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mode != null) 'mode': mode,
      if (title != null) 'title': title,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (questionCount != null) 'question_count': questionCount,
      if (answeredCount != null) 'answered_count': answeredCount,
      if (correctCount != null) 'correct_count': correctCount,
      if (totalElapsedMs != null) 'total_elapsed_ms': totalElapsedMs,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudySessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? mode,
    Value<String>? title,
    Value<int>? startedAt,
    Value<int?>? endedAt,
    Value<int>? questionCount,
    Value<int>? answeredCount,
    Value<int>? correctCount,
    Value<int>? totalElapsedMs,
    Value<int>? updatedAt,
    Value<bool>? dirty,
    Value<int>? rowid,
  }) {
    return StudySessionsCompanion(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      title: title ?? this.title,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      questionCount: questionCount ?? this.questionCount,
      answeredCount: answeredCount ?? this.answeredCount,
      correctCount: correctCount ?? this.correctCount,
      totalElapsedMs: totalElapsedMs ?? this.totalElapsedMs,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (questionCount.present) {
      map['question_count'] = Variable<int>(questionCount.value);
    }
    if (answeredCount.present) {
      map['answered_count'] = Variable<int>(answeredCount.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (totalElapsedMs.present) {
      map['total_elapsed_ms'] = Variable<int>(totalElapsedMs.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudySessionsCompanion(')
          ..write('id: $id, ')
          ..write('mode: $mode, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('questionCount: $questionCount, ')
          ..write('answeredCount: $answeredCount, ')
          ..write('correctCount: $correctCount, ')
          ..write('totalElapsedMs: $totalElapsedMs, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestionAttemptsTable extends QuestionAttempts
    with TableInfo<$QuestionAttemptsTable, QuestionAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedIdxMeta = const VerificationMeta(
    'selectedIdx',
  );
  @override
  late final GeneratedColumn<int> selectedIdx = GeneratedColumn<int>(
    'selected_idx',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<int> confidence = GeneratedColumn<int>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedMsMeta = const VerificationMeta(
    'elapsedMs',
  );
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
    'elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptedAtMeta = const VerificationMeta(
    'attemptedAt',
  );
  @override
  late final GeneratedColumn<int> attemptedAt = GeneratedColumn<int>(
    'attempted_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studyDayMeta = const VerificationMeta(
    'studyDay',
  );
  @override
  late final GeneratedColumn<int> studyDay = GeneratedColumn<int>(
    'study_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wasFirstAttemptMeta = const VerificationMeta(
    'wasFirstAttempt',
  );
  @override
  late final GeneratedColumn<bool> wasFirstAttempt = GeneratedColumn<bool>(
    'was_first_attempt',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("was_first_attempt" IN (0, 1))',
    ),
  );
  static const VerificationMeta _wasDueMeta = const VerificationMeta('wasDue');
  @override
  late final GeneratedColumn<bool> wasDue = GeneratedColumn<bool>(
    'was_due',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("was_due" IN (0, 1))',
    ),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    questionId,
    selectedIdx,
    isCorrect,
    confidence,
    elapsedMs,
    rating,
    attemptedAt,
    studyDay,
    wasFirstAttempt,
    wasDue,
    dirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionAttempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('selected_idx')) {
      context.handle(
        _selectedIdxMeta,
        selectedIdx.isAcceptableOrUnknown(
          data['selected_idx']!,
          _selectedIdxMeta,
        ),
      );
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(
        _elapsedMsMeta,
        elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_elapsedMsMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('attempted_at')) {
      context.handle(
        _attemptedAtMeta,
        attemptedAt.isAcceptableOrUnknown(
          data['attempted_at']!,
          _attemptedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attemptedAtMeta);
    }
    if (data.containsKey('study_day')) {
      context.handle(
        _studyDayMeta,
        studyDay.isAcceptableOrUnknown(data['study_day']!, _studyDayMeta),
      );
    } else if (isInserting) {
      context.missing(_studyDayMeta);
    }
    if (data.containsKey('was_first_attempt')) {
      context.handle(
        _wasFirstAttemptMeta,
        wasFirstAttempt.isAcceptableOrUnknown(
          data['was_first_attempt']!,
          _wasFirstAttemptMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wasFirstAttemptMeta);
    }
    if (data.containsKey('was_due')) {
      context.handle(
        _wasDueMeta,
        wasDue.isAcceptableOrUnknown(data['was_due']!, _wasDueMeta),
      );
    } else if (isInserting) {
      context.missing(_wasDueMeta);
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuestionAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionAttempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      selectedIdx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selected_idx'],
      ),
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}confidence'],
      )!,
      elapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_ms'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      attemptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempted_at'],
      )!,
      studyDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}study_day'],
      )!,
      wasFirstAttempt: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}was_first_attempt'],
      )!,
      wasDue: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}was_due'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
    );
  }

  @override
  $QuestionAttemptsTable createAlias(String alias) {
    return $QuestionAttemptsTable(attachedDatabase, alias);
  }
}

class QuestionAttempt extends DataClass implements Insertable<QuestionAttempt> {
  final String id;
  final String? sessionId;
  final String questionId;

  /// 고른 선지 번호. "모르겠어요"로 넘긴 경우 null.
  final int? selectedIdx;
  final bool isCorrect;

  /// [Confidence.code]
  final int confidence;
  final int elapsedMs;

  /// 이 풀이에 매겨진 FSRS 등급.
  final int rating;
  final int attemptedAt;
  final int studyDay;

  /// 이 문항을 처음 푼 풀이인지(오늘의 "신규" 진도 계산용).
  final bool wasFirstAttempt;

  /// 복습 예정일이 된 문항을 푼 풀이인지(오늘의 "복습" 진도 계산용).
  final bool wasDue;
  final bool dirty;
  const QuestionAttempt({
    required this.id,
    this.sessionId,
    required this.questionId,
    this.selectedIdx,
    required this.isCorrect,
    required this.confidence,
    required this.elapsedMs,
    required this.rating,
    required this.attemptedAt,
    required this.studyDay,
    required this.wasFirstAttempt,
    required this.wasDue,
    required this.dirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    map['question_id'] = Variable<String>(questionId);
    if (!nullToAbsent || selectedIdx != null) {
      map['selected_idx'] = Variable<int>(selectedIdx);
    }
    map['is_correct'] = Variable<bool>(isCorrect);
    map['confidence'] = Variable<int>(confidence);
    map['elapsed_ms'] = Variable<int>(elapsedMs);
    map['rating'] = Variable<int>(rating);
    map['attempted_at'] = Variable<int>(attemptedAt);
    map['study_day'] = Variable<int>(studyDay);
    map['was_first_attempt'] = Variable<bool>(wasFirstAttempt);
    map['was_due'] = Variable<bool>(wasDue);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  QuestionAttemptsCompanion toCompanion(bool nullToAbsent) {
    return QuestionAttemptsCompanion(
      id: Value(id),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      questionId: Value(questionId),
      selectedIdx: selectedIdx == null && nullToAbsent
          ? const Value.absent()
          : Value(selectedIdx),
      isCorrect: Value(isCorrect),
      confidence: Value(confidence),
      elapsedMs: Value(elapsedMs),
      rating: Value(rating),
      attemptedAt: Value(attemptedAt),
      studyDay: Value(studyDay),
      wasFirstAttempt: Value(wasFirstAttempt),
      wasDue: Value(wasDue),
      dirty: Value(dirty),
    );
  }

  factory QuestionAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionAttempt(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      questionId: serializer.fromJson<String>(json['questionId']),
      selectedIdx: serializer.fromJson<int?>(json['selectedIdx']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      confidence: serializer.fromJson<int>(json['confidence']),
      elapsedMs: serializer.fromJson<int>(json['elapsedMs']),
      rating: serializer.fromJson<int>(json['rating']),
      attemptedAt: serializer.fromJson<int>(json['attemptedAt']),
      studyDay: serializer.fromJson<int>(json['studyDay']),
      wasFirstAttempt: serializer.fromJson<bool>(json['wasFirstAttempt']),
      wasDue: serializer.fromJson<bool>(json['wasDue']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String?>(sessionId),
      'questionId': serializer.toJson<String>(questionId),
      'selectedIdx': serializer.toJson<int?>(selectedIdx),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'confidence': serializer.toJson<int>(confidence),
      'elapsedMs': serializer.toJson<int>(elapsedMs),
      'rating': serializer.toJson<int>(rating),
      'attemptedAt': serializer.toJson<int>(attemptedAt),
      'studyDay': serializer.toJson<int>(studyDay),
      'wasFirstAttempt': serializer.toJson<bool>(wasFirstAttempt),
      'wasDue': serializer.toJson<bool>(wasDue),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  QuestionAttempt copyWith({
    String? id,
    Value<String?> sessionId = const Value.absent(),
    String? questionId,
    Value<int?> selectedIdx = const Value.absent(),
    bool? isCorrect,
    int? confidence,
    int? elapsedMs,
    int? rating,
    int? attemptedAt,
    int? studyDay,
    bool? wasFirstAttempt,
    bool? wasDue,
    bool? dirty,
  }) => QuestionAttempt(
    id: id ?? this.id,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    questionId: questionId ?? this.questionId,
    selectedIdx: selectedIdx.present ? selectedIdx.value : this.selectedIdx,
    isCorrect: isCorrect ?? this.isCorrect,
    confidence: confidence ?? this.confidence,
    elapsedMs: elapsedMs ?? this.elapsedMs,
    rating: rating ?? this.rating,
    attemptedAt: attemptedAt ?? this.attemptedAt,
    studyDay: studyDay ?? this.studyDay,
    wasFirstAttempt: wasFirstAttempt ?? this.wasFirstAttempt,
    wasDue: wasDue ?? this.wasDue,
    dirty: dirty ?? this.dirty,
  );
  QuestionAttempt copyWithCompanion(QuestionAttemptsCompanion data) {
    return QuestionAttempt(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      selectedIdx: data.selectedIdx.present
          ? data.selectedIdx.value
          : this.selectedIdx,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
      rating: data.rating.present ? data.rating.value : this.rating,
      attemptedAt: data.attemptedAt.present
          ? data.attemptedAt.value
          : this.attemptedAt,
      studyDay: data.studyDay.present ? data.studyDay.value : this.studyDay,
      wasFirstAttempt: data.wasFirstAttempt.present
          ? data.wasFirstAttempt.value
          : this.wasFirstAttempt,
      wasDue: data.wasDue.present ? data.wasDue.value : this.wasDue,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionAttempt(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('questionId: $questionId, ')
          ..write('selectedIdx: $selectedIdx, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('confidence: $confidence, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('rating: $rating, ')
          ..write('attemptedAt: $attemptedAt, ')
          ..write('studyDay: $studyDay, ')
          ..write('wasFirstAttempt: $wasFirstAttempt, ')
          ..write('wasDue: $wasDue, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    questionId,
    selectedIdx,
    isCorrect,
    confidence,
    elapsedMs,
    rating,
    attemptedAt,
    studyDay,
    wasFirstAttempt,
    wasDue,
    dirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionAttempt &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.questionId == this.questionId &&
          other.selectedIdx == this.selectedIdx &&
          other.isCorrect == this.isCorrect &&
          other.confidence == this.confidence &&
          other.elapsedMs == this.elapsedMs &&
          other.rating == this.rating &&
          other.attemptedAt == this.attemptedAt &&
          other.studyDay == this.studyDay &&
          other.wasFirstAttempt == this.wasFirstAttempt &&
          other.wasDue == this.wasDue &&
          other.dirty == this.dirty);
}

class QuestionAttemptsCompanion extends UpdateCompanion<QuestionAttempt> {
  final Value<String> id;
  final Value<String?> sessionId;
  final Value<String> questionId;
  final Value<int?> selectedIdx;
  final Value<bool> isCorrect;
  final Value<int> confidence;
  final Value<int> elapsedMs;
  final Value<int> rating;
  final Value<int> attemptedAt;
  final Value<int> studyDay;
  final Value<bool> wasFirstAttempt;
  final Value<bool> wasDue;
  final Value<bool> dirty;
  final Value<int> rowid;
  const QuestionAttemptsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.selectedIdx = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.confidence = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.rating = const Value.absent(),
    this.attemptedAt = const Value.absent(),
    this.studyDay = const Value.absent(),
    this.wasFirstAttempt = const Value.absent(),
    this.wasDue = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionAttemptsCompanion.insert({
    required String id,
    this.sessionId = const Value.absent(),
    required String questionId,
    this.selectedIdx = const Value.absent(),
    required bool isCorrect,
    required int confidence,
    required int elapsedMs,
    required int rating,
    required int attemptedAt,
    required int studyDay,
    required bool wasFirstAttempt,
    required bool wasDue,
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       questionId = Value(questionId),
       isCorrect = Value(isCorrect),
       confidence = Value(confidence),
       elapsedMs = Value(elapsedMs),
       rating = Value(rating),
       attemptedAt = Value(attemptedAt),
       studyDay = Value(studyDay),
       wasFirstAttempt = Value(wasFirstAttempt),
       wasDue = Value(wasDue);
  static Insertable<QuestionAttempt> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? questionId,
    Expression<int>? selectedIdx,
    Expression<bool>? isCorrect,
    Expression<int>? confidence,
    Expression<int>? elapsedMs,
    Expression<int>? rating,
    Expression<int>? attemptedAt,
    Expression<int>? studyDay,
    Expression<bool>? wasFirstAttempt,
    Expression<bool>? wasDue,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (questionId != null) 'question_id': questionId,
      if (selectedIdx != null) 'selected_idx': selectedIdx,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (confidence != null) 'confidence': confidence,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
      if (rating != null) 'rating': rating,
      if (attemptedAt != null) 'attempted_at': attemptedAt,
      if (studyDay != null) 'study_day': studyDay,
      if (wasFirstAttempt != null) 'was_first_attempt': wasFirstAttempt,
      if (wasDue != null) 'was_due': wasDue,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionAttemptsCompanion copyWith({
    Value<String>? id,
    Value<String?>? sessionId,
    Value<String>? questionId,
    Value<int?>? selectedIdx,
    Value<bool>? isCorrect,
    Value<int>? confidence,
    Value<int>? elapsedMs,
    Value<int>? rating,
    Value<int>? attemptedAt,
    Value<int>? studyDay,
    Value<bool>? wasFirstAttempt,
    Value<bool>? wasDue,
    Value<bool>? dirty,
    Value<int>? rowid,
  }) {
    return QuestionAttemptsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      questionId: questionId ?? this.questionId,
      selectedIdx: selectedIdx ?? this.selectedIdx,
      isCorrect: isCorrect ?? this.isCorrect,
      confidence: confidence ?? this.confidence,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      rating: rating ?? this.rating,
      attemptedAt: attemptedAt ?? this.attemptedAt,
      studyDay: studyDay ?? this.studyDay,
      wasFirstAttempt: wasFirstAttempt ?? this.wasFirstAttempt,
      wasDue: wasDue ?? this.wasDue,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (selectedIdx.present) {
      map['selected_idx'] = Variable<int>(selectedIdx.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<int>(confidence.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (attemptedAt.present) {
      map['attempted_at'] = Variable<int>(attemptedAt.value);
    }
    if (studyDay.present) {
      map['study_day'] = Variable<int>(studyDay.value);
    }
    if (wasFirstAttempt.present) {
      map['was_first_attempt'] = Variable<bool>(wasFirstAttempt.value);
    }
    if (wasDue.present) {
      map['was_due'] = Variable<bool>(wasDue.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('questionId: $questionId, ')
          ..write('selectedIdx: $selectedIdx, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('confidence: $confidence, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('rating: $rating, ')
          ..write('attemptedAt: $attemptedAt, ')
          ..write('studyDay: $studyDay, ')
          ..write('wasFirstAttempt: $wasFirstAttempt, ')
          ..write('wasDue: $wasDue, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewItemsTable extends ReviewItems
    with TableInfo<$ReviewItemsTable, ReviewItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemTypeMeta = const VerificationMeta(
    'itemType',
  );
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
    'item_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewDayMeta = const VerificationMeta(
    'lastReviewDay',
  );
  @override
  late final GeneratedColumn<int> lastReviewDay = GeneratedColumn<int>(
    'last_review_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<int> lastReviewedAt = GeneratedColumn<int>(
    'last_reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wrongCountMeta = const VerificationMeta(
    'wrongCount',
  );
  @override
  late final GeneratedColumn<int> wrongCount = GeneratedColumn<int>(
    'wrong_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _consecutiveCorrectMeta =
      const VerificationMeta('consecutiveCorrect');
  @override
  late final GeneratedColumn<int> consecutiveCorrect = GeneratedColumn<int>(
    'consecutive_correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastRatingMeta = const VerificationMeta(
    'lastRating',
  );
  @override
  late final GeneratedColumn<int> lastRating = GeneratedColumn<int>(
    'last_rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastConfidenceMeta = const VerificationMeta(
    'lastConfidence',
  );
  @override
  late final GeneratedColumn<int> lastConfidence = GeneratedColumn<int>(
    'last_confidence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastCorrectMeta = const VerificationMeta(
    'lastCorrect',
  );
  @override
  late final GeneratedColumn<bool> lastCorrect = GeneratedColumn<bool>(
    'last_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("last_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemType,
    itemId,
    stability,
    difficulty,
    dueDay,
    lastReviewDay,
    lastReviewedAt,
    reps,
    lapses,
    wrongCount,
    consecutiveCorrect,
    lastRating,
    lastConfidence,
    lastCorrect,
    updatedAt,
    dirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_type')) {
      context.handle(
        _itemTypeMeta,
        itemType.isAcceptableOrUnknown(data['item_type']!, _itemTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_itemTypeMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    } else if (isInserting) {
      context.missing(_stabilityMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
    }
    if (data.containsKey('last_review_day')) {
      context.handle(
        _lastReviewDayMeta,
        lastReviewDay.isAcceptableOrUnknown(
          data['last_review_day']!,
          _lastReviewDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastReviewDayMeta);
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastReviewedAtMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    } else if (isInserting) {
      context.missing(_lapsesMeta);
    }
    if (data.containsKey('wrong_count')) {
      context.handle(
        _wrongCountMeta,
        wrongCount.isAcceptableOrUnknown(data['wrong_count']!, _wrongCountMeta),
      );
    } else if (isInserting) {
      context.missing(_wrongCountMeta);
    }
    if (data.containsKey('consecutive_correct')) {
      context.handle(
        _consecutiveCorrectMeta,
        consecutiveCorrect.isAcceptableOrUnknown(
          data['consecutive_correct']!,
          _consecutiveCorrectMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consecutiveCorrectMeta);
    }
    if (data.containsKey('last_rating')) {
      context.handle(
        _lastRatingMeta,
        lastRating.isAcceptableOrUnknown(data['last_rating']!, _lastRatingMeta),
      );
    } else if (isInserting) {
      context.missing(_lastRatingMeta);
    }
    if (data.containsKey('last_confidence')) {
      context.handle(
        _lastConfidenceMeta,
        lastConfidence.isAcceptableOrUnknown(
          data['last_confidence']!,
          _lastConfidenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastConfidenceMeta);
    }
    if (data.containsKey('last_correct')) {
      context.handle(
        _lastCorrectMeta,
        lastCorrect.isAcceptableOrUnknown(
          data['last_correct']!,
          _lastCorrectMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastCorrectMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemType, itemId};
  @override
  ReviewItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewItem(
      itemType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_type'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      lastReviewDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_review_day'],
      )!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_reviewed_at'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      wrongCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wrong_count'],
      )!,
      consecutiveCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}consecutive_correct'],
      )!,
      lastRating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_rating'],
      )!,
      lastConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_confidence'],
      )!,
      lastCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}last_correct'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
    );
  }

  @override
  $ReviewItemsTable createAlias(String alias) {
    return $ReviewItemsTable(attachedDatabase, alias);
  }
}

class ReviewItem extends DataClass implements Insertable<ReviewItem> {
  final String itemType;
  final String itemId;
  final double stability;
  final double difficulty;
  final int dueDay;
  final int lastReviewDay;
  final int lastReviewedAt;
  final int reps;
  final int lapses;
  final int wrongCount;
  final int consecutiveCorrect;
  final int lastRating;
  final int lastConfidence;
  final bool lastCorrect;
  final int updatedAt;
  final bool dirty;
  const ReviewItem({
    required this.itemType,
    required this.itemId,
    required this.stability,
    required this.difficulty,
    required this.dueDay,
    required this.lastReviewDay,
    required this.lastReviewedAt,
    required this.reps,
    required this.lapses,
    required this.wrongCount,
    required this.consecutiveCorrect,
    required this.lastRating,
    required this.lastConfidence,
    required this.lastCorrect,
    required this.updatedAt,
    required this.dirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_type'] = Variable<String>(itemType);
    map['item_id'] = Variable<String>(itemId);
    map['stability'] = Variable<double>(stability);
    map['difficulty'] = Variable<double>(difficulty);
    map['due_day'] = Variable<int>(dueDay);
    map['last_review_day'] = Variable<int>(lastReviewDay);
    map['last_reviewed_at'] = Variable<int>(lastReviewedAt);
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    map['wrong_count'] = Variable<int>(wrongCount);
    map['consecutive_correct'] = Variable<int>(consecutiveCorrect);
    map['last_rating'] = Variable<int>(lastRating);
    map['last_confidence'] = Variable<int>(lastConfidence);
    map['last_correct'] = Variable<bool>(lastCorrect);
    map['updated_at'] = Variable<int>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  ReviewItemsCompanion toCompanion(bool nullToAbsent) {
    return ReviewItemsCompanion(
      itemType: Value(itemType),
      itemId: Value(itemId),
      stability: Value(stability),
      difficulty: Value(difficulty),
      dueDay: Value(dueDay),
      lastReviewDay: Value(lastReviewDay),
      lastReviewedAt: Value(lastReviewedAt),
      reps: Value(reps),
      lapses: Value(lapses),
      wrongCount: Value(wrongCount),
      consecutiveCorrect: Value(consecutiveCorrect),
      lastRating: Value(lastRating),
      lastConfidence: Value(lastConfidence),
      lastCorrect: Value(lastCorrect),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
    );
  }

  factory ReviewItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewItem(
      itemType: serializer.fromJson<String>(json['itemType']),
      itemId: serializer.fromJson<String>(json['itemId']),
      stability: serializer.fromJson<double>(json['stability']),
      difficulty: serializer.fromJson<double>(json['difficulty']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      lastReviewDay: serializer.fromJson<int>(json['lastReviewDay']),
      lastReviewedAt: serializer.fromJson<int>(json['lastReviewedAt']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
      wrongCount: serializer.fromJson<int>(json['wrongCount']),
      consecutiveCorrect: serializer.fromJson<int>(json['consecutiveCorrect']),
      lastRating: serializer.fromJson<int>(json['lastRating']),
      lastConfidence: serializer.fromJson<int>(json['lastConfidence']),
      lastCorrect: serializer.fromJson<bool>(json['lastCorrect']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemType': serializer.toJson<String>(itemType),
      'itemId': serializer.toJson<String>(itemId),
      'stability': serializer.toJson<double>(stability),
      'difficulty': serializer.toJson<double>(difficulty),
      'dueDay': serializer.toJson<int>(dueDay),
      'lastReviewDay': serializer.toJson<int>(lastReviewDay),
      'lastReviewedAt': serializer.toJson<int>(lastReviewedAt),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
      'wrongCount': serializer.toJson<int>(wrongCount),
      'consecutiveCorrect': serializer.toJson<int>(consecutiveCorrect),
      'lastRating': serializer.toJson<int>(lastRating),
      'lastConfidence': serializer.toJson<int>(lastConfidence),
      'lastCorrect': serializer.toJson<bool>(lastCorrect),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  ReviewItem copyWith({
    String? itemType,
    String? itemId,
    double? stability,
    double? difficulty,
    int? dueDay,
    int? lastReviewDay,
    int? lastReviewedAt,
    int? reps,
    int? lapses,
    int? wrongCount,
    int? consecutiveCorrect,
    int? lastRating,
    int? lastConfidence,
    bool? lastCorrect,
    int? updatedAt,
    bool? dirty,
  }) => ReviewItem(
    itemType: itemType ?? this.itemType,
    itemId: itemId ?? this.itemId,
    stability: stability ?? this.stability,
    difficulty: difficulty ?? this.difficulty,
    dueDay: dueDay ?? this.dueDay,
    lastReviewDay: lastReviewDay ?? this.lastReviewDay,
    lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
    wrongCount: wrongCount ?? this.wrongCount,
    consecutiveCorrect: consecutiveCorrect ?? this.consecutiveCorrect,
    lastRating: lastRating ?? this.lastRating,
    lastConfidence: lastConfidence ?? this.lastConfidence,
    lastCorrect: lastCorrect ?? this.lastCorrect,
    updatedAt: updatedAt ?? this.updatedAt,
    dirty: dirty ?? this.dirty,
  );
  ReviewItem copyWithCompanion(ReviewItemsCompanion data) {
    return ReviewItem(
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      lastReviewDay: data.lastReviewDay.present
          ? data.lastReviewDay.value
          : this.lastReviewDay,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      wrongCount: data.wrongCount.present
          ? data.wrongCount.value
          : this.wrongCount,
      consecutiveCorrect: data.consecutiveCorrect.present
          ? data.consecutiveCorrect.value
          : this.consecutiveCorrect,
      lastRating: data.lastRating.present
          ? data.lastRating.value
          : this.lastRating,
      lastConfidence: data.lastConfidence.present
          ? data.lastConfidence.value
          : this.lastConfidence,
      lastCorrect: data.lastCorrect.present
          ? data.lastCorrect.value
          : this.lastCorrect,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewItem(')
          ..write('itemType: $itemType, ')
          ..write('itemId: $itemId, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('dueDay: $dueDay, ')
          ..write('lastReviewDay: $lastReviewDay, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('consecutiveCorrect: $consecutiveCorrect, ')
          ..write('lastRating: $lastRating, ')
          ..write('lastConfidence: $lastConfidence, ')
          ..write('lastCorrect: $lastCorrect, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    itemType,
    itemId,
    stability,
    difficulty,
    dueDay,
    lastReviewDay,
    lastReviewedAt,
    reps,
    lapses,
    wrongCount,
    consecutiveCorrect,
    lastRating,
    lastConfidence,
    lastCorrect,
    updatedAt,
    dirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewItem &&
          other.itemType == this.itemType &&
          other.itemId == this.itemId &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.dueDay == this.dueDay &&
          other.lastReviewDay == this.lastReviewDay &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.reps == this.reps &&
          other.lapses == this.lapses &&
          other.wrongCount == this.wrongCount &&
          other.consecutiveCorrect == this.consecutiveCorrect &&
          other.lastRating == this.lastRating &&
          other.lastConfidence == this.lastConfidence &&
          other.lastCorrect == this.lastCorrect &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty);
}

class ReviewItemsCompanion extends UpdateCompanion<ReviewItem> {
  final Value<String> itemType;
  final Value<String> itemId;
  final Value<double> stability;
  final Value<double> difficulty;
  final Value<int> dueDay;
  final Value<int> lastReviewDay;
  final Value<int> lastReviewedAt;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<int> wrongCount;
  final Value<int> consecutiveCorrect;
  final Value<int> lastRating;
  final Value<int> lastConfidence;
  final Value<bool> lastCorrect;
  final Value<int> updatedAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const ReviewItemsCompanion({
    this.itemType = const Value.absent(),
    this.itemId = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.lastReviewDay = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.wrongCount = const Value.absent(),
    this.consecutiveCorrect = const Value.absent(),
    this.lastRating = const Value.absent(),
    this.lastConfidence = const Value.absent(),
    this.lastCorrect = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewItemsCompanion.insert({
    required String itemType,
    required String itemId,
    required double stability,
    required double difficulty,
    required int dueDay,
    required int lastReviewDay,
    required int lastReviewedAt,
    required int reps,
    required int lapses,
    required int wrongCount,
    required int consecutiveCorrect,
    required int lastRating,
    required int lastConfidence,
    required bool lastCorrect,
    required int updatedAt,
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : itemType = Value(itemType),
       itemId = Value(itemId),
       stability = Value(stability),
       difficulty = Value(difficulty),
       dueDay = Value(dueDay),
       lastReviewDay = Value(lastReviewDay),
       lastReviewedAt = Value(lastReviewedAt),
       reps = Value(reps),
       lapses = Value(lapses),
       wrongCount = Value(wrongCount),
       consecutiveCorrect = Value(consecutiveCorrect),
       lastRating = Value(lastRating),
       lastConfidence = Value(lastConfidence),
       lastCorrect = Value(lastCorrect),
       updatedAt = Value(updatedAt);
  static Insertable<ReviewItem> custom({
    Expression<String>? itemType,
    Expression<String>? itemId,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<int>? dueDay,
    Expression<int>? lastReviewDay,
    Expression<int>? lastReviewedAt,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<int>? wrongCount,
    Expression<int>? consecutiveCorrect,
    Expression<int>? lastRating,
    Expression<int>? lastConfidence,
    Expression<bool>? lastCorrect,
    Expression<int>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemType != null) 'item_type': itemType,
      if (itemId != null) 'item_id': itemId,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (dueDay != null) 'due_day': dueDay,
      if (lastReviewDay != null) 'last_review_day': lastReviewDay,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (wrongCount != null) 'wrong_count': wrongCount,
      if (consecutiveCorrect != null) 'consecutive_correct': consecutiveCorrect,
      if (lastRating != null) 'last_rating': lastRating,
      if (lastConfidence != null) 'last_confidence': lastConfidence,
      if (lastCorrect != null) 'last_correct': lastCorrect,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewItemsCompanion copyWith({
    Value<String>? itemType,
    Value<String>? itemId,
    Value<double>? stability,
    Value<double>? difficulty,
    Value<int>? dueDay,
    Value<int>? lastReviewDay,
    Value<int>? lastReviewedAt,
    Value<int>? reps,
    Value<int>? lapses,
    Value<int>? wrongCount,
    Value<int>? consecutiveCorrect,
    Value<int>? lastRating,
    Value<int>? lastConfidence,
    Value<bool>? lastCorrect,
    Value<int>? updatedAt,
    Value<bool>? dirty,
    Value<int>? rowid,
  }) {
    return ReviewItemsCompanion(
      itemType: itemType ?? this.itemType,
      itemId: itemId ?? this.itemId,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      dueDay: dueDay ?? this.dueDay,
      lastReviewDay: lastReviewDay ?? this.lastReviewDay,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      wrongCount: wrongCount ?? this.wrongCount,
      consecutiveCorrect: consecutiveCorrect ?? this.consecutiveCorrect,
      lastRating: lastRating ?? this.lastRating,
      lastConfidence: lastConfidence ?? this.lastConfidence,
      lastCorrect: lastCorrect ?? this.lastCorrect,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemType.present) {
      map['item_type'] = Variable<String>(itemType.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (lastReviewDay.present) {
      map['last_review_day'] = Variable<int>(lastReviewDay.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<int>(lastReviewedAt.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (wrongCount.present) {
      map['wrong_count'] = Variable<int>(wrongCount.value);
    }
    if (consecutiveCorrect.present) {
      map['consecutive_correct'] = Variable<int>(consecutiveCorrect.value);
    }
    if (lastRating.present) {
      map['last_rating'] = Variable<int>(lastRating.value);
    }
    if (lastConfidence.present) {
      map['last_confidence'] = Variable<int>(lastConfidence.value);
    }
    if (lastCorrect.present) {
      map['last_correct'] = Variable<bool>(lastCorrect.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewItemsCompanion(')
          ..write('itemType: $itemType, ')
          ..write('itemId: $itemId, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('dueDay: $dueDay, ')
          ..write('lastReviewDay: $lastReviewDay, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('consecutiveCorrect: $consecutiveCorrect, ')
          ..write('lastRating: $lastRating, ')
          ..write('lastConfidence: $lastConfidence, ')
          ..write('lastCorrect: $lastCorrect, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewLogsTable extends ReviewLogs
    with TableInfo<$ReviewLogsTable, ReviewLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemTypeMeta = const VerificationMeta(
    'itemType',
  );
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
    'item_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptIdMeta = const VerificationMeta(
    'attemptId',
  );
  @override
  late final GeneratedColumn<String> attemptId = GeneratedColumn<String>(
    'attempt_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedDaysMeta = const VerificationMeta(
    'elapsedDays',
  );
  @override
  late final GeneratedColumn<int> elapsedDays = GeneratedColumn<int>(
    'elapsed_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledDaysMeta = const VerificationMeta(
    'scheduledDays',
  );
  @override
  late final GeneratedColumn<int> scheduledDays = GeneratedColumn<int>(
    'scheduled_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stabilityBeforeMeta = const VerificationMeta(
    'stabilityBefore',
  );
  @override
  late final GeneratedColumn<double> stabilityBefore = GeneratedColumn<double>(
    'stability_before',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyBeforeMeta = const VerificationMeta(
    'difficultyBefore',
  );
  @override
  late final GeneratedColumn<double> difficultyBefore = GeneratedColumn<double>(
    'difficulty_before',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stabilityAfterMeta = const VerificationMeta(
    'stabilityAfter',
  );
  @override
  late final GeneratedColumn<double> stabilityAfter = GeneratedColumn<double>(
    'stability_after',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyAfterMeta = const VerificationMeta(
    'difficultyAfter',
  );
  @override
  late final GeneratedColumn<double> difficultyAfter = GeneratedColumn<double>(
    'difficulty_after',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _retrievabilityBeforeMeta =
      const VerificationMeta('retrievabilityBefore');
  @override
  late final GeneratedColumn<double> retrievabilityBefore =
      GeneratedColumn<double>(
        'retrievability_before',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _desiredRetentionMeta = const VerificationMeta(
    'desiredRetention',
  );
  @override
  late final GeneratedColumn<double> desiredRetention = GeneratedColumn<double>(
    'desired_retention',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<int> reviewedAt = GeneratedColumn<int>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studyDayMeta = const VerificationMeta(
    'studyDay',
  );
  @override
  late final GeneratedColumn<int> studyDay = GeneratedColumn<int>(
    'study_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemType,
    itemId,
    attemptId,
    rating,
    elapsedDays,
    scheduledDays,
    stabilityBefore,
    difficultyBefore,
    stabilityAfter,
    difficultyAfter,
    retrievabilityBefore,
    desiredRetention,
    reviewedAt,
    studyDay,
    dirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_type')) {
      context.handle(
        _itemTypeMeta,
        itemType.isAcceptableOrUnknown(data['item_type']!, _itemTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_itemTypeMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('attempt_id')) {
      context.handle(
        _attemptIdMeta,
        attemptId.isAcceptableOrUnknown(data['attempt_id']!, _attemptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptIdMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('elapsed_days')) {
      context.handle(
        _elapsedDaysMeta,
        elapsedDays.isAcceptableOrUnknown(
          data['elapsed_days']!,
          _elapsedDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_elapsedDaysMeta);
    }
    if (data.containsKey('scheduled_days')) {
      context.handle(
        _scheduledDaysMeta,
        scheduledDays.isAcceptableOrUnknown(
          data['scheduled_days']!,
          _scheduledDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledDaysMeta);
    }
    if (data.containsKey('stability_before')) {
      context.handle(
        _stabilityBeforeMeta,
        stabilityBefore.isAcceptableOrUnknown(
          data['stability_before']!,
          _stabilityBeforeMeta,
        ),
      );
    }
    if (data.containsKey('difficulty_before')) {
      context.handle(
        _difficultyBeforeMeta,
        difficultyBefore.isAcceptableOrUnknown(
          data['difficulty_before']!,
          _difficultyBeforeMeta,
        ),
      );
    }
    if (data.containsKey('stability_after')) {
      context.handle(
        _stabilityAfterMeta,
        stabilityAfter.isAcceptableOrUnknown(
          data['stability_after']!,
          _stabilityAfterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stabilityAfterMeta);
    }
    if (data.containsKey('difficulty_after')) {
      context.handle(
        _difficultyAfterMeta,
        difficultyAfter.isAcceptableOrUnknown(
          data['difficulty_after']!,
          _difficultyAfterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_difficultyAfterMeta);
    }
    if (data.containsKey('retrievability_before')) {
      context.handle(
        _retrievabilityBeforeMeta,
        retrievabilityBefore.isAcceptableOrUnknown(
          data['retrievability_before']!,
          _retrievabilityBeforeMeta,
        ),
      );
    }
    if (data.containsKey('desired_retention')) {
      context.handle(
        _desiredRetentionMeta,
        desiredRetention.isAcceptableOrUnknown(
          data['desired_retention']!,
          _desiredRetentionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_desiredRetentionMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('study_day')) {
      context.handle(
        _studyDayMeta,
        studyDay.isAcceptableOrUnknown(data['study_day']!, _studyDayMeta),
      );
    } else if (isInserting) {
      context.missing(_studyDayMeta);
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_type'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      attemptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attempt_id'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      elapsedDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_days'],
      )!,
      scheduledDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_days'],
      )!,
      stabilityBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability_before'],
      ),
      difficultyBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty_before'],
      ),
      stabilityAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability_after'],
      )!,
      difficultyAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty_after'],
      )!,
      retrievabilityBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}retrievability_before'],
      ),
      desiredRetention: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}desired_retention'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviewed_at'],
      )!,
      studyDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}study_day'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
    );
  }

  @override
  $ReviewLogsTable createAlias(String alias) {
    return $ReviewLogsTable(attachedDatabase, alias);
  }
}

class ReviewLog extends DataClass implements Insertable<ReviewLog> {
  final String id;
  final String itemType;
  final String itemId;
  final String attemptId;
  final int rating;
  final int elapsedDays;
  final int scheduledDays;
  final double? stabilityBefore;
  final double? difficultyBefore;
  final double stabilityAfter;
  final double difficultyAfter;
  final double? retrievabilityBefore;
  final double desiredRetention;
  final int reviewedAt;
  final int studyDay;
  final bool dirty;
  const ReviewLog({
    required this.id,
    required this.itemType,
    required this.itemId,
    required this.attemptId,
    required this.rating,
    required this.elapsedDays,
    required this.scheduledDays,
    this.stabilityBefore,
    this.difficultyBefore,
    required this.stabilityAfter,
    required this.difficultyAfter,
    this.retrievabilityBefore,
    required this.desiredRetention,
    required this.reviewedAt,
    required this.studyDay,
    required this.dirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_type'] = Variable<String>(itemType);
    map['item_id'] = Variable<String>(itemId);
    map['attempt_id'] = Variable<String>(attemptId);
    map['rating'] = Variable<int>(rating);
    map['elapsed_days'] = Variable<int>(elapsedDays);
    map['scheduled_days'] = Variable<int>(scheduledDays);
    if (!nullToAbsent || stabilityBefore != null) {
      map['stability_before'] = Variable<double>(stabilityBefore);
    }
    if (!nullToAbsent || difficultyBefore != null) {
      map['difficulty_before'] = Variable<double>(difficultyBefore);
    }
    map['stability_after'] = Variable<double>(stabilityAfter);
    map['difficulty_after'] = Variable<double>(difficultyAfter);
    if (!nullToAbsent || retrievabilityBefore != null) {
      map['retrievability_before'] = Variable<double>(retrievabilityBefore);
    }
    map['desired_retention'] = Variable<double>(desiredRetention);
    map['reviewed_at'] = Variable<int>(reviewedAt);
    map['study_day'] = Variable<int>(studyDay);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  ReviewLogsCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogsCompanion(
      id: Value(id),
      itemType: Value(itemType),
      itemId: Value(itemId),
      attemptId: Value(attemptId),
      rating: Value(rating),
      elapsedDays: Value(elapsedDays),
      scheduledDays: Value(scheduledDays),
      stabilityBefore: stabilityBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(stabilityBefore),
      difficultyBefore: difficultyBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(difficultyBefore),
      stabilityAfter: Value(stabilityAfter),
      difficultyAfter: Value(difficultyAfter),
      retrievabilityBefore: retrievabilityBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(retrievabilityBefore),
      desiredRetention: Value(desiredRetention),
      reviewedAt: Value(reviewedAt),
      studyDay: Value(studyDay),
      dirty: Value(dirty),
    );
  }

  factory ReviewLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLog(
      id: serializer.fromJson<String>(json['id']),
      itemType: serializer.fromJson<String>(json['itemType']),
      itemId: serializer.fromJson<String>(json['itemId']),
      attemptId: serializer.fromJson<String>(json['attemptId']),
      rating: serializer.fromJson<int>(json['rating']),
      elapsedDays: serializer.fromJson<int>(json['elapsedDays']),
      scheduledDays: serializer.fromJson<int>(json['scheduledDays']),
      stabilityBefore: serializer.fromJson<double?>(json['stabilityBefore']),
      difficultyBefore: serializer.fromJson<double?>(json['difficultyBefore']),
      stabilityAfter: serializer.fromJson<double>(json['stabilityAfter']),
      difficultyAfter: serializer.fromJson<double>(json['difficultyAfter']),
      retrievabilityBefore: serializer.fromJson<double?>(
        json['retrievabilityBefore'],
      ),
      desiredRetention: serializer.fromJson<double>(json['desiredRetention']),
      reviewedAt: serializer.fromJson<int>(json['reviewedAt']),
      studyDay: serializer.fromJson<int>(json['studyDay']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemType': serializer.toJson<String>(itemType),
      'itemId': serializer.toJson<String>(itemId),
      'attemptId': serializer.toJson<String>(attemptId),
      'rating': serializer.toJson<int>(rating),
      'elapsedDays': serializer.toJson<int>(elapsedDays),
      'scheduledDays': serializer.toJson<int>(scheduledDays),
      'stabilityBefore': serializer.toJson<double?>(stabilityBefore),
      'difficultyBefore': serializer.toJson<double?>(difficultyBefore),
      'stabilityAfter': serializer.toJson<double>(stabilityAfter),
      'difficultyAfter': serializer.toJson<double>(difficultyAfter),
      'retrievabilityBefore': serializer.toJson<double?>(retrievabilityBefore),
      'desiredRetention': serializer.toJson<double>(desiredRetention),
      'reviewedAt': serializer.toJson<int>(reviewedAt),
      'studyDay': serializer.toJson<int>(studyDay),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  ReviewLog copyWith({
    String? id,
    String? itemType,
    String? itemId,
    String? attemptId,
    int? rating,
    int? elapsedDays,
    int? scheduledDays,
    Value<double?> stabilityBefore = const Value.absent(),
    Value<double?> difficultyBefore = const Value.absent(),
    double? stabilityAfter,
    double? difficultyAfter,
    Value<double?> retrievabilityBefore = const Value.absent(),
    double? desiredRetention,
    int? reviewedAt,
    int? studyDay,
    bool? dirty,
  }) => ReviewLog(
    id: id ?? this.id,
    itemType: itemType ?? this.itemType,
    itemId: itemId ?? this.itemId,
    attemptId: attemptId ?? this.attemptId,
    rating: rating ?? this.rating,
    elapsedDays: elapsedDays ?? this.elapsedDays,
    scheduledDays: scheduledDays ?? this.scheduledDays,
    stabilityBefore: stabilityBefore.present
        ? stabilityBefore.value
        : this.stabilityBefore,
    difficultyBefore: difficultyBefore.present
        ? difficultyBefore.value
        : this.difficultyBefore,
    stabilityAfter: stabilityAfter ?? this.stabilityAfter,
    difficultyAfter: difficultyAfter ?? this.difficultyAfter,
    retrievabilityBefore: retrievabilityBefore.present
        ? retrievabilityBefore.value
        : this.retrievabilityBefore,
    desiredRetention: desiredRetention ?? this.desiredRetention,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    studyDay: studyDay ?? this.studyDay,
    dirty: dirty ?? this.dirty,
  );
  ReviewLog copyWithCompanion(ReviewLogsCompanion data) {
    return ReviewLog(
      id: data.id.present ? data.id.value : this.id,
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      attemptId: data.attemptId.present ? data.attemptId.value : this.attemptId,
      rating: data.rating.present ? data.rating.value : this.rating,
      elapsedDays: data.elapsedDays.present
          ? data.elapsedDays.value
          : this.elapsedDays,
      scheduledDays: data.scheduledDays.present
          ? data.scheduledDays.value
          : this.scheduledDays,
      stabilityBefore: data.stabilityBefore.present
          ? data.stabilityBefore.value
          : this.stabilityBefore,
      difficultyBefore: data.difficultyBefore.present
          ? data.difficultyBefore.value
          : this.difficultyBefore,
      stabilityAfter: data.stabilityAfter.present
          ? data.stabilityAfter.value
          : this.stabilityAfter,
      difficultyAfter: data.difficultyAfter.present
          ? data.difficultyAfter.value
          : this.difficultyAfter,
      retrievabilityBefore: data.retrievabilityBefore.present
          ? data.retrievabilityBefore.value
          : this.retrievabilityBefore,
      desiredRetention: data.desiredRetention.present
          ? data.desiredRetention.value
          : this.desiredRetention,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      studyDay: data.studyDay.present ? data.studyDay.value : this.studyDay,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLog(')
          ..write('id: $id, ')
          ..write('itemType: $itemType, ')
          ..write('itemId: $itemId, ')
          ..write('attemptId: $attemptId, ')
          ..write('rating: $rating, ')
          ..write('elapsedDays: $elapsedDays, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('stabilityBefore: $stabilityBefore, ')
          ..write('difficultyBefore: $difficultyBefore, ')
          ..write('stabilityAfter: $stabilityAfter, ')
          ..write('difficultyAfter: $difficultyAfter, ')
          ..write('retrievabilityBefore: $retrievabilityBefore, ')
          ..write('desiredRetention: $desiredRetention, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('studyDay: $studyDay, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemType,
    itemId,
    attemptId,
    rating,
    elapsedDays,
    scheduledDays,
    stabilityBefore,
    difficultyBefore,
    stabilityAfter,
    difficultyAfter,
    retrievabilityBefore,
    desiredRetention,
    reviewedAt,
    studyDay,
    dirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLog &&
          other.id == this.id &&
          other.itemType == this.itemType &&
          other.itemId == this.itemId &&
          other.attemptId == this.attemptId &&
          other.rating == this.rating &&
          other.elapsedDays == this.elapsedDays &&
          other.scheduledDays == this.scheduledDays &&
          other.stabilityBefore == this.stabilityBefore &&
          other.difficultyBefore == this.difficultyBefore &&
          other.stabilityAfter == this.stabilityAfter &&
          other.difficultyAfter == this.difficultyAfter &&
          other.retrievabilityBefore == this.retrievabilityBefore &&
          other.desiredRetention == this.desiredRetention &&
          other.reviewedAt == this.reviewedAt &&
          other.studyDay == this.studyDay &&
          other.dirty == this.dirty);
}

class ReviewLogsCompanion extends UpdateCompanion<ReviewLog> {
  final Value<String> id;
  final Value<String> itemType;
  final Value<String> itemId;
  final Value<String> attemptId;
  final Value<int> rating;
  final Value<int> elapsedDays;
  final Value<int> scheduledDays;
  final Value<double?> stabilityBefore;
  final Value<double?> difficultyBefore;
  final Value<double> stabilityAfter;
  final Value<double> difficultyAfter;
  final Value<double?> retrievabilityBefore;
  final Value<double> desiredRetention;
  final Value<int> reviewedAt;
  final Value<int> studyDay;
  final Value<bool> dirty;
  final Value<int> rowid;
  const ReviewLogsCompanion({
    this.id = const Value.absent(),
    this.itemType = const Value.absent(),
    this.itemId = const Value.absent(),
    this.attemptId = const Value.absent(),
    this.rating = const Value.absent(),
    this.elapsedDays = const Value.absent(),
    this.scheduledDays = const Value.absent(),
    this.stabilityBefore = const Value.absent(),
    this.difficultyBefore = const Value.absent(),
    this.stabilityAfter = const Value.absent(),
    this.difficultyAfter = const Value.absent(),
    this.retrievabilityBefore = const Value.absent(),
    this.desiredRetention = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.studyDay = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewLogsCompanion.insert({
    required String id,
    required String itemType,
    required String itemId,
    required String attemptId,
    required int rating,
    required int elapsedDays,
    required int scheduledDays,
    this.stabilityBefore = const Value.absent(),
    this.difficultyBefore = const Value.absent(),
    required double stabilityAfter,
    required double difficultyAfter,
    this.retrievabilityBefore = const Value.absent(),
    required double desiredRetention,
    required int reviewedAt,
    required int studyDay,
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemType = Value(itemType),
       itemId = Value(itemId),
       attemptId = Value(attemptId),
       rating = Value(rating),
       elapsedDays = Value(elapsedDays),
       scheduledDays = Value(scheduledDays),
       stabilityAfter = Value(stabilityAfter),
       difficultyAfter = Value(difficultyAfter),
       desiredRetention = Value(desiredRetention),
       reviewedAt = Value(reviewedAt),
       studyDay = Value(studyDay);
  static Insertable<ReviewLog> custom({
    Expression<String>? id,
    Expression<String>? itemType,
    Expression<String>? itemId,
    Expression<String>? attemptId,
    Expression<int>? rating,
    Expression<int>? elapsedDays,
    Expression<int>? scheduledDays,
    Expression<double>? stabilityBefore,
    Expression<double>? difficultyBefore,
    Expression<double>? stabilityAfter,
    Expression<double>? difficultyAfter,
    Expression<double>? retrievabilityBefore,
    Expression<double>? desiredRetention,
    Expression<int>? reviewedAt,
    Expression<int>? studyDay,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemType != null) 'item_type': itemType,
      if (itemId != null) 'item_id': itemId,
      if (attemptId != null) 'attempt_id': attemptId,
      if (rating != null) 'rating': rating,
      if (elapsedDays != null) 'elapsed_days': elapsedDays,
      if (scheduledDays != null) 'scheduled_days': scheduledDays,
      if (stabilityBefore != null) 'stability_before': stabilityBefore,
      if (difficultyBefore != null) 'difficulty_before': difficultyBefore,
      if (stabilityAfter != null) 'stability_after': stabilityAfter,
      if (difficultyAfter != null) 'difficulty_after': difficultyAfter,
      if (retrievabilityBefore != null)
        'retrievability_before': retrievabilityBefore,
      if (desiredRetention != null) 'desired_retention': desiredRetention,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (studyDay != null) 'study_day': studyDay,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? itemType,
    Value<String>? itemId,
    Value<String>? attemptId,
    Value<int>? rating,
    Value<int>? elapsedDays,
    Value<int>? scheduledDays,
    Value<double?>? stabilityBefore,
    Value<double?>? difficultyBefore,
    Value<double>? stabilityAfter,
    Value<double>? difficultyAfter,
    Value<double?>? retrievabilityBefore,
    Value<double>? desiredRetention,
    Value<int>? reviewedAt,
    Value<int>? studyDay,
    Value<bool>? dirty,
    Value<int>? rowid,
  }) {
    return ReviewLogsCompanion(
      id: id ?? this.id,
      itemType: itemType ?? this.itemType,
      itemId: itemId ?? this.itemId,
      attemptId: attemptId ?? this.attemptId,
      rating: rating ?? this.rating,
      elapsedDays: elapsedDays ?? this.elapsedDays,
      scheduledDays: scheduledDays ?? this.scheduledDays,
      stabilityBefore: stabilityBefore ?? this.stabilityBefore,
      difficultyBefore: difficultyBefore ?? this.difficultyBefore,
      stabilityAfter: stabilityAfter ?? this.stabilityAfter,
      difficultyAfter: difficultyAfter ?? this.difficultyAfter,
      retrievabilityBefore: retrievabilityBefore ?? this.retrievabilityBefore,
      desiredRetention: desiredRetention ?? this.desiredRetention,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      studyDay: studyDay ?? this.studyDay,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itemType.present) {
      map['item_type'] = Variable<String>(itemType.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (attemptId.present) {
      map['attempt_id'] = Variable<String>(attemptId.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (elapsedDays.present) {
      map['elapsed_days'] = Variable<int>(elapsedDays.value);
    }
    if (scheduledDays.present) {
      map['scheduled_days'] = Variable<int>(scheduledDays.value);
    }
    if (stabilityBefore.present) {
      map['stability_before'] = Variable<double>(stabilityBefore.value);
    }
    if (difficultyBefore.present) {
      map['difficulty_before'] = Variable<double>(difficultyBefore.value);
    }
    if (stabilityAfter.present) {
      map['stability_after'] = Variable<double>(stabilityAfter.value);
    }
    if (difficultyAfter.present) {
      map['difficulty_after'] = Variable<double>(difficultyAfter.value);
    }
    if (retrievabilityBefore.present) {
      map['retrievability_before'] = Variable<double>(
        retrievabilityBefore.value,
      );
    }
    if (desiredRetention.present) {
      map['desired_retention'] = Variable<double>(desiredRetention.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<int>(reviewedAt.value);
    }
    if (studyDay.present) {
      map['study_day'] = Variable<int>(studyDay.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogsCompanion(')
          ..write('id: $id, ')
          ..write('itemType: $itemType, ')
          ..write('itemId: $itemId, ')
          ..write('attemptId: $attemptId, ')
          ..write('rating: $rating, ')
          ..write('elapsedDays: $elapsedDays, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('stabilityBefore: $stabilityBefore, ')
          ..write('difficultyBefore: $difficultyBefore, ')
          ..write('stabilityAfter: $stabilityAfter, ')
          ..write('difficultyAfter: $difficultyAfter, ')
          ..write('retrievabilityBefore: $retrievabilityBefore, ')
          ..write('desiredRetention: $desiredRetention, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('studyDay: $studyDay, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Bookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    questionId,
    createdAt,
    isDeleted,
    updatedAt,
    dirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {questionId};
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final String questionId;
  final int createdAt;

  /// 해제한 북마크. 동기화를 위해 행을 지우지 않고 표시만 한다.
  final bool isDeleted;
  final int updatedAt;
  final bool dirty;
  const Bookmark({
    required this.questionId,
    required this.createdAt,
    required this.isDeleted,
    required this.updatedAt,
    required this.dirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['question_id'] = Variable<String>(questionId);
    map['created_at'] = Variable<int>(createdAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['updated_at'] = Variable<int>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      questionId: Value(questionId),
      createdAt: Value(createdAt),
      isDeleted: Value(isDeleted),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
    );
  }

  factory Bookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      questionId: serializer.fromJson<String>(json['questionId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'questionId': serializer.toJson<String>(questionId),
      'createdAt': serializer.toJson<int>(createdAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  Bookmark copyWith({
    String? questionId,
    int? createdAt,
    bool? isDeleted,
    int? updatedAt,
    bool? dirty,
  }) => Bookmark(
    questionId: questionId ?? this.questionId,
    createdAt: createdAt ?? this.createdAt,
    isDeleted: isDeleted ?? this.isDeleted,
    updatedAt: updatedAt ?? this.updatedAt,
    dirty: dirty ?? this.dirty,
  );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('questionId: $questionId, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(questionId, createdAt, isDeleted, updatedAt, dirty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.questionId == this.questionId &&
          other.createdAt == this.createdAt &&
          other.isDeleted == this.isDeleted &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<String> questionId;
  final Value<int> createdAt;
  final Value<bool> isDeleted;
  final Value<int> updatedAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const BookmarksCompanion({
    this.questionId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookmarksCompanion.insert({
    required String questionId,
    required int createdAt,
    this.isDeleted = const Value.absent(),
    required int updatedAt,
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : questionId = Value(questionId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Bookmark> custom({
    Expression<String>? questionId,
    Expression<int>? createdAt,
    Expression<bool>? isDeleted,
    Expression<int>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (questionId != null) 'question_id': questionId,
      if (createdAt != null) 'created_at': createdAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookmarksCompanion copyWith({
    Value<String>? questionId,
    Value<int>? createdAt,
    Value<bool>? isDeleted,
    Value<int>? updatedAt,
    Value<bool>? dirty,
    Value<int>? rowid,
  }) {
    return BookmarksCompanion(
      questionId: questionId ?? this.questionId,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('questionId: $questionId, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyPlansTable extends DailyPlans
    with TableInfo<$DailyPlansTable, DailyPlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _studyDayMeta = const VerificationMeta(
    'studyDay',
  );
  @override
  late final GeneratedColumn<int> studyDay = GeneratedColumn<int>(
    'study_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _capacityMeta = const VerificationMeta(
    'capacity',
  );
  @override
  late final GeneratedColumn<int> capacity = GeneratedColumn<int>(
    'capacity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewTargetMeta = const VerificationMeta(
    'reviewTarget',
  );
  @override
  late final GeneratedColumn<int> reviewTarget = GeneratedColumn<int>(
    'review_target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newTargetMeta = const VerificationMeta(
    'newTarget',
  );
  @override
  late final GeneratedColumn<int> newTarget = GeneratedColumn<int>(
    'new_target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deferredReviewsMeta = const VerificationMeta(
    'deferredReviews',
  );
  @override
  late final GeneratedColumn<int> deferredReviews = GeneratedColumn<int>(
    'deferred_reviews',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requiredNewPerDayMeta = const VerificationMeta(
    'requiredNewPerDay',
  );
  @override
  late final GeneratedColumn<int> requiredNewPerDay = GeneratedColumn<int>(
    'required_new_per_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondsPerQuestionMeta =
      const VerificationMeta('secondsPerQuestion');
  @override
  late final GeneratedColumn<int> secondsPerQuestion = GeneratedColumn<int>(
    'seconds_per_question',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intensityMeta = const VerificationMeta(
    'intensity',
  );
  @override
  late final GeneratedColumn<String> intensity = GeneratedColumn<String>(
    'intensity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    studyDay,
    capacity,
    reviewTarget,
    newTarget,
    deferredReviews,
    requiredNewPerDay,
    secondsPerQuestion,
    intensity,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyPlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('study_day')) {
      context.handle(
        _studyDayMeta,
        studyDay.isAcceptableOrUnknown(data['study_day']!, _studyDayMeta),
      );
    }
    if (data.containsKey('capacity')) {
      context.handle(
        _capacityMeta,
        capacity.isAcceptableOrUnknown(data['capacity']!, _capacityMeta),
      );
    } else if (isInserting) {
      context.missing(_capacityMeta);
    }
    if (data.containsKey('review_target')) {
      context.handle(
        _reviewTargetMeta,
        reviewTarget.isAcceptableOrUnknown(
          data['review_target']!,
          _reviewTargetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reviewTargetMeta);
    }
    if (data.containsKey('new_target')) {
      context.handle(
        _newTargetMeta,
        newTarget.isAcceptableOrUnknown(data['new_target']!, _newTargetMeta),
      );
    } else if (isInserting) {
      context.missing(_newTargetMeta);
    }
    if (data.containsKey('deferred_reviews')) {
      context.handle(
        _deferredReviewsMeta,
        deferredReviews.isAcceptableOrUnknown(
          data['deferred_reviews']!,
          _deferredReviewsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deferredReviewsMeta);
    }
    if (data.containsKey('required_new_per_day')) {
      context.handle(
        _requiredNewPerDayMeta,
        requiredNewPerDay.isAcceptableOrUnknown(
          data['required_new_per_day']!,
          _requiredNewPerDayMeta,
        ),
      );
    }
    if (data.containsKey('seconds_per_question')) {
      context.handle(
        _secondsPerQuestionMeta,
        secondsPerQuestion.isAcceptableOrUnknown(
          data['seconds_per_question']!,
          _secondsPerQuestionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_secondsPerQuestionMeta);
    }
    if (data.containsKey('intensity')) {
      context.handle(
        _intensityMeta,
        intensity.isAcceptableOrUnknown(data['intensity']!, _intensityMeta),
      );
    } else if (isInserting) {
      context.missing(_intensityMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {studyDay};
  @override
  DailyPlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyPlanRow(
      studyDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}study_day'],
      )!,
      capacity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capacity'],
      )!,
      reviewTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}review_target'],
      )!,
      newTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_target'],
      )!,
      deferredReviews: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deferred_reviews'],
      )!,
      requiredNewPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}required_new_per_day'],
      ),
      secondsPerQuestion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds_per_question'],
      )!,
      intensity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intensity'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DailyPlansTable createAlias(String alias) {
    return $DailyPlansTable(attachedDatabase, alias);
  }
}

class DailyPlanRow extends DataClass implements Insertable<DailyPlanRow> {
  final int studyDay;
  final int capacity;
  final int reviewTarget;
  final int newTarget;
  final int deferredReviews;
  final int? requiredNewPerDay;
  final int secondsPerQuestion;
  final String intensity;
  final int createdAt;
  final int updatedAt;
  const DailyPlanRow({
    required this.studyDay,
    required this.capacity,
    required this.reviewTarget,
    required this.newTarget,
    required this.deferredReviews,
    this.requiredNewPerDay,
    required this.secondsPerQuestion,
    required this.intensity,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['study_day'] = Variable<int>(studyDay);
    map['capacity'] = Variable<int>(capacity);
    map['review_target'] = Variable<int>(reviewTarget);
    map['new_target'] = Variable<int>(newTarget);
    map['deferred_reviews'] = Variable<int>(deferredReviews);
    if (!nullToAbsent || requiredNewPerDay != null) {
      map['required_new_per_day'] = Variable<int>(requiredNewPerDay);
    }
    map['seconds_per_question'] = Variable<int>(secondsPerQuestion);
    map['intensity'] = Variable<String>(intensity);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DailyPlansCompanion toCompanion(bool nullToAbsent) {
    return DailyPlansCompanion(
      studyDay: Value(studyDay),
      capacity: Value(capacity),
      reviewTarget: Value(reviewTarget),
      newTarget: Value(newTarget),
      deferredReviews: Value(deferredReviews),
      requiredNewPerDay: requiredNewPerDay == null && nullToAbsent
          ? const Value.absent()
          : Value(requiredNewPerDay),
      secondsPerQuestion: Value(secondsPerQuestion),
      intensity: Value(intensity),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DailyPlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyPlanRow(
      studyDay: serializer.fromJson<int>(json['studyDay']),
      capacity: serializer.fromJson<int>(json['capacity']),
      reviewTarget: serializer.fromJson<int>(json['reviewTarget']),
      newTarget: serializer.fromJson<int>(json['newTarget']),
      deferredReviews: serializer.fromJson<int>(json['deferredReviews']),
      requiredNewPerDay: serializer.fromJson<int?>(json['requiredNewPerDay']),
      secondsPerQuestion: serializer.fromJson<int>(json['secondsPerQuestion']),
      intensity: serializer.fromJson<String>(json['intensity']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'studyDay': serializer.toJson<int>(studyDay),
      'capacity': serializer.toJson<int>(capacity),
      'reviewTarget': serializer.toJson<int>(reviewTarget),
      'newTarget': serializer.toJson<int>(newTarget),
      'deferredReviews': serializer.toJson<int>(deferredReviews),
      'requiredNewPerDay': serializer.toJson<int?>(requiredNewPerDay),
      'secondsPerQuestion': serializer.toJson<int>(secondsPerQuestion),
      'intensity': serializer.toJson<String>(intensity),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DailyPlanRow copyWith({
    int? studyDay,
    int? capacity,
    int? reviewTarget,
    int? newTarget,
    int? deferredReviews,
    Value<int?> requiredNewPerDay = const Value.absent(),
    int? secondsPerQuestion,
    String? intensity,
    int? createdAt,
    int? updatedAt,
  }) => DailyPlanRow(
    studyDay: studyDay ?? this.studyDay,
    capacity: capacity ?? this.capacity,
    reviewTarget: reviewTarget ?? this.reviewTarget,
    newTarget: newTarget ?? this.newTarget,
    deferredReviews: deferredReviews ?? this.deferredReviews,
    requiredNewPerDay: requiredNewPerDay.present
        ? requiredNewPerDay.value
        : this.requiredNewPerDay,
    secondsPerQuestion: secondsPerQuestion ?? this.secondsPerQuestion,
    intensity: intensity ?? this.intensity,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DailyPlanRow copyWithCompanion(DailyPlansCompanion data) {
    return DailyPlanRow(
      studyDay: data.studyDay.present ? data.studyDay.value : this.studyDay,
      capacity: data.capacity.present ? data.capacity.value : this.capacity,
      reviewTarget: data.reviewTarget.present
          ? data.reviewTarget.value
          : this.reviewTarget,
      newTarget: data.newTarget.present ? data.newTarget.value : this.newTarget,
      deferredReviews: data.deferredReviews.present
          ? data.deferredReviews.value
          : this.deferredReviews,
      requiredNewPerDay: data.requiredNewPerDay.present
          ? data.requiredNewPerDay.value
          : this.requiredNewPerDay,
      secondsPerQuestion: data.secondsPerQuestion.present
          ? data.secondsPerQuestion.value
          : this.secondsPerQuestion,
      intensity: data.intensity.present ? data.intensity.value : this.intensity,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyPlanRow(')
          ..write('studyDay: $studyDay, ')
          ..write('capacity: $capacity, ')
          ..write('reviewTarget: $reviewTarget, ')
          ..write('newTarget: $newTarget, ')
          ..write('deferredReviews: $deferredReviews, ')
          ..write('requiredNewPerDay: $requiredNewPerDay, ')
          ..write('secondsPerQuestion: $secondsPerQuestion, ')
          ..write('intensity: $intensity, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    studyDay,
    capacity,
    reviewTarget,
    newTarget,
    deferredReviews,
    requiredNewPerDay,
    secondsPerQuestion,
    intensity,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyPlanRow &&
          other.studyDay == this.studyDay &&
          other.capacity == this.capacity &&
          other.reviewTarget == this.reviewTarget &&
          other.newTarget == this.newTarget &&
          other.deferredReviews == this.deferredReviews &&
          other.requiredNewPerDay == this.requiredNewPerDay &&
          other.secondsPerQuestion == this.secondsPerQuestion &&
          other.intensity == this.intensity &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DailyPlansCompanion extends UpdateCompanion<DailyPlanRow> {
  final Value<int> studyDay;
  final Value<int> capacity;
  final Value<int> reviewTarget;
  final Value<int> newTarget;
  final Value<int> deferredReviews;
  final Value<int?> requiredNewPerDay;
  final Value<int> secondsPerQuestion;
  final Value<String> intensity;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const DailyPlansCompanion({
    this.studyDay = const Value.absent(),
    this.capacity = const Value.absent(),
    this.reviewTarget = const Value.absent(),
    this.newTarget = const Value.absent(),
    this.deferredReviews = const Value.absent(),
    this.requiredNewPerDay = const Value.absent(),
    this.secondsPerQuestion = const Value.absent(),
    this.intensity = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DailyPlansCompanion.insert({
    this.studyDay = const Value.absent(),
    required int capacity,
    required int reviewTarget,
    required int newTarget,
    required int deferredReviews,
    this.requiredNewPerDay = const Value.absent(),
    required int secondsPerQuestion,
    required String intensity,
    required int createdAt,
    required int updatedAt,
  }) : capacity = Value(capacity),
       reviewTarget = Value(reviewTarget),
       newTarget = Value(newTarget),
       deferredReviews = Value(deferredReviews),
       secondsPerQuestion = Value(secondsPerQuestion),
       intensity = Value(intensity),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DailyPlanRow> custom({
    Expression<int>? studyDay,
    Expression<int>? capacity,
    Expression<int>? reviewTarget,
    Expression<int>? newTarget,
    Expression<int>? deferredReviews,
    Expression<int>? requiredNewPerDay,
    Expression<int>? secondsPerQuestion,
    Expression<String>? intensity,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (studyDay != null) 'study_day': studyDay,
      if (capacity != null) 'capacity': capacity,
      if (reviewTarget != null) 'review_target': reviewTarget,
      if (newTarget != null) 'new_target': newTarget,
      if (deferredReviews != null) 'deferred_reviews': deferredReviews,
      if (requiredNewPerDay != null) 'required_new_per_day': requiredNewPerDay,
      if (secondsPerQuestion != null)
        'seconds_per_question': secondsPerQuestion,
      if (intensity != null) 'intensity': intensity,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DailyPlansCompanion copyWith({
    Value<int>? studyDay,
    Value<int>? capacity,
    Value<int>? reviewTarget,
    Value<int>? newTarget,
    Value<int>? deferredReviews,
    Value<int?>? requiredNewPerDay,
    Value<int>? secondsPerQuestion,
    Value<String>? intensity,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return DailyPlansCompanion(
      studyDay: studyDay ?? this.studyDay,
      capacity: capacity ?? this.capacity,
      reviewTarget: reviewTarget ?? this.reviewTarget,
      newTarget: newTarget ?? this.newTarget,
      deferredReviews: deferredReviews ?? this.deferredReviews,
      requiredNewPerDay: requiredNewPerDay ?? this.requiredNewPerDay,
      secondsPerQuestion: secondsPerQuestion ?? this.secondsPerQuestion,
      intensity: intensity ?? this.intensity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (studyDay.present) {
      map['study_day'] = Variable<int>(studyDay.value);
    }
    if (capacity.present) {
      map['capacity'] = Variable<int>(capacity.value);
    }
    if (reviewTarget.present) {
      map['review_target'] = Variable<int>(reviewTarget.value);
    }
    if (newTarget.present) {
      map['new_target'] = Variable<int>(newTarget.value);
    }
    if (deferredReviews.present) {
      map['deferred_reviews'] = Variable<int>(deferredReviews.value);
    }
    if (requiredNewPerDay.present) {
      map['required_new_per_day'] = Variable<int>(requiredNewPerDay.value);
    }
    if (secondsPerQuestion.present) {
      map['seconds_per_question'] = Variable<int>(secondsPerQuestion.value);
    }
    if (intensity.present) {
      map['intensity'] = Variable<String>(intensity.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyPlansCompanion(')
          ..write('studyDay: $studyDay, ')
          ..write('capacity: $capacity, ')
          ..write('reviewTarget: $reviewTarget, ')
          ..write('newTarget: $newTarget, ')
          ..write('deferredReviews: $deferredReviews, ')
          ..write('requiredNewPerDay: $requiredNewPerDay, ')
          ..write('secondsPerQuestion: $secondsPerQuestion, ')
          ..write('intensity: $intensity, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ContentReportsTable extends ContentReports
    with TableInfo<$ContentReportsTable, ContentReport> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentReportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportTypeMeta = const VerificationMeta(
    'reportType',
  );
  @override
  late final GeneratedColumn<String> reportType = GeneratedColumn<String>(
    'report_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    questionId,
    reportType,
    message,
    createdAt,
    dirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'content_reports';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentReport> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('report_type')) {
      context.handle(
        _reportTypeMeta,
        reportType.isAcceptableOrUnknown(data['report_type']!, _reportTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_reportTypeMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContentReport map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentReport(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      reportType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}report_type'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
    );
  }

  @override
  $ContentReportsTable createAlias(String alias) {
    return $ContentReportsTable(attachedDatabase, alias);
  }
}

class ContentReport extends DataClass implements Insertable<ContentReport> {
  final String id;
  final String questionId;
  final String reportType;
  final String message;
  final int createdAt;
  final bool dirty;
  const ContentReport({
    required this.id,
    required this.questionId,
    required this.reportType,
    required this.message,
    required this.createdAt,
    required this.dirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['question_id'] = Variable<String>(questionId);
    map['report_type'] = Variable<String>(reportType);
    map['message'] = Variable<String>(message);
    map['created_at'] = Variable<int>(createdAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  ContentReportsCompanion toCompanion(bool nullToAbsent) {
    return ContentReportsCompanion(
      id: Value(id),
      questionId: Value(questionId),
      reportType: Value(reportType),
      message: Value(message),
      createdAt: Value(createdAt),
      dirty: Value(dirty),
    );
  }

  factory ContentReport.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentReport(
      id: serializer.fromJson<String>(json['id']),
      questionId: serializer.fromJson<String>(json['questionId']),
      reportType: serializer.fromJson<String>(json['reportType']),
      message: serializer.fromJson<String>(json['message']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'questionId': serializer.toJson<String>(questionId),
      'reportType': serializer.toJson<String>(reportType),
      'message': serializer.toJson<String>(message),
      'createdAt': serializer.toJson<int>(createdAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  ContentReport copyWith({
    String? id,
    String? questionId,
    String? reportType,
    String? message,
    int? createdAt,
    bool? dirty,
  }) => ContentReport(
    id: id ?? this.id,
    questionId: questionId ?? this.questionId,
    reportType: reportType ?? this.reportType,
    message: message ?? this.message,
    createdAt: createdAt ?? this.createdAt,
    dirty: dirty ?? this.dirty,
  );
  ContentReport copyWithCompanion(ContentReportsCompanion data) {
    return ContentReport(
      id: data.id.present ? data.id.value : this.id,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      reportType: data.reportType.present
          ? data.reportType.value
          : this.reportType,
      message: data.message.present ? data.message.value : this.message,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentReport(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('reportType: $reportType, ')
          ..write('message: $message, ')
          ..write('createdAt: $createdAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, questionId, reportType, message, createdAt, dirty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContentReport &&
          other.id == this.id &&
          other.questionId == this.questionId &&
          other.reportType == this.reportType &&
          other.message == this.message &&
          other.createdAt == this.createdAt &&
          other.dirty == this.dirty);
}

class ContentReportsCompanion extends UpdateCompanion<ContentReport> {
  final Value<String> id;
  final Value<String> questionId;
  final Value<String> reportType;
  final Value<String> message;
  final Value<int> createdAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const ContentReportsCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.reportType = const Value.absent(),
    this.message = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContentReportsCompanion.insert({
    required String id,
    required String questionId,
    required String reportType,
    required String message,
    required int createdAt,
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       questionId = Value(questionId),
       reportType = Value(reportType),
       message = Value(message),
       createdAt = Value(createdAt);
  static Insertable<ContentReport> custom({
    Expression<String>? id,
    Expression<String>? questionId,
    Expression<String>? reportType,
    Expression<String>? message,
    Expression<int>? createdAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (reportType != null) 'report_type': reportType,
      if (message != null) 'message': message,
      if (createdAt != null) 'created_at': createdAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContentReportsCompanion copyWith({
    Value<String>? id,
    Value<String>? questionId,
    Value<String>? reportType,
    Value<String>? message,
    Value<int>? createdAt,
    Value<bool>? dirty,
    Value<int>? rowid,
  }) {
    return ContentReportsCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      reportType: reportType ?? this.reportType,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (reportType.present) {
      map['report_type'] = Variable<String>(reportType.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentReportsCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('reportType: $reportType, ')
          ..write('message: $message, ')
          ..write('createdAt: $createdAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ExamTypesTable examTypes = $ExamTypesTable(this);
  late final $ExamVersionsTable examVersions = $ExamVersionsTable(this);
  late final $ExamSessionsTable examSessions = $ExamSessionsTable(this);
  late final $SubjectsTable subjects = $SubjectsTable(this);
  late final $ChaptersTable chapters = $ChaptersTable(this);
  late final $SourcesTable sources = $SourcesTable(this);
  late final $QuestionsTable questions = $QuestionsTable(this);
  late final $QuestionChoicesTable questionChoices = $QuestionChoicesTable(
    this,
  );
  late final $ExplanationsTable explanations = $ExplanationsTable(this);
  late final $UserGoalsTable userGoals = $UserGoalsTable(this);
  late final $StudySessionsTable studySessions = $StudySessionsTable(this);
  late final $QuestionAttemptsTable questionAttempts = $QuestionAttemptsTable(
    this,
  );
  late final $ReviewItemsTable reviewItems = $ReviewItemsTable(this);
  late final $ReviewLogsTable reviewLogs = $ReviewLogsTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $DailyPlansTable dailyPlans = $DailyPlansTable(this);
  late final $ContentReportsTable contentReports = $ContentReportsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final Index idxChaptersSubject = Index(
    'idx_chapters_subject',
    'CREATE INDEX idx_chapters_subject ON chapters (subject_id)',
  );
  late final Index idxQuestionsSubject = Index(
    'idx_questions_subject',
    'CREATE INDEX idx_questions_subject ON questions (subject_id, chapter_id)',
  );
  late final Index idxQuestionsSource = Index(
    'idx_questions_source',
    'CREATE INDEX idx_questions_source ON questions (source_id)',
  );
  late final Index idxChoicesQuestion = Index(
    'idx_choices_question',
    'CREATE INDEX idx_choices_question ON question_choices (question_id)',
  );
  late final Index idxExplanationsQuestion = Index(
    'idx_explanations_question',
    'CREATE INDEX idx_explanations_question ON explanations (question_id)',
  );
  late final Index idxAttemptsQuestion = Index(
    'idx_attempts_question',
    'CREATE INDEX idx_attempts_question ON question_attempts (question_id, attempted_at)',
  );
  late final Index idxAttemptsDay = Index(
    'idx_attempts_day',
    'CREATE INDEX idx_attempts_day ON question_attempts (study_day)',
  );
  late final Index idxReviewDue = Index(
    'idx_review_due',
    'CREATE INDEX idx_review_due ON review_items (due_day)',
  );
  late final Index idxReviewLogsItem = Index(
    'idx_review_logs_item',
    'CREATE INDEX idx_review_logs_item ON review_logs (item_type, item_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    examTypes,
    examVersions,
    examSessions,
    subjects,
    chapters,
    sources,
    questions,
    questionChoices,
    explanations,
    userGoals,
    studySessions,
    questionAttempts,
    reviewItems,
    reviewLogs,
    bookmarks,
    dailyPlans,
    contentReports,
    appSettings,
    idxChaptersSubject,
    idxQuestionsSubject,
    idxQuestionsSource,
    idxChoicesQuestion,
    idxExplanationsQuestion,
    idxAttemptsQuestion,
    idxAttemptsDay,
    idxReviewDue,
    idxReviewLogsItem,
  ];
}

typedef $$ExamTypesTableCreateCompanionBuilder = ExamTypesCompanion Function({
  required String id,
  required String code,
  required String name,
  required int sortOrder,
  Value<int> rowid,
});
typedef $$ExamTypesTableUpdateCompanionBuilder = ExamTypesCompanion Function({
  Value<String> id,
  Value<String> code,
  Value<String> name,
  Value<int> sortOrder,
  Value<int> rowid,
});

class $$ExamTypesTableFilterComposer
    extends Composer<_$AppDatabase, $ExamTypesTable> {
  $$ExamTypesTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExamTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamTypesTable> {
  $$ExamTypesTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamTypesTable> {
  $$ExamTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$ExamTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamTypesTable,
          ExamType,
          $$ExamTypesTableFilterComposer,
          $$ExamTypesTableOrderingComposer,
          $$ExamTypesTableAnnotationComposer,
          $$ExamTypesTableCreateCompanionBuilder,
          $$ExamTypesTableUpdateCompanionBuilder,
          (ExamType, BaseReferences<_$AppDatabase, $ExamTypesTable, ExamType>),
          ExamType,
          PrefetchHooks Function()
        > {
  $$ExamTypesTableTableManager(_$AppDatabase db, $ExamTypesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamTypesCompanion(
                id: id,
                code: code,
                name: name,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String name,
                required int sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => ExamTypesCompanion.insert(
                id: id,
                code: code,
                name: name,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamTypesTable, ExamType>(table),
                  BaseReferences<_$AppDatabase, $ExamTypesTable, ExamType>(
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

typedef $$ExamTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamTypesTable,
      ExamType,
      $$ExamTypesTableFilterComposer,
      $$ExamTypesTableOrderingComposer,
      $$ExamTypesTableAnnotationComposer,
      $$ExamTypesTableCreateCompanionBuilder,
      $$ExamTypesTableUpdateCompanionBuilder,
      (ExamType, BaseReferences<_$AppDatabase, $ExamTypesTable, ExamType>),
      ExamType,
      PrefetchHooks Function()
    >;
typedef $$ExamVersionsTableCreateCompanionBuilder =
    ExamVersionsCompanion Function({
      required String id,
      required String examTypeId,
      required String code,
      required int validFromYear,
      Value<int?> validToYear,
      required int totalMinutes,
      required int choicesPerQuestion,
      required String structureJson,
      Value<String?> sourceUrl,
      Value<String?> sourceNote,
      required bool verified,
      Value<int> rowid,
    });
typedef $$ExamVersionsTableUpdateCompanionBuilder =
    ExamVersionsCompanion Function({
      Value<String> id,
      Value<String> examTypeId,
      Value<String> code,
      Value<int> validFromYear,
      Value<int?> validToYear,
      Value<int> totalMinutes,
      Value<int> choicesPerQuestion,
      Value<String> structureJson,
      Value<String?> sourceUrl,
      Value<String?> sourceNote,
      Value<bool> verified,
      Value<int> rowid,
    });

class $$ExamVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $ExamVersionsTable> {
  $$ExamVersionsTableFilterComposer({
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

  ColumnFilters<String> get examTypeId => $composableBuilder(
    column: $table.examTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get validFromYear => $composableBuilder(
    column: $table.validFromYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get validToYear => $composableBuilder(
    column: $table.validToYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalMinutes => $composableBuilder(
    column: $table.totalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get choicesPerQuestion => $composableBuilder(
    column: $table.choicesPerQuestion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get structureJson => $composableBuilder(
    column: $table.structureJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceNote => $composableBuilder(
    column: $table.sourceNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExamVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamVersionsTable> {
  $$ExamVersionsTableOrderingComposer({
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

  ColumnOrderings<String> get examTypeId => $composableBuilder(
    column: $table.examTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get validFromYear => $composableBuilder(
    column: $table.validFromYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get validToYear => $composableBuilder(
    column: $table.validToYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalMinutes => $composableBuilder(
    column: $table.totalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get choicesPerQuestion => $composableBuilder(
    column: $table.choicesPerQuestion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get structureJson => $composableBuilder(
    column: $table.structureJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceNote => $composableBuilder(
    column: $table.sourceNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamVersionsTable> {
  $$ExamVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get examTypeId => $composableBuilder(
    column: $table.examTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get validFromYear => $composableBuilder(
    column: $table.validFromYear,
    builder: (column) => column,
  );

  GeneratedColumn<int> get validToYear => $composableBuilder(
    column: $table.validToYear,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalMinutes => $composableBuilder(
    column: $table.totalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get choicesPerQuestion => $composableBuilder(
    column: $table.choicesPerQuestion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get structureJson => $composableBuilder(
    column: $table.structureJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get sourceNote => $composableBuilder(
    column: $table.sourceNote,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get verified =>
      $composableBuilder(column: $table.verified, builder: (column) => column);
}

class $$ExamVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamVersionsTable,
          ExamVersion,
          $$ExamVersionsTableFilterComposer,
          $$ExamVersionsTableOrderingComposer,
          $$ExamVersionsTableAnnotationComposer,
          $$ExamVersionsTableCreateCompanionBuilder,
          $$ExamVersionsTableUpdateCompanionBuilder,
          (
            ExamVersion,
            BaseReferences<_$AppDatabase, $ExamVersionsTable, ExamVersion>,
          ),
          ExamVersion,
          PrefetchHooks Function()
        > {
  $$ExamVersionsTableTableManager(_$AppDatabase db, $ExamVersionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> examTypeId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<int> validFromYear = const Value.absent(),
                Value<int?> validToYear = const Value.absent(),
                Value<int> totalMinutes = const Value.absent(),
                Value<int> choicesPerQuestion = const Value.absent(),
                Value<String> structureJson = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> sourceNote = const Value.absent(),
                Value<bool> verified = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamVersionsCompanion(
                id: id,
                examTypeId: examTypeId,
                code: code,
                validFromYear: validFromYear,
                validToYear: validToYear,
                totalMinutes: totalMinutes,
                choicesPerQuestion: choicesPerQuestion,
                structureJson: structureJson,
                sourceUrl: sourceUrl,
                sourceNote: sourceNote,
                verified: verified,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String examTypeId,
                required String code,
                required int validFromYear,
                Value<int?> validToYear = const Value.absent(),
                required int totalMinutes,
                required int choicesPerQuestion,
                required String structureJson,
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> sourceNote = const Value.absent(),
                required bool verified,
                Value<int> rowid = const Value.absent(),
              }) => ExamVersionsCompanion.insert(
                id: id,
                examTypeId: examTypeId,
                code: code,
                validFromYear: validFromYear,
                validToYear: validToYear,
                totalMinutes: totalMinutes,
                choicesPerQuestion: choicesPerQuestion,
                structureJson: structureJson,
                sourceUrl: sourceUrl,
                sourceNote: sourceNote,
                verified: verified,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamVersionsTable, ExamVersion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExamVersionsTable,
                    ExamVersion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExamVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamVersionsTable,
      ExamVersion,
      $$ExamVersionsTableFilterComposer,
      $$ExamVersionsTableOrderingComposer,
      $$ExamVersionsTableAnnotationComposer,
      $$ExamVersionsTableCreateCompanionBuilder,
      $$ExamVersionsTableUpdateCompanionBuilder,
      (
        ExamVersion,
        BaseReferences<_$AppDatabase, $ExamVersionsTable, ExamVersion>,
      ),
      ExamVersion,
      PrefetchHooks Function()
    >;
typedef $$ExamSessionsTableCreateCompanionBuilder =
    ExamSessionsCompanion Function({
      required String id,
      required String examTypeId,
      required int year,
      required String name,
      Value<String?> writtenExamDate,
      required String dateStatus,
      Value<String?> sourceUrl,
      Value<int> rowid,
    });
typedef $$ExamSessionsTableUpdateCompanionBuilder =
    ExamSessionsCompanion Function({
      Value<String> id,
      Value<String> examTypeId,
      Value<int> year,
      Value<String> name,
      Value<String?> writtenExamDate,
      Value<String> dateStatus,
      Value<String?> sourceUrl,
      Value<int> rowid,
    });

class $$ExamSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ExamSessionsTable> {
  $$ExamSessionsTableFilterComposer({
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

  ColumnFilters<String> get examTypeId => $composableBuilder(
    column: $table.examTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get writtenExamDate => $composableBuilder(
    column: $table.writtenExamDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateStatus => $composableBuilder(
    column: $table.dateStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExamSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamSessionsTable> {
  $$ExamSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get examTypeId => $composableBuilder(
    column: $table.examTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get writtenExamDate => $composableBuilder(
    column: $table.writtenExamDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateStatus => $composableBuilder(
    column: $table.dateStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamSessionsTable> {
  $$ExamSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get examTypeId => $composableBuilder(
    column: $table.examTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get writtenExamDate => $composableBuilder(
    column: $table.writtenExamDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dateStatus => $composableBuilder(
    column: $table.dateStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);
}

class $$ExamSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamSessionsTable,
          ExamSession,
          $$ExamSessionsTableFilterComposer,
          $$ExamSessionsTableOrderingComposer,
          $$ExamSessionsTableAnnotationComposer,
          $$ExamSessionsTableCreateCompanionBuilder,
          $$ExamSessionsTableUpdateCompanionBuilder,
          (
            ExamSession,
            BaseReferences<_$AppDatabase, $ExamSessionsTable, ExamSession>,
          ),
          ExamSession,
          PrefetchHooks Function()
        > {
  $$ExamSessionsTableTableManager(_$AppDatabase db, $ExamSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> examTypeId = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> writtenExamDate = const Value.absent(),
                Value<String> dateStatus = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamSessionsCompanion(
                id: id,
                examTypeId: examTypeId,
                year: year,
                name: name,
                writtenExamDate: writtenExamDate,
                dateStatus: dateStatus,
                sourceUrl: sourceUrl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String examTypeId,
                required int year,
                required String name,
                Value<String?> writtenExamDate = const Value.absent(),
                required String dateStatus,
                Value<String?> sourceUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamSessionsCompanion.insert(
                id: id,
                examTypeId: examTypeId,
                year: year,
                name: name,
                writtenExamDate: writtenExamDate,
                dateStatus: dateStatus,
                sourceUrl: sourceUrl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamSessionsTable, ExamSession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExamSessionsTable,
                    ExamSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExamSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamSessionsTable,
      ExamSession,
      $$ExamSessionsTableFilterComposer,
      $$ExamSessionsTableOrderingComposer,
      $$ExamSessionsTableAnnotationComposer,
      $$ExamSessionsTableCreateCompanionBuilder,
      $$ExamSessionsTableUpdateCompanionBuilder,
      (
        ExamSession,
        BaseReferences<_$AppDatabase, $ExamSessionsTable, ExamSession>,
      ),
      ExamSession,
      PrefetchHooks Function()
    >;
typedef $$SubjectsTableCreateCompanionBuilder = SubjectsCompanion Function({
  required String id,
  required String code,
  required String name,
  required int sortOrder,
  required bool isActive,
  Value<int> rowid,
});
typedef $$SubjectsTableUpdateCompanionBuilder = SubjectsCompanion Function({
  Value<String> id,
  Value<String> code,
  Value<String> name,
  Value<int> sortOrder,
  Value<bool> isActive,
  Value<int> rowid,
});

class $$SubjectsTableFilterComposer
    extends Composer<_$AppDatabase, $SubjectsTable> {
  $$SubjectsTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SubjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubjectsTable> {
  $$SubjectsTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubjectsTable> {
  $$SubjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$SubjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubjectsTable,
          Subject,
          $$SubjectsTableFilterComposer,
          $$SubjectsTableOrderingComposer,
          $$SubjectsTableAnnotationComposer,
          $$SubjectsTableCreateCompanionBuilder,
          $$SubjectsTableUpdateCompanionBuilder,
          (Subject, BaseReferences<_$AppDatabase, $SubjectsTable, Subject>),
          Subject,
          PrefetchHooks Function()
        > {
  $$SubjectsTableTableManager(_$AppDatabase db, $SubjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubjectsCompanion(
                id: id,
                code: code,
                name: name,
                sortOrder: sortOrder,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String name,
                required int sortOrder,
                required bool isActive,
                Value<int> rowid = const Value.absent(),
              }) => SubjectsCompanion.insert(
                id: id,
                code: code,
                name: name,
                sortOrder: sortOrder,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubjectsTable, Subject>(table),
                  BaseReferences<_$AppDatabase, $SubjectsTable, Subject>(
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

typedef $$SubjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubjectsTable,
      Subject,
      $$SubjectsTableFilterComposer,
      $$SubjectsTableOrderingComposer,
      $$SubjectsTableAnnotationComposer,
      $$SubjectsTableCreateCompanionBuilder,
      $$SubjectsTableUpdateCompanionBuilder,
      (Subject, BaseReferences<_$AppDatabase, $SubjectsTable, Subject>),
      Subject,
      PrefetchHooks Function()
    >;
typedef $$ChaptersTableCreateCompanionBuilder = ChaptersCompanion Function({
  required String id,
  required String subjectId,
  required String code,
  required String name,
  required int sortOrder,
  Value<int> rowid,
});
typedef $$ChaptersTableUpdateCompanionBuilder = ChaptersCompanion Function({
  Value<String> id,
  Value<String> subjectId,
  Value<String> code,
  Value<String> name,
  Value<int> sortOrder,
  Value<int> rowid,
});

class $$ChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableFilterComposer({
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

  ColumnFilters<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableOrderingComposer({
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

  ColumnOrderings<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$ChaptersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChaptersTable,
          Chapter,
          $$ChaptersTableFilterComposer,
          $$ChaptersTableOrderingComposer,
          $$ChaptersTableAnnotationComposer,
          $$ChaptersTableCreateCompanionBuilder,
          $$ChaptersTableUpdateCompanionBuilder,
          (Chapter, BaseReferences<_$AppDatabase, $ChaptersTable, Chapter>),
          Chapter,
          PrefetchHooks Function()
        > {
  $$ChaptersTableTableManager(_$AppDatabase db, $ChaptersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> subjectId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChaptersCompanion(
                id: id,
                subjectId: subjectId,
                code: code,
                name: name,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String subjectId,
                required String code,
                required String name,
                required int sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => ChaptersCompanion.insert(
                id: id,
                subjectId: subjectId,
                code: code,
                name: name,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChaptersTable, Chapter>(table),
                  BaseReferences<_$AppDatabase, $ChaptersTable, Chapter>(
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

typedef $$ChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChaptersTable,
      Chapter,
      $$ChaptersTableFilterComposer,
      $$ChaptersTableOrderingComposer,
      $$ChaptersTableAnnotationComposer,
      $$ChaptersTableCreateCompanionBuilder,
      $$ChaptersTableUpdateCompanionBuilder,
      (Chapter, BaseReferences<_$AppDatabase, $ChaptersTable, Chapter>),
      Chapter,
      PrefetchHooks Function()
    >;
typedef $$SourcesTableCreateCompanionBuilder = SourcesCompanion Function({
  required String id,
  required String code,
  required String sourceType,
  required String title,
  required String organization,
  required int year,
  required String license,
  Value<String?> sourceUrl,
  required bool isSample,
  Value<int> rowid,
});
typedef $$SourcesTableUpdateCompanionBuilder = SourcesCompanion Function({
  Value<String> id,
  Value<String> code,
  Value<String> sourceType,
  Value<String> title,
  Value<String> organization,
  Value<int> year,
  Value<String> license,
  Value<String?> sourceUrl,
  Value<bool> isSample,
  Value<int> rowid,
});

class $$SourcesTableFilterComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organization => $composableBuilder(
    column: $table.organization,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSample => $composableBuilder(
    column: $table.isSample,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organization => $composableBuilder(
    column: $table.organization,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSample => $composableBuilder(
    column: $table.isSample,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get organization => $composableBuilder(
    column: $table.organization,
    builder: (column) => column,
  );

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get license =>
      $composableBuilder(column: $table.license, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<bool> get isSample =>
      $composableBuilder(column: $table.isSample, builder: (column) => column);
}

class $$SourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SourcesTable,
          Source,
          $$SourcesTableFilterComposer,
          $$SourcesTableOrderingComposer,
          $$SourcesTableAnnotationComposer,
          $$SourcesTableCreateCompanionBuilder,
          $$SourcesTableUpdateCompanionBuilder,
          (Source, BaseReferences<_$AppDatabase, $SourcesTable, Source>),
          Source,
          PrefetchHooks Function()
        > {
  $$SourcesTableTableManager(_$AppDatabase db, $SourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> organization = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<String> license = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<bool> isSample = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourcesCompanion(
                id: id,
                code: code,
                sourceType: sourceType,
                title: title,
                organization: organization,
                year: year,
                license: license,
                sourceUrl: sourceUrl,
                isSample: isSample,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String sourceType,
                required String title,
                required String organization,
                required int year,
                required String license,
                Value<String?> sourceUrl = const Value.absent(),
                required bool isSample,
                Value<int> rowid = const Value.absent(),
              }) => SourcesCompanion.insert(
                id: id,
                code: code,
                sourceType: sourceType,
                title: title,
                organization: organization,
                year: year,
                license: license,
                sourceUrl: sourceUrl,
                isSample: isSample,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SourcesTable, Source>(table),
                  BaseReferences<_$AppDatabase, $SourcesTable, Source>(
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

typedef $$SourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SourcesTable,
      Source,
      $$SourcesTableFilterComposer,
      $$SourcesTableOrderingComposer,
      $$SourcesTableAnnotationComposer,
      $$SourcesTableCreateCompanionBuilder,
      $$SourcesTableUpdateCompanionBuilder,
      (Source, BaseReferences<_$AppDatabase, $SourcesTable, Source>),
      Source,
      PrefetchHooks Function()
    >;
typedef $$QuestionsTableCreateCompanionBuilder = QuestionsCompanion Function({
  required String id,
  required String sourceId,
  required String subjectId,
  Value<String?> chapterId,
  required int year,
  required int number,
  required String stem,
  required int answerIdx,
  required int choiceCount,
  required bool isSample,
  Value<String?> lawBasisDate,
  required String lawReviewStatus,
  required String contentHash,
  required int version,
  Value<bool> isActive,
  Value<int> rowid,
});
typedef $$QuestionsTableUpdateCompanionBuilder = QuestionsCompanion Function({
  Value<String> id,
  Value<String> sourceId,
  Value<String> subjectId,
  Value<String?> chapterId,
  Value<int> year,
  Value<int> number,
  Value<String> stem,
  Value<int> answerIdx,
  Value<int> choiceCount,
  Value<bool> isSample,
  Value<String?> lawBasisDate,
  Value<String> lawReviewStatus,
  Value<String> contentHash,
  Value<int> version,
  Value<bool> isActive,
  Value<int> rowid,
});

class $$QuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableFilterComposer({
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

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stem => $composableBuilder(
    column: $table.stem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answerIdx => $composableBuilder(
    column: $table.answerIdx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get choiceCount => $composableBuilder(
    column: $table.choiceCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSample => $composableBuilder(
    column: $table.isSample,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lawBasisDate => $composableBuilder(
    column: $table.lawBasisDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lawReviewStatus => $composableBuilder(
    column: $table.lawReviewStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableOrderingComposer({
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

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stem => $composableBuilder(
    column: $table.stem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answerIdx => $composableBuilder(
    column: $table.answerIdx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get choiceCount => $composableBuilder(
    column: $table.choiceCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSample => $composableBuilder(
    column: $table.isSample,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lawBasisDate => $composableBuilder(
    column: $table.lawBasisDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lawReviewStatus => $composableBuilder(
    column: $table.lawReviewStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);

  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get stem =>
      $composableBuilder(column: $table.stem, builder: (column) => column);

  GeneratedColumn<int> get answerIdx =>
      $composableBuilder(column: $table.answerIdx, builder: (column) => column);

  GeneratedColumn<int> get choiceCount => $composableBuilder(
    column: $table.choiceCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSample =>
      $composableBuilder(column: $table.isSample, builder: (column) => column);

  GeneratedColumn<String> get lawBasisDate => $composableBuilder(
    column: $table.lawBasisDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lawReviewStatus => $composableBuilder(
    column: $table.lawReviewStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$QuestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestionsTable,
          Question,
          $$QuestionsTableFilterComposer,
          $$QuestionsTableOrderingComposer,
          $$QuestionsTableAnnotationComposer,
          $$QuestionsTableCreateCompanionBuilder,
          $$QuestionsTableUpdateCompanionBuilder,
          (Question, BaseReferences<_$AppDatabase, $QuestionsTable, Question>),
          Question,
          PrefetchHooks Function()
        > {
  $$QuestionsTableTableManager(_$AppDatabase db, $QuestionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> subjectId = const Value.absent(),
                Value<String?> chapterId = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> stem = const Value.absent(),
                Value<int> answerIdx = const Value.absent(),
                Value<int> choiceCount = const Value.absent(),
                Value<bool> isSample = const Value.absent(),
                Value<String?> lawBasisDate = const Value.absent(),
                Value<String> lawReviewStatus = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionsCompanion(
                id: id,
                sourceId: sourceId,
                subjectId: subjectId,
                chapterId: chapterId,
                year: year,
                number: number,
                stem: stem,
                answerIdx: answerIdx,
                choiceCount: choiceCount,
                isSample: isSample,
                lawBasisDate: lawBasisDate,
                lawReviewStatus: lawReviewStatus,
                contentHash: contentHash,
                version: version,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sourceId,
                required String subjectId,
                Value<String?> chapterId = const Value.absent(),
                required int year,
                required int number,
                required String stem,
                required int answerIdx,
                required int choiceCount,
                required bool isSample,
                Value<String?> lawBasisDate = const Value.absent(),
                required String lawReviewStatus,
                required String contentHash,
                required int version,
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionsCompanion.insert(
                id: id,
                sourceId: sourceId,
                subjectId: subjectId,
                chapterId: chapterId,
                year: year,
                number: number,
                stem: stem,
                answerIdx: answerIdx,
                choiceCount: choiceCount,
                isSample: isSample,
                lawBasisDate: lawBasisDate,
                lawReviewStatus: lawReviewStatus,
                contentHash: contentHash,
                version: version,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestionsTable, Question>(table),
                  BaseReferences<_$AppDatabase, $QuestionsTable, Question>(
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

typedef $$QuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestionsTable,
      Question,
      $$QuestionsTableFilterComposer,
      $$QuestionsTableOrderingComposer,
      $$QuestionsTableAnnotationComposer,
      $$QuestionsTableCreateCompanionBuilder,
      $$QuestionsTableUpdateCompanionBuilder,
      (Question, BaseReferences<_$AppDatabase, $QuestionsTable, Question>),
      Question,
      PrefetchHooks Function()
    >;
typedef $$QuestionChoicesTableCreateCompanionBuilder =
    QuestionChoicesCompanion Function({
      required String id,
      required String questionId,
      required int idx,
      required String body,
      Value<int> rowid,
    });
typedef $$QuestionChoicesTableUpdateCompanionBuilder =
    QuestionChoicesCompanion Function({
      Value<String> id,
      Value<String> questionId,
      Value<int> idx,
      Value<String> body,
      Value<int> rowid,
    });

class $$QuestionChoicesTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionChoicesTable> {
  $$QuestionChoicesTableFilterComposer({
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

  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get idx => $composableBuilder(
    column: $table.idx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuestionChoicesTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionChoicesTable> {
  $$QuestionChoicesTableOrderingComposer({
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

  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get idx => $composableBuilder(
    column: $table.idx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuestionChoicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionChoicesTable> {
  $$QuestionChoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get idx =>
      $composableBuilder(column: $table.idx, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);
}

class $$QuestionChoicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestionChoicesTable,
          QuestionChoice,
          $$QuestionChoicesTableFilterComposer,
          $$QuestionChoicesTableOrderingComposer,
          $$QuestionChoicesTableAnnotationComposer,
          $$QuestionChoicesTableCreateCompanionBuilder,
          $$QuestionChoicesTableUpdateCompanionBuilder,
          (
            QuestionChoice,
            BaseReferences<
              _$AppDatabase,
              $QuestionChoicesTable,
              QuestionChoice
            >,
          ),
          QuestionChoice,
          PrefetchHooks Function()
        > {
  $$QuestionChoicesTableTableManager(
    _$AppDatabase db,
    $QuestionChoicesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionChoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionChoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionChoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<int> idx = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionChoicesCompanion(
                id: id,
                questionId: questionId,
                idx: idx,
                body: body,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String questionId,
                required int idx,
                required String body,
                Value<int> rowid = const Value.absent(),
              }) => QuestionChoicesCompanion.insert(
                id: id,
                questionId: questionId,
                idx: idx,
                body: body,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestionChoicesTable, QuestionChoice>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $QuestionChoicesTable,
                    QuestionChoice
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuestionChoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestionChoicesTable,
      QuestionChoice,
      $$QuestionChoicesTableFilterComposer,
      $$QuestionChoicesTableOrderingComposer,
      $$QuestionChoicesTableAnnotationComposer,
      $$QuestionChoicesTableCreateCompanionBuilder,
      $$QuestionChoicesTableUpdateCompanionBuilder,
      (
        QuestionChoice,
        BaseReferences<_$AppDatabase, $QuestionChoicesTable, QuestionChoice>,
      ),
      QuestionChoice,
      PrefetchHooks Function()
    >;
typedef $$ExplanationsTableCreateCompanionBuilder =
    ExplanationsCompanion Function({
      required String id,
      required String questionId,
      required String body,
      required String origin,
      required String reviewStatus,
      Value<int> rowid,
    });
typedef $$ExplanationsTableUpdateCompanionBuilder =
    ExplanationsCompanion Function({
      Value<String> id,
      Value<String> questionId,
      Value<String> body,
      Value<String> origin,
      Value<String> reviewStatus,
      Value<int> rowid,
    });

class $$ExplanationsTableFilterComposer
    extends Composer<_$AppDatabase, $ExplanationsTable> {
  $$ExplanationsTableFilterComposer({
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

  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewStatus => $composableBuilder(
    column: $table.reviewStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExplanationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExplanationsTable> {
  $$ExplanationsTableOrderingComposer({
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

  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewStatus => $composableBuilder(
    column: $table.reviewStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExplanationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExplanationsTable> {
  $$ExplanationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get reviewStatus => $composableBuilder(
    column: $table.reviewStatus,
    builder: (column) => column,
  );
}

class $$ExplanationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExplanationsTable,
          Explanation,
          $$ExplanationsTableFilterComposer,
          $$ExplanationsTableOrderingComposer,
          $$ExplanationsTableAnnotationComposer,
          $$ExplanationsTableCreateCompanionBuilder,
          $$ExplanationsTableUpdateCompanionBuilder,
          (
            Explanation,
            BaseReferences<_$AppDatabase, $ExplanationsTable, Explanation>,
          ),
          Explanation,
          PrefetchHooks Function()
        > {
  $$ExplanationsTableTableManager(_$AppDatabase db, $ExplanationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExplanationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExplanationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExplanationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> reviewStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExplanationsCompanion(
                id: id,
                questionId: questionId,
                body: body,
                origin: origin,
                reviewStatus: reviewStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String questionId,
                required String body,
                required String origin,
                required String reviewStatus,
                Value<int> rowid = const Value.absent(),
              }) => ExplanationsCompanion.insert(
                id: id,
                questionId: questionId,
                body: body,
                origin: origin,
                reviewStatus: reviewStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExplanationsTable, Explanation>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExplanationsTable,
                    Explanation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExplanationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExplanationsTable,
      Explanation,
      $$ExplanationsTableFilterComposer,
      $$ExplanationsTableOrderingComposer,
      $$ExplanationsTableAnnotationComposer,
      $$ExplanationsTableCreateCompanionBuilder,
      $$ExplanationsTableUpdateCompanionBuilder,
      (
        Explanation,
        BaseReferences<_$AppDatabase, $ExplanationsTable, Explanation>,
      ),
      Explanation,
      PrefetchHooks Function()
    >;
typedef $$UserGoalsTableCreateCompanionBuilder = UserGoalsCompanion Function({
  required String id,
  required String examTypeId,
  Value<int?> examDay,
  required String subjectIdsJson,
  required int dailyMinutes,
  required int targetScore,
  required String level,
  Value<int?> onboardedAt,
  required int updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});
typedef $$UserGoalsTableUpdateCompanionBuilder = UserGoalsCompanion Function({
  Value<String> id,
  Value<String> examTypeId,
  Value<int?> examDay,
  Value<String> subjectIdsJson,
  Value<int> dailyMinutes,
  Value<int> targetScore,
  Value<String> level,
  Value<int?> onboardedAt,
  Value<int> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});

class $$UserGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $UserGoalsTable> {
  $$UserGoalsTableFilterComposer({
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

  ColumnFilters<String> get examTypeId => $composableBuilder(
    column: $table.examTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get examDay => $composableBuilder(
    column: $table.examDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectIdsJson => $composableBuilder(
    column: $table.subjectIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyMinutes => $composableBuilder(
    column: $table.dailyMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetScore => $composableBuilder(
    column: $table.targetScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get onboardedAt => $composableBuilder(
    column: $table.onboardedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserGoalsTable> {
  $$UserGoalsTableOrderingComposer({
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

  ColumnOrderings<String> get examTypeId => $composableBuilder(
    column: $table.examTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get examDay => $composableBuilder(
    column: $table.examDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectIdsJson => $composableBuilder(
    column: $table.subjectIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyMinutes => $composableBuilder(
    column: $table.dailyMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetScore => $composableBuilder(
    column: $table.targetScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onboardedAt => $composableBuilder(
    column: $table.onboardedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserGoalsTable> {
  $$UserGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get examTypeId => $composableBuilder(
    column: $table.examTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get examDay =>
      $composableBuilder(column: $table.examDay, builder: (column) => column);

  GeneratedColumn<String> get subjectIdsJson => $composableBuilder(
    column: $table.subjectIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyMinutes => $composableBuilder(
    column: $table.dailyMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetScore => $composableBuilder(
    column: $table.targetScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get onboardedAt => $composableBuilder(
    column: $table.onboardedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$UserGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserGoalsTable,
          UserGoal,
          $$UserGoalsTableFilterComposer,
          $$UserGoalsTableOrderingComposer,
          $$UserGoalsTableAnnotationComposer,
          $$UserGoalsTableCreateCompanionBuilder,
          $$UserGoalsTableUpdateCompanionBuilder,
          (UserGoal, BaseReferences<_$AppDatabase, $UserGoalsTable, UserGoal>),
          UserGoal,
          PrefetchHooks Function()
        > {
  $$UserGoalsTableTableManager(_$AppDatabase db, $UserGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> examTypeId = const Value.absent(),
                Value<int?> examDay = const Value.absent(),
                Value<String> subjectIdsJson = const Value.absent(),
                Value<int> dailyMinutes = const Value.absent(),
                Value<int> targetScore = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<int?> onboardedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserGoalsCompanion(
                id: id,
                examTypeId: examTypeId,
                examDay: examDay,
                subjectIdsJson: subjectIdsJson,
                dailyMinutes: dailyMinutes,
                targetScore: targetScore,
                level: level,
                onboardedAt: onboardedAt,
                updatedAt: updatedAt,
                dirty: dirty,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String examTypeId,
                Value<int?> examDay = const Value.absent(),
                required String subjectIdsJson,
                required int dailyMinutes,
                required int targetScore,
                required String level,
                Value<int?> onboardedAt = const Value.absent(),
                required int updatedAt,
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserGoalsCompanion.insert(
                id: id,
                examTypeId: examTypeId,
                examDay: examDay,
                subjectIdsJson: subjectIdsJson,
                dailyMinutes: dailyMinutes,
                targetScore: targetScore,
                level: level,
                onboardedAt: onboardedAt,
                updatedAt: updatedAt,
                dirty: dirty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserGoalsTable, UserGoal>(table),
                  BaseReferences<_$AppDatabase, $UserGoalsTable, UserGoal>(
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

typedef $$UserGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserGoalsTable,
      UserGoal,
      $$UserGoalsTableFilterComposer,
      $$UserGoalsTableOrderingComposer,
      $$UserGoalsTableAnnotationComposer,
      $$UserGoalsTableCreateCompanionBuilder,
      $$UserGoalsTableUpdateCompanionBuilder,
      (UserGoal, BaseReferences<_$AppDatabase, $UserGoalsTable, UserGoal>),
      UserGoal,
      PrefetchHooks Function()
    >;
typedef $$StudySessionsTableCreateCompanionBuilder =
    StudySessionsCompanion Function({
      required String id,
      required String mode,
      required String title,
      required int startedAt,
      Value<int?> endedAt,
      required int questionCount,
      Value<int> answeredCount,
      Value<int> correctCount,
      Value<int> totalElapsedMs,
      required int updatedAt,
      Value<bool> dirty,
      Value<int> rowid,
    });
typedef $$StudySessionsTableUpdateCompanionBuilder =
    StudySessionsCompanion Function({
      Value<String> id,
      Value<String> mode,
      Value<String> title,
      Value<int> startedAt,
      Value<int?> endedAt,
      Value<int> questionCount,
      Value<int> answeredCount,
      Value<int> correctCount,
      Value<int> totalElapsedMs,
      Value<int> updatedAt,
      Value<bool> dirty,
      Value<int> rowid,
    });

class $$StudySessionsTableFilterComposer
    extends Composer<_$AppDatabase, $StudySessionsTable> {
  $$StudySessionsTableFilterComposer({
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

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answeredCount => $composableBuilder(
    column: $table.answeredCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalElapsedMs => $composableBuilder(
    column: $table.totalElapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StudySessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudySessionsTable> {
  $$StudySessionsTableOrderingComposer({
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

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answeredCount => $composableBuilder(
    column: $table.answeredCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalElapsedMs => $composableBuilder(
    column: $table.totalElapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StudySessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudySessionsTable> {
  $$StudySessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get answeredCount => $composableBuilder(
    column: $table.answeredCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalElapsedMs => $composableBuilder(
    column: $table.totalElapsedMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$StudySessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudySessionsTable,
          StudySession,
          $$StudySessionsTableFilterComposer,
          $$StudySessionsTableOrderingComposer,
          $$StudySessionsTableAnnotationComposer,
          $$StudySessionsTableCreateCompanionBuilder,
          $$StudySessionsTableUpdateCompanionBuilder,
          (
            StudySession,
            BaseReferences<_$AppDatabase, $StudySessionsTable, StudySession>,
          ),
          StudySession,
          PrefetchHooks Function()
        > {
  $$StudySessionsTableTableManager(_$AppDatabase db, $StudySessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudySessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudySessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudySessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<int> questionCount = const Value.absent(),
                Value<int> answeredCount = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> totalElapsedMs = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudySessionsCompanion(
                id: id,
                mode: mode,
                title: title,
                startedAt: startedAt,
                endedAt: endedAt,
                questionCount: questionCount,
                answeredCount: answeredCount,
                correctCount: correctCount,
                totalElapsedMs: totalElapsedMs,
                updatedAt: updatedAt,
                dirty: dirty,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String mode,
                required String title,
                required int startedAt,
                Value<int?> endedAt = const Value.absent(),
                required int questionCount,
                Value<int> answeredCount = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> totalElapsedMs = const Value.absent(),
                required int updatedAt,
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudySessionsCompanion.insert(
                id: id,
                mode: mode,
                title: title,
                startedAt: startedAt,
                endedAt: endedAt,
                questionCount: questionCount,
                answeredCount: answeredCount,
                correctCount: correctCount,
                totalElapsedMs: totalElapsedMs,
                updatedAt: updatedAt,
                dirty: dirty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudySessionsTable, StudySession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StudySessionsTable,
                    StudySession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StudySessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudySessionsTable,
      StudySession,
      $$StudySessionsTableFilterComposer,
      $$StudySessionsTableOrderingComposer,
      $$StudySessionsTableAnnotationComposer,
      $$StudySessionsTableCreateCompanionBuilder,
      $$StudySessionsTableUpdateCompanionBuilder,
      (
        StudySession,
        BaseReferences<_$AppDatabase, $StudySessionsTable, StudySession>,
      ),
      StudySession,
      PrefetchHooks Function()
    >;
typedef $$QuestionAttemptsTableCreateCompanionBuilder =
    QuestionAttemptsCompanion Function({
      required String id,
      Value<String?> sessionId,
      required String questionId,
      Value<int?> selectedIdx,
      required bool isCorrect,
      required int confidence,
      required int elapsedMs,
      required int rating,
      required int attemptedAt,
      required int studyDay,
      required bool wasFirstAttempt,
      required bool wasDue,
      Value<bool> dirty,
      Value<int> rowid,
    });
typedef $$QuestionAttemptsTableUpdateCompanionBuilder =
    QuestionAttemptsCompanion Function({
      Value<String> id,
      Value<String?> sessionId,
      Value<String> questionId,
      Value<int?> selectedIdx,
      Value<bool> isCorrect,
      Value<int> confidence,
      Value<int> elapsedMs,
      Value<int> rating,
      Value<int> attemptedAt,
      Value<int> studyDay,
      Value<bool> wasFirstAttempt,
      Value<bool> wasDue,
      Value<bool> dirty,
      Value<int> rowid,
    });

class $$QuestionAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionAttemptsTable> {
  $$QuestionAttemptsTableFilterComposer({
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

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get selectedIdx => $composableBuilder(
    column: $table.selectedIdx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptedAt => $composableBuilder(
    column: $table.attemptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get studyDay => $composableBuilder(
    column: $table.studyDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wasFirstAttempt => $composableBuilder(
    column: $table.wasFirstAttempt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wasDue => $composableBuilder(
    column: $table.wasDue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuestionAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionAttemptsTable> {
  $$QuestionAttemptsTableOrderingComposer({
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

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get selectedIdx => $composableBuilder(
    column: $table.selectedIdx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptedAt => $composableBuilder(
    column: $table.attemptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get studyDay => $composableBuilder(
    column: $table.studyDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wasFirstAttempt => $composableBuilder(
    column: $table.wasFirstAttempt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wasDue => $composableBuilder(
    column: $table.wasDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuestionAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionAttemptsTable> {
  $$QuestionAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get selectedIdx => $composableBuilder(
    column: $table.selectedIdx,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<int> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<int> get attemptedAt => $composableBuilder(
    column: $table.attemptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get studyDay =>
      $composableBuilder(column: $table.studyDay, builder: (column) => column);

  GeneratedColumn<bool> get wasFirstAttempt => $composableBuilder(
    column: $table.wasFirstAttempt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get wasDue =>
      $composableBuilder(column: $table.wasDue, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$QuestionAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestionAttemptsTable,
          QuestionAttempt,
          $$QuestionAttemptsTableFilterComposer,
          $$QuestionAttemptsTableOrderingComposer,
          $$QuestionAttemptsTableAnnotationComposer,
          $$QuestionAttemptsTableCreateCompanionBuilder,
          $$QuestionAttemptsTableUpdateCompanionBuilder,
          (
            QuestionAttempt,
            BaseReferences<
              _$AppDatabase,
              $QuestionAttemptsTable,
              QuestionAttempt
            >,
          ),
          QuestionAttempt,
          PrefetchHooks Function()
        > {
  $$QuestionAttemptsTableTableManager(
    _$AppDatabase db,
    $QuestionAttemptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<int?> selectedIdx = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<int> confidence = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<int> attemptedAt = const Value.absent(),
                Value<int> studyDay = const Value.absent(),
                Value<bool> wasFirstAttempt = const Value.absent(),
                Value<bool> wasDue = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionAttemptsCompanion(
                id: id,
                sessionId: sessionId,
                questionId: questionId,
                selectedIdx: selectedIdx,
                isCorrect: isCorrect,
                confidence: confidence,
                elapsedMs: elapsedMs,
                rating: rating,
                attemptedAt: attemptedAt,
                studyDay: studyDay,
                wasFirstAttempt: wasFirstAttempt,
                wasDue: wasDue,
                dirty: dirty,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> sessionId = const Value.absent(),
                required String questionId,
                Value<int?> selectedIdx = const Value.absent(),
                required bool isCorrect,
                required int confidence,
                required int elapsedMs,
                required int rating,
                required int attemptedAt,
                required int studyDay,
                required bool wasFirstAttempt,
                required bool wasDue,
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionAttemptsCompanion.insert(
                id: id,
                sessionId: sessionId,
                questionId: questionId,
                selectedIdx: selectedIdx,
                isCorrect: isCorrect,
                confidence: confidence,
                elapsedMs: elapsedMs,
                rating: rating,
                attemptedAt: attemptedAt,
                studyDay: studyDay,
                wasFirstAttempt: wasFirstAttempt,
                wasDue: wasDue,
                dirty: dirty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestionAttemptsTable, QuestionAttempt>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $QuestionAttemptsTable,
                    QuestionAttempt
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuestionAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestionAttemptsTable,
      QuestionAttempt,
      $$QuestionAttemptsTableFilterComposer,
      $$QuestionAttemptsTableOrderingComposer,
      $$QuestionAttemptsTableAnnotationComposer,
      $$QuestionAttemptsTableCreateCompanionBuilder,
      $$QuestionAttemptsTableUpdateCompanionBuilder,
      (
        QuestionAttempt,
        BaseReferences<_$AppDatabase, $QuestionAttemptsTable, QuestionAttempt>,
      ),
      QuestionAttempt,
      PrefetchHooks Function()
    >;
typedef $$ReviewItemsTableCreateCompanionBuilder =
    ReviewItemsCompanion Function({
      required String itemType,
      required String itemId,
      required double stability,
      required double difficulty,
      required int dueDay,
      required int lastReviewDay,
      required int lastReviewedAt,
      required int reps,
      required int lapses,
      required int wrongCount,
      required int consecutiveCorrect,
      required int lastRating,
      required int lastConfidence,
      required bool lastCorrect,
      required int updatedAt,
      Value<bool> dirty,
      Value<int> rowid,
    });
typedef $$ReviewItemsTableUpdateCompanionBuilder =
    ReviewItemsCompanion Function({
      Value<String> itemType,
      Value<String> itemId,
      Value<double> stability,
      Value<double> difficulty,
      Value<int> dueDay,
      Value<int> lastReviewDay,
      Value<int> lastReviewedAt,
      Value<int> reps,
      Value<int> lapses,
      Value<int> wrongCount,
      Value<int> consecutiveCorrect,
      Value<int> lastRating,
      Value<int> lastConfidence,
      Value<bool> lastCorrect,
      Value<int> updatedAt,
      Value<bool> dirty,
      Value<int> rowid,
    });

class $$ReviewItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewItemsTable> {
  $$ReviewItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReviewDay => $composableBuilder(
    column: $table.lastReviewDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get consecutiveCorrect => $composableBuilder(
    column: $table.consecutiveCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastRating => $composableBuilder(
    column: $table.lastRating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastConfidence => $composableBuilder(
    column: $table.lastConfidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lastCorrect => $composableBuilder(
    column: $table.lastCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewItemsTable> {
  $$ReviewItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReviewDay => $composableBuilder(
    column: $table.lastReviewDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get consecutiveCorrect => $composableBuilder(
    column: $table.consecutiveCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastRating => $composableBuilder(
    column: $table.lastRating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastConfidence => $composableBuilder(
    column: $table.lastConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lastCorrect => $composableBuilder(
    column: $table.lastCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewItemsTable> {
  $$ReviewItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get lastReviewDay => $composableBuilder(
    column: $table.lastReviewDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get consecutiveCorrect => $composableBuilder(
    column: $table.consecutiveCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastRating => $composableBuilder(
    column: $table.lastRating,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastConfidence => $composableBuilder(
    column: $table.lastConfidence,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lastCorrect => $composableBuilder(
    column: $table.lastCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$ReviewItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewItemsTable,
          ReviewItem,
          $$ReviewItemsTableFilterComposer,
          $$ReviewItemsTableOrderingComposer,
          $$ReviewItemsTableAnnotationComposer,
          $$ReviewItemsTableCreateCompanionBuilder,
          $$ReviewItemsTableUpdateCompanionBuilder,
          (
            ReviewItem,
            BaseReferences<_$AppDatabase, $ReviewItemsTable, ReviewItem>,
          ),
          ReviewItem,
          PrefetchHooks Function()
        > {
  $$ReviewItemsTableTableManager(_$AppDatabase db, $ReviewItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemType = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<double> stability = const Value.absent(),
                Value<double> difficulty = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<int> lastReviewDay = const Value.absent(),
                Value<int> lastReviewedAt = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int> wrongCount = const Value.absent(),
                Value<int> consecutiveCorrect = const Value.absent(),
                Value<int> lastRating = const Value.absent(),
                Value<int> lastConfidence = const Value.absent(),
                Value<bool> lastCorrect = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewItemsCompanion(
                itemType: itemType,
                itemId: itemId,
                stability: stability,
                difficulty: difficulty,
                dueDay: dueDay,
                lastReviewDay: lastReviewDay,
                lastReviewedAt: lastReviewedAt,
                reps: reps,
                lapses: lapses,
                wrongCount: wrongCount,
                consecutiveCorrect: consecutiveCorrect,
                lastRating: lastRating,
                lastConfidence: lastConfidence,
                lastCorrect: lastCorrect,
                updatedAt: updatedAt,
                dirty: dirty,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemType,
                required String itemId,
                required double stability,
                required double difficulty,
                required int dueDay,
                required int lastReviewDay,
                required int lastReviewedAt,
                required int reps,
                required int lapses,
                required int wrongCount,
                required int consecutiveCorrect,
                required int lastRating,
                required int lastConfidence,
                required bool lastCorrect,
                required int updatedAt,
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewItemsCompanion.insert(
                itemType: itemType,
                itemId: itemId,
                stability: stability,
                difficulty: difficulty,
                dueDay: dueDay,
                lastReviewDay: lastReviewDay,
                lastReviewedAt: lastReviewedAt,
                reps: reps,
                lapses: lapses,
                wrongCount: wrongCount,
                consecutiveCorrect: consecutiveCorrect,
                lastRating: lastRating,
                lastConfidence: lastConfidence,
                lastCorrect: lastCorrect,
                updatedAt: updatedAt,
                dirty: dirty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewItemsTable, ReviewItem>(table),
                  BaseReferences<_$AppDatabase, $ReviewItemsTable, ReviewItem>(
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

typedef $$ReviewItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewItemsTable,
      ReviewItem,
      $$ReviewItemsTableFilterComposer,
      $$ReviewItemsTableOrderingComposer,
      $$ReviewItemsTableAnnotationComposer,
      $$ReviewItemsTableCreateCompanionBuilder,
      $$ReviewItemsTableUpdateCompanionBuilder,
      (
        ReviewItem,
        BaseReferences<_$AppDatabase, $ReviewItemsTable, ReviewItem>,
      ),
      ReviewItem,
      PrefetchHooks Function()
    >;
typedef $$ReviewLogsTableCreateCompanionBuilder = ReviewLogsCompanion Function({
  required String id,
  required String itemType,
  required String itemId,
  required String attemptId,
  required int rating,
  required int elapsedDays,
  required int scheduledDays,
  Value<double?> stabilityBefore,
  Value<double?> difficultyBefore,
  required double stabilityAfter,
  required double difficultyAfter,
  Value<double?> retrievabilityBefore,
  required double desiredRetention,
  required int reviewedAt,
  required int studyDay,
  Value<bool> dirty,
  Value<int> rowid,
});
typedef $$ReviewLogsTableUpdateCompanionBuilder = ReviewLogsCompanion Function({
  Value<String> id,
  Value<String> itemType,
  Value<String> itemId,
  Value<String> attemptId,
  Value<int> rating,
  Value<int> elapsedDays,
  Value<int> scheduledDays,
  Value<double?> stabilityBefore,
  Value<double?> difficultyBefore,
  Value<double> stabilityAfter,
  Value<double> difficultyAfter,
  Value<double?> retrievabilityBefore,
  Value<double> desiredRetention,
  Value<int> reviewedAt,
  Value<int> studyDay,
  Value<bool> dirty,
  Value<int> rowid,
});

class $$ReviewLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableFilterComposer({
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

  ColumnFilters<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attemptId => $composableBuilder(
    column: $table.attemptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stabilityBefore => $composableBuilder(
    column: $table.stabilityBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficultyBefore => $composableBuilder(
    column: $table.difficultyBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stabilityAfter => $composableBuilder(
    column: $table.stabilityAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficultyAfter => $composableBuilder(
    column: $table.difficultyAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get retrievabilityBefore => $composableBuilder(
    column: $table.retrievabilityBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get studyDay => $composableBuilder(
    column: $table.studyDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableOrderingComposer({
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

  ColumnOrderings<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attemptId => $composableBuilder(
    column: $table.attemptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stabilityBefore => $composableBuilder(
    column: $table.stabilityBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficultyBefore => $composableBuilder(
    column: $table.difficultyBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stabilityAfter => $composableBuilder(
    column: $table.stabilityAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficultyAfter => $composableBuilder(
    column: $table.difficultyAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get retrievabilityBefore => $composableBuilder(
    column: $table.retrievabilityBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get studyDay => $composableBuilder(
    column: $table.studyDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get attemptId =>
      $composableBuilder(column: $table.attemptId, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stabilityBefore => $composableBuilder(
    column: $table.stabilityBefore,
    builder: (column) => column,
  );

  GeneratedColumn<double> get difficultyBefore => $composableBuilder(
    column: $table.difficultyBefore,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stabilityAfter => $composableBuilder(
    column: $table.stabilityAfter,
    builder: (column) => column,
  );

  GeneratedColumn<double> get difficultyAfter => $composableBuilder(
    column: $table.difficultyAfter,
    builder: (column) => column,
  );

  GeneratedColumn<double> get retrievabilityBefore => $composableBuilder(
    column: $table.retrievabilityBefore,
    builder: (column) => column,
  );

  GeneratedColumn<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get studyDay =>
      $composableBuilder(column: $table.studyDay, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$ReviewLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewLogsTable,
          ReviewLog,
          $$ReviewLogsTableFilterComposer,
          $$ReviewLogsTableOrderingComposer,
          $$ReviewLogsTableAnnotationComposer,
          $$ReviewLogsTableCreateCompanionBuilder,
          $$ReviewLogsTableUpdateCompanionBuilder,
          (
            ReviewLog,
            BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLog>,
          ),
          ReviewLog,
          PrefetchHooks Function()
        > {
  $$ReviewLogsTableTableManager(_$AppDatabase db, $ReviewLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemType = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> attemptId = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<int> elapsedDays = const Value.absent(),
                Value<int> scheduledDays = const Value.absent(),
                Value<double?> stabilityBefore = const Value.absent(),
                Value<double?> difficultyBefore = const Value.absent(),
                Value<double> stabilityAfter = const Value.absent(),
                Value<double> difficultyAfter = const Value.absent(),
                Value<double?> retrievabilityBefore = const Value.absent(),
                Value<double> desiredRetention = const Value.absent(),
                Value<int> reviewedAt = const Value.absent(),
                Value<int> studyDay = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewLogsCompanion(
                id: id,
                itemType: itemType,
                itemId: itemId,
                attemptId: attemptId,
                rating: rating,
                elapsedDays: elapsedDays,
                scheduledDays: scheduledDays,
                stabilityBefore: stabilityBefore,
                difficultyBefore: difficultyBefore,
                stabilityAfter: stabilityAfter,
                difficultyAfter: difficultyAfter,
                retrievabilityBefore: retrievabilityBefore,
                desiredRetention: desiredRetention,
                reviewedAt: reviewedAt,
                studyDay: studyDay,
                dirty: dirty,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemType,
                required String itemId,
                required String attemptId,
                required int rating,
                required int elapsedDays,
                required int scheduledDays,
                Value<double?> stabilityBefore = const Value.absent(),
                Value<double?> difficultyBefore = const Value.absent(),
                required double stabilityAfter,
                required double difficultyAfter,
                Value<double?> retrievabilityBefore = const Value.absent(),
                required double desiredRetention,
                required int reviewedAt,
                required int studyDay,
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewLogsCompanion.insert(
                id: id,
                itemType: itemType,
                itemId: itemId,
                attemptId: attemptId,
                rating: rating,
                elapsedDays: elapsedDays,
                scheduledDays: scheduledDays,
                stabilityBefore: stabilityBefore,
                difficultyBefore: difficultyBefore,
                stabilityAfter: stabilityAfter,
                difficultyAfter: difficultyAfter,
                retrievabilityBefore: retrievabilityBefore,
                desiredRetention: desiredRetention,
                reviewedAt: reviewedAt,
                studyDay: studyDay,
                dirty: dirty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewLogsTable, ReviewLog>(table),
                  BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLog>(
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

typedef $$ReviewLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewLogsTable,
      ReviewLog,
      $$ReviewLogsTableFilterComposer,
      $$ReviewLogsTableOrderingComposer,
      $$ReviewLogsTableAnnotationComposer,
      $$ReviewLogsTableCreateCompanionBuilder,
      $$ReviewLogsTableUpdateCompanionBuilder,
      (ReviewLog, BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLog>),
      ReviewLog,
      PrefetchHooks Function()
    >;
typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  required String questionId,
  required int createdAt,
  Value<bool> isDeleted,
  required int updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<String> questionId,
  Value<int> createdAt,
  Value<bool> isDeleted,
  Value<int> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});

class $$BookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTable,
          Bookmark,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (Bookmark, BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>),
          Bookmark,
          PrefetchHooks Function()
        > {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> questionId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookmarksCompanion(
                questionId: questionId,
                createdAt: createdAt,
                isDeleted: isDeleted,
                updatedAt: updatedAt,
                dirty: dirty,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String questionId,
                required int createdAt,
                Value<bool> isDeleted = const Value.absent(),
                required int updatedAt,
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookmarksCompanion.insert(
                questionId: questionId,
                createdAt: createdAt,
                isDeleted: isDeleted,
                updatedAt: updatedAt,
                dirty: dirty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTable, Bookmark>(table),
                  BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>(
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

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTable,
      Bookmark,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Bookmark, BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>),
      Bookmark,
      PrefetchHooks Function()
    >;
typedef $$DailyPlansTableCreateCompanionBuilder = DailyPlansCompanion Function({
  Value<int> studyDay,
  required int capacity,
  required int reviewTarget,
  required int newTarget,
  required int deferredReviews,
  Value<int?> requiredNewPerDay,
  required int secondsPerQuestion,
  required String intensity,
  required int createdAt,
  required int updatedAt,
});
typedef $$DailyPlansTableUpdateCompanionBuilder = DailyPlansCompanion Function({
  Value<int> studyDay,
  Value<int> capacity,
  Value<int> reviewTarget,
  Value<int> newTarget,
  Value<int> deferredReviews,
  Value<int?> requiredNewPerDay,
  Value<int> secondsPerQuestion,
  Value<String> intensity,
  Value<int> createdAt,
  Value<int> updatedAt,
});

class $$DailyPlansTableFilterComposer
    extends Composer<_$AppDatabase, $DailyPlansTable> {
  $$DailyPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get studyDay => $composableBuilder(
    column: $table.studyDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewTarget => $composableBuilder(
    column: $table.reviewTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newTarget => $composableBuilder(
    column: $table.newTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deferredReviews => $composableBuilder(
    column: $table.deferredReviews,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get requiredNewPerDay => $composableBuilder(
    column: $table.requiredNewPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get secondsPerQuestion => $composableBuilder(
    column: $table.secondsPerQuestion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyPlansTable> {
  $$DailyPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get studyDay => $composableBuilder(
    column: $table.studyDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewTarget => $composableBuilder(
    column: $table.reviewTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newTarget => $composableBuilder(
    column: $table.newTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deferredReviews => $composableBuilder(
    column: $table.deferredReviews,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get requiredNewPerDay => $composableBuilder(
    column: $table.requiredNewPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get secondsPerQuestion => $composableBuilder(
    column: $table.secondsPerQuestion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyPlansTable> {
  $$DailyPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get studyDay =>
      $composableBuilder(column: $table.studyDay, builder: (column) => column);

  GeneratedColumn<int> get capacity =>
      $composableBuilder(column: $table.capacity, builder: (column) => column);

  GeneratedColumn<int> get reviewTarget => $composableBuilder(
    column: $table.reviewTarget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get newTarget =>
      $composableBuilder(column: $table.newTarget, builder: (column) => column);

  GeneratedColumn<int> get deferredReviews => $composableBuilder(
    column: $table.deferredReviews,
    builder: (column) => column,
  );

  GeneratedColumn<int> get requiredNewPerDay => $composableBuilder(
    column: $table.requiredNewPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get secondsPerQuestion => $composableBuilder(
    column: $table.secondsPerQuestion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get intensity =>
      $composableBuilder(column: $table.intensity, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DailyPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyPlansTable,
          DailyPlanRow,
          $$DailyPlansTableFilterComposer,
          $$DailyPlansTableOrderingComposer,
          $$DailyPlansTableAnnotationComposer,
          $$DailyPlansTableCreateCompanionBuilder,
          $$DailyPlansTableUpdateCompanionBuilder,
          (
            DailyPlanRow,
            BaseReferences<_$AppDatabase, $DailyPlansTable, DailyPlanRow>,
          ),
          DailyPlanRow,
          PrefetchHooks Function()
        > {
  $$DailyPlansTableTableManager(_$AppDatabase db, $DailyPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> studyDay = const Value.absent(),
                Value<int> capacity = const Value.absent(),
                Value<int> reviewTarget = const Value.absent(),
                Value<int> newTarget = const Value.absent(),
                Value<int> deferredReviews = const Value.absent(),
                Value<int?> requiredNewPerDay = const Value.absent(),
                Value<int> secondsPerQuestion = const Value.absent(),
                Value<String> intensity = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => DailyPlansCompanion(
                studyDay: studyDay,
                capacity: capacity,
                reviewTarget: reviewTarget,
                newTarget: newTarget,
                deferredReviews: deferredReviews,
                requiredNewPerDay: requiredNewPerDay,
                secondsPerQuestion: secondsPerQuestion,
                intensity: intensity,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> studyDay = const Value.absent(),
                required int capacity,
                required int reviewTarget,
                required int newTarget,
                required int deferredReviews,
                Value<int?> requiredNewPerDay = const Value.absent(),
                required int secondsPerQuestion,
                required String intensity,
                required int createdAt,
                required int updatedAt,
              }) => DailyPlansCompanion.insert(
                studyDay: studyDay,
                capacity: capacity,
                reviewTarget: reviewTarget,
                newTarget: newTarget,
                deferredReviews: deferredReviews,
                requiredNewPerDay: requiredNewPerDay,
                secondsPerQuestion: secondsPerQuestion,
                intensity: intensity,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyPlansTable, DailyPlanRow>(table),
                  BaseReferences<_$AppDatabase, $DailyPlansTable, DailyPlanRow>(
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

typedef $$DailyPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyPlansTable,
      DailyPlanRow,
      $$DailyPlansTableFilterComposer,
      $$DailyPlansTableOrderingComposer,
      $$DailyPlansTableAnnotationComposer,
      $$DailyPlansTableCreateCompanionBuilder,
      $$DailyPlansTableUpdateCompanionBuilder,
      (
        DailyPlanRow,
        BaseReferences<_$AppDatabase, $DailyPlansTable, DailyPlanRow>,
      ),
      DailyPlanRow,
      PrefetchHooks Function()
    >;
typedef $$ContentReportsTableCreateCompanionBuilder =
    ContentReportsCompanion Function({
      required String id,
      required String questionId,
      required String reportType,
      required String message,
      required int createdAt,
      Value<bool> dirty,
      Value<int> rowid,
    });
typedef $$ContentReportsTableUpdateCompanionBuilder =
    ContentReportsCompanion Function({
      Value<String> id,
      Value<String> questionId,
      Value<String> reportType,
      Value<String> message,
      Value<int> createdAt,
      Value<bool> dirty,
      Value<int> rowid,
    });

class $$ContentReportsTableFilterComposer
    extends Composer<_$AppDatabase, $ContentReportsTable> {
  $$ContentReportsTableFilterComposer({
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

  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reportType => $composableBuilder(
    column: $table.reportType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContentReportsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContentReportsTable> {
  $$ContentReportsTableOrderingComposer({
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

  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reportType => $composableBuilder(
    column: $table.reportType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContentReportsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContentReportsTable> {
  $$ContentReportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reportType => $composableBuilder(
    column: $table.reportType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$ContentReportsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContentReportsTable,
          ContentReport,
          $$ContentReportsTableFilterComposer,
          $$ContentReportsTableOrderingComposer,
          $$ContentReportsTableAnnotationComposer,
          $$ContentReportsTableCreateCompanionBuilder,
          $$ContentReportsTableUpdateCompanionBuilder,
          (
            ContentReport,
            BaseReferences<_$AppDatabase, $ContentReportsTable, ContentReport>,
          ),
          ContentReport,
          PrefetchHooks Function()
        > {
  $$ContentReportsTableTableManager(
    _$AppDatabase db,
    $ContentReportsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentReportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentReportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentReportsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<String> reportType = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContentReportsCompanion(
                id: id,
                questionId: questionId,
                reportType: reportType,
                message: message,
                createdAt: createdAt,
                dirty: dirty,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String questionId,
                required String reportType,
                required String message,
                required int createdAt,
                Value<bool> dirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContentReportsCompanion.insert(
                id: id,
                questionId: questionId,
                reportType: reportType,
                message: message,
                createdAt: createdAt,
                dirty: dirty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContentReportsTable, ContentReport>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ContentReportsTable,
                    ContentReport
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContentReportsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContentReportsTable,
      ContentReport,
      $$ContentReportsTableFilterComposer,
      $$ContentReportsTableOrderingComposer,
      $$ContentReportsTableAnnotationComposer,
      $$ContentReportsTableCreateCompanionBuilder,
      $$ContentReportsTableUpdateCompanionBuilder,
      (
        ContentReport,
        BaseReferences<_$AppDatabase, $ContentReportsTable, ContentReport>,
      ),
      ContentReport,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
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

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ExamTypesTableTableManager get examTypes =>
      $$ExamTypesTableTableManager(_db, _db.examTypes);
  $$ExamVersionsTableTableManager get examVersions =>
      $$ExamVersionsTableTableManager(_db, _db.examVersions);
  $$ExamSessionsTableTableManager get examSessions =>
      $$ExamSessionsTableTableManager(_db, _db.examSessions);
  $$SubjectsTableTableManager get subjects =>
      $$SubjectsTableTableManager(_db, _db.subjects);
  $$ChaptersTableTableManager get chapters =>
      $$ChaptersTableTableManager(_db, _db.chapters);
  $$SourcesTableTableManager get sources =>
      $$SourcesTableTableManager(_db, _db.sources);
  $$QuestionsTableTableManager get questions =>
      $$QuestionsTableTableManager(_db, _db.questions);
  $$QuestionChoicesTableTableManager get questionChoices =>
      $$QuestionChoicesTableTableManager(_db, _db.questionChoices);
  $$ExplanationsTableTableManager get explanations =>
      $$ExplanationsTableTableManager(_db, _db.explanations);
  $$UserGoalsTableTableManager get userGoals =>
      $$UserGoalsTableTableManager(_db, _db.userGoals);
  $$StudySessionsTableTableManager get studySessions =>
      $$StudySessionsTableTableManager(_db, _db.studySessions);
  $$QuestionAttemptsTableTableManager get questionAttempts =>
      $$QuestionAttemptsTableTableManager(_db, _db.questionAttempts);
  $$ReviewItemsTableTableManager get reviewItems =>
      $$ReviewItemsTableTableManager(_db, _db.reviewItems);
  $$ReviewLogsTableTableManager get reviewLogs =>
      $$ReviewLogsTableTableManager(_db, _db.reviewLogs);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$DailyPlansTableTableManager get dailyPlans =>
      $$DailyPlansTableTableManager(_db, _db.dailyPlans);
  $$ContentReportsTableTableManager get contentReports =>
      $$ContentReportsTableTableManager(_db, _db.contentReports);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
