// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SchedulesTable extends Schedules
    with TableInfo<$SchedulesTable, Schedule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _academicYearMeta = const VerificationMeta(
    'academicYear',
  );
  @override
  late final GeneratedColumn<String> academicYear = GeneratedColumn<String>(
    'academic_year',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  @override
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  static const VerificationMeta _scheduleTypeMeta = const VerificationMeta(
    'scheduleType',
  );
  @override
  late final GeneratedColumn<String> scheduleType = GeneratedColumn<String>(
    'schedule_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('class'),
  );
  static const VerificationMeta _ojtCompanyMeta = const VerificationMeta(
    'ojtCompany',
  );
  @override
  late final GeneratedColumn<String> ojtCompany = GeneratedColumn<String>(
    'ojt_company',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ojtRoleMeta = const VerificationMeta(
    'ojtRole',
  );
  @override
  late final GeneratedColumn<String> ojtRole = GeneratedColumn<String>(
    'ojt_role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ojtSupervisorMeta = const VerificationMeta(
    'ojtSupervisor',
  );
  @override
  late final GeneratedColumn<String> ojtSupervisor = GeneratedColumn<String>(
    'ojt_supervisor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ojtRequiredMinutesMeta =
      const VerificationMeta('ojtRequiredMinutes');
  @override
  late final GeneratedColumn<int> ojtRequiredMinutes = GeneratedColumn<int>(
    'ojt_required_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ojtCompletedOffsetMinutesMeta =
      const VerificationMeta('ojtCompletedOffsetMinutes');
  @override
  late final GeneratedColumn<int> ojtCompletedOffsetMinutes =
      GeneratedColumn<int>(
        'ojt_completed_offset_minutes',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ojtBreakMinutesMeta = const VerificationMeta(
    'ojtBreakMinutes',
  );
  @override
  late final GeneratedColumn<int> ojtBreakMinutes = GeneratedColumn<int>(
    'ojt_break_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ojtDutyModeMeta = const VerificationMeta(
    'ojtDutyMode',
  );
  @override
  late final GeneratedColumn<String> ojtDutyMode = GeneratedColumn<String>(
    'ojt_duty_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ojtShiftPatternIdMeta = const VerificationMeta(
    'ojtShiftPatternId',
  );
  @override
  late final GeneratedColumn<String> ojtShiftPatternId =
      GeneratedColumn<String>(
        'ojt_shift_pattern_id',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    description,
    academicYear,
    term,
    startDate,
    endDate,
    isActive,
    scheduleType,
    ojtCompany,
    ojtRole,
    ojtSupervisor,
    ojtRequiredMinutes,
    ojtCompletedOffsetMinutes,
    ojtBreakMinutes,
    ojtDutyMode,
    ojtShiftPatternId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<Schedule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('academic_year')) {
      context.handle(
        _academicYearMeta,
        academicYear.isAcceptableOrUnknown(
          data['academic_year']!,
          _academicYearMeta,
        ),
      );
    }
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('schedule_type')) {
      context.handle(
        _scheduleTypeMeta,
        scheduleType.isAcceptableOrUnknown(
          data['schedule_type']!,
          _scheduleTypeMeta,
        ),
      );
    }
    if (data.containsKey('ojt_company')) {
      context.handle(
        _ojtCompanyMeta,
        ojtCompany.isAcceptableOrUnknown(data['ojt_company']!, _ojtCompanyMeta),
      );
    }
    if (data.containsKey('ojt_role')) {
      context.handle(
        _ojtRoleMeta,
        ojtRole.isAcceptableOrUnknown(data['ojt_role']!, _ojtRoleMeta),
      );
    }
    if (data.containsKey('ojt_supervisor')) {
      context.handle(
        _ojtSupervisorMeta,
        ojtSupervisor.isAcceptableOrUnknown(
          data['ojt_supervisor']!,
          _ojtSupervisorMeta,
        ),
      );
    }
    if (data.containsKey('ojt_required_minutes')) {
      context.handle(
        _ojtRequiredMinutesMeta,
        ojtRequiredMinutes.isAcceptableOrUnknown(
          data['ojt_required_minutes']!,
          _ojtRequiredMinutesMeta,
        ),
      );
    }
    if (data.containsKey('ojt_completed_offset_minutes')) {
      context.handle(
        _ojtCompletedOffsetMinutesMeta,
        ojtCompletedOffsetMinutes.isAcceptableOrUnknown(
          data['ojt_completed_offset_minutes']!,
          _ojtCompletedOffsetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('ojt_break_minutes')) {
      context.handle(
        _ojtBreakMinutesMeta,
        ojtBreakMinutes.isAcceptableOrUnknown(
          data['ojt_break_minutes']!,
          _ojtBreakMinutesMeta,
        ),
      );
    }
    if (data.containsKey('ojt_duty_mode')) {
      context.handle(
        _ojtDutyModeMeta,
        ojtDutyMode.isAcceptableOrUnknown(
          data['ojt_duty_mode']!,
          _ojtDutyModeMeta,
        ),
      );
    }
    if (data.containsKey('ojt_shift_pattern_id')) {
      context.handle(
        _ojtShiftPatternIdMeta,
        ojtShiftPatternId.isAcceptableOrUnknown(
          data['ojt_shift_pattern_id']!,
          _ojtShiftPatternIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Schedule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Schedule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      academicYear: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}academic_year'],
      ),
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      ),
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      scheduleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_type'],
      )!,
      ojtCompany: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ojt_company'],
      ),
      ojtRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ojt_role'],
      ),
      ojtSupervisor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ojt_supervisor'],
      ),
      ojtRequiredMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ojt_required_minutes'],
      ),
      ojtCompletedOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ojt_completed_offset_minutes'],
      ),
      ojtBreakMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ojt_break_minutes'],
      ),
      ojtDutyMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ojt_duty_mode'],
      ),
      ojtShiftPatternId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ojt_shift_pattern_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SchedulesTable createAlias(String alias) {
    return $SchedulesTable(attachedDatabase, alias);
  }
}

class Schedule extends DataClass implements Insertable<Schedule> {
  final String id;
  final String title;
  final String? description;
  final String? academicYear;
  final String? term;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isActive;
  final String scheduleType;
  final String? ojtCompany;
  final String? ojtRole;
  final String? ojtSupervisor;
  final int? ojtRequiredMinutes;
  final int? ojtCompletedOffsetMinutes;
  final int? ojtBreakMinutes;
  final String? ojtDutyMode;
  final String? ojtShiftPatternId;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Schedule({
    required this.id,
    required this.title,
    this.description,
    this.academicYear,
    this.term,
    this.startDate,
    this.endDate,
    required this.isActive,
    required this.scheduleType,
    this.ojtCompany,
    this.ojtRole,
    this.ojtSupervisor,
    this.ojtRequiredMinutes,
    this.ojtCompletedOffsetMinutes,
    this.ojtBreakMinutes,
    this.ojtDutyMode,
    this.ojtShiftPatternId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || academicYear != null) {
      map['academic_year'] = Variable<String>(academicYear);
    }
    if (!nullToAbsent || term != null) {
      map['term'] = Variable<String>(term);
    }
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<DateTime>(startDate);
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['schedule_type'] = Variable<String>(scheduleType);
    if (!nullToAbsent || ojtCompany != null) {
      map['ojt_company'] = Variable<String>(ojtCompany);
    }
    if (!nullToAbsent || ojtRole != null) {
      map['ojt_role'] = Variable<String>(ojtRole);
    }
    if (!nullToAbsent || ojtSupervisor != null) {
      map['ojt_supervisor'] = Variable<String>(ojtSupervisor);
    }
    if (!nullToAbsent || ojtRequiredMinutes != null) {
      map['ojt_required_minutes'] = Variable<int>(ojtRequiredMinutes);
    }
    if (!nullToAbsent || ojtCompletedOffsetMinutes != null) {
      map['ojt_completed_offset_minutes'] = Variable<int>(
        ojtCompletedOffsetMinutes,
      );
    }
    if (!nullToAbsent || ojtBreakMinutes != null) {
      map['ojt_break_minutes'] = Variable<int>(ojtBreakMinutes);
    }
    if (!nullToAbsent || ojtDutyMode != null) {
      map['ojt_duty_mode'] = Variable<String>(ojtDutyMode);
    }
    if (!nullToAbsent || ojtShiftPatternId != null) {
      map['ojt_shift_pattern_id'] = Variable<String>(ojtShiftPatternId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SchedulesCompanion toCompanion(bool nullToAbsent) {
    return SchedulesCompanion(
      id: Value(id),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      academicYear: academicYear == null && nullToAbsent
          ? const Value.absent()
          : Value(academicYear),
      term: term == null && nullToAbsent ? const Value.absent() : Value(term),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      isActive: Value(isActive),
      scheduleType: Value(scheduleType),
      ojtCompany: ojtCompany == null && nullToAbsent
          ? const Value.absent()
          : Value(ojtCompany),
      ojtRole: ojtRole == null && nullToAbsent
          ? const Value.absent()
          : Value(ojtRole),
      ojtSupervisor: ojtSupervisor == null && nullToAbsent
          ? const Value.absent()
          : Value(ojtSupervisor),
      ojtRequiredMinutes: ojtRequiredMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(ojtRequiredMinutes),
      ojtCompletedOffsetMinutes:
          ojtCompletedOffsetMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(ojtCompletedOffsetMinutes),
      ojtBreakMinutes: ojtBreakMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(ojtBreakMinutes),
      ojtDutyMode: ojtDutyMode == null && nullToAbsent
          ? const Value.absent()
          : Value(ojtDutyMode),
      ojtShiftPatternId: ojtShiftPatternId == null && nullToAbsent
          ? const Value.absent()
          : Value(ojtShiftPatternId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Schedule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Schedule(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      academicYear: serializer.fromJson<String?>(json['academicYear']),
      term: serializer.fromJson<String?>(json['term']),
      startDate: serializer.fromJson<DateTime?>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      scheduleType: serializer.fromJson<String>(json['scheduleType']),
      ojtCompany: serializer.fromJson<String?>(json['ojtCompany']),
      ojtRole: serializer.fromJson<String?>(json['ojtRole']),
      ojtSupervisor: serializer.fromJson<String?>(json['ojtSupervisor']),
      ojtRequiredMinutes: serializer.fromJson<int?>(json['ojtRequiredMinutes']),
      ojtCompletedOffsetMinutes: serializer.fromJson<int?>(
        json['ojtCompletedOffsetMinutes'],
      ),
      ojtBreakMinutes: serializer.fromJson<int?>(json['ojtBreakMinutes']),
      ojtDutyMode: serializer.fromJson<String?>(json['ojtDutyMode']),
      ojtShiftPatternId: serializer.fromJson<String?>(
        json['ojtShiftPatternId'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'academicYear': serializer.toJson<String?>(academicYear),
      'term': serializer.toJson<String?>(term),
      'startDate': serializer.toJson<DateTime?>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'isActive': serializer.toJson<bool>(isActive),
      'scheduleType': serializer.toJson<String>(scheduleType),
      'ojtCompany': serializer.toJson<String?>(ojtCompany),
      'ojtRole': serializer.toJson<String?>(ojtRole),
      'ojtSupervisor': serializer.toJson<String?>(ojtSupervisor),
      'ojtRequiredMinutes': serializer.toJson<int?>(ojtRequiredMinutes),
      'ojtCompletedOffsetMinutes': serializer.toJson<int?>(
        ojtCompletedOffsetMinutes,
      ),
      'ojtBreakMinutes': serializer.toJson<int?>(ojtBreakMinutes),
      'ojtDutyMode': serializer.toJson<String?>(ojtDutyMode),
      'ojtShiftPatternId': serializer.toJson<String?>(ojtShiftPatternId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Schedule copyWith({
    String? id,
    String? title,
    Value<String?> description = const Value.absent(),
    Value<String?> academicYear = const Value.absent(),
    Value<String?> term = const Value.absent(),
    Value<DateTime?> startDate = const Value.absent(),
    Value<DateTime?> endDate = const Value.absent(),
    bool? isActive,
    String? scheduleType,
    Value<String?> ojtCompany = const Value.absent(),
    Value<String?> ojtRole = const Value.absent(),
    Value<String?> ojtSupervisor = const Value.absent(),
    Value<int?> ojtRequiredMinutes = const Value.absent(),
    Value<int?> ojtCompletedOffsetMinutes = const Value.absent(),
    Value<int?> ojtBreakMinutes = const Value.absent(),
    Value<String?> ojtDutyMode = const Value.absent(),
    Value<String?> ojtShiftPatternId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Schedule(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    academicYear: academicYear.present ? academicYear.value : this.academicYear,
    term: term.present ? term.value : this.term,
    startDate: startDate.present ? startDate.value : this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    isActive: isActive ?? this.isActive,
    scheduleType: scheduleType ?? this.scheduleType,
    ojtCompany: ojtCompany.present ? ojtCompany.value : this.ojtCompany,
    ojtRole: ojtRole.present ? ojtRole.value : this.ojtRole,
    ojtSupervisor: ojtSupervisor.present
        ? ojtSupervisor.value
        : this.ojtSupervisor,
    ojtRequiredMinutes: ojtRequiredMinutes.present
        ? ojtRequiredMinutes.value
        : this.ojtRequiredMinutes,
    ojtCompletedOffsetMinutes: ojtCompletedOffsetMinutes.present
        ? ojtCompletedOffsetMinutes.value
        : this.ojtCompletedOffsetMinutes,
    ojtBreakMinutes: ojtBreakMinutes.present
        ? ojtBreakMinutes.value
        : this.ojtBreakMinutes,
    ojtDutyMode: ojtDutyMode.present ? ojtDutyMode.value : this.ojtDutyMode,
    ojtShiftPatternId: ojtShiftPatternId.present
        ? ojtShiftPatternId.value
        : this.ojtShiftPatternId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Schedule copyWithCompanion(SchedulesCompanion data) {
    return Schedule(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      academicYear: data.academicYear.present
          ? data.academicYear.value
          : this.academicYear,
      term: data.term.present ? data.term.value : this.term,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      scheduleType: data.scheduleType.present
          ? data.scheduleType.value
          : this.scheduleType,
      ojtCompany: data.ojtCompany.present
          ? data.ojtCompany.value
          : this.ojtCompany,
      ojtRole: data.ojtRole.present ? data.ojtRole.value : this.ojtRole,
      ojtSupervisor: data.ojtSupervisor.present
          ? data.ojtSupervisor.value
          : this.ojtSupervisor,
      ojtRequiredMinutes: data.ojtRequiredMinutes.present
          ? data.ojtRequiredMinutes.value
          : this.ojtRequiredMinutes,
      ojtCompletedOffsetMinutes: data.ojtCompletedOffsetMinutes.present
          ? data.ojtCompletedOffsetMinutes.value
          : this.ojtCompletedOffsetMinutes,
      ojtBreakMinutes: data.ojtBreakMinutes.present
          ? data.ojtBreakMinutes.value
          : this.ojtBreakMinutes,
      ojtDutyMode: data.ojtDutyMode.present
          ? data.ojtDutyMode.value
          : this.ojtDutyMode,
      ojtShiftPatternId: data.ojtShiftPatternId.present
          ? data.ojtShiftPatternId.value
          : this.ojtShiftPatternId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Schedule(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('academicYear: $academicYear, ')
          ..write('term: $term, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('isActive: $isActive, ')
          ..write('scheduleType: $scheduleType, ')
          ..write('ojtCompany: $ojtCompany, ')
          ..write('ojtRole: $ojtRole, ')
          ..write('ojtSupervisor: $ojtSupervisor, ')
          ..write('ojtRequiredMinutes: $ojtRequiredMinutes, ')
          ..write('ojtCompletedOffsetMinutes: $ojtCompletedOffsetMinutes, ')
          ..write('ojtBreakMinutes: $ojtBreakMinutes, ')
          ..write('ojtDutyMode: $ojtDutyMode, ')
          ..write('ojtShiftPatternId: $ojtShiftPatternId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    academicYear,
    term,
    startDate,
    endDate,
    isActive,
    scheduleType,
    ojtCompany,
    ojtRole,
    ojtSupervisor,
    ojtRequiredMinutes,
    ojtCompletedOffsetMinutes,
    ojtBreakMinutes,
    ojtDutyMode,
    ojtShiftPatternId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Schedule &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.academicYear == this.academicYear &&
          other.term == this.term &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.isActive == this.isActive &&
          other.scheduleType == this.scheduleType &&
          other.ojtCompany == this.ojtCompany &&
          other.ojtRole == this.ojtRole &&
          other.ojtSupervisor == this.ojtSupervisor &&
          other.ojtRequiredMinutes == this.ojtRequiredMinutes &&
          other.ojtCompletedOffsetMinutes == this.ojtCompletedOffsetMinutes &&
          other.ojtBreakMinutes == this.ojtBreakMinutes &&
          other.ojtDutyMode == this.ojtDutyMode &&
          other.ojtShiftPatternId == this.ojtShiftPatternId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SchedulesCompanion extends UpdateCompanion<Schedule> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> description;
  final Value<String?> academicYear;
  final Value<String?> term;
  final Value<DateTime?> startDate;
  final Value<DateTime?> endDate;
  final Value<bool> isActive;
  final Value<String> scheduleType;
  final Value<String?> ojtCompany;
  final Value<String?> ojtRole;
  final Value<String?> ojtSupervisor;
  final Value<int?> ojtRequiredMinutes;
  final Value<int?> ojtCompletedOffsetMinutes;
  final Value<int?> ojtBreakMinutes;
  final Value<String?> ojtDutyMode;
  final Value<String?> ojtShiftPatternId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SchedulesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.academicYear = const Value.absent(),
    this.term = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.isActive = const Value.absent(),
    this.scheduleType = const Value.absent(),
    this.ojtCompany = const Value.absent(),
    this.ojtRole = const Value.absent(),
    this.ojtSupervisor = const Value.absent(),
    this.ojtRequiredMinutes = const Value.absent(),
    this.ojtCompletedOffsetMinutes = const Value.absent(),
    this.ojtBreakMinutes = const Value.absent(),
    this.ojtDutyMode = const Value.absent(),
    this.ojtShiftPatternId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SchedulesCompanion.insert({
    required String id,
    required String title,
    this.description = const Value.absent(),
    this.academicYear = const Value.absent(),
    this.term = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.isActive = const Value.absent(),
    this.scheduleType = const Value.absent(),
    this.ojtCompany = const Value.absent(),
    this.ojtRole = const Value.absent(),
    this.ojtSupervisor = const Value.absent(),
    this.ojtRequiredMinutes = const Value.absent(),
    this.ojtCompletedOffsetMinutes = const Value.absent(),
    this.ojtBreakMinutes = const Value.absent(),
    this.ojtDutyMode = const Value.absent(),
    this.ojtShiftPatternId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title);
  static Insertable<Schedule> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? academicYear,
    Expression<String>? term,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<bool>? isActive,
    Expression<String>? scheduleType,
    Expression<String>? ojtCompany,
    Expression<String>? ojtRole,
    Expression<String>? ojtSupervisor,
    Expression<int>? ojtRequiredMinutes,
    Expression<int>? ojtCompletedOffsetMinutes,
    Expression<int>? ojtBreakMinutes,
    Expression<String>? ojtDutyMode,
    Expression<String>? ojtShiftPatternId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (academicYear != null) 'academic_year': academicYear,
      if (term != null) 'term': term,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (isActive != null) 'is_active': isActive,
      if (scheduleType != null) 'schedule_type': scheduleType,
      if (ojtCompany != null) 'ojt_company': ojtCompany,
      if (ojtRole != null) 'ojt_role': ojtRole,
      if (ojtSupervisor != null) 'ojt_supervisor': ojtSupervisor,
      if (ojtRequiredMinutes != null)
        'ojt_required_minutes': ojtRequiredMinutes,
      if (ojtCompletedOffsetMinutes != null)
        'ojt_completed_offset_minutes': ojtCompletedOffsetMinutes,
      if (ojtBreakMinutes != null) 'ojt_break_minutes': ojtBreakMinutes,
      if (ojtDutyMode != null) 'ojt_duty_mode': ojtDutyMode,
      if (ojtShiftPatternId != null) 'ojt_shift_pattern_id': ojtShiftPatternId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SchedulesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? description,
    Value<String?>? academicYear,
    Value<String?>? term,
    Value<DateTime?>? startDate,
    Value<DateTime?>? endDate,
    Value<bool>? isActive,
    Value<String>? scheduleType,
    Value<String?>? ojtCompany,
    Value<String?>? ojtRole,
    Value<String?>? ojtSupervisor,
    Value<int?>? ojtRequiredMinutes,
    Value<int?>? ojtCompletedOffsetMinutes,
    Value<int?>? ojtBreakMinutes,
    Value<String?>? ojtDutyMode,
    Value<String?>? ojtShiftPatternId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SchedulesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      academicYear: academicYear ?? this.academicYear,
      term: term ?? this.term,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      scheduleType: scheduleType ?? this.scheduleType,
      ojtCompany: ojtCompany ?? this.ojtCompany,
      ojtRole: ojtRole ?? this.ojtRole,
      ojtSupervisor: ojtSupervisor ?? this.ojtSupervisor,
      ojtRequiredMinutes: ojtRequiredMinutes ?? this.ojtRequiredMinutes,
      ojtCompletedOffsetMinutes:
          ojtCompletedOffsetMinutes ?? this.ojtCompletedOffsetMinutes,
      ojtBreakMinutes: ojtBreakMinutes ?? this.ojtBreakMinutes,
      ojtDutyMode: ojtDutyMode ?? this.ojtDutyMode,
      ojtShiftPatternId: ojtShiftPatternId ?? this.ojtShiftPatternId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (academicYear.present) {
      map['academic_year'] = Variable<String>(academicYear.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (scheduleType.present) {
      map['schedule_type'] = Variable<String>(scheduleType.value);
    }
    if (ojtCompany.present) {
      map['ojt_company'] = Variable<String>(ojtCompany.value);
    }
    if (ojtRole.present) {
      map['ojt_role'] = Variable<String>(ojtRole.value);
    }
    if (ojtSupervisor.present) {
      map['ojt_supervisor'] = Variable<String>(ojtSupervisor.value);
    }
    if (ojtRequiredMinutes.present) {
      map['ojt_required_minutes'] = Variable<int>(ojtRequiredMinutes.value);
    }
    if (ojtCompletedOffsetMinutes.present) {
      map['ojt_completed_offset_minutes'] = Variable<int>(
        ojtCompletedOffsetMinutes.value,
      );
    }
    if (ojtBreakMinutes.present) {
      map['ojt_break_minutes'] = Variable<int>(ojtBreakMinutes.value);
    }
    if (ojtDutyMode.present) {
      map['ojt_duty_mode'] = Variable<String>(ojtDutyMode.value);
    }
    if (ojtShiftPatternId.present) {
      map['ojt_shift_pattern_id'] = Variable<String>(ojtShiftPatternId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SchedulesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('academicYear: $academicYear, ')
          ..write('term: $term, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('isActive: $isActive, ')
          ..write('scheduleType: $scheduleType, ')
          ..write('ojtCompany: $ojtCompany, ')
          ..write('ojtRole: $ojtRole, ')
          ..write('ojtSupervisor: $ojtSupervisor, ')
          ..write('ojtRequiredMinutes: $ojtRequiredMinutes, ')
          ..write('ojtCompletedOffsetMinutes: $ojtCompletedOffsetMinutes, ')
          ..write('ojtBreakMinutes: $ojtBreakMinutes, ')
          ..write('ojtDutyMode: $ojtDutyMode, ')
          ..write('ojtShiftPatternId: $ojtShiftPatternId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduleEntriesTable extends ScheduleEntries
    with TableInfo<$ScheduleEntriesTable, ScheduleEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduleEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<String> scheduleId = GeneratedColumn<String>(
    'schedule_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES schedules (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 300,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayOfWeekMeta = const VerificationMeta(
    'dayOfWeek',
  );
  @override
  late final GeneratedColumn<int> dayOfWeek = GeneratedColumn<int>(
    'day_of_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<String> startTime = GeneratedColumn<String>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<String> endTime = GeneratedColumn<String>(
    'end_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _instructorMeta = const VerificationMeta(
    'instructor',
  );
  @override
  late final GeneratedColumn<String> instructor = GeneratedColumn<String>(
    'instructor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('class'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF2947C7),
  );
  static const VerificationMeta _recurrenceRuleMeta = const VerificationMeta(
    'recurrenceRule',
  );
  @override
  late final GeneratedColumn<String> recurrenceRule = GeneratedColumn<String>(
    'recurrence_rule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAllDayMeta = const VerificationMeta(
    'isAllDay',
  );
  @override
  late final GeneratedColumn<bool> isAllDay = GeneratedColumn<bool>(
    'is_all_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_all_day" IN (0, 1))',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scheduleId,
    title,
    description,
    dayOfWeek,
    startTime,
    endTime,
    location,
    instructor,
    category,
    color,
    recurrenceRule,
    isAllDay,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduleEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scheduleIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('day_of_week')) {
      context.handle(
        _dayOfWeekMeta,
        dayOfWeek.isAcceptableOrUnknown(data['day_of_week']!, _dayOfWeekMeta),
      );
    } else if (isInserting) {
      context.missing(_dayOfWeekMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('instructor')) {
      context.handle(
        _instructorMeta,
        instructor.isAcceptableOrUnknown(data['instructor']!, _instructorMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('recurrence_rule')) {
      context.handle(
        _recurrenceRuleMeta,
        recurrenceRule.isAcceptableOrUnknown(
          data['recurrence_rule']!,
          _recurrenceRuleMeta,
        ),
      );
    }
    if (data.containsKey('is_all_day')) {
      context.handle(
        _isAllDayMeta,
        isAllDay.isAcceptableOrUnknown(data['is_all_day']!, _isAllDayMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScheduleEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      dayOfWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_of_week'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_time'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      instructor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructor'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      recurrenceRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_rule'],
      ),
      isAllDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_all_day'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ScheduleEntriesTable createAlias(String alias) {
    return $ScheduleEntriesTable(attachedDatabase, alias);
  }
}

class ScheduleEntry extends DataClass implements Insertable<ScheduleEntry> {
  final String id;
  final String scheduleId;
  final String title;
  final String? description;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final String? location;
  final String? instructor;
  final String category;
  final int color;
  final String? recurrenceRule;
  final bool isAllDay;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ScheduleEntry({
    required this.id,
    required this.scheduleId,
    required this.title,
    this.description,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.location,
    this.instructor,
    required this.category,
    required this.color,
    this.recurrenceRule,
    required this.isAllDay,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['schedule_id'] = Variable<String>(scheduleId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['day_of_week'] = Variable<int>(dayOfWeek);
    map['start_time'] = Variable<String>(startTime);
    map['end_time'] = Variable<String>(endTime);
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || instructor != null) {
      map['instructor'] = Variable<String>(instructor);
    }
    map['category'] = Variable<String>(category);
    map['color'] = Variable<int>(color);
    if (!nullToAbsent || recurrenceRule != null) {
      map['recurrence_rule'] = Variable<String>(recurrenceRule);
    }
    map['is_all_day'] = Variable<bool>(isAllDay);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ScheduleEntriesCompanion toCompanion(bool nullToAbsent) {
    return ScheduleEntriesCompanion(
      id: Value(id),
      scheduleId: Value(scheduleId),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      dayOfWeek: Value(dayOfWeek),
      startTime: Value(startTime),
      endTime: Value(endTime),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      instructor: instructor == null && nullToAbsent
          ? const Value.absent()
          : Value(instructor),
      category: Value(category),
      color: Value(color),
      recurrenceRule: recurrenceRule == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceRule),
      isAllDay: Value(isAllDay),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ScheduleEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleEntry(
      id: serializer.fromJson<String>(json['id']),
      scheduleId: serializer.fromJson<String>(json['scheduleId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      dayOfWeek: serializer.fromJson<int>(json['dayOfWeek']),
      startTime: serializer.fromJson<String>(json['startTime']),
      endTime: serializer.fromJson<String>(json['endTime']),
      location: serializer.fromJson<String?>(json['location']),
      instructor: serializer.fromJson<String?>(json['instructor']),
      category: serializer.fromJson<String>(json['category']),
      color: serializer.fromJson<int>(json['color']),
      recurrenceRule: serializer.fromJson<String?>(json['recurrenceRule']),
      isAllDay: serializer.fromJson<bool>(json['isAllDay']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scheduleId': serializer.toJson<String>(scheduleId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'dayOfWeek': serializer.toJson<int>(dayOfWeek),
      'startTime': serializer.toJson<String>(startTime),
      'endTime': serializer.toJson<String>(endTime),
      'location': serializer.toJson<String?>(location),
      'instructor': serializer.toJson<String?>(instructor),
      'category': serializer.toJson<String>(category),
      'color': serializer.toJson<int>(color),
      'recurrenceRule': serializer.toJson<String?>(recurrenceRule),
      'isAllDay': serializer.toJson<bool>(isAllDay),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ScheduleEntry copyWith({
    String? id,
    String? scheduleId,
    String? title,
    Value<String?> description = const Value.absent(),
    int? dayOfWeek,
    String? startTime,
    String? endTime,
    Value<String?> location = const Value.absent(),
    Value<String?> instructor = const Value.absent(),
    String? category,
    int? color,
    Value<String?> recurrenceRule = const Value.absent(),
    bool? isAllDay,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ScheduleEntry(
    id: id ?? this.id,
    scheduleId: scheduleId ?? this.scheduleId,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    dayOfWeek: dayOfWeek ?? this.dayOfWeek,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    location: location.present ? location.value : this.location,
    instructor: instructor.present ? instructor.value : this.instructor,
    category: category ?? this.category,
    color: color ?? this.color,
    recurrenceRule: recurrenceRule.present
        ? recurrenceRule.value
        : this.recurrenceRule,
    isAllDay: isAllDay ?? this.isAllDay,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ScheduleEntry copyWithCompanion(ScheduleEntriesCompanion data) {
    return ScheduleEntry(
      id: data.id.present ? data.id.value : this.id,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      dayOfWeek: data.dayOfWeek.present ? data.dayOfWeek.value : this.dayOfWeek,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      location: data.location.present ? data.location.value : this.location,
      instructor: data.instructor.present
          ? data.instructor.value
          : this.instructor,
      category: data.category.present ? data.category.value : this.category,
      color: data.color.present ? data.color.value : this.color,
      recurrenceRule: data.recurrenceRule.present
          ? data.recurrenceRule.value
          : this.recurrenceRule,
      isAllDay: data.isAllDay.present ? data.isAllDay.value : this.isAllDay,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleEntry(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('location: $location, ')
          ..write('instructor: $instructor, ')
          ..write('category: $category, ')
          ..write('color: $color, ')
          ..write('recurrenceRule: $recurrenceRule, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scheduleId,
    title,
    description,
    dayOfWeek,
    startTime,
    endTime,
    location,
    instructor,
    category,
    color,
    recurrenceRule,
    isAllDay,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleEntry &&
          other.id == this.id &&
          other.scheduleId == this.scheduleId &&
          other.title == this.title &&
          other.description == this.description &&
          other.dayOfWeek == this.dayOfWeek &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.location == this.location &&
          other.instructor == this.instructor &&
          other.category == this.category &&
          other.color == this.color &&
          other.recurrenceRule == this.recurrenceRule &&
          other.isAllDay == this.isAllDay &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ScheduleEntriesCompanion extends UpdateCompanion<ScheduleEntry> {
  final Value<String> id;
  final Value<String> scheduleId;
  final Value<String> title;
  final Value<String?> description;
  final Value<int> dayOfWeek;
  final Value<String> startTime;
  final Value<String> endTime;
  final Value<String?> location;
  final Value<String?> instructor;
  final Value<String> category;
  final Value<int> color;
  final Value<String?> recurrenceRule;
  final Value<bool> isAllDay;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ScheduleEntriesCompanion({
    this.id = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.dayOfWeek = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.location = const Value.absent(),
    this.instructor = const Value.absent(),
    this.category = const Value.absent(),
    this.color = const Value.absent(),
    this.recurrenceRule = const Value.absent(),
    this.isAllDay = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScheduleEntriesCompanion.insert({
    required String id,
    required String scheduleId,
    required String title,
    this.description = const Value.absent(),
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    this.location = const Value.absent(),
    this.instructor = const Value.absent(),
    this.category = const Value.absent(),
    this.color = const Value.absent(),
    this.recurrenceRule = const Value.absent(),
    this.isAllDay = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       scheduleId = Value(scheduleId),
       title = Value(title),
       dayOfWeek = Value(dayOfWeek),
       startTime = Value(startTime),
       endTime = Value(endTime);
  static Insertable<ScheduleEntry> custom({
    Expression<String>? id,
    Expression<String>? scheduleId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<int>? dayOfWeek,
    Expression<String>? startTime,
    Expression<String>? endTime,
    Expression<String>? location,
    Expression<String>? instructor,
    Expression<String>? category,
    Expression<int>? color,
    Expression<String>? recurrenceRule,
    Expression<bool>? isAllDay,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (dayOfWeek != null) 'day_of_week': dayOfWeek,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (location != null) 'location': location,
      if (instructor != null) 'instructor': instructor,
      if (category != null) 'category': category,
      if (color != null) 'color': color,
      if (recurrenceRule != null) 'recurrence_rule': recurrenceRule,
      if (isAllDay != null) 'is_all_day': isAllDay,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScheduleEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? scheduleId,
    Value<String>? title,
    Value<String?>? description,
    Value<int>? dayOfWeek,
    Value<String>? startTime,
    Value<String>? endTime,
    Value<String?>? location,
    Value<String?>? instructor,
    Value<String>? category,
    Value<int>? color,
    Value<String?>? recurrenceRule,
    Value<bool>? isAllDay,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ScheduleEntriesCompanion(
      id: id ?? this.id,
      scheduleId: scheduleId ?? this.scheduleId,
      title: title ?? this.title,
      description: description ?? this.description,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      location: location ?? this.location,
      instructor: instructor ?? this.instructor,
      category: category ?? this.category,
      color: color ?? this.color,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      isAllDay: isAllDay ?? this.isAllDay,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<String>(scheduleId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (dayOfWeek.present) {
      map['day_of_week'] = Variable<int>(dayOfWeek.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<String>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<String>(endTime.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (instructor.present) {
      map['instructor'] = Variable<String>(instructor.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (recurrenceRule.present) {
      map['recurrence_rule'] = Variable<String>(recurrenceRule.value);
    }
    if (isAllDay.present) {
      map['is_all_day'] = Variable<bool>(isAllDay.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleEntriesCompanion(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('location: $location, ')
          ..write('instructor: $instructor, ')
          ..write('category: $category, ')
          ..write('color: $color, ')
          ..write('recurrenceRule: $recurrenceRule, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportsTable extends Imports with TableInfo<$ImportsTable, Import> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<String> scheduleId = GeneratedColumn<String>(
    'schedule_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES schedules (id)',
    ),
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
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
  static const VerificationMeta _processingStatusMeta = const VerificationMeta(
    'processingStatus',
  );
  @override
  late final GeneratedColumn<String> processingStatus = GeneratedColumn<String>(
    'processing_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    true,
    type: DriftSqlType.double,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scheduleId,
    fileName,
    sourceType,
    processingStatus,
    rawText,
    confidence,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'imports';
  @override
  VerificationContext validateIntegrity(
    Insertable<Import> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('processing_status')) {
      context.handle(
        _processingStatusMeta,
        processingStatus.isAcceptableOrUnknown(
          data['processing_status']!,
          _processingStatusMeta,
        ),
      );
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Import map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Import(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_id'],
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      processingStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}processing_status'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ImportsTable createAlias(String alias) {
    return $ImportsTable(attachedDatabase, alias);
  }
}

class Import extends DataClass implements Insertable<Import> {
  final String id;
  final String? scheduleId;
  final String fileName;
  final String sourceType;
  final String processingStatus;
  final String? rawText;
  final double? confidence;
  final DateTime createdAt;
  const Import({
    required this.id,
    this.scheduleId,
    required this.fileName,
    required this.sourceType,
    required this.processingStatus,
    this.rawText,
    this.confidence,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || scheduleId != null) {
      map['schedule_id'] = Variable<String>(scheduleId);
    }
    map['file_name'] = Variable<String>(fileName);
    map['source_type'] = Variable<String>(sourceType);
    map['processing_status'] = Variable<String>(processingStatus);
    if (!nullToAbsent || rawText != null) {
      map['raw_text'] = Variable<String>(rawText);
    }
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<double>(confidence);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ImportsCompanion toCompanion(bool nullToAbsent) {
    return ImportsCompanion(
      id: Value(id),
      scheduleId: scheduleId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduleId),
      fileName: Value(fileName),
      sourceType: Value(sourceType),
      processingStatus: Value(processingStatus),
      rawText: rawText == null && nullToAbsent
          ? const Value.absent()
          : Value(rawText),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      createdAt: Value(createdAt),
    );
  }

  factory Import.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Import(
      id: serializer.fromJson<String>(json['id']),
      scheduleId: serializer.fromJson<String?>(json['scheduleId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      processingStatus: serializer.fromJson<String>(json['processingStatus']),
      rawText: serializer.fromJson<String?>(json['rawText']),
      confidence: serializer.fromJson<double?>(json['confidence']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scheduleId': serializer.toJson<String?>(scheduleId),
      'fileName': serializer.toJson<String>(fileName),
      'sourceType': serializer.toJson<String>(sourceType),
      'processingStatus': serializer.toJson<String>(processingStatus),
      'rawText': serializer.toJson<String?>(rawText),
      'confidence': serializer.toJson<double?>(confidence),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Import copyWith({
    String? id,
    Value<String?> scheduleId = const Value.absent(),
    String? fileName,
    String? sourceType,
    String? processingStatus,
    Value<String?> rawText = const Value.absent(),
    Value<double?> confidence = const Value.absent(),
    DateTime? createdAt,
  }) => Import(
    id: id ?? this.id,
    scheduleId: scheduleId.present ? scheduleId.value : this.scheduleId,
    fileName: fileName ?? this.fileName,
    sourceType: sourceType ?? this.sourceType,
    processingStatus: processingStatus ?? this.processingStatus,
    rawText: rawText.present ? rawText.value : this.rawText,
    confidence: confidence.present ? confidence.value : this.confidence,
    createdAt: createdAt ?? this.createdAt,
  );
  Import copyWithCompanion(ImportsCompanion data) {
    return Import(
      id: data.id.present ? data.id.value : this.id,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      processingStatus: data.processingStatus.present
          ? data.processingStatus.value
          : this.processingStatus,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Import(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('fileName: $fileName, ')
          ..write('sourceType: $sourceType, ')
          ..write('processingStatus: $processingStatus, ')
          ..write('rawText: $rawText, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scheduleId,
    fileName,
    sourceType,
    processingStatus,
    rawText,
    confidence,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Import &&
          other.id == this.id &&
          other.scheduleId == this.scheduleId &&
          other.fileName == this.fileName &&
          other.sourceType == this.sourceType &&
          other.processingStatus == this.processingStatus &&
          other.rawText == this.rawText &&
          other.confidence == this.confidence &&
          other.createdAt == this.createdAt);
}

class ImportsCompanion extends UpdateCompanion<Import> {
  final Value<String> id;
  final Value<String?> scheduleId;
  final Value<String> fileName;
  final Value<String> sourceType;
  final Value<String> processingStatus;
  final Value<String?> rawText;
  final Value<double?> confidence;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ImportsCompanion({
    this.id = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.processingStatus = const Value.absent(),
    this.rawText = const Value.absent(),
    this.confidence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportsCompanion.insert({
    required String id,
    this.scheduleId = const Value.absent(),
    required String fileName,
    required String sourceType,
    this.processingStatus = const Value.absent(),
    this.rawText = const Value.absent(),
    this.confidence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fileName = Value(fileName),
       sourceType = Value(sourceType);
  static Insertable<Import> custom({
    Expression<String>? id,
    Expression<String>? scheduleId,
    Expression<String>? fileName,
    Expression<String>? sourceType,
    Expression<String>? processingStatus,
    Expression<String>? rawText,
    Expression<double>? confidence,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (fileName != null) 'file_name': fileName,
      if (sourceType != null) 'source_type': sourceType,
      if (processingStatus != null) 'processing_status': processingStatus,
      if (rawText != null) 'raw_text': rawText,
      if (confidence != null) 'confidence': confidence,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportsCompanion copyWith({
    Value<String>? id,
    Value<String?>? scheduleId,
    Value<String>? fileName,
    Value<String>? sourceType,
    Value<String>? processingStatus,
    Value<String?>? rawText,
    Value<double?>? confidence,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ImportsCompanion(
      id: id ?? this.id,
      scheduleId: scheduleId ?? this.scheduleId,
      fileName: fileName ?? this.fileName,
      sourceType: sourceType ?? this.sourceType,
      processingStatus: processingStatus ?? this.processingStatus,
      rawText: rawText ?? this.rawText,
      confidence: confidence ?? this.confidence,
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
    if (scheduleId.present) {
      map['schedule_id'] = Variable<String>(scheduleId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (processingStatus.present) {
      map['processing_status'] = Variable<String>(processingStatus.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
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
    return (StringBuffer('ImportsCompanion(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('fileName: $fileName, ')
          ..write('sourceType: $sourceType, ')
          ..write('processingStatus: $processingStatus, ')
          ..write('rawText: $rawText, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserPreferencesTable extends UserPreferences
    with TableInfo<$UserPreferencesTable, UserPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('light'),
  );
  static const VerificationMeta _timeFormatMeta = const VerificationMeta(
    'timeFormat',
  );
  @override
  late final GeneratedColumn<String> timeFormat = GeneratedColumn<String>(
    'time_format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('12h'),
  );
  static const VerificationMeta _weekStartsMondayMeta = const VerificationMeta(
    'weekStartsMonday',
  );
  @override
  late final GeneratedColumn<bool> weekStartsMonday = GeneratedColumn<bool>(
    'week_starts_monday',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("week_starts_monday" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _defaultScheduleViewMeta =
      const VerificationMeta('defaultScheduleView');
  @override
  late final GeneratedColumn<String> defaultScheduleView =
      GeneratedColumn<String>(
        'default_schedule_view',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('week'),
      );
  static const VerificationMeta _notify30MinMeta = const VerificationMeta(
    'notify30Min',
  );
  @override
  late final GeneratedColumn<bool> notify30Min = GeneratedColumn<bool>(
    'notify30_min',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify30_min" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notify15MinMeta = const VerificationMeta(
    'notify15Min',
  );
  @override
  late final GeneratedColumn<bool> notify15Min = GeneratedColumn<bool>(
    'notify15_min',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify15_min" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notify10MinMeta = const VerificationMeta(
    'notify10Min',
  );
  @override
  late final GeneratedColumn<bool> notify10Min = GeneratedColumn<bool>(
    'notify10_min',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify10_min" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notify5MinMeta = const VerificationMeta(
    'notify5Min',
  );
  @override
  late final GeneratedColumn<bool> notify5Min = GeneratedColumn<bool>(
    'notify5_min',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify5_min" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notifyAtStartMeta = const VerificationMeta(
    'notifyAtStart',
  );
  @override
  late final GeneratedColumn<bool> notifyAtStart = GeneratedColumn<bool>(
    'notify_at_start',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_at_start" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    themeMode,
    timeFormat,
    weekStartsMonday,
    defaultScheduleView,
    notify30Min,
    notify15Min,
    notify10Min,
    notify5Min,
    notifyAtStart,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserPreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('time_format')) {
      context.handle(
        _timeFormatMeta,
        timeFormat.isAcceptableOrUnknown(data['time_format']!, _timeFormatMeta),
      );
    }
    if (data.containsKey('week_starts_monday')) {
      context.handle(
        _weekStartsMondayMeta,
        weekStartsMonday.isAcceptableOrUnknown(
          data['week_starts_monday']!,
          _weekStartsMondayMeta,
        ),
      );
    }
    if (data.containsKey('default_schedule_view')) {
      context.handle(
        _defaultScheduleViewMeta,
        defaultScheduleView.isAcceptableOrUnknown(
          data['default_schedule_view']!,
          _defaultScheduleViewMeta,
        ),
      );
    }
    if (data.containsKey('notify30_min')) {
      context.handle(
        _notify30MinMeta,
        notify30Min.isAcceptableOrUnknown(
          data['notify30_min']!,
          _notify30MinMeta,
        ),
      );
    }
    if (data.containsKey('notify15_min')) {
      context.handle(
        _notify15MinMeta,
        notify15Min.isAcceptableOrUnknown(
          data['notify15_min']!,
          _notify15MinMeta,
        ),
      );
    }
    if (data.containsKey('notify10_min')) {
      context.handle(
        _notify10MinMeta,
        notify10Min.isAcceptableOrUnknown(
          data['notify10_min']!,
          _notify10MinMeta,
        ),
      );
    }
    if (data.containsKey('notify5_min')) {
      context.handle(
        _notify5MinMeta,
        notify5Min.isAcceptableOrUnknown(data['notify5_min']!, _notify5MinMeta),
      );
    }
    if (data.containsKey('notify_at_start')) {
      context.handle(
        _notifyAtStartMeta,
        notifyAtStart.isAcceptableOrUnknown(
          data['notify_at_start']!,
          _notifyAtStartMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPreference(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      timeFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_format'],
      )!,
      weekStartsMonday: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}week_starts_monday'],
      )!,
      defaultScheduleView: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_schedule_view'],
      )!,
      notify30Min: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify30_min'],
      )!,
      notify15Min: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify15_min'],
      )!,
      notify10Min: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify10_min'],
      )!,
      notify5Min: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify5_min'],
      )!,
      notifyAtStart: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_at_start'],
      )!,
    );
  }

  @override
  $UserPreferencesTable createAlias(String alias) {
    return $UserPreferencesTable(attachedDatabase, alias);
  }
}

class UserPreference extends DataClass implements Insertable<UserPreference> {
  final int id;
  final String themeMode;
  final String timeFormat;
  final bool weekStartsMonday;
  final String defaultScheduleView;
  final bool notify30Min;
  final bool notify15Min;
  final bool notify10Min;
  final bool notify5Min;
  final bool notifyAtStart;
  const UserPreference({
    required this.id,
    required this.themeMode,
    required this.timeFormat,
    required this.weekStartsMonday,
    required this.defaultScheduleView,
    required this.notify30Min,
    required this.notify15Min,
    required this.notify10Min,
    required this.notify5Min,
    required this.notifyAtStart,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['theme_mode'] = Variable<String>(themeMode);
    map['time_format'] = Variable<String>(timeFormat);
    map['week_starts_monday'] = Variable<bool>(weekStartsMonday);
    map['default_schedule_view'] = Variable<String>(defaultScheduleView);
    map['notify30_min'] = Variable<bool>(notify30Min);
    map['notify15_min'] = Variable<bool>(notify15Min);
    map['notify10_min'] = Variable<bool>(notify10Min);
    map['notify5_min'] = Variable<bool>(notify5Min);
    map['notify_at_start'] = Variable<bool>(notifyAtStart);
    return map;
  }

  UserPreferencesCompanion toCompanion(bool nullToAbsent) {
    return UserPreferencesCompanion(
      id: Value(id),
      themeMode: Value(themeMode),
      timeFormat: Value(timeFormat),
      weekStartsMonday: Value(weekStartsMonday),
      defaultScheduleView: Value(defaultScheduleView),
      notify30Min: Value(notify30Min),
      notify15Min: Value(notify15Min),
      notify10Min: Value(notify10Min),
      notify5Min: Value(notify5Min),
      notifyAtStart: Value(notifyAtStart),
    );
  }

  factory UserPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPreference(
      id: serializer.fromJson<int>(json['id']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      timeFormat: serializer.fromJson<String>(json['timeFormat']),
      weekStartsMonday: serializer.fromJson<bool>(json['weekStartsMonday']),
      defaultScheduleView: serializer.fromJson<String>(
        json['defaultScheduleView'],
      ),
      notify30Min: serializer.fromJson<bool>(json['notify30Min']),
      notify15Min: serializer.fromJson<bool>(json['notify15Min']),
      notify10Min: serializer.fromJson<bool>(json['notify10Min']),
      notify5Min: serializer.fromJson<bool>(json['notify5Min']),
      notifyAtStart: serializer.fromJson<bool>(json['notifyAtStart']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'themeMode': serializer.toJson<String>(themeMode),
      'timeFormat': serializer.toJson<String>(timeFormat),
      'weekStartsMonday': serializer.toJson<bool>(weekStartsMonday),
      'defaultScheduleView': serializer.toJson<String>(defaultScheduleView),
      'notify30Min': serializer.toJson<bool>(notify30Min),
      'notify15Min': serializer.toJson<bool>(notify15Min),
      'notify10Min': serializer.toJson<bool>(notify10Min),
      'notify5Min': serializer.toJson<bool>(notify5Min),
      'notifyAtStart': serializer.toJson<bool>(notifyAtStart),
    };
  }

  UserPreference copyWith({
    int? id,
    String? themeMode,
    String? timeFormat,
    bool? weekStartsMonday,
    String? defaultScheduleView,
    bool? notify30Min,
    bool? notify15Min,
    bool? notify10Min,
    bool? notify5Min,
    bool? notifyAtStart,
  }) => UserPreference(
    id: id ?? this.id,
    themeMode: themeMode ?? this.themeMode,
    timeFormat: timeFormat ?? this.timeFormat,
    weekStartsMonday: weekStartsMonday ?? this.weekStartsMonday,
    defaultScheduleView: defaultScheduleView ?? this.defaultScheduleView,
    notify30Min: notify30Min ?? this.notify30Min,
    notify15Min: notify15Min ?? this.notify15Min,
    notify10Min: notify10Min ?? this.notify10Min,
    notify5Min: notify5Min ?? this.notify5Min,
    notifyAtStart: notifyAtStart ?? this.notifyAtStart,
  );
  UserPreference copyWithCompanion(UserPreferencesCompanion data) {
    return UserPreference(
      id: data.id.present ? data.id.value : this.id,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      timeFormat: data.timeFormat.present
          ? data.timeFormat.value
          : this.timeFormat,
      weekStartsMonday: data.weekStartsMonday.present
          ? data.weekStartsMonday.value
          : this.weekStartsMonday,
      defaultScheduleView: data.defaultScheduleView.present
          ? data.defaultScheduleView.value
          : this.defaultScheduleView,
      notify30Min: data.notify30Min.present
          ? data.notify30Min.value
          : this.notify30Min,
      notify15Min: data.notify15Min.present
          ? data.notify15Min.value
          : this.notify15Min,
      notify10Min: data.notify10Min.present
          ? data.notify10Min.value
          : this.notify10Min,
      notify5Min: data.notify5Min.present
          ? data.notify5Min.value
          : this.notify5Min,
      notifyAtStart: data.notifyAtStart.present
          ? data.notifyAtStart.value
          : this.notifyAtStart,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPreference(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('timeFormat: $timeFormat, ')
          ..write('weekStartsMonday: $weekStartsMonday, ')
          ..write('defaultScheduleView: $defaultScheduleView, ')
          ..write('notify30Min: $notify30Min, ')
          ..write('notify15Min: $notify15Min, ')
          ..write('notify10Min: $notify10Min, ')
          ..write('notify5Min: $notify5Min, ')
          ..write('notifyAtStart: $notifyAtStart')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    themeMode,
    timeFormat,
    weekStartsMonday,
    defaultScheduleView,
    notify30Min,
    notify15Min,
    notify10Min,
    notify5Min,
    notifyAtStart,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreference &&
          other.id == this.id &&
          other.themeMode == this.themeMode &&
          other.timeFormat == this.timeFormat &&
          other.weekStartsMonday == this.weekStartsMonday &&
          other.defaultScheduleView == this.defaultScheduleView &&
          other.notify30Min == this.notify30Min &&
          other.notify15Min == this.notify15Min &&
          other.notify10Min == this.notify10Min &&
          other.notify5Min == this.notify5Min &&
          other.notifyAtStart == this.notifyAtStart);
}

class UserPreferencesCompanion extends UpdateCompanion<UserPreference> {
  final Value<int> id;
  final Value<String> themeMode;
  final Value<String> timeFormat;
  final Value<bool> weekStartsMonday;
  final Value<String> defaultScheduleView;
  final Value<bool> notify30Min;
  final Value<bool> notify15Min;
  final Value<bool> notify10Min;
  final Value<bool> notify5Min;
  final Value<bool> notifyAtStart;
  const UserPreferencesCompanion({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.timeFormat = const Value.absent(),
    this.weekStartsMonday = const Value.absent(),
    this.defaultScheduleView = const Value.absent(),
    this.notify30Min = const Value.absent(),
    this.notify15Min = const Value.absent(),
    this.notify10Min = const Value.absent(),
    this.notify5Min = const Value.absent(),
    this.notifyAtStart = const Value.absent(),
  });
  UserPreferencesCompanion.insert({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.timeFormat = const Value.absent(),
    this.weekStartsMonday = const Value.absent(),
    this.defaultScheduleView = const Value.absent(),
    this.notify30Min = const Value.absent(),
    this.notify15Min = const Value.absent(),
    this.notify10Min = const Value.absent(),
    this.notify5Min = const Value.absent(),
    this.notifyAtStart = const Value.absent(),
  });
  static Insertable<UserPreference> custom({
    Expression<int>? id,
    Expression<String>? themeMode,
    Expression<String>? timeFormat,
    Expression<bool>? weekStartsMonday,
    Expression<String>? defaultScheduleView,
    Expression<bool>? notify30Min,
    Expression<bool>? notify15Min,
    Expression<bool>? notify10Min,
    Expression<bool>? notify5Min,
    Expression<bool>? notifyAtStart,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themeMode != null) 'theme_mode': themeMode,
      if (timeFormat != null) 'time_format': timeFormat,
      if (weekStartsMonday != null) 'week_starts_monday': weekStartsMonday,
      if (defaultScheduleView != null)
        'default_schedule_view': defaultScheduleView,
      if (notify30Min != null) 'notify30_min': notify30Min,
      if (notify15Min != null) 'notify15_min': notify15Min,
      if (notify10Min != null) 'notify10_min': notify10Min,
      if (notify5Min != null) 'notify5_min': notify5Min,
      if (notifyAtStart != null) 'notify_at_start': notifyAtStart,
    });
  }

  UserPreferencesCompanion copyWith({
    Value<int>? id,
    Value<String>? themeMode,
    Value<String>? timeFormat,
    Value<bool>? weekStartsMonday,
    Value<String>? defaultScheduleView,
    Value<bool>? notify30Min,
    Value<bool>? notify15Min,
    Value<bool>? notify10Min,
    Value<bool>? notify5Min,
    Value<bool>? notifyAtStart,
  }) {
    return UserPreferencesCompanion(
      id: id ?? this.id,
      themeMode: themeMode ?? this.themeMode,
      timeFormat: timeFormat ?? this.timeFormat,
      weekStartsMonday: weekStartsMonday ?? this.weekStartsMonday,
      defaultScheduleView: defaultScheduleView ?? this.defaultScheduleView,
      notify30Min: notify30Min ?? this.notify30Min,
      notify15Min: notify15Min ?? this.notify15Min,
      notify10Min: notify10Min ?? this.notify10Min,
      notify5Min: notify5Min ?? this.notify5Min,
      notifyAtStart: notifyAtStart ?? this.notifyAtStart,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (timeFormat.present) {
      map['time_format'] = Variable<String>(timeFormat.value);
    }
    if (weekStartsMonday.present) {
      map['week_starts_monday'] = Variable<bool>(weekStartsMonday.value);
    }
    if (defaultScheduleView.present) {
      map['default_schedule_view'] = Variable<String>(
        defaultScheduleView.value,
      );
    }
    if (notify30Min.present) {
      map['notify30_min'] = Variable<bool>(notify30Min.value);
    }
    if (notify15Min.present) {
      map['notify15_min'] = Variable<bool>(notify15Min.value);
    }
    if (notify10Min.present) {
      map['notify10_min'] = Variable<bool>(notify10Min.value);
    }
    if (notify5Min.present) {
      map['notify5_min'] = Variable<bool>(notify5Min.value);
    }
    if (notifyAtStart.present) {
      map['notify_at_start'] = Variable<bool>(notifyAtStart.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesCompanion(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('timeFormat: $timeFormat, ')
          ..write('weekStartsMonday: $weekStartsMonday, ')
          ..write('defaultScheduleView: $defaultScheduleView, ')
          ..write('notify30Min: $notify30Min, ')
          ..write('notify15Min: $notify15Min, ')
          ..write('notify10Min: $notify10Min, ')
          ..write('notify5Min: $notify5Min, ')
          ..write('notifyAtStart: $notifyAtStart')
          ..write(')'))
        .toString();
  }
}

class $AttendanceLogsTable extends AttendanceLogs
    with TableInfo<$AttendanceLogsTable, AttendanceLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES schedule_entries (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entryId,
    date,
    status,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttendanceLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttendanceLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AttendanceLogsTable createAlias(String alias) {
    return $AttendanceLogsTable(attachedDatabase, alias);
  }
}

class AttendanceLog extends DataClass implements Insertable<AttendanceLog> {
  final String id;
  final String entryId;
  final String date;
  final String status;
  final String? notes;
  final DateTime createdAt;
  const AttendanceLog({
    required this.id,
    required this.entryId,
    required this.date,
    required this.status,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entry_id'] = Variable<String>(entryId);
    map['date'] = Variable<String>(date);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AttendanceLogsCompanion toCompanion(bool nullToAbsent) {
    return AttendanceLogsCompanion(
      id: Value(id),
      entryId: Value(entryId),
      date: Value(date),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory AttendanceLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceLog(
      id: serializer.fromJson<String>(json['id']),
      entryId: serializer.fromJson<String>(json['entryId']),
      date: serializer.fromJson<String>(json['date']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entryId': serializer.toJson<String>(entryId),
      'date': serializer.toJson<String>(date),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AttendanceLog copyWith({
    String? id,
    String? entryId,
    String? date,
    String? status,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => AttendanceLog(
    id: id ?? this.id,
    entryId: entryId ?? this.entryId,
    date: date ?? this.date,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  AttendanceLog copyWithCompanion(AttendanceLogsCompanion data) {
    return AttendanceLog(
      id: data.id.present ? data.id.value : this.id,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      date: data.date.present ? data.date.value : this.date,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceLog(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, entryId, date, status, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceLog &&
          other.id == this.id &&
          other.entryId == this.entryId &&
          other.date == this.date &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class AttendanceLogsCompanion extends UpdateCompanion<AttendanceLog> {
  final Value<String> id;
  final Value<String> entryId;
  final Value<String> date;
  final Value<String> status;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AttendanceLogsCompanion({
    this.id = const Value.absent(),
    this.entryId = const Value.absent(),
    this.date = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceLogsCompanion.insert({
    required String id,
    required String entryId,
    required String date,
    required String status,
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entryId = Value(entryId),
       date = Value(date),
       status = Value(status);
  static Insertable<AttendanceLog> custom({
    Expression<String>? id,
    Expression<String>? entryId,
    Expression<String>? date,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entryId != null) 'entry_id': entryId,
      if (date != null) 'date': date,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? entryId,
    Value<String>? date,
    Value<String>? status,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AttendanceLogsCompanion(
      id: id ?? this.id,
      entryId: entryId ?? this.entryId,
      date: date ?? this.date,
      status: status ?? this.status,
      notes: notes ?? this.notes,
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
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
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
    return (StringBuffer('AttendanceLogsCompanion(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssignmentsTable extends Assignments
    with TableInfo<$AssignmentsTable, Assignment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssignmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 300,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectTitleMeta = const VerificationMeta(
    'subjectTitle',
  );
  @override
  late final GeneratedColumn<String> subjectTitle = GeneratedColumn<String>(
    'subject_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('assignment'),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<String> scheduleId = GeneratedColumn<String>(
    'schedule_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES schedules (id)',
    ),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    subjectTitle,
    dueDate,
    type,
    isCompleted,
    scheduleId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assignments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Assignment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subject_title')) {
      context.handle(
        _subjectTitleMeta,
        subjectTitle.isAcceptableOrUnknown(
          data['subject_title']!,
          _subjectTitleMeta,
        ),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Assignment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Assignment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subjectTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_title'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AssignmentsTable createAlias(String alias) {
    return $AssignmentsTable(attachedDatabase, alias);
  }
}

class Assignment extends DataClass implements Insertable<Assignment> {
  final String id;
  final String title;
  final String? subjectTitle;
  final DateTime dueDate;
  final String type;
  final bool isCompleted;
  final String? scheduleId;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Assignment({
    required this.id,
    required this.title,
    this.subjectTitle,
    required this.dueDate,
    required this.type,
    required this.isCompleted,
    this.scheduleId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || subjectTitle != null) {
      map['subject_title'] = Variable<String>(subjectTitle);
    }
    map['due_date'] = Variable<DateTime>(dueDate);
    map['type'] = Variable<String>(type);
    map['is_completed'] = Variable<bool>(isCompleted);
    if (!nullToAbsent || scheduleId != null) {
      map['schedule_id'] = Variable<String>(scheduleId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AssignmentsCompanion toCompanion(bool nullToAbsent) {
    return AssignmentsCompanion(
      id: Value(id),
      title: Value(title),
      subjectTitle: subjectTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectTitle),
      dueDate: Value(dueDate),
      type: Value(type),
      isCompleted: Value(isCompleted),
      scheduleId: scheduleId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduleId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Assignment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Assignment(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      subjectTitle: serializer.fromJson<String?>(json['subjectTitle']),
      dueDate: serializer.fromJson<DateTime>(json['dueDate']),
      type: serializer.fromJson<String>(json['type']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      scheduleId: serializer.fromJson<String?>(json['scheduleId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'subjectTitle': serializer.toJson<String?>(subjectTitle),
      'dueDate': serializer.toJson<DateTime>(dueDate),
      'type': serializer.toJson<String>(type),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'scheduleId': serializer.toJson<String?>(scheduleId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Assignment copyWith({
    String? id,
    String? title,
    Value<String?> subjectTitle = const Value.absent(),
    DateTime? dueDate,
    String? type,
    bool? isCompleted,
    Value<String?> scheduleId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Assignment(
    id: id ?? this.id,
    title: title ?? this.title,
    subjectTitle: subjectTitle.present ? subjectTitle.value : this.subjectTitle,
    dueDate: dueDate ?? this.dueDate,
    type: type ?? this.type,
    isCompleted: isCompleted ?? this.isCompleted,
    scheduleId: scheduleId.present ? scheduleId.value : this.scheduleId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Assignment copyWithCompanion(AssignmentsCompanion data) {
    return Assignment(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      subjectTitle: data.subjectTitle.present
          ? data.subjectTitle.value
          : this.subjectTitle,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      type: data.type.present ? data.type.value : this.type,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Assignment(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('subjectTitle: $subjectTitle, ')
          ..write('dueDate: $dueDate, ')
          ..write('type: $type, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    subjectTitle,
    dueDate,
    type,
    isCompleted,
    scheduleId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Assignment &&
          other.id == this.id &&
          other.title == this.title &&
          other.subjectTitle == this.subjectTitle &&
          other.dueDate == this.dueDate &&
          other.type == this.type &&
          other.isCompleted == this.isCompleted &&
          other.scheduleId == this.scheduleId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AssignmentsCompanion extends UpdateCompanion<Assignment> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> subjectTitle;
  final Value<DateTime> dueDate;
  final Value<String> type;
  final Value<bool> isCompleted;
  final Value<String?> scheduleId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AssignmentsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.subjectTitle = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.type = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssignmentsCompanion.insert({
    required String id,
    required String title,
    this.subjectTitle = const Value.absent(),
    required DateTime dueDate,
    this.type = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       dueDate = Value(dueDate);
  static Insertable<Assignment> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? subjectTitle,
    Expression<DateTime>? dueDate,
    Expression<String>? type,
    Expression<bool>? isCompleted,
    Expression<String>? scheduleId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (subjectTitle != null) 'subject_title': subjectTitle,
      if (dueDate != null) 'due_date': dueDate,
      if (type != null) 'type': type,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssignmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? subjectTitle,
    Value<DateTime>? dueDate,
    Value<String>? type,
    Value<bool>? isCompleted,
    Value<String?>? scheduleId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AssignmentsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      subjectTitle: subjectTitle ?? this.subjectTitle,
      dueDate: dueDate ?? this.dueDate,
      type: type ?? this.type,
      isCompleted: isCompleted ?? this.isCompleted,
      scheduleId: scheduleId ?? this.scheduleId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subjectTitle.present) {
      map['subject_title'] = Variable<String>(subjectTitle.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<String>(scheduleId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssignmentsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('subjectTitle: $subjectTitle, ')
          ..write('dueDate: $dueDate, ')
          ..write('type: $type, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GradesTable extends Grades with TableInfo<$GradesTable, Grade> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GradesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<String> scheduleId = GeneratedColumn<String>(
    'schedule_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES schedules (id)',
    ),
  );
  static const VerificationMeta _subjectTitleMeta = const VerificationMeta(
    'subjectTitle',
  );
  @override
  late final GeneratedColumn<String> subjectTitle = GeneratedColumn<String>(
    'subject_title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseCodeMeta = const VerificationMeta(
    'courseCode',
  );
  @override
  late final GeneratedColumn<String> courseCode = GeneratedColumn<String>(
    'course_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<double> grade = GeneratedColumn<double>(
    'grade',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<double> units = GeneratedColumn<double>(
    'units',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(3.0),
  );
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  @override
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPassedMeta = const VerificationMeta(
    'isPassed',
  );
  @override
  late final GeneratedColumn<bool> isPassed = GeneratedColumn<bool>(
    'is_passed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_passed" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scheduleId,
    subjectTitle,
    courseCode,
    grade,
    units,
    term,
    isPassed,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grades';
  @override
  VerificationContext validateIntegrity(
    Insertable<Grade> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    }
    if (data.containsKey('subject_title')) {
      context.handle(
        _subjectTitleMeta,
        subjectTitle.isAcceptableOrUnknown(
          data['subject_title']!,
          _subjectTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subjectTitleMeta);
    }
    if (data.containsKey('course_code')) {
      context.handle(
        _courseCodeMeta,
        courseCode.isAcceptableOrUnknown(data['course_code']!, _courseCodeMeta),
      );
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    } else if (isInserting) {
      context.missing(_gradeMeta);
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    }
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    }
    if (data.containsKey('is_passed')) {
      context.handle(
        _isPassedMeta,
        isPassed.isAcceptableOrUnknown(data['is_passed']!, _isPassedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Grade map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Grade(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_id'],
      ),
      subjectTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_title'],
      )!,
      courseCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_code'],
      ),
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grade'],
      )!,
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}units'],
      )!,
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      ),
      isPassed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_passed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $GradesTable createAlias(String alias) {
    return $GradesTable(attachedDatabase, alias);
  }
}

class Grade extends DataClass implements Insertable<Grade> {
  final String id;
  final String? scheduleId;
  final String subjectTitle;
  final String? courseCode;
  final double grade;
  final double units;
  final String? term;
  final bool isPassed;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Grade({
    required this.id,
    this.scheduleId,
    required this.subjectTitle,
    this.courseCode,
    required this.grade,
    required this.units,
    this.term,
    required this.isPassed,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || scheduleId != null) {
      map['schedule_id'] = Variable<String>(scheduleId);
    }
    map['subject_title'] = Variable<String>(subjectTitle);
    if (!nullToAbsent || courseCode != null) {
      map['course_code'] = Variable<String>(courseCode);
    }
    map['grade'] = Variable<double>(grade);
    map['units'] = Variable<double>(units);
    if (!nullToAbsent || term != null) {
      map['term'] = Variable<String>(term);
    }
    map['is_passed'] = Variable<bool>(isPassed);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  GradesCompanion toCompanion(bool nullToAbsent) {
    return GradesCompanion(
      id: Value(id),
      scheduleId: scheduleId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduleId),
      subjectTitle: Value(subjectTitle),
      courseCode: courseCode == null && nullToAbsent
          ? const Value.absent()
          : Value(courseCode),
      grade: Value(grade),
      units: Value(units),
      term: term == null && nullToAbsent ? const Value.absent() : Value(term),
      isPassed: Value(isPassed),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Grade.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Grade(
      id: serializer.fromJson<String>(json['id']),
      scheduleId: serializer.fromJson<String?>(json['scheduleId']),
      subjectTitle: serializer.fromJson<String>(json['subjectTitle']),
      courseCode: serializer.fromJson<String?>(json['courseCode']),
      grade: serializer.fromJson<double>(json['grade']),
      units: serializer.fromJson<double>(json['units']),
      term: serializer.fromJson<String?>(json['term']),
      isPassed: serializer.fromJson<bool>(json['isPassed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scheduleId': serializer.toJson<String?>(scheduleId),
      'subjectTitle': serializer.toJson<String>(subjectTitle),
      'courseCode': serializer.toJson<String?>(courseCode),
      'grade': serializer.toJson<double>(grade),
      'units': serializer.toJson<double>(units),
      'term': serializer.toJson<String?>(term),
      'isPassed': serializer.toJson<bool>(isPassed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Grade copyWith({
    String? id,
    Value<String?> scheduleId = const Value.absent(),
    String? subjectTitle,
    Value<String?> courseCode = const Value.absent(),
    double? grade,
    double? units,
    Value<String?> term = const Value.absent(),
    bool? isPassed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Grade(
    id: id ?? this.id,
    scheduleId: scheduleId.present ? scheduleId.value : this.scheduleId,
    subjectTitle: subjectTitle ?? this.subjectTitle,
    courseCode: courseCode.present ? courseCode.value : this.courseCode,
    grade: grade ?? this.grade,
    units: units ?? this.units,
    term: term.present ? term.value : this.term,
    isPassed: isPassed ?? this.isPassed,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Grade copyWithCompanion(GradesCompanion data) {
    return Grade(
      id: data.id.present ? data.id.value : this.id,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      subjectTitle: data.subjectTitle.present
          ? data.subjectTitle.value
          : this.subjectTitle,
      courseCode: data.courseCode.present
          ? data.courseCode.value
          : this.courseCode,
      grade: data.grade.present ? data.grade.value : this.grade,
      units: data.units.present ? data.units.value : this.units,
      term: data.term.present ? data.term.value : this.term,
      isPassed: data.isPassed.present ? data.isPassed.value : this.isPassed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Grade(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('subjectTitle: $subjectTitle, ')
          ..write('courseCode: $courseCode, ')
          ..write('grade: $grade, ')
          ..write('units: $units, ')
          ..write('term: $term, ')
          ..write('isPassed: $isPassed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scheduleId,
    subjectTitle,
    courseCode,
    grade,
    units,
    term,
    isPassed,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Grade &&
          other.id == this.id &&
          other.scheduleId == this.scheduleId &&
          other.subjectTitle == this.subjectTitle &&
          other.courseCode == this.courseCode &&
          other.grade == this.grade &&
          other.units == this.units &&
          other.term == this.term &&
          other.isPassed == this.isPassed &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class GradesCompanion extends UpdateCompanion<Grade> {
  final Value<String> id;
  final Value<String?> scheduleId;
  final Value<String> subjectTitle;
  final Value<String?> courseCode;
  final Value<double> grade;
  final Value<double> units;
  final Value<String?> term;
  final Value<bool> isPassed;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const GradesCompanion({
    this.id = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.subjectTitle = const Value.absent(),
    this.courseCode = const Value.absent(),
    this.grade = const Value.absent(),
    this.units = const Value.absent(),
    this.term = const Value.absent(),
    this.isPassed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GradesCompanion.insert({
    required String id,
    this.scheduleId = const Value.absent(),
    required String subjectTitle,
    this.courseCode = const Value.absent(),
    required double grade,
    this.units = const Value.absent(),
    this.term = const Value.absent(),
    this.isPassed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subjectTitle = Value(subjectTitle),
       grade = Value(grade);
  static Insertable<Grade> custom({
    Expression<String>? id,
    Expression<String>? scheduleId,
    Expression<String>? subjectTitle,
    Expression<String>? courseCode,
    Expression<double>? grade,
    Expression<double>? units,
    Expression<String>? term,
    Expression<bool>? isPassed,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (subjectTitle != null) 'subject_title': subjectTitle,
      if (courseCode != null) 'course_code': courseCode,
      if (grade != null) 'grade': grade,
      if (units != null) 'units': units,
      if (term != null) 'term': term,
      if (isPassed != null) 'is_passed': isPassed,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GradesCompanion copyWith({
    Value<String>? id,
    Value<String?>? scheduleId,
    Value<String>? subjectTitle,
    Value<String?>? courseCode,
    Value<double>? grade,
    Value<double>? units,
    Value<String?>? term,
    Value<bool>? isPassed,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return GradesCompanion(
      id: id ?? this.id,
      scheduleId: scheduleId ?? this.scheduleId,
      subjectTitle: subjectTitle ?? this.subjectTitle,
      courseCode: courseCode ?? this.courseCode,
      grade: grade ?? this.grade,
      units: units ?? this.units,
      term: term ?? this.term,
      isPassed: isPassed ?? this.isPassed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<String>(scheduleId.value);
    }
    if (subjectTitle.present) {
      map['subject_title'] = Variable<String>(subjectTitle.value);
    }
    if (courseCode.present) {
      map['course_code'] = Variable<String>(courseCode.value);
    }
    if (grade.present) {
      map['grade'] = Variable<double>(grade.value);
    }
    if (units.present) {
      map['units'] = Variable<double>(units.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (isPassed.present) {
      map['is_passed'] = Variable<bool>(isPassed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GradesCompanion(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('subjectTitle: $subjectTitle, ')
          ..write('courseCode: $courseCode, ')
          ..write('grade: $grade, ')
          ..write('units: $units, ')
          ..write('term: $term, ')
          ..write('isPassed: $isPassed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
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
  static const VerificationMeta _subjectTitleMeta = const VerificationMeta(
    'subjectTitle',
  );
  @override
  late final GeneratedColumn<String> subjectTitle = GeneratedColumn<String>(
    'subject_title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseCodeMeta = const VerificationMeta(
    'courseCode',
  );
  @override
  late final GeneratedColumn<String> courseCode = GeneratedColumn<String>(
    'course_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scheduleEntryIdMeta = const VerificationMeta(
    'scheduleEntryId',
  );
  @override
  late final GeneratedColumn<String> scheduleEntryId = GeneratedColumn<String>(
    'schedule_entry_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES schedule_entries (id)',
    ),
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionTypeMeta = const VerificationMeta(
    'sessionType',
  );
  @override
  late final GeneratedColumn<String> sessionType = GeneratedColumn<String>(
    'session_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pomodoro'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subjectTitle,
    courseCode,
    scheduleEntryId,
    durationMinutes,
    sessionType,
    notes,
    completedAt,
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
    if (data.containsKey('subject_title')) {
      context.handle(
        _subjectTitleMeta,
        subjectTitle.isAcceptableOrUnknown(
          data['subject_title']!,
          _subjectTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subjectTitleMeta);
    }
    if (data.containsKey('course_code')) {
      context.handle(
        _courseCodeMeta,
        courseCode.isAcceptableOrUnknown(data['course_code']!, _courseCodeMeta),
      );
    }
    if (data.containsKey('schedule_entry_id')) {
      context.handle(
        _scheduleEntryIdMeta,
        scheduleEntryId.isAcceptableOrUnknown(
          data['schedule_entry_id']!,
          _scheduleEntryIdMeta,
        ),
      );
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinutesMeta);
    }
    if (data.containsKey('session_type')) {
      context.handle(
        _sessionTypeMeta,
        sessionType.isAcceptableOrUnknown(
          data['session_type']!,
          _sessionTypeMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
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
      subjectTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_title'],
      )!,
      courseCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_code'],
      ),
      scheduleEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_entry_id'],
      ),
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      sessionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_type'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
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
  final String subjectTitle;
  final String? courseCode;
  final String? scheduleEntryId;
  final int durationMinutes;
  final String sessionType;
  final String? notes;
  final DateTime completedAt;
  const StudySession({
    required this.id,
    required this.subjectTitle,
    this.courseCode,
    this.scheduleEntryId,
    required this.durationMinutes,
    required this.sessionType,
    this.notes,
    required this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['subject_title'] = Variable<String>(subjectTitle);
    if (!nullToAbsent || courseCode != null) {
      map['course_code'] = Variable<String>(courseCode);
    }
    if (!nullToAbsent || scheduleEntryId != null) {
      map['schedule_entry_id'] = Variable<String>(scheduleEntryId);
    }
    map['duration_minutes'] = Variable<int>(durationMinutes);
    map['session_type'] = Variable<String>(sessionType);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['completed_at'] = Variable<DateTime>(completedAt);
    return map;
  }

  StudySessionsCompanion toCompanion(bool nullToAbsent) {
    return StudySessionsCompanion(
      id: Value(id),
      subjectTitle: Value(subjectTitle),
      courseCode: courseCode == null && nullToAbsent
          ? const Value.absent()
          : Value(courseCode),
      scheduleEntryId: scheduleEntryId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduleEntryId),
      durationMinutes: Value(durationMinutes),
      sessionType: Value(sessionType),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      completedAt: Value(completedAt),
    );
  }

  factory StudySession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudySession(
      id: serializer.fromJson<String>(json['id']),
      subjectTitle: serializer.fromJson<String>(json['subjectTitle']),
      courseCode: serializer.fromJson<String?>(json['courseCode']),
      scheduleEntryId: serializer.fromJson<String?>(json['scheduleEntryId']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      sessionType: serializer.fromJson<String>(json['sessionType']),
      notes: serializer.fromJson<String?>(json['notes']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subjectTitle': serializer.toJson<String>(subjectTitle),
      'courseCode': serializer.toJson<String?>(courseCode),
      'scheduleEntryId': serializer.toJson<String?>(scheduleEntryId),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'sessionType': serializer.toJson<String>(sessionType),
      'notes': serializer.toJson<String?>(notes),
      'completedAt': serializer.toJson<DateTime>(completedAt),
    };
  }

  StudySession copyWith({
    String? id,
    String? subjectTitle,
    Value<String?> courseCode = const Value.absent(),
    Value<String?> scheduleEntryId = const Value.absent(),
    int? durationMinutes,
    String? sessionType,
    Value<String?> notes = const Value.absent(),
    DateTime? completedAt,
  }) => StudySession(
    id: id ?? this.id,
    subjectTitle: subjectTitle ?? this.subjectTitle,
    courseCode: courseCode.present ? courseCode.value : this.courseCode,
    scheduleEntryId: scheduleEntryId.present
        ? scheduleEntryId.value
        : this.scheduleEntryId,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    sessionType: sessionType ?? this.sessionType,
    notes: notes.present ? notes.value : this.notes,
    completedAt: completedAt ?? this.completedAt,
  );
  StudySession copyWithCompanion(StudySessionsCompanion data) {
    return StudySession(
      id: data.id.present ? data.id.value : this.id,
      subjectTitle: data.subjectTitle.present
          ? data.subjectTitle.value
          : this.subjectTitle,
      courseCode: data.courseCode.present
          ? data.courseCode.value
          : this.courseCode,
      scheduleEntryId: data.scheduleEntryId.present
          ? data.scheduleEntryId.value
          : this.scheduleEntryId,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      sessionType: data.sessionType.present
          ? data.sessionType.value
          : this.sessionType,
      notes: data.notes.present ? data.notes.value : this.notes,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudySession(')
          ..write('id: $id, ')
          ..write('subjectTitle: $subjectTitle, ')
          ..write('courseCode: $courseCode, ')
          ..write('scheduleEntryId: $scheduleEntryId, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('sessionType: $sessionType, ')
          ..write('notes: $notes, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    subjectTitle,
    courseCode,
    scheduleEntryId,
    durationMinutes,
    sessionType,
    notes,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudySession &&
          other.id == this.id &&
          other.subjectTitle == this.subjectTitle &&
          other.courseCode == this.courseCode &&
          other.scheduleEntryId == this.scheduleEntryId &&
          other.durationMinutes == this.durationMinutes &&
          other.sessionType == this.sessionType &&
          other.notes == this.notes &&
          other.completedAt == this.completedAt);
}

class StudySessionsCompanion extends UpdateCompanion<StudySession> {
  final Value<String> id;
  final Value<String> subjectTitle;
  final Value<String?> courseCode;
  final Value<String?> scheduleEntryId;
  final Value<int> durationMinutes;
  final Value<String> sessionType;
  final Value<String?> notes;
  final Value<DateTime> completedAt;
  final Value<int> rowid;
  const StudySessionsCompanion({
    this.id = const Value.absent(),
    this.subjectTitle = const Value.absent(),
    this.courseCode = const Value.absent(),
    this.scheduleEntryId = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.sessionType = const Value.absent(),
    this.notes = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudySessionsCompanion.insert({
    required String id,
    required String subjectTitle,
    this.courseCode = const Value.absent(),
    this.scheduleEntryId = const Value.absent(),
    required int durationMinutes,
    this.sessionType = const Value.absent(),
    this.notes = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subjectTitle = Value(subjectTitle),
       durationMinutes = Value(durationMinutes);
  static Insertable<StudySession> custom({
    Expression<String>? id,
    Expression<String>? subjectTitle,
    Expression<String>? courseCode,
    Expression<String>? scheduleEntryId,
    Expression<int>? durationMinutes,
    Expression<String>? sessionType,
    Expression<String>? notes,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subjectTitle != null) 'subject_title': subjectTitle,
      if (courseCode != null) 'course_code': courseCode,
      if (scheduleEntryId != null) 'schedule_entry_id': scheduleEntryId,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (sessionType != null) 'session_type': sessionType,
      if (notes != null) 'notes': notes,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudySessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? subjectTitle,
    Value<String?>? courseCode,
    Value<String?>? scheduleEntryId,
    Value<int>? durationMinutes,
    Value<String>? sessionType,
    Value<String?>? notes,
    Value<DateTime>? completedAt,
    Value<int>? rowid,
  }) {
    return StudySessionsCompanion(
      id: id ?? this.id,
      subjectTitle: subjectTitle ?? this.subjectTitle,
      courseCode: courseCode ?? this.courseCode,
      scheduleEntryId: scheduleEntryId ?? this.scheduleEntryId,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      sessionType: sessionType ?? this.sessionType,
      notes: notes ?? this.notes,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subjectTitle.present) {
      map['subject_title'] = Variable<String>(subjectTitle.value);
    }
    if (courseCode.present) {
      map['course_code'] = Variable<String>(courseCode.value);
    }
    if (scheduleEntryId.present) {
      map['schedule_entry_id'] = Variable<String>(scheduleEntryId.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (sessionType.present) {
      map['session_type'] = Variable<String>(sessionType.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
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
          ..write('subjectTitle: $subjectTitle, ')
          ..write('courseCode: $courseCode, ')
          ..write('scheduleEntryId: $scheduleEntryId, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('sessionType: $sessionType, ')
          ..write('notes: $notes, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShiftPatternsTable extends ShiftPatterns
    with TableInfo<$ShiftPatternsTable, ShiftPattern> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShiftPatternsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekStartsSundayMeta = const VerificationMeta(
    'weekStartsSunday',
  );
  @override
  late final GeneratedColumn<bool> weekStartsSunday = GeneratedColumn<bool>(
    'week_starts_sunday',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("week_starts_sunday" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _legendJsonMeta = const VerificationMeta(
    'legendJson',
  );
  @override
  late final GeneratedColumn<String> legendJson = GeneratedColumn<String>(
    'legend_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patternJsonMeta = const VerificationMeta(
    'patternJson',
  );
  @override
  late final GeneratedColumn<String> patternJson = GeneratedColumn<String>(
    'pattern_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fixedOffDaysJsonMeta = const VerificationMeta(
    'fixedOffDaysJson',
  );
  @override
  late final GeneratedColumn<String> fixedOffDaysJson = GeneratedColumn<String>(
    'fixed_off_days_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fixedWeekdayShiftsJsonMeta =
      const VerificationMeta('fixedWeekdayShiftsJson');
  @override
  late final GeneratedColumn<String> fixedWeekdayShiftsJson =
      GeneratedColumn<String>(
        'fixed_weekday_shifts_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _overridesJsonMeta = const VerificationMeta(
    'overridesJson',
  );
  @override
  late final GeneratedColumn<String> overridesJson = GeneratedColumn<String>(
    'overrides_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _attendanceLogsJsonMeta =
      const VerificationMeta('attendanceLogsJson');
  @override
  late final GeneratedColumn<String> attendanceLogsJson =
      GeneratedColumn<String>(
        'attendance_logs_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    startDate,
    endDate,
    weekStartsSunday,
    legendJson,
    patternJson,
    fixedOffDaysJson,
    fixedWeekdayShiftsJson,
    overridesJson,
    attendanceLogsJson,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shift_patterns';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShiftPattern> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('week_starts_sunday')) {
      context.handle(
        _weekStartsSundayMeta,
        weekStartsSunday.isAcceptableOrUnknown(
          data['week_starts_sunday']!,
          _weekStartsSundayMeta,
        ),
      );
    }
    if (data.containsKey('legend_json')) {
      context.handle(
        _legendJsonMeta,
        legendJson.isAcceptableOrUnknown(data['legend_json']!, _legendJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_legendJsonMeta);
    }
    if (data.containsKey('pattern_json')) {
      context.handle(
        _patternJsonMeta,
        patternJson.isAcceptableOrUnknown(
          data['pattern_json']!,
          _patternJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_patternJsonMeta);
    }
    if (data.containsKey('fixed_off_days_json')) {
      context.handle(
        _fixedOffDaysJsonMeta,
        fixedOffDaysJson.isAcceptableOrUnknown(
          data['fixed_off_days_json']!,
          _fixedOffDaysJsonMeta,
        ),
      );
    }
    if (data.containsKey('fixed_weekday_shifts_json')) {
      context.handle(
        _fixedWeekdayShiftsJsonMeta,
        fixedWeekdayShiftsJson.isAcceptableOrUnknown(
          data['fixed_weekday_shifts_json']!,
          _fixedWeekdayShiftsJsonMeta,
        ),
      );
    }
    if (data.containsKey('overrides_json')) {
      context.handle(
        _overridesJsonMeta,
        overridesJson.isAcceptableOrUnknown(
          data['overrides_json']!,
          _overridesJsonMeta,
        ),
      );
    }
    if (data.containsKey('attendance_logs_json')) {
      context.handle(
        _attendanceLogsJsonMeta,
        attendanceLogsJson.isAcceptableOrUnknown(
          data['attendance_logs_json']!,
          _attendanceLogsJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShiftPattern map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShiftPattern(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      )!,
      weekStartsSunday: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}week_starts_sunday'],
      )!,
      legendJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}legend_json'],
      )!,
      patternJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pattern_json'],
      )!,
      fixedOffDaysJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fixed_off_days_json'],
      ),
      fixedWeekdayShiftsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fixed_weekday_shifts_json'],
      ),
      overridesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overrides_json'],
      )!,
      attendanceLogsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attendance_logs_json'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ShiftPatternsTable createAlias(String alias) {
    return $ShiftPatternsTable(attachedDatabase, alias);
  }
}

class ShiftPattern extends DataClass implements Insertable<ShiftPattern> {
  final String id;
  final String title;
  final String startDate;
  final String endDate;
  final bool weekStartsSunday;
  final String legendJson;
  final String patternJson;
  final String? fixedOffDaysJson;
  final String? fixedWeekdayShiftsJson;
  final String overridesJson;
  final String attendanceLogsJson;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ShiftPattern({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.weekStartsSunday,
    required this.legendJson,
    required this.patternJson,
    this.fixedOffDaysJson,
    this.fixedWeekdayShiftsJson,
    required this.overridesJson,
    required this.attendanceLogsJson,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    map['week_starts_sunday'] = Variable<bool>(weekStartsSunday);
    map['legend_json'] = Variable<String>(legendJson);
    map['pattern_json'] = Variable<String>(patternJson);
    if (!nullToAbsent || fixedOffDaysJson != null) {
      map['fixed_off_days_json'] = Variable<String>(fixedOffDaysJson);
    }
    if (!nullToAbsent || fixedWeekdayShiftsJson != null) {
      map['fixed_weekday_shifts_json'] = Variable<String>(
        fixedWeekdayShiftsJson,
      );
    }
    map['overrides_json'] = Variable<String>(overridesJson);
    map['attendance_logs_json'] = Variable<String>(attendanceLogsJson);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ShiftPatternsCompanion toCompanion(bool nullToAbsent) {
    return ShiftPatternsCompanion(
      id: Value(id),
      title: Value(title),
      startDate: Value(startDate),
      endDate: Value(endDate),
      weekStartsSunday: Value(weekStartsSunday),
      legendJson: Value(legendJson),
      patternJson: Value(patternJson),
      fixedOffDaysJson: fixedOffDaysJson == null && nullToAbsent
          ? const Value.absent()
          : Value(fixedOffDaysJson),
      fixedWeekdayShiftsJson: fixedWeekdayShiftsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(fixedWeekdayShiftsJson),
      overridesJson: Value(overridesJson),
      attendanceLogsJson: Value(attendanceLogsJson),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ShiftPattern.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShiftPattern(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
      weekStartsSunday: serializer.fromJson<bool>(json['weekStartsSunday']),
      legendJson: serializer.fromJson<String>(json['legendJson']),
      patternJson: serializer.fromJson<String>(json['patternJson']),
      fixedOffDaysJson: serializer.fromJson<String?>(json['fixedOffDaysJson']),
      fixedWeekdayShiftsJson: serializer.fromJson<String?>(
        json['fixedWeekdayShiftsJson'],
      ),
      overridesJson: serializer.fromJson<String>(json['overridesJson']),
      attendanceLogsJson: serializer.fromJson<String>(
        json['attendanceLogsJson'],
      ),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
      'weekStartsSunday': serializer.toJson<bool>(weekStartsSunday),
      'legendJson': serializer.toJson<String>(legendJson),
      'patternJson': serializer.toJson<String>(patternJson),
      'fixedOffDaysJson': serializer.toJson<String?>(fixedOffDaysJson),
      'fixedWeekdayShiftsJson': serializer.toJson<String?>(
        fixedWeekdayShiftsJson,
      ),
      'overridesJson': serializer.toJson<String>(overridesJson),
      'attendanceLogsJson': serializer.toJson<String>(attendanceLogsJson),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ShiftPattern copyWith({
    String? id,
    String? title,
    String? startDate,
    String? endDate,
    bool? weekStartsSunday,
    String? legendJson,
    String? patternJson,
    Value<String?> fixedOffDaysJson = const Value.absent(),
    Value<String?> fixedWeekdayShiftsJson = const Value.absent(),
    String? overridesJson,
    String? attendanceLogsJson,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ShiftPattern(
    id: id ?? this.id,
    title: title ?? this.title,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    weekStartsSunday: weekStartsSunday ?? this.weekStartsSunday,
    legendJson: legendJson ?? this.legendJson,
    patternJson: patternJson ?? this.patternJson,
    fixedOffDaysJson: fixedOffDaysJson.present
        ? fixedOffDaysJson.value
        : this.fixedOffDaysJson,
    fixedWeekdayShiftsJson: fixedWeekdayShiftsJson.present
        ? fixedWeekdayShiftsJson.value
        : this.fixedWeekdayShiftsJson,
    overridesJson: overridesJson ?? this.overridesJson,
    attendanceLogsJson: attendanceLogsJson ?? this.attendanceLogsJson,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ShiftPattern copyWithCompanion(ShiftPatternsCompanion data) {
    return ShiftPattern(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      weekStartsSunday: data.weekStartsSunday.present
          ? data.weekStartsSunday.value
          : this.weekStartsSunday,
      legendJson: data.legendJson.present
          ? data.legendJson.value
          : this.legendJson,
      patternJson: data.patternJson.present
          ? data.patternJson.value
          : this.patternJson,
      fixedOffDaysJson: data.fixedOffDaysJson.present
          ? data.fixedOffDaysJson.value
          : this.fixedOffDaysJson,
      fixedWeekdayShiftsJson: data.fixedWeekdayShiftsJson.present
          ? data.fixedWeekdayShiftsJson.value
          : this.fixedWeekdayShiftsJson,
      overridesJson: data.overridesJson.present
          ? data.overridesJson.value
          : this.overridesJson,
      attendanceLogsJson: data.attendanceLogsJson.present
          ? data.attendanceLogsJson.value
          : this.attendanceLogsJson,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShiftPattern(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('weekStartsSunday: $weekStartsSunday, ')
          ..write('legendJson: $legendJson, ')
          ..write('patternJson: $patternJson, ')
          ..write('fixedOffDaysJson: $fixedOffDaysJson, ')
          ..write('fixedWeekdayShiftsJson: $fixedWeekdayShiftsJson, ')
          ..write('overridesJson: $overridesJson, ')
          ..write('attendanceLogsJson: $attendanceLogsJson, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    startDate,
    endDate,
    weekStartsSunday,
    legendJson,
    patternJson,
    fixedOffDaysJson,
    fixedWeekdayShiftsJson,
    overridesJson,
    attendanceLogsJson,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShiftPattern &&
          other.id == this.id &&
          other.title == this.title &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.weekStartsSunday == this.weekStartsSunday &&
          other.legendJson == this.legendJson &&
          other.patternJson == this.patternJson &&
          other.fixedOffDaysJson == this.fixedOffDaysJson &&
          other.fixedWeekdayShiftsJson == this.fixedWeekdayShiftsJson &&
          other.overridesJson == this.overridesJson &&
          other.attendanceLogsJson == this.attendanceLogsJson &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ShiftPatternsCompanion extends UpdateCompanion<ShiftPattern> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<bool> weekStartsSunday;
  final Value<String> legendJson;
  final Value<String> patternJson;
  final Value<String?> fixedOffDaysJson;
  final Value<String?> fixedWeekdayShiftsJson;
  final Value<String> overridesJson;
  final Value<String> attendanceLogsJson;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ShiftPatternsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.weekStartsSunday = const Value.absent(),
    this.legendJson = const Value.absent(),
    this.patternJson = const Value.absent(),
    this.fixedOffDaysJson = const Value.absent(),
    this.fixedWeekdayShiftsJson = const Value.absent(),
    this.overridesJson = const Value.absent(),
    this.attendanceLogsJson = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShiftPatternsCompanion.insert({
    required String id,
    required String title,
    required String startDate,
    required String endDate,
    this.weekStartsSunday = const Value.absent(),
    required String legendJson,
    required String patternJson,
    this.fixedOffDaysJson = const Value.absent(),
    this.fixedWeekdayShiftsJson = const Value.absent(),
    this.overridesJson = const Value.absent(),
    this.attendanceLogsJson = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       startDate = Value(startDate),
       endDate = Value(endDate),
       legendJson = Value(legendJson),
       patternJson = Value(patternJson);
  static Insertable<ShiftPattern> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<bool>? weekStartsSunday,
    Expression<String>? legendJson,
    Expression<String>? patternJson,
    Expression<String>? fixedOffDaysJson,
    Expression<String>? fixedWeekdayShiftsJson,
    Expression<String>? overridesJson,
    Expression<String>? attendanceLogsJson,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (weekStartsSunday != null) 'week_starts_sunday': weekStartsSunday,
      if (legendJson != null) 'legend_json': legendJson,
      if (patternJson != null) 'pattern_json': patternJson,
      if (fixedOffDaysJson != null) 'fixed_off_days_json': fixedOffDaysJson,
      if (fixedWeekdayShiftsJson != null)
        'fixed_weekday_shifts_json': fixedWeekdayShiftsJson,
      if (overridesJson != null) 'overrides_json': overridesJson,
      if (attendanceLogsJson != null)
        'attendance_logs_json': attendanceLogsJson,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShiftPatternsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? startDate,
    Value<String>? endDate,
    Value<bool>? weekStartsSunday,
    Value<String>? legendJson,
    Value<String>? patternJson,
    Value<String?>? fixedOffDaysJson,
    Value<String?>? fixedWeekdayShiftsJson,
    Value<String>? overridesJson,
    Value<String>? attendanceLogsJson,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ShiftPatternsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      weekStartsSunday: weekStartsSunday ?? this.weekStartsSunday,
      legendJson: legendJson ?? this.legendJson,
      patternJson: patternJson ?? this.patternJson,
      fixedOffDaysJson: fixedOffDaysJson ?? this.fixedOffDaysJson,
      fixedWeekdayShiftsJson:
          fixedWeekdayShiftsJson ?? this.fixedWeekdayShiftsJson,
      overridesJson: overridesJson ?? this.overridesJson,
      attendanceLogsJson: attendanceLogsJson ?? this.attendanceLogsJson,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (weekStartsSunday.present) {
      map['week_starts_sunday'] = Variable<bool>(weekStartsSunday.value);
    }
    if (legendJson.present) {
      map['legend_json'] = Variable<String>(legendJson.value);
    }
    if (patternJson.present) {
      map['pattern_json'] = Variable<String>(patternJson.value);
    }
    if (fixedOffDaysJson.present) {
      map['fixed_off_days_json'] = Variable<String>(fixedOffDaysJson.value);
    }
    if (fixedWeekdayShiftsJson.present) {
      map['fixed_weekday_shifts_json'] = Variable<String>(
        fixedWeekdayShiftsJson.value,
      );
    }
    if (overridesJson.present) {
      map['overrides_json'] = Variable<String>(overridesJson.value);
    }
    if (attendanceLogsJson.present) {
      map['attendance_logs_json'] = Variable<String>(attendanceLogsJson.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShiftPatternsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('weekStartsSunday: $weekStartsSunday, ')
          ..write('legendJson: $legendJson, ')
          ..write('patternJson: $patternJson, ')
          ..write('fixedOffDaysJson: $fixedOffDaysJson, ')
          ..write('fixedWeekdayShiftsJson: $fixedWeekdayShiftsJson, ')
          ..write('overridesJson: $overridesJson, ')
          ..write('attendanceLogsJson: $attendanceLogsJson, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SchedulesTable schedules = $SchedulesTable(this);
  late final $ScheduleEntriesTable scheduleEntries = $ScheduleEntriesTable(
    this,
  );
  late final $ImportsTable imports = $ImportsTable(this);
  late final $UserPreferencesTable userPreferences = $UserPreferencesTable(
    this,
  );
  late final $AttendanceLogsTable attendanceLogs = $AttendanceLogsTable(this);
  late final $AssignmentsTable assignments = $AssignmentsTable(this);
  late final $GradesTable grades = $GradesTable(this);
  late final $StudySessionsTable studySessions = $StudySessionsTable(this);
  late final $ShiftPatternsTable shiftPatterns = $ShiftPatternsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    schedules,
    scheduleEntries,
    imports,
    userPreferences,
    attendanceLogs,
    assignments,
    grades,
    studySessions,
    shiftPatterns,
  ];
}

typedef $$SchedulesTableCreateCompanionBuilder =
    SchedulesCompanion Function({
      required String id,
      required String title,
      Value<String?> description,
      Value<String?> academicYear,
      Value<String?> term,
      Value<DateTime?> startDate,
      Value<DateTime?> endDate,
      Value<bool> isActive,
      Value<String> scheduleType,
      Value<String?> ojtCompany,
      Value<String?> ojtRole,
      Value<String?> ojtSupervisor,
      Value<int?> ojtRequiredMinutes,
      Value<int?> ojtCompletedOffsetMinutes,
      Value<int?> ojtBreakMinutes,
      Value<String?> ojtDutyMode,
      Value<String?> ojtShiftPatternId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$SchedulesTableUpdateCompanionBuilder =
    SchedulesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> description,
      Value<String?> academicYear,
      Value<String?> term,
      Value<DateTime?> startDate,
      Value<DateTime?> endDate,
      Value<bool> isActive,
      Value<String> scheduleType,
      Value<String?> ojtCompany,
      Value<String?> ojtRole,
      Value<String?> ojtSupervisor,
      Value<int?> ojtRequiredMinutes,
      Value<int?> ojtCompletedOffsetMinutes,
      Value<int?> ojtBreakMinutes,
      Value<String?> ojtDutyMode,
      Value<String?> ojtShiftPatternId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$SchedulesTableReferences
    extends BaseReferences<_$AppDatabase, $SchedulesTable, Schedule> {
  $$SchedulesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ScheduleEntriesTable, List<ScheduleEntry>>
  _scheduleEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.scheduleEntries,
    aliasName: $_aliasNameGenerator(
      db.schedules.id,
      db.scheduleEntries.scheduleId,
    ),
  );

  $$ScheduleEntriesTableProcessedTableManager get scheduleEntriesRefs {
    final manager = $$ScheduleEntriesTableTableManager(
      $_db,
      $_db.scheduleEntries,
    ).filter((f) => f.scheduleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _scheduleEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ImportsTable, List<Import>> _importsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.imports,
    aliasName: $_aliasNameGenerator(db.schedules.id, db.imports.scheduleId),
  );

  $$ImportsTableProcessedTableManager get importsRefs {
    final manager = $$ImportsTableTableManager(
      $_db,
      $_db.imports,
    ).filter((f) => f.scheduleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_importsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AssignmentsTable, List<Assignment>>
  _assignmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.assignments,
    aliasName: $_aliasNameGenerator(db.schedules.id, db.assignments.scheduleId),
  );

  $$AssignmentsTableProcessedTableManager get assignmentsRefs {
    final manager = $$AssignmentsTableTableManager(
      $_db,
      $_db.assignments,
    ).filter((f) => f.scheduleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_assignmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GradesTable, List<Grade>> _gradesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.grades,
    aliasName: $_aliasNameGenerator(db.schedules.id, db.grades.scheduleId),
  );

  $$GradesTableProcessedTableManager get gradesRefs {
    final manager = $$GradesTableTableManager(
      $_db,
      $_db.grades,
    ).filter((f) => f.scheduleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_gradesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $SchedulesTable> {
  $$SchedulesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get academicYear => $composableBuilder(
    column: $table.academicYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleType => $composableBuilder(
    column: $table.scheduleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ojtCompany => $composableBuilder(
    column: $table.ojtCompany,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ojtRole => $composableBuilder(
    column: $table.ojtRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ojtSupervisor => $composableBuilder(
    column: $table.ojtSupervisor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ojtRequiredMinutes => $composableBuilder(
    column: $table.ojtRequiredMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ojtCompletedOffsetMinutes => $composableBuilder(
    column: $table.ojtCompletedOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ojtBreakMinutes => $composableBuilder(
    column: $table.ojtBreakMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ojtDutyMode => $composableBuilder(
    column: $table.ojtDutyMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ojtShiftPatternId => $composableBuilder(
    column: $table.ojtShiftPatternId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> scheduleEntriesRefs(
    Expression<bool> Function($$ScheduleEntriesTableFilterComposer f) f,
  ) {
    final $$ScheduleEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleEntries,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleEntriesTableFilterComposer(
            $db: $db,
            $table: $db.scheduleEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> importsRefs(
    Expression<bool> Function($$ImportsTableFilterComposer f) f,
  ) {
    final $$ImportsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.imports,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportsTableFilterComposer(
            $db: $db,
            $table: $db.imports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> assignmentsRefs(
    Expression<bool> Function($$AssignmentsTableFilterComposer f) f,
  ) {
    final $$AssignmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.assignments,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssignmentsTableFilterComposer(
            $db: $db,
            $table: $db.assignments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gradesRefs(
    Expression<bool> Function($$GradesTableFilterComposer f) f,
  ) {
    final $$GradesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grades,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GradesTableFilterComposer(
            $db: $db,
            $table: $db.grades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $SchedulesTable> {
  $$SchedulesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get academicYear => $composableBuilder(
    column: $table.academicYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleType => $composableBuilder(
    column: $table.scheduleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ojtCompany => $composableBuilder(
    column: $table.ojtCompany,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ojtRole => $composableBuilder(
    column: $table.ojtRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ojtSupervisor => $composableBuilder(
    column: $table.ojtSupervisor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ojtRequiredMinutes => $composableBuilder(
    column: $table.ojtRequiredMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ojtCompletedOffsetMinutes => $composableBuilder(
    column: $table.ojtCompletedOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ojtBreakMinutes => $composableBuilder(
    column: $table.ojtBreakMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ojtDutyMode => $composableBuilder(
    column: $table.ojtDutyMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ojtShiftPatternId => $composableBuilder(
    column: $table.ojtShiftPatternId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SchedulesTable> {
  $$SchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get academicYear => $composableBuilder(
    column: $table.academicYear,
    builder: (column) => column,
  );

  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get scheduleType => $composableBuilder(
    column: $table.scheduleType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ojtCompany => $composableBuilder(
    column: $table.ojtCompany,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ojtRole =>
      $composableBuilder(column: $table.ojtRole, builder: (column) => column);

  GeneratedColumn<String> get ojtSupervisor => $composableBuilder(
    column: $table.ojtSupervisor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ojtRequiredMinutes => $composableBuilder(
    column: $table.ojtRequiredMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ojtCompletedOffsetMinutes => $composableBuilder(
    column: $table.ojtCompletedOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ojtBreakMinutes => $composableBuilder(
    column: $table.ojtBreakMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ojtDutyMode => $composableBuilder(
    column: $table.ojtDutyMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ojtShiftPatternId => $composableBuilder(
    column: $table.ojtShiftPatternId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> scheduleEntriesRefs<T extends Object>(
    Expression<T> Function($$ScheduleEntriesTableAnnotationComposer a) f,
  ) {
    final $$ScheduleEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleEntries,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.scheduleEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> importsRefs<T extends Object>(
    Expression<T> Function($$ImportsTableAnnotationComposer a) f,
  ) {
    final $$ImportsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.imports,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportsTableAnnotationComposer(
            $db: $db,
            $table: $db.imports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> assignmentsRefs<T extends Object>(
    Expression<T> Function($$AssignmentsTableAnnotationComposer a) f,
  ) {
    final $$AssignmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.assignments,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssignmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.assignments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> gradesRefs<T extends Object>(
    Expression<T> Function($$GradesTableAnnotationComposer a) f,
  ) {
    final $$GradesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grades,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GradesTableAnnotationComposer(
            $db: $db,
            $table: $db.grades,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SchedulesTable,
          Schedule,
          $$SchedulesTableFilterComposer,
          $$SchedulesTableOrderingComposer,
          $$SchedulesTableAnnotationComposer,
          $$SchedulesTableCreateCompanionBuilder,
          $$SchedulesTableUpdateCompanionBuilder,
          (Schedule, $$SchedulesTableReferences),
          Schedule,
          PrefetchHooks Function({
            bool scheduleEntriesRefs,
            bool importsRefs,
            bool assignmentsRefs,
            bool gradesRefs,
          })
        > {
  $$SchedulesTableTableManager(_$AppDatabase db, $SchedulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SchedulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SchedulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> academicYear = const Value.absent(),
                Value<String?> term = const Value.absent(),
                Value<DateTime?> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> scheduleType = const Value.absent(),
                Value<String?> ojtCompany = const Value.absent(),
                Value<String?> ojtRole = const Value.absent(),
                Value<String?> ojtSupervisor = const Value.absent(),
                Value<int?> ojtRequiredMinutes = const Value.absent(),
                Value<int?> ojtCompletedOffsetMinutes = const Value.absent(),
                Value<int?> ojtBreakMinutes = const Value.absent(),
                Value<String?> ojtDutyMode = const Value.absent(),
                Value<String?> ojtShiftPatternId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SchedulesCompanion(
                id: id,
                title: title,
                description: description,
                academicYear: academicYear,
                term: term,
                startDate: startDate,
                endDate: endDate,
                isActive: isActive,
                scheduleType: scheduleType,
                ojtCompany: ojtCompany,
                ojtRole: ojtRole,
                ojtSupervisor: ojtSupervisor,
                ojtRequiredMinutes: ojtRequiredMinutes,
                ojtCompletedOffsetMinutes: ojtCompletedOffsetMinutes,
                ojtBreakMinutes: ojtBreakMinutes,
                ojtDutyMode: ojtDutyMode,
                ojtShiftPatternId: ojtShiftPatternId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> description = const Value.absent(),
                Value<String?> academicYear = const Value.absent(),
                Value<String?> term = const Value.absent(),
                Value<DateTime?> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> scheduleType = const Value.absent(),
                Value<String?> ojtCompany = const Value.absent(),
                Value<String?> ojtRole = const Value.absent(),
                Value<String?> ojtSupervisor = const Value.absent(),
                Value<int?> ojtRequiredMinutes = const Value.absent(),
                Value<int?> ojtCompletedOffsetMinutes = const Value.absent(),
                Value<int?> ojtBreakMinutes = const Value.absent(),
                Value<String?> ojtDutyMode = const Value.absent(),
                Value<String?> ojtShiftPatternId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SchedulesCompanion.insert(
                id: id,
                title: title,
                description: description,
                academicYear: academicYear,
                term: term,
                startDate: startDate,
                endDate: endDate,
                isActive: isActive,
                scheduleType: scheduleType,
                ojtCompany: ojtCompany,
                ojtRole: ojtRole,
                ojtSupervisor: ojtSupervisor,
                ojtRequiredMinutes: ojtRequiredMinutes,
                ojtCompletedOffsetMinutes: ojtCompletedOffsetMinutes,
                ojtBreakMinutes: ojtBreakMinutes,
                ojtDutyMode: ojtDutyMode,
                ojtShiftPatternId: ojtShiftPatternId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SchedulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                scheduleEntriesRefs = false,
                importsRefs = false,
                assignmentsRefs = false,
                gradesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (scheduleEntriesRefs) db.scheduleEntries,
                    if (importsRefs) db.imports,
                    if (assignmentsRefs) db.assignments,
                    if (gradesRefs) db.grades,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (scheduleEntriesRefs)
                        await $_getPrefetchedData<
                          Schedule,
                          $SchedulesTable,
                          ScheduleEntry
                        >(
                          currentTable: table,
                          referencedTable: $$SchedulesTableReferences
                              ._scheduleEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchedulesTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduleEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.scheduleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (importsRefs)
                        await $_getPrefetchedData<
                          Schedule,
                          $SchedulesTable,
                          Import
                        >(
                          currentTable: table,
                          referencedTable: $$SchedulesTableReferences
                              ._importsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchedulesTableReferences(
                                db,
                                table,
                                p0,
                              ).importsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.scheduleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (assignmentsRefs)
                        await $_getPrefetchedData<
                          Schedule,
                          $SchedulesTable,
                          Assignment
                        >(
                          currentTable: table,
                          referencedTable: $$SchedulesTableReferences
                              ._assignmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchedulesTableReferences(
                                db,
                                table,
                                p0,
                              ).assignmentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.scheduleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (gradesRefs)
                        await $_getPrefetchedData<
                          Schedule,
                          $SchedulesTable,
                          Grade
                        >(
                          currentTable: table,
                          referencedTable: $$SchedulesTableReferences
                              ._gradesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchedulesTableReferences(
                                db,
                                table,
                                p0,
                              ).gradesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.scheduleId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SchedulesTable,
      Schedule,
      $$SchedulesTableFilterComposer,
      $$SchedulesTableOrderingComposer,
      $$SchedulesTableAnnotationComposer,
      $$SchedulesTableCreateCompanionBuilder,
      $$SchedulesTableUpdateCompanionBuilder,
      (Schedule, $$SchedulesTableReferences),
      Schedule,
      PrefetchHooks Function({
        bool scheduleEntriesRefs,
        bool importsRefs,
        bool assignmentsRefs,
        bool gradesRefs,
      })
    >;
typedef $$ScheduleEntriesTableCreateCompanionBuilder =
    ScheduleEntriesCompanion Function({
      required String id,
      required String scheduleId,
      required String title,
      Value<String?> description,
      required int dayOfWeek,
      required String startTime,
      required String endTime,
      Value<String?> location,
      Value<String?> instructor,
      Value<String> category,
      Value<int> color,
      Value<String?> recurrenceRule,
      Value<bool> isAllDay,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$ScheduleEntriesTableUpdateCompanionBuilder =
    ScheduleEntriesCompanion Function({
      Value<String> id,
      Value<String> scheduleId,
      Value<String> title,
      Value<String?> description,
      Value<int> dayOfWeek,
      Value<String> startTime,
      Value<String> endTime,
      Value<String?> location,
      Value<String?> instructor,
      Value<String> category,
      Value<int> color,
      Value<String?> recurrenceRule,
      Value<bool> isAllDay,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ScheduleEntriesTableReferences
    extends
        BaseReferences<_$AppDatabase, $ScheduleEntriesTable, ScheduleEntry> {
  $$ScheduleEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SchedulesTable _scheduleIdTable(_$AppDatabase db) =>
      db.schedules.createAlias(
        $_aliasNameGenerator(db.scheduleEntries.scheduleId, db.schedules.id),
      );

  $$SchedulesTableProcessedTableManager get scheduleId {
    final $_column = $_itemColumn<String>('schedule_id')!;

    final manager = $$SchedulesTableTableManager(
      $_db,
      $_db.schedules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AttendanceLogsTable, List<AttendanceLog>>
  _attendanceLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attendanceLogs,
    aliasName: $_aliasNameGenerator(
      db.scheduleEntries.id,
      db.attendanceLogs.entryId,
    ),
  );

  $$AttendanceLogsTableProcessedTableManager get attendanceLogsRefs {
    final manager = $$AttendanceLogsTableTableManager(
      $_db,
      $_db.attendanceLogs,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attendanceLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StudySessionsTable, List<StudySession>>
  _studySessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.studySessions,
    aliasName: $_aliasNameGenerator(
      db.scheduleEntries.id,
      db.studySessions.scheduleEntryId,
    ),
  );

  $$StudySessionsTableProcessedTableManager get studySessionsRefs {
    final manager = $$StudySessionsTableTableManager($_db, $_db.studySessions)
        .filter(
          (f) => f.scheduleEntryId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_studySessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ScheduleEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduleEntriesTable> {
  $$ScheduleEntriesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayOfWeek => $composableBuilder(
    column: $table.dayOfWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructor => $composableBuilder(
    column: $table.instructor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrenceRule => $composableBuilder(
    column: $table.recurrenceRule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAllDay => $composableBuilder(
    column: $table.isAllDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SchedulesTableFilterComposer get scheduleId {
    final $$SchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableFilterComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> attendanceLogsRefs(
    Expression<bool> Function($$AttendanceLogsTableFilterComposer f) f,
  ) {
    final $$AttendanceLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attendanceLogs,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceLogsTableFilterComposer(
            $db: $db,
            $table: $db.attendanceLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> studySessionsRefs(
    Expression<bool> Function($$StudySessionsTableFilterComposer f) f,
  ) {
    final $$StudySessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studySessions,
      getReferencedColumn: (t) => t.scheduleEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudySessionsTableFilterComposer(
            $db: $db,
            $table: $db.studySessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ScheduleEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduleEntriesTable> {
  $$ScheduleEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayOfWeek => $composableBuilder(
    column: $table.dayOfWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructor => $composableBuilder(
    column: $table.instructor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrenceRule => $composableBuilder(
    column: $table.recurrenceRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAllDay => $composableBuilder(
    column: $table.isAllDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SchedulesTableOrderingComposer get scheduleId {
    final $$SchedulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableOrderingComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduleEntriesTable> {
  $$ScheduleEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dayOfWeek =>
      $composableBuilder(column: $table.dayOfWeek, builder: (column) => column);

  GeneratedColumn<String> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<String> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get instructor => $composableBuilder(
    column: $table.instructor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get recurrenceRule => $composableBuilder(
    column: $table.recurrenceRule,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAllDay =>
      $composableBuilder(column: $table.isAllDay, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$SchedulesTableAnnotationComposer get scheduleId {
    final $$SchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> attendanceLogsRefs<T extends Object>(
    Expression<T> Function($$AttendanceLogsTableAnnotationComposer a) f,
  ) {
    final $$AttendanceLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attendanceLogs,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.attendanceLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> studySessionsRefs<T extends Object>(
    Expression<T> Function($$StudySessionsTableAnnotationComposer a) f,
  ) {
    final $$StudySessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studySessions,
      getReferencedColumn: (t) => t.scheduleEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudySessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.studySessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ScheduleEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduleEntriesTable,
          ScheduleEntry,
          $$ScheduleEntriesTableFilterComposer,
          $$ScheduleEntriesTableOrderingComposer,
          $$ScheduleEntriesTableAnnotationComposer,
          $$ScheduleEntriesTableCreateCompanionBuilder,
          $$ScheduleEntriesTableUpdateCompanionBuilder,
          (ScheduleEntry, $$ScheduleEntriesTableReferences),
          ScheduleEntry,
          PrefetchHooks Function({
            bool scheduleId,
            bool attendanceLogsRefs,
            bool studySessionsRefs,
          })
        > {
  $$ScheduleEntriesTableTableManager(
    _$AppDatabase db,
    $ScheduleEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduleEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScheduleEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScheduleEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> scheduleId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> dayOfWeek = const Value.absent(),
                Value<String> startTime = const Value.absent(),
                Value<String> endTime = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> instructor = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String?> recurrenceRule = const Value.absent(),
                Value<bool> isAllDay = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScheduleEntriesCompanion(
                id: id,
                scheduleId: scheduleId,
                title: title,
                description: description,
                dayOfWeek: dayOfWeek,
                startTime: startTime,
                endTime: endTime,
                location: location,
                instructor: instructor,
                category: category,
                color: color,
                recurrenceRule: recurrenceRule,
                isAllDay: isAllDay,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String scheduleId,
                required String title,
                Value<String?> description = const Value.absent(),
                required int dayOfWeek,
                required String startTime,
                required String endTime,
                Value<String?> location = const Value.absent(),
                Value<String?> instructor = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String?> recurrenceRule = const Value.absent(),
                Value<bool> isAllDay = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScheduleEntriesCompanion.insert(
                id: id,
                scheduleId: scheduleId,
                title: title,
                description: description,
                dayOfWeek: dayOfWeek,
                startTime: startTime,
                endTime: endTime,
                location: location,
                instructor: instructor,
                category: category,
                color: color,
                recurrenceRule: recurrenceRule,
                isAllDay: isAllDay,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ScheduleEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                scheduleId = false,
                attendanceLogsRefs = false,
                studySessionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (attendanceLogsRefs) db.attendanceLogs,
                    if (studySessionsRefs) db.studySessions,
                  ],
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
                        if (scheduleId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.scheduleId,
                                    referencedTable:
                                        $$ScheduleEntriesTableReferences
                                            ._scheduleIdTable(db),
                                    referencedColumn:
                                        $$ScheduleEntriesTableReferences
                                            ._scheduleIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (attendanceLogsRefs)
                        await $_getPrefetchedData<
                          ScheduleEntry,
                          $ScheduleEntriesTable,
                          AttendanceLog
                        >(
                          currentTable: table,
                          referencedTable: $$ScheduleEntriesTableReferences
                              ._attendanceLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ScheduleEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).attendanceLogsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.entryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (studySessionsRefs)
                        await $_getPrefetchedData<
                          ScheduleEntry,
                          $ScheduleEntriesTable,
                          StudySession
                        >(
                          currentTable: table,
                          referencedTable: $$ScheduleEntriesTableReferences
                              ._studySessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ScheduleEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).studySessionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.scheduleEntryId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ScheduleEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduleEntriesTable,
      ScheduleEntry,
      $$ScheduleEntriesTableFilterComposer,
      $$ScheduleEntriesTableOrderingComposer,
      $$ScheduleEntriesTableAnnotationComposer,
      $$ScheduleEntriesTableCreateCompanionBuilder,
      $$ScheduleEntriesTableUpdateCompanionBuilder,
      (ScheduleEntry, $$ScheduleEntriesTableReferences),
      ScheduleEntry,
      PrefetchHooks Function({
        bool scheduleId,
        bool attendanceLogsRefs,
        bool studySessionsRefs,
      })
    >;
typedef $$ImportsTableCreateCompanionBuilder =
    ImportsCompanion Function({
      required String id,
      Value<String?> scheduleId,
      required String fileName,
      required String sourceType,
      Value<String> processingStatus,
      Value<String?> rawText,
      Value<double?> confidence,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$ImportsTableUpdateCompanionBuilder =
    ImportsCompanion Function({
      Value<String> id,
      Value<String?> scheduleId,
      Value<String> fileName,
      Value<String> sourceType,
      Value<String> processingStatus,
      Value<String?> rawText,
      Value<double?> confidence,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ImportsTableReferences
    extends BaseReferences<_$AppDatabase, $ImportsTable, Import> {
  $$ImportsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SchedulesTable _scheduleIdTable(_$AppDatabase db) =>
      db.schedules.createAlias(
        $_aliasNameGenerator(db.imports.scheduleId, db.schedules.id),
      );

  $$SchedulesTableProcessedTableManager? get scheduleId {
    final $_column = $_itemColumn<String>('schedule_id');
    if ($_column == null) return null;
    final manager = $$SchedulesTableTableManager(
      $_db,
      $_db.schedules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ImportsTableFilterComposer
    extends Composer<_$AppDatabase, $ImportsTable> {
  $$ImportsTableFilterComposer({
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

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SchedulesTableFilterComposer get scheduleId {
    final $$SchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableFilterComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportsTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportsTable> {
  $$ImportsTableOrderingComposer({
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

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SchedulesTableOrderingComposer get scheduleId {
    final $$SchedulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableOrderingComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportsTable> {
  $$ImportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$SchedulesTableAnnotationComposer get scheduleId {
    final $$SchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportsTable,
          Import,
          $$ImportsTableFilterComposer,
          $$ImportsTableOrderingComposer,
          $$ImportsTableAnnotationComposer,
          $$ImportsTableCreateCompanionBuilder,
          $$ImportsTableUpdateCompanionBuilder,
          (Import, $$ImportsTableReferences),
          Import,
          PrefetchHooks Function({bool scheduleId})
        > {
  $$ImportsTableTableManager(_$AppDatabase db, $ImportsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> scheduleId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> processingStatus = const Value.absent(),
                Value<String?> rawText = const Value.absent(),
                Value<double?> confidence = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportsCompanion(
                id: id,
                scheduleId: scheduleId,
                fileName: fileName,
                sourceType: sourceType,
                processingStatus: processingStatus,
                rawText: rawText,
                confidence: confidence,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> scheduleId = const Value.absent(),
                required String fileName,
                required String sourceType,
                Value<String> processingStatus = const Value.absent(),
                Value<String?> rawText = const Value.absent(),
                Value<double?> confidence = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportsCompanion.insert(
                id: id,
                scheduleId: scheduleId,
                fileName: fileName,
                sourceType: sourceType,
                processingStatus: processingStatus,
                rawText: rawText,
                confidence: confidence,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ImportsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({scheduleId = false}) {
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
                    if (scheduleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.scheduleId,
                                referencedTable: $$ImportsTableReferences
                                    ._scheduleIdTable(db),
                                referencedColumn: $$ImportsTableReferences
                                    ._scheduleIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$ImportsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportsTable,
      Import,
      $$ImportsTableFilterComposer,
      $$ImportsTableOrderingComposer,
      $$ImportsTableAnnotationComposer,
      $$ImportsTableCreateCompanionBuilder,
      $$ImportsTableUpdateCompanionBuilder,
      (Import, $$ImportsTableReferences),
      Import,
      PrefetchHooks Function({bool scheduleId})
    >;
typedef $$UserPreferencesTableCreateCompanionBuilder =
    UserPreferencesCompanion Function({
      Value<int> id,
      Value<String> themeMode,
      Value<String> timeFormat,
      Value<bool> weekStartsMonday,
      Value<String> defaultScheduleView,
      Value<bool> notify30Min,
      Value<bool> notify15Min,
      Value<bool> notify10Min,
      Value<bool> notify5Min,
      Value<bool> notifyAtStart,
    });
typedef $$UserPreferencesTableUpdateCompanionBuilder =
    UserPreferencesCompanion Function({
      Value<int> id,
      Value<String> themeMode,
      Value<String> timeFormat,
      Value<bool> weekStartsMonday,
      Value<String> defaultScheduleView,
      Value<bool> notify30Min,
      Value<bool> notify15Min,
      Value<bool> notify10Min,
      Value<bool> notify5Min,
      Value<bool> notifyAtStart,
    });

class $$UserPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeFormat => $composableBuilder(
    column: $table.timeFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get weekStartsMonday => $composableBuilder(
    column: $table.weekStartsMonday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultScheduleView => $composableBuilder(
    column: $table.defaultScheduleView,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notify30Min => $composableBuilder(
    column: $table.notify30Min,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notify15Min => $composableBuilder(
    column: $table.notify15Min,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notify10Min => $composableBuilder(
    column: $table.notify10Min,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notify5Min => $composableBuilder(
    column: $table.notify5Min,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notifyAtStart => $composableBuilder(
    column: $table.notifyAtStart,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeFormat => $composableBuilder(
    column: $table.timeFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get weekStartsMonday => $composableBuilder(
    column: $table.weekStartsMonday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultScheduleView => $composableBuilder(
    column: $table.defaultScheduleView,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notify30Min => $composableBuilder(
    column: $table.notify30Min,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notify15Min => $composableBuilder(
    column: $table.notify15Min,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notify10Min => $composableBuilder(
    column: $table.notify10Min,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notify5Min => $composableBuilder(
    column: $table.notify5Min,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyAtStart => $composableBuilder(
    column: $table.notifyAtStart,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get timeFormat => $composableBuilder(
    column: $table.timeFormat,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get weekStartsMonday => $composableBuilder(
    column: $table.weekStartsMonday,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultScheduleView => $composableBuilder(
    column: $table.defaultScheduleView,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notify30Min => $composableBuilder(
    column: $table.notify30Min,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notify15Min => $composableBuilder(
    column: $table.notify15Min,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notify10Min => $composableBuilder(
    column: $table.notify10Min,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notify5Min => $composableBuilder(
    column: $table.notify5Min,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notifyAtStart => $composableBuilder(
    column: $table.notifyAtStart,
    builder: (column) => column,
  );
}

class $$UserPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserPreferencesTable,
          UserPreference,
          $$UserPreferencesTableFilterComposer,
          $$UserPreferencesTableOrderingComposer,
          $$UserPreferencesTableAnnotationComposer,
          $$UserPreferencesTableCreateCompanionBuilder,
          $$UserPreferencesTableUpdateCompanionBuilder,
          (
            UserPreference,
            BaseReferences<
              _$AppDatabase,
              $UserPreferencesTable,
              UserPreference
            >,
          ),
          UserPreference,
          PrefetchHooks Function()
        > {
  $$UserPreferencesTableTableManager(
    _$AppDatabase db,
    $UserPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> timeFormat = const Value.absent(),
                Value<bool> weekStartsMonday = const Value.absent(),
                Value<String> defaultScheduleView = const Value.absent(),
                Value<bool> notify30Min = const Value.absent(),
                Value<bool> notify15Min = const Value.absent(),
                Value<bool> notify10Min = const Value.absent(),
                Value<bool> notify5Min = const Value.absent(),
                Value<bool> notifyAtStart = const Value.absent(),
              }) => UserPreferencesCompanion(
                id: id,
                themeMode: themeMode,
                timeFormat: timeFormat,
                weekStartsMonday: weekStartsMonday,
                defaultScheduleView: defaultScheduleView,
                notify30Min: notify30Min,
                notify15Min: notify15Min,
                notify10Min: notify10Min,
                notify5Min: notify5Min,
                notifyAtStart: notifyAtStart,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> timeFormat = const Value.absent(),
                Value<bool> weekStartsMonday = const Value.absent(),
                Value<String> defaultScheduleView = const Value.absent(),
                Value<bool> notify30Min = const Value.absent(),
                Value<bool> notify15Min = const Value.absent(),
                Value<bool> notify10Min = const Value.absent(),
                Value<bool> notify5Min = const Value.absent(),
                Value<bool> notifyAtStart = const Value.absent(),
              }) => UserPreferencesCompanion.insert(
                id: id,
                themeMode: themeMode,
                timeFormat: timeFormat,
                weekStartsMonday: weekStartsMonday,
                defaultScheduleView: defaultScheduleView,
                notify30Min: notify30Min,
                notify15Min: notify15Min,
                notify10Min: notify10Min,
                notify5Min: notify5Min,
                notifyAtStart: notifyAtStart,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserPreferencesTable,
      UserPreference,
      $$UserPreferencesTableFilterComposer,
      $$UserPreferencesTableOrderingComposer,
      $$UserPreferencesTableAnnotationComposer,
      $$UserPreferencesTableCreateCompanionBuilder,
      $$UserPreferencesTableUpdateCompanionBuilder,
      (
        UserPreference,
        BaseReferences<_$AppDatabase, $UserPreferencesTable, UserPreference>,
      ),
      UserPreference,
      PrefetchHooks Function()
    >;
typedef $$AttendanceLogsTableCreateCompanionBuilder =
    AttendanceLogsCompanion Function({
      required String id,
      required String entryId,
      required String date,
      required String status,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$AttendanceLogsTableUpdateCompanionBuilder =
    AttendanceLogsCompanion Function({
      Value<String> id,
      Value<String> entryId,
      Value<String> date,
      Value<String> status,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$AttendanceLogsTableReferences
    extends BaseReferences<_$AppDatabase, $AttendanceLogsTable, AttendanceLog> {
  $$AttendanceLogsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ScheduleEntriesTable _entryIdTable(_$AppDatabase db) =>
      db.scheduleEntries.createAlias(
        $_aliasNameGenerator(db.attendanceLogs.entryId, db.scheduleEntries.id),
      );

  $$ScheduleEntriesTableProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $$ScheduleEntriesTableTableManager(
      $_db,
      $_db.scheduleEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttendanceLogsTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceLogsTable> {
  $$AttendanceLogsTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ScheduleEntriesTableFilterComposer get entryId {
    final $$ScheduleEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.scheduleEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleEntriesTableFilterComposer(
            $db: $db,
            $table: $db.scheduleEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceLogsTable> {
  $$AttendanceLogsTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ScheduleEntriesTableOrderingComposer get entryId {
    final $$ScheduleEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.scheduleEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.scheduleEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceLogsTable> {
  $$AttendanceLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ScheduleEntriesTableAnnotationComposer get entryId {
    final $$ScheduleEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.scheduleEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.scheduleEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttendanceLogsTable,
          AttendanceLog,
          $$AttendanceLogsTableFilterComposer,
          $$AttendanceLogsTableOrderingComposer,
          $$AttendanceLogsTableAnnotationComposer,
          $$AttendanceLogsTableCreateCompanionBuilder,
          $$AttendanceLogsTableUpdateCompanionBuilder,
          (AttendanceLog, $$AttendanceLogsTableReferences),
          AttendanceLog,
          PrefetchHooks Function({bool entryId})
        > {
  $$AttendanceLogsTableTableManager(
    _$AppDatabase db,
    $AttendanceLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttendanceLogsCompanion(
                id: id,
                entryId: entryId,
                date: date,
                status: status,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entryId,
                required String date,
                required String status,
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttendanceLogsCompanion.insert(
                id: id,
                entryId: entryId,
                date: date,
                status: status,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AttendanceLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false}) {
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
                    if (entryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.entryId,
                                referencedTable: $$AttendanceLogsTableReferences
                                    ._entryIdTable(db),
                                referencedColumn:
                                    $$AttendanceLogsTableReferences
                                        ._entryIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$AttendanceLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttendanceLogsTable,
      AttendanceLog,
      $$AttendanceLogsTableFilterComposer,
      $$AttendanceLogsTableOrderingComposer,
      $$AttendanceLogsTableAnnotationComposer,
      $$AttendanceLogsTableCreateCompanionBuilder,
      $$AttendanceLogsTableUpdateCompanionBuilder,
      (AttendanceLog, $$AttendanceLogsTableReferences),
      AttendanceLog,
      PrefetchHooks Function({bool entryId})
    >;
typedef $$AssignmentsTableCreateCompanionBuilder =
    AssignmentsCompanion Function({
      required String id,
      required String title,
      Value<String?> subjectTitle,
      required DateTime dueDate,
      Value<String> type,
      Value<bool> isCompleted,
      Value<String?> scheduleId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$AssignmentsTableUpdateCompanionBuilder =
    AssignmentsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> subjectTitle,
      Value<DateTime> dueDate,
      Value<String> type,
      Value<bool> isCompleted,
      Value<String?> scheduleId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$AssignmentsTableReferences
    extends BaseReferences<_$AppDatabase, $AssignmentsTable, Assignment> {
  $$AssignmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SchedulesTable _scheduleIdTable(_$AppDatabase db) =>
      db.schedules.createAlias(
        $_aliasNameGenerator(db.assignments.scheduleId, db.schedules.id),
      );

  $$SchedulesTableProcessedTableManager? get scheduleId {
    final $_column = $_itemColumn<String>('schedule_id');
    if ($_column == null) return null;
    final manager = $$SchedulesTableTableManager(
      $_db,
      $_db.schedules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AssignmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AssignmentsTable> {
  $$AssignmentsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectTitle => $composableBuilder(
    column: $table.subjectTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SchedulesTableFilterComposer get scheduleId {
    final $$SchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableFilterComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AssignmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssignmentsTable> {
  $$AssignmentsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectTitle => $composableBuilder(
    column: $table.subjectTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SchedulesTableOrderingComposer get scheduleId {
    final $$SchedulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableOrderingComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AssignmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssignmentsTable> {
  $$AssignmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subjectTitle => $composableBuilder(
    column: $table.subjectTitle,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$SchedulesTableAnnotationComposer get scheduleId {
    final $$SchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AssignmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssignmentsTable,
          Assignment,
          $$AssignmentsTableFilterComposer,
          $$AssignmentsTableOrderingComposer,
          $$AssignmentsTableAnnotationComposer,
          $$AssignmentsTableCreateCompanionBuilder,
          $$AssignmentsTableUpdateCompanionBuilder,
          (Assignment, $$AssignmentsTableReferences),
          Assignment,
          PrefetchHooks Function({bool scheduleId})
        > {
  $$AssignmentsTableTableManager(_$AppDatabase db, $AssignmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssignmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssignmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssignmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> subjectTitle = const Value.absent(),
                Value<DateTime> dueDate = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<String?> scheduleId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssignmentsCompanion(
                id: id,
                title: title,
                subjectTitle: subjectTitle,
                dueDate: dueDate,
                type: type,
                isCompleted: isCompleted,
                scheduleId: scheduleId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> subjectTitle = const Value.absent(),
                required DateTime dueDate,
                Value<String> type = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<String?> scheduleId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssignmentsCompanion.insert(
                id: id,
                title: title,
                subjectTitle: subjectTitle,
                dueDate: dueDate,
                type: type,
                isCompleted: isCompleted,
                scheduleId: scheduleId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AssignmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({scheduleId = false}) {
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
                    if (scheduleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.scheduleId,
                                referencedTable: $$AssignmentsTableReferences
                                    ._scheduleIdTable(db),
                                referencedColumn: $$AssignmentsTableReferences
                                    ._scheduleIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$AssignmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssignmentsTable,
      Assignment,
      $$AssignmentsTableFilterComposer,
      $$AssignmentsTableOrderingComposer,
      $$AssignmentsTableAnnotationComposer,
      $$AssignmentsTableCreateCompanionBuilder,
      $$AssignmentsTableUpdateCompanionBuilder,
      (Assignment, $$AssignmentsTableReferences),
      Assignment,
      PrefetchHooks Function({bool scheduleId})
    >;
typedef $$GradesTableCreateCompanionBuilder =
    GradesCompanion Function({
      required String id,
      Value<String?> scheduleId,
      required String subjectTitle,
      Value<String?> courseCode,
      required double grade,
      Value<double> units,
      Value<String?> term,
      Value<bool> isPassed,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$GradesTableUpdateCompanionBuilder =
    GradesCompanion Function({
      Value<String> id,
      Value<String?> scheduleId,
      Value<String> subjectTitle,
      Value<String?> courseCode,
      Value<double> grade,
      Value<double> units,
      Value<String?> term,
      Value<bool> isPassed,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$GradesTableReferences
    extends BaseReferences<_$AppDatabase, $GradesTable, Grade> {
  $$GradesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SchedulesTable _scheduleIdTable(_$AppDatabase db) => db.schedules
      .createAlias($_aliasNameGenerator(db.grades.scheduleId, db.schedules.id));

  $$SchedulesTableProcessedTableManager? get scheduleId {
    final $_column = $_itemColumn<String>('schedule_id');
    if ($_column == null) return null;
    final manager = $$SchedulesTableTableManager(
      $_db,
      $_db.schedules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GradesTableFilterComposer
    extends Composer<_$AppDatabase, $GradesTable> {
  $$GradesTableFilterComposer({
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

  ColumnFilters<String> get subjectTitle => $composableBuilder(
    column: $table.subjectTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPassed => $composableBuilder(
    column: $table.isPassed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SchedulesTableFilterComposer get scheduleId {
    final $$SchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableFilterComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GradesTableOrderingComposer
    extends Composer<_$AppDatabase, $GradesTable> {
  $$GradesTableOrderingComposer({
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

  ColumnOrderings<String> get subjectTitle => $composableBuilder(
    column: $table.subjectTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPassed => $composableBuilder(
    column: $table.isPassed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SchedulesTableOrderingComposer get scheduleId {
    final $$SchedulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableOrderingComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GradesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GradesTable> {
  $$GradesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get subjectTitle => $composableBuilder(
    column: $table.subjectTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<double> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<bool> get isPassed =>
      $composableBuilder(column: $table.isPassed, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$SchedulesTableAnnotationComposer get scheduleId {
    final $$SchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GradesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GradesTable,
          Grade,
          $$GradesTableFilterComposer,
          $$GradesTableOrderingComposer,
          $$GradesTableAnnotationComposer,
          $$GradesTableCreateCompanionBuilder,
          $$GradesTableUpdateCompanionBuilder,
          (Grade, $$GradesTableReferences),
          Grade,
          PrefetchHooks Function({bool scheduleId})
        > {
  $$GradesTableTableManager(_$AppDatabase db, $GradesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GradesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GradesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GradesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> scheduleId = const Value.absent(),
                Value<String> subjectTitle = const Value.absent(),
                Value<String?> courseCode = const Value.absent(),
                Value<double> grade = const Value.absent(),
                Value<double> units = const Value.absent(),
                Value<String?> term = const Value.absent(),
                Value<bool> isPassed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GradesCompanion(
                id: id,
                scheduleId: scheduleId,
                subjectTitle: subjectTitle,
                courseCode: courseCode,
                grade: grade,
                units: units,
                term: term,
                isPassed: isPassed,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> scheduleId = const Value.absent(),
                required String subjectTitle,
                Value<String?> courseCode = const Value.absent(),
                required double grade,
                Value<double> units = const Value.absent(),
                Value<String?> term = const Value.absent(),
                Value<bool> isPassed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GradesCompanion.insert(
                id: id,
                scheduleId: scheduleId,
                subjectTitle: subjectTitle,
                courseCode: courseCode,
                grade: grade,
                units: units,
                term: term,
                isPassed: isPassed,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$GradesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({scheduleId = false}) {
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
                    if (scheduleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.scheduleId,
                                referencedTable: $$GradesTableReferences
                                    ._scheduleIdTable(db),
                                referencedColumn: $$GradesTableReferences
                                    ._scheduleIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$GradesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GradesTable,
      Grade,
      $$GradesTableFilterComposer,
      $$GradesTableOrderingComposer,
      $$GradesTableAnnotationComposer,
      $$GradesTableCreateCompanionBuilder,
      $$GradesTableUpdateCompanionBuilder,
      (Grade, $$GradesTableReferences),
      Grade,
      PrefetchHooks Function({bool scheduleId})
    >;
typedef $$StudySessionsTableCreateCompanionBuilder =
    StudySessionsCompanion Function({
      required String id,
      required String subjectTitle,
      Value<String?> courseCode,
      Value<String?> scheduleEntryId,
      required int durationMinutes,
      Value<String> sessionType,
      Value<String?> notes,
      Value<DateTime> completedAt,
      Value<int> rowid,
    });
typedef $$StudySessionsTableUpdateCompanionBuilder =
    StudySessionsCompanion Function({
      Value<String> id,
      Value<String> subjectTitle,
      Value<String?> courseCode,
      Value<String?> scheduleEntryId,
      Value<int> durationMinutes,
      Value<String> sessionType,
      Value<String?> notes,
      Value<DateTime> completedAt,
      Value<int> rowid,
    });

final class $$StudySessionsTableReferences
    extends BaseReferences<_$AppDatabase, $StudySessionsTable, StudySession> {
  $$StudySessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ScheduleEntriesTable _scheduleEntryIdTable(_$AppDatabase db) =>
      db.scheduleEntries.createAlias(
        $_aliasNameGenerator(
          db.studySessions.scheduleEntryId,
          db.scheduleEntries.id,
        ),
      );

  $$ScheduleEntriesTableProcessedTableManager? get scheduleEntryId {
    final $_column = $_itemColumn<String>('schedule_entry_id');
    if ($_column == null) return null;
    final manager = $$ScheduleEntriesTableTableManager(
      $_db,
      $_db.scheduleEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduleEntryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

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

  ColumnFilters<String> get subjectTitle => $composableBuilder(
    column: $table.subjectTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionType => $composableBuilder(
    column: $table.sessionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ScheduleEntriesTableFilterComposer get scheduleEntryId {
    final $$ScheduleEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleEntryId,
      referencedTable: $db.scheduleEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleEntriesTableFilterComposer(
            $db: $db,
            $table: $db.scheduleEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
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

  ColumnOrderings<String> get subjectTitle => $composableBuilder(
    column: $table.subjectTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionType => $composableBuilder(
    column: $table.sessionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ScheduleEntriesTableOrderingComposer get scheduleEntryId {
    final $$ScheduleEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleEntryId,
      referencedTable: $db.scheduleEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.scheduleEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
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

  GeneratedColumn<String> get subjectTitle => $composableBuilder(
    column: $table.subjectTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionType => $composableBuilder(
    column: $table.sessionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$ScheduleEntriesTableAnnotationComposer get scheduleEntryId {
    final $$ScheduleEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleEntryId,
      referencedTable: $db.scheduleEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.scheduleEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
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
          (StudySession, $$StudySessionsTableReferences),
          StudySession,
          PrefetchHooks Function({bool scheduleEntryId})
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
                Value<String> subjectTitle = const Value.absent(),
                Value<String?> courseCode = const Value.absent(),
                Value<String?> scheduleEntryId = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<String> sessionType = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudySessionsCompanion(
                id: id,
                subjectTitle: subjectTitle,
                courseCode: courseCode,
                scheduleEntryId: scheduleEntryId,
                durationMinutes: durationMinutes,
                sessionType: sessionType,
                notes: notes,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String subjectTitle,
                Value<String?> courseCode = const Value.absent(),
                Value<String?> scheduleEntryId = const Value.absent(),
                required int durationMinutes,
                Value<String> sessionType = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudySessionsCompanion.insert(
                id: id,
                subjectTitle: subjectTitle,
                courseCode: courseCode,
                scheduleEntryId: scheduleEntryId,
                durationMinutes: durationMinutes,
                sessionType: sessionType,
                notes: notes,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$StudySessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({scheduleEntryId = false}) {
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
                    if (scheduleEntryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.scheduleEntryId,
                                referencedTable: $$StudySessionsTableReferences
                                    ._scheduleEntryIdTable(db),
                                referencedColumn: $$StudySessionsTableReferences
                                    ._scheduleEntryIdTable(db)
                                    .id,
                              )
                              as T;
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
      (StudySession, $$StudySessionsTableReferences),
      StudySession,
      PrefetchHooks Function({bool scheduleEntryId})
    >;
typedef $$ShiftPatternsTableCreateCompanionBuilder =
    ShiftPatternsCompanion Function({
      required String id,
      required String title,
      required String startDate,
      required String endDate,
      Value<bool> weekStartsSunday,
      required String legendJson,
      required String patternJson,
      Value<String?> fixedOffDaysJson,
      Value<String?> fixedWeekdayShiftsJson,
      Value<String> overridesJson,
      Value<String> attendanceLogsJson,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$ShiftPatternsTableUpdateCompanionBuilder =
    ShiftPatternsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> startDate,
      Value<String> endDate,
      Value<bool> weekStartsSunday,
      Value<String> legendJson,
      Value<String> patternJson,
      Value<String?> fixedOffDaysJson,
      Value<String?> fixedWeekdayShiftsJson,
      Value<String> overridesJson,
      Value<String> attendanceLogsJson,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ShiftPatternsTableFilterComposer
    extends Composer<_$AppDatabase, $ShiftPatternsTable> {
  $$ShiftPatternsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get weekStartsSunday => $composableBuilder(
    column: $table.weekStartsSunday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get legendJson => $composableBuilder(
    column: $table.legendJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patternJson => $composableBuilder(
    column: $table.patternJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixedOffDaysJson => $composableBuilder(
    column: $table.fixedOffDaysJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixedWeekdayShiftsJson => $composableBuilder(
    column: $table.fixedWeekdayShiftsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overridesJson => $composableBuilder(
    column: $table.overridesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attendanceLogsJson => $composableBuilder(
    column: $table.attendanceLogsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShiftPatternsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShiftPatternsTable> {
  $$ShiftPatternsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get weekStartsSunday => $composableBuilder(
    column: $table.weekStartsSunday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get legendJson => $composableBuilder(
    column: $table.legendJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patternJson => $composableBuilder(
    column: $table.patternJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixedOffDaysJson => $composableBuilder(
    column: $table.fixedOffDaysJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixedWeekdayShiftsJson => $composableBuilder(
    column: $table.fixedWeekdayShiftsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overridesJson => $composableBuilder(
    column: $table.overridesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attendanceLogsJson => $composableBuilder(
    column: $table.attendanceLogsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShiftPatternsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShiftPatternsTable> {
  $$ShiftPatternsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<bool> get weekStartsSunday => $composableBuilder(
    column: $table.weekStartsSunday,
    builder: (column) => column,
  );

  GeneratedColumn<String> get legendJson => $composableBuilder(
    column: $table.legendJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get patternJson => $composableBuilder(
    column: $table.patternJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fixedOffDaysJson => $composableBuilder(
    column: $table.fixedOffDaysJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fixedWeekdayShiftsJson => $composableBuilder(
    column: $table.fixedWeekdayShiftsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get overridesJson => $composableBuilder(
    column: $table.overridesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attendanceLogsJson => $composableBuilder(
    column: $table.attendanceLogsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ShiftPatternsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShiftPatternsTable,
          ShiftPattern,
          $$ShiftPatternsTableFilterComposer,
          $$ShiftPatternsTableOrderingComposer,
          $$ShiftPatternsTableAnnotationComposer,
          $$ShiftPatternsTableCreateCompanionBuilder,
          $$ShiftPatternsTableUpdateCompanionBuilder,
          (
            ShiftPattern,
            BaseReferences<_$AppDatabase, $ShiftPatternsTable, ShiftPattern>,
          ),
          ShiftPattern,
          PrefetchHooks Function()
        > {
  $$ShiftPatternsTableTableManager(_$AppDatabase db, $ShiftPatternsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShiftPatternsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShiftPatternsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShiftPatternsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> endDate = const Value.absent(),
                Value<bool> weekStartsSunday = const Value.absent(),
                Value<String> legendJson = const Value.absent(),
                Value<String> patternJson = const Value.absent(),
                Value<String?> fixedOffDaysJson = const Value.absent(),
                Value<String?> fixedWeekdayShiftsJson = const Value.absent(),
                Value<String> overridesJson = const Value.absent(),
                Value<String> attendanceLogsJson = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShiftPatternsCompanion(
                id: id,
                title: title,
                startDate: startDate,
                endDate: endDate,
                weekStartsSunday: weekStartsSunday,
                legendJson: legendJson,
                patternJson: patternJson,
                fixedOffDaysJson: fixedOffDaysJson,
                fixedWeekdayShiftsJson: fixedWeekdayShiftsJson,
                overridesJson: overridesJson,
                attendanceLogsJson: attendanceLogsJson,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String startDate,
                required String endDate,
                Value<bool> weekStartsSunday = const Value.absent(),
                required String legendJson,
                required String patternJson,
                Value<String?> fixedOffDaysJson = const Value.absent(),
                Value<String?> fixedWeekdayShiftsJson = const Value.absent(),
                Value<String> overridesJson = const Value.absent(),
                Value<String> attendanceLogsJson = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShiftPatternsCompanion.insert(
                id: id,
                title: title,
                startDate: startDate,
                endDate: endDate,
                weekStartsSunday: weekStartsSunday,
                legendJson: legendJson,
                patternJson: patternJson,
                fixedOffDaysJson: fixedOffDaysJson,
                fixedWeekdayShiftsJson: fixedWeekdayShiftsJson,
                overridesJson: overridesJson,
                attendanceLogsJson: attendanceLogsJson,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ShiftPatternsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShiftPatternsTable,
      ShiftPattern,
      $$ShiftPatternsTableFilterComposer,
      $$ShiftPatternsTableOrderingComposer,
      $$ShiftPatternsTableAnnotationComposer,
      $$ShiftPatternsTableCreateCompanionBuilder,
      $$ShiftPatternsTableUpdateCompanionBuilder,
      (
        ShiftPattern,
        BaseReferences<_$AppDatabase, $ShiftPatternsTable, ShiftPattern>,
      ),
      ShiftPattern,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SchedulesTableTableManager get schedules =>
      $$SchedulesTableTableManager(_db, _db.schedules);
  $$ScheduleEntriesTableTableManager get scheduleEntries =>
      $$ScheduleEntriesTableTableManager(_db, _db.scheduleEntries);
  $$ImportsTableTableManager get imports =>
      $$ImportsTableTableManager(_db, _db.imports);
  $$UserPreferencesTableTableManager get userPreferences =>
      $$UserPreferencesTableTableManager(_db, _db.userPreferences);
  $$AttendanceLogsTableTableManager get attendanceLogs =>
      $$AttendanceLogsTableTableManager(_db, _db.attendanceLogs);
  $$AssignmentsTableTableManager get assignments =>
      $$AssignmentsTableTableManager(_db, _db.assignments);
  $$GradesTableTableManager get grades =>
      $$GradesTableTableManager(_db, _db.grades);
  $$StudySessionsTableTableManager get studySessions =>
      $$StudySessionsTableTableManager(_db, _db.studySessions);
  $$ShiftPatternsTableTableManager get shiftPatterns =>
      $$ShiftPatternsTableTableManager(_db, _db.shiftPatterns);
}
