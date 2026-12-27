// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $CheckInsTable extends CheckIns with TableInfo<$CheckInsTable, DayLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckInsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _weightKgMeta =
      const VerificationMeta('weightKg');
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
      'weight_kg', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _habitsDoneMeta =
      const VerificationMeta('habitsDone');
  @override
  late final GeneratedColumn<String> habitsDone = GeneratedColumn<String>(
      'habits_done', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _extrasMeta = const VerificationMeta('extras');
  @override
  late final GeneratedColumn<String> extras = GeneratedColumn<String>(
      'extras', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _planMeta = const VerificationMeta('plan');
  @override
  late final GeneratedColumn<String> plan = GeneratedColumn<String>(
      'plan', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
      'integrity_score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _stepCountMeta =
      const VerificationMeta('stepCount');
  @override
  late final GeneratedColumn<int> stepCount = GeneratedColumn<int>(
      'step_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _waterLitresMeta =
      const VerificationMeta('waterLitres');
  @override
  late final GeneratedColumn<double> waterLitres = GeneratedColumn<double>(
      'water_litres', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _sleepHoursMeta =
      const VerificationMeta('sleepHours');
  @override
  late final GeneratedColumn<double> sleepHours = GeneratedColumn<double>(
      'sleep_hours', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _caloriesMeta =
      const VerificationMeta('calories');
  @override
  late final GeneratedColumn<int> calories = GeneratedColumn<int>(
      'calories', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _waistCmMeta =
      const VerificationMeta('waistCm');
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
      'waist_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _cravingsResistedCountMeta =
      const VerificationMeta('cravingsResistedCount');
  @override
  late final GeneratedColumn<int> cravingsResistedCount = GeneratedColumn<int>(
      'cravings_resisted_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _restDayMeta =
      const VerificationMeta('restDay');
  @override
  late final GeneratedColumn<bool> restDay = GeneratedColumn<bool>(
      'in_recovery_mode', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("in_recovery_mode" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<int> mood = GeneratedColumn<int>(
      'mood', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isBootstrapRecordMeta =
      const VerificationMeta('isBootstrapRecord');
  @override
  late final GeneratedColumn<bool> isBootstrapRecord = GeneratedColumn<bool>(
      'is_bootstrap_record', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_bootstrap_record" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        date,
        weightKg,
        habitsDone,
        extras,
        plan,
        score,
        stepCount,
        waterLitres,
        sleepHours,
        calories,
        waistCm,
        cravingsResistedCount,
        restDay,
        mood,
        notes,
        isBootstrapRecord,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'check_ins';
  @override
  VerificationContext validateIntegrity(Insertable<DayLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(_weightKgMeta,
          weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta));
    }
    if (data.containsKey('habits_done')) {
      context.handle(
          _habitsDoneMeta,
          habitsDone.isAcceptableOrUnknown(
              data['habits_done']!, _habitsDoneMeta));
    }
    if (data.containsKey('extras')) {
      context.handle(_extrasMeta,
          extras.isAcceptableOrUnknown(data['extras']!, _extrasMeta));
    }
    if (data.containsKey('plan')) {
      context.handle(
          _planMeta, plan.isAcceptableOrUnknown(data['plan']!, _planMeta));
    }
    if (data.containsKey('integrity_score')) {
      context.handle(_scoreMeta,
          score.isAcceptableOrUnknown(data['integrity_score']!, _scoreMeta));
    }
    if (data.containsKey('step_count')) {
      context.handle(_stepCountMeta,
          stepCount.isAcceptableOrUnknown(data['step_count']!, _stepCountMeta));
    }
    if (data.containsKey('water_litres')) {
      context.handle(
          _waterLitresMeta,
          waterLitres.isAcceptableOrUnknown(
              data['water_litres']!, _waterLitresMeta));
    }
    if (data.containsKey('sleep_hours')) {
      context.handle(
          _sleepHoursMeta,
          sleepHours.isAcceptableOrUnknown(
              data['sleep_hours']!, _sleepHoursMeta));
    }
    if (data.containsKey('calories')) {
      context.handle(_caloriesMeta,
          calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta));
    }
    if (data.containsKey('waist_cm')) {
      context.handle(_waistCmMeta,
          waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta));
    }
    if (data.containsKey('cravings_resisted_count')) {
      context.handle(
          _cravingsResistedCountMeta,
          cravingsResistedCount.isAcceptableOrUnknown(
              data['cravings_resisted_count']!, _cravingsResistedCountMeta));
    }
    if (data.containsKey('in_recovery_mode')) {
      context.handle(
          _restDayMeta,
          restDay.isAcceptableOrUnknown(
              data['in_recovery_mode']!, _restDayMeta));
    }
    if (data.containsKey('mood')) {
      context.handle(
          _moodMeta, mood.isAcceptableOrUnknown(data['mood']!, _moodMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('is_bootstrap_record')) {
      context.handle(
          _isBootstrapRecordMeta,
          isBootstrapRecord.isAcceptableOrUnknown(
              data['is_bootstrap_record']!, _isBootstrapRecordMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DayLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      weightKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}weight_kg']),
      habitsDone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}habits_done'])!,
      extras: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}extras'])!,
      plan: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}plan'])!,
      score: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}integrity_score'])!,
      stepCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}step_count'])!,
      waterLitres: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}water_litres'])!,
      sleepHours: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}sleep_hours'])!,
      calories: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}calories']),
      waistCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}waist_cm']),
      cravingsResistedCount: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}cravings_resisted_count'])!,
      restDay: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}in_recovery_mode'])!,
      mood: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}mood'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      isBootstrapRecord: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_bootstrap_record'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CheckInsTable createAlias(String alias) {
    return $CheckInsTable(attachedDatabase, alias);
  }
}

class DayLog extends DataClass implements Insertable<DayLog> {
  final int id;
  final String date;
  final double? weightKg;
  final String habitsDone;
  final String extras;
  final String plan;
  final int score;
  final int stepCount;
  final double waterLitres;
  final double sleepHours;
  final int? calories;
  final double? waistCm;
  final int cravingsResistedCount;
  final bool restDay;
  final int mood;
  final String? notes;
  final bool isBootstrapRecord;
  final int createdAt;
  final int updatedAt;
  const DayLog(
      {required this.id,
      required this.date,
      this.weightKg,
      required this.habitsDone,
      required this.extras,
      required this.plan,
      required this.score,
      required this.stepCount,
      required this.waterLitres,
      required this.sleepHours,
      this.calories,
      this.waistCm,
      required this.cravingsResistedCount,
      required this.restDay,
      required this.mood,
      this.notes,
      required this.isBootstrapRecord,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    map['habits_done'] = Variable<String>(habitsDone);
    map['extras'] = Variable<String>(extras);
    map['plan'] = Variable<String>(plan);
    map['integrity_score'] = Variable<int>(score);
    map['step_count'] = Variable<int>(stepCount);
    map['water_litres'] = Variable<double>(waterLitres);
    map['sleep_hours'] = Variable<double>(sleepHours);
    if (!nullToAbsent || calories != null) {
      map['calories'] = Variable<int>(calories);
    }
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    map['cravings_resisted_count'] = Variable<int>(cravingsResistedCount);
    map['in_recovery_mode'] = Variable<bool>(restDay);
    map['mood'] = Variable<int>(mood);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_bootstrap_record'] = Variable<bool>(isBootstrapRecord);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  CheckInsCompanion toCompanion(bool nullToAbsent) {
    return CheckInsCompanion(
      id: Value(id),
      date: Value(date),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      habitsDone: Value(habitsDone),
      extras: Value(extras),
      plan: Value(plan),
      score: Value(score),
      stepCount: Value(stepCount),
      waterLitres: Value(waterLitres),
      sleepHours: Value(sleepHours),
      calories: calories == null && nullToAbsent
          ? const Value.absent()
          : Value(calories),
      waistCm: waistCm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistCm),
      cravingsResistedCount: Value(cravingsResistedCount),
      restDay: Value(restDay),
      mood: Value(mood),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      isBootstrapRecord: Value(isBootstrapRecord),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DayLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayLog(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      habitsDone: serializer.fromJson<String>(json['habitsDone']),
      extras: serializer.fromJson<String>(json['extras']),
      plan: serializer.fromJson<String>(json['plan']),
      score: serializer.fromJson<int>(json['score']),
      stepCount: serializer.fromJson<int>(json['stepCount']),
      waterLitres: serializer.fromJson<double>(json['waterLitres']),
      sleepHours: serializer.fromJson<double>(json['sleepHours']),
      calories: serializer.fromJson<int?>(json['calories']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      cravingsResistedCount:
          serializer.fromJson<int>(json['cravingsResistedCount']),
      restDay: serializer.fromJson<bool>(json['restDay']),
      mood: serializer.fromJson<int>(json['mood']),
      notes: serializer.fromJson<String?>(json['notes']),
      isBootstrapRecord: serializer.fromJson<bool>(json['isBootstrapRecord']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'weightKg': serializer.toJson<double?>(weightKg),
      'habitsDone': serializer.toJson<String>(habitsDone),
      'extras': serializer.toJson<String>(extras),
      'plan': serializer.toJson<String>(plan),
      'score': serializer.toJson<int>(score),
      'stepCount': serializer.toJson<int>(stepCount),
      'waterLitres': serializer.toJson<double>(waterLitres),
      'sleepHours': serializer.toJson<double>(sleepHours),
      'calories': serializer.toJson<int?>(calories),
      'waistCm': serializer.toJson<double?>(waistCm),
      'cravingsResistedCount': serializer.toJson<int>(cravingsResistedCount),
      'restDay': serializer.toJson<bool>(restDay),
      'mood': serializer.toJson<int>(mood),
      'notes': serializer.toJson<String?>(notes),
      'isBootstrapRecord': serializer.toJson<bool>(isBootstrapRecord),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DayLog copyWith(
          {int? id,
          String? date,
          Value<double?> weightKg = const Value.absent(),
          String? habitsDone,
          String? extras,
          String? plan,
          int? score,
          int? stepCount,
          double? waterLitres,
          double? sleepHours,
          Value<int?> calories = const Value.absent(),
          Value<double?> waistCm = const Value.absent(),
          int? cravingsResistedCount,
          bool? restDay,
          int? mood,
          Value<String?> notes = const Value.absent(),
          bool? isBootstrapRecord,
          int? createdAt,
          int? updatedAt}) =>
      DayLog(
        id: id ?? this.id,
        date: date ?? this.date,
        weightKg: weightKg.present ? weightKg.value : this.weightKg,
        habitsDone: habitsDone ?? this.habitsDone,
        extras: extras ?? this.extras,
        plan: plan ?? this.plan,
        score: score ?? this.score,
        stepCount: stepCount ?? this.stepCount,
        waterLitres: waterLitres ?? this.waterLitres,
        sleepHours: sleepHours ?? this.sleepHours,
        calories: calories.present ? calories.value : this.calories,
        waistCm: waistCm.present ? waistCm.value : this.waistCm,
        cravingsResistedCount:
            cravingsResistedCount ?? this.cravingsResistedCount,
        restDay: restDay ?? this.restDay,
        mood: mood ?? this.mood,
        notes: notes.present ? notes.value : this.notes,
        isBootstrapRecord: isBootstrapRecord ?? this.isBootstrapRecord,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  DayLog copyWithCompanion(CheckInsCompanion data) {
    return DayLog(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      habitsDone:
          data.habitsDone.present ? data.habitsDone.value : this.habitsDone,
      extras: data.extras.present ? data.extras.value : this.extras,
      plan: data.plan.present ? data.plan.value : this.plan,
      score: data.score.present ? data.score.value : this.score,
      stepCount: data.stepCount.present ? data.stepCount.value : this.stepCount,
      waterLitres:
          data.waterLitres.present ? data.waterLitres.value : this.waterLitres,
      sleepHours:
          data.sleepHours.present ? data.sleepHours.value : this.sleepHours,
      calories: data.calories.present ? data.calories.value : this.calories,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      cravingsResistedCount: data.cravingsResistedCount.present
          ? data.cravingsResistedCount.value
          : this.cravingsResistedCount,
      restDay: data.restDay.present ? data.restDay.value : this.restDay,
      mood: data.mood.present ? data.mood.value : this.mood,
      notes: data.notes.present ? data.notes.value : this.notes,
      isBootstrapRecord: data.isBootstrapRecord.present
          ? data.isBootstrapRecord.value
          : this.isBootstrapRecord,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayLog(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('weightKg: $weightKg, ')
          ..write('habitsDone: $habitsDone, ')
          ..write('extras: $extras, ')
          ..write('plan: $plan, ')
          ..write('score: $score, ')
          ..write('stepCount: $stepCount, ')
          ..write('waterLitres: $waterLitres, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('calories: $calories, ')
          ..write('waistCm: $waistCm, ')
          ..write('cravingsResistedCount: $cravingsResistedCount, ')
          ..write('restDay: $restDay, ')
          ..write('mood: $mood, ')
          ..write('notes: $notes, ')
          ..write('isBootstrapRecord: $isBootstrapRecord, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      date,
      weightKg,
      habitsDone,
      extras,
      plan,
      score,
      stepCount,
      waterLitres,
      sleepHours,
      calories,
      waistCm,
      cravingsResistedCount,
      restDay,
      mood,
      notes,
      isBootstrapRecord,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayLog &&
          other.id == this.id &&
          other.date == this.date &&
          other.weightKg == this.weightKg &&
          other.habitsDone == this.habitsDone &&
          other.extras == this.extras &&
          other.plan == this.plan &&
          other.score == this.score &&
          other.stepCount == this.stepCount &&
          other.waterLitres == this.waterLitres &&
          other.sleepHours == this.sleepHours &&
          other.calories == this.calories &&
          other.waistCm == this.waistCm &&
          other.cravingsResistedCount == this.cravingsResistedCount &&
          other.restDay == this.restDay &&
          other.mood == this.mood &&
          other.notes == this.notes &&
          other.isBootstrapRecord == this.isBootstrapRecord &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CheckInsCompanion extends UpdateCompanion<DayLog> {
  final Value<int> id;
  final Value<String> date;
  final Value<double?> weightKg;
  final Value<String> habitsDone;
  final Value<String> extras;
  final Value<String> plan;
  final Value<int> score;
  final Value<int> stepCount;
  final Value<double> waterLitres;
  final Value<double> sleepHours;
  final Value<int?> calories;
  final Value<double?> waistCm;
  final Value<int> cravingsResistedCount;
  final Value<bool> restDay;
  final Value<int> mood;
  final Value<String?> notes;
  final Value<bool> isBootstrapRecord;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const CheckInsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.habitsDone = const Value.absent(),
    this.extras = const Value.absent(),
    this.plan = const Value.absent(),
    this.score = const Value.absent(),
    this.stepCount = const Value.absent(),
    this.waterLitres = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.calories = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.cravingsResistedCount = const Value.absent(),
    this.restDay = const Value.absent(),
    this.mood = const Value.absent(),
    this.notes = const Value.absent(),
    this.isBootstrapRecord = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CheckInsCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    this.weightKg = const Value.absent(),
    this.habitsDone = const Value.absent(),
    this.extras = const Value.absent(),
    this.plan = const Value.absent(),
    this.score = const Value.absent(),
    this.stepCount = const Value.absent(),
    this.waterLitres = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.calories = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.cravingsResistedCount = const Value.absent(),
    this.restDay = const Value.absent(),
    this.mood = const Value.absent(),
    this.notes = const Value.absent(),
    this.isBootstrapRecord = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  })  : date = Value(date),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<DayLog> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<double>? weightKg,
    Expression<String>? habitsDone,
    Expression<String>? extras,
    Expression<String>? plan,
    Expression<int>? score,
    Expression<int>? stepCount,
    Expression<double>? waterLitres,
    Expression<double>? sleepHours,
    Expression<int>? calories,
    Expression<double>? waistCm,
    Expression<int>? cravingsResistedCount,
    Expression<bool>? restDay,
    Expression<int>? mood,
    Expression<String>? notes,
    Expression<bool>? isBootstrapRecord,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (weightKg != null) 'weight_kg': weightKg,
      if (habitsDone != null) 'habits_done': habitsDone,
      if (extras != null) 'extras': extras,
      if (plan != null) 'plan': plan,
      if (score != null) 'integrity_score': score,
      if (stepCount != null) 'step_count': stepCount,
      if (waterLitres != null) 'water_litres': waterLitres,
      if (sleepHours != null) 'sleep_hours': sleepHours,
      if (calories != null) 'calories': calories,
      if (waistCm != null) 'waist_cm': waistCm,
      if (cravingsResistedCount != null)
        'cravings_resisted_count': cravingsResistedCount,
      if (restDay != null) 'in_recovery_mode': restDay,
      if (mood != null) 'mood': mood,
      if (notes != null) 'notes': notes,
      if (isBootstrapRecord != null) 'is_bootstrap_record': isBootstrapRecord,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CheckInsCompanion copyWith(
      {Value<int>? id,
      Value<String>? date,
      Value<double?>? weightKg,
      Value<String>? habitsDone,
      Value<String>? extras,
      Value<String>? plan,
      Value<int>? score,
      Value<int>? stepCount,
      Value<double>? waterLitres,
      Value<double>? sleepHours,
      Value<int?>? calories,
      Value<double?>? waistCm,
      Value<int>? cravingsResistedCount,
      Value<bool>? restDay,
      Value<int>? mood,
      Value<String?>? notes,
      Value<bool>? isBootstrapRecord,
      Value<int>? createdAt,
      Value<int>? updatedAt}) {
    return CheckInsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      weightKg: weightKg ?? this.weightKg,
      habitsDone: habitsDone ?? this.habitsDone,
      extras: extras ?? this.extras,
      plan: plan ?? this.plan,
      score: score ?? this.score,
      stepCount: stepCount ?? this.stepCount,
      waterLitres: waterLitres ?? this.waterLitres,
      sleepHours: sleepHours ?? this.sleepHours,
      calories: calories ?? this.calories,
      waistCm: waistCm ?? this.waistCm,
      cravingsResistedCount:
          cravingsResistedCount ?? this.cravingsResistedCount,
      restDay: restDay ?? this.restDay,
      mood: mood ?? this.mood,
      notes: notes ?? this.notes,
      isBootstrapRecord: isBootstrapRecord ?? this.isBootstrapRecord,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (habitsDone.present) {
      map['habits_done'] = Variable<String>(habitsDone.value);
    }
    if (extras.present) {
      map['extras'] = Variable<String>(extras.value);
    }
    if (plan.present) {
      map['plan'] = Variable<String>(plan.value);
    }
    if (score.present) {
      map['integrity_score'] = Variable<int>(score.value);
    }
    if (stepCount.present) {
      map['step_count'] = Variable<int>(stepCount.value);
    }
    if (waterLitres.present) {
      map['water_litres'] = Variable<double>(waterLitres.value);
    }
    if (sleepHours.present) {
      map['sleep_hours'] = Variable<double>(sleepHours.value);
    }
    if (calories.present) {
      map['calories'] = Variable<int>(calories.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (cravingsResistedCount.present) {
      map['cravings_resisted_count'] =
          Variable<int>(cravingsResistedCount.value);
    }
    if (restDay.present) {
      map['in_recovery_mode'] = Variable<bool>(restDay.value);
    }
    if (mood.present) {
      map['mood'] = Variable<int>(mood.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isBootstrapRecord.present) {
      map['is_bootstrap_record'] = Variable<bool>(isBootstrapRecord.value);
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
    return (StringBuffer('CheckInsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('weightKg: $weightKg, ')
          ..write('habitsDone: $habitsDone, ')
          ..write('extras: $extras, ')
          ..write('plan: $plan, ')
          ..write('score: $score, ')
          ..write('stepCount: $stepCount, ')
          ..write('waterLitres: $waterLitres, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('calories: $calories, ')
          ..write('waistCm: $waistCm, ')
          ..write('cravingsResistedCount: $cravingsResistedCount, ')
          ..write('restDay: $restDay, ')
          ..write('mood: $mood, ')
          ..write('notes: $notes, ')
          ..write('isBootstrapRecord: $isBootstrapRecord, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SettingsTableTable extends SettingsTable
    with TableInfo<$SettingsTableTable, SettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings_table';
  @override
  VerificationContext validateIntegrity(Insertable<SettingsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsTableData(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SettingsTableTable createAlias(String alias) {
    return $SettingsTableTable(attachedDatabase, alias);
  }
}

class SettingsTableData extends DataClass
    implements Insertable<SettingsTableData> {
  final String key;
  final String value;
  const SettingsTableData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsTableCompanion toCompanion(bool nullToAbsent) {
    return SettingsTableCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory SettingsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsTableData(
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

  SettingsTableData copyWith({String? key, String? value}) => SettingsTableData(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  SettingsTableData copyWithCompanion(SettingsTableCompanion data) {
    return SettingsTableData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTableData(')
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
      (other is SettingsTableData &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsTableCompanion extends UpdateCompanion<SettingsTableData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsTableCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<SettingsTableData> custom({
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

  SettingsTableCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SettingsTableCompanion(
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
    return (StringBuffer('SettingsTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
      'started_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _secondsMeta =
      const VerificationMeta('seconds');
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
      'seconds', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _metresMeta = const VerificationMeta('metres');
  @override
  late final GeneratedColumn<double> metres = GeneratedColumn<double>(
      'metres', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
      'kcal', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
      'data', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  @override
  List<GeneratedColumn> get $columns =>
      [startedAt, kind, date, seconds, metres, kcal, data];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(Insertable<Session> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(_secondsMeta,
          seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta));
    }
    if (data.containsKey('metres')) {
      context.handle(_metresMeta,
          metres.isAcceptableOrUnknown(data['metres']!, _metresMeta));
    }
    if (data.containsKey('kcal')) {
      context.handle(
          _kcalMeta, kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta));
    }
    if (data.containsKey('data')) {
      context.handle(
          _dataMeta, this.data.isAcceptableOrUnknown(data['data']!, _dataMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {startedAt};
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}started_at'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      seconds: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seconds'])!,
      metres: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}metres'])!,
      kcal: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}kcal'])!,
      data: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}data'])!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class Session extends DataClass implements Insertable<Session> {
  final int startedAt;
  final String kind;
  final String date;
  final int seconds;
  final double metres;
  final int kcal;
  final String data;
  const Session(
      {required this.startedAt,
      required this.kind,
      required this.date,
      required this.seconds,
      required this.metres,
      required this.kcal,
      required this.data});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['started_at'] = Variable<int>(startedAt);
    map['kind'] = Variable<String>(kind);
    map['date'] = Variable<String>(date);
    map['seconds'] = Variable<int>(seconds);
    map['metres'] = Variable<double>(metres);
    map['kcal'] = Variable<int>(kcal);
    map['data'] = Variable<String>(data);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      startedAt: Value(startedAt),
      kind: Value(kind),
      date: Value(date),
      seconds: Value(seconds),
      metres: Value(metres),
      kcal: Value(kcal),
      data: Value(data),
    );
  }

  factory Session.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Session(
      startedAt: serializer.fromJson<int>(json['startedAt']),
      kind: serializer.fromJson<String>(json['kind']),
      date: serializer.fromJson<String>(json['date']),
      seconds: serializer.fromJson<int>(json['seconds']),
      metres: serializer.fromJson<double>(json['metres']),
      kcal: serializer.fromJson<int>(json['kcal']),
      data: serializer.fromJson<String>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'startedAt': serializer.toJson<int>(startedAt),
      'kind': serializer.toJson<String>(kind),
      'date': serializer.toJson<String>(date),
      'seconds': serializer.toJson<int>(seconds),
      'metres': serializer.toJson<double>(metres),
      'kcal': serializer.toJson<int>(kcal),
      'data': serializer.toJson<String>(data),
    };
  }

  Session copyWith(
          {int? startedAt,
          String? kind,
          String? date,
          int? seconds,
          double? metres,
          int? kcal,
          String? data}) =>
      Session(
        startedAt: startedAt ?? this.startedAt,
        kind: kind ?? this.kind,
        date: date ?? this.date,
        seconds: seconds ?? this.seconds,
        metres: metres ?? this.metres,
        kcal: kcal ?? this.kcal,
        data: data ?? this.data,
      );
  Session copyWithCompanion(SessionsCompanion data) {
    return Session(
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      kind: data.kind.present ? data.kind.value : this.kind,
      date: data.date.present ? data.date.value : this.date,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      metres: data.metres.present ? data.metres.value : this.metres,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Session(')
          ..write('startedAt: $startedAt, ')
          ..write('kind: $kind, ')
          ..write('date: $date, ')
          ..write('seconds: $seconds, ')
          ..write('metres: $metres, ')
          ..write('kcal: $kcal, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(startedAt, kind, date, seconds, metres, kcal, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Session &&
          other.startedAt == this.startedAt &&
          other.kind == this.kind &&
          other.date == this.date &&
          other.seconds == this.seconds &&
          other.metres == this.metres &&
          other.kcal == this.kcal &&
          other.data == this.data);
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<int> startedAt;
  final Value<String> kind;
  final Value<String> date;
  final Value<int> seconds;
  final Value<double> metres;
  final Value<int> kcal;
  final Value<String> data;
  const SessionsCompanion({
    this.startedAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.date = const Value.absent(),
    this.seconds = const Value.absent(),
    this.metres = const Value.absent(),
    this.kcal = const Value.absent(),
    this.data = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.startedAt = const Value.absent(),
    required String kind,
    required String date,
    this.seconds = const Value.absent(),
    this.metres = const Value.absent(),
    this.kcal = const Value.absent(),
    this.data = const Value.absent(),
  })  : kind = Value(kind),
        date = Value(date);
  static Insertable<Session> custom({
    Expression<int>? startedAt,
    Expression<String>? kind,
    Expression<String>? date,
    Expression<int>? seconds,
    Expression<double>? metres,
    Expression<int>? kcal,
    Expression<String>? data,
  }) {
    return RawValuesInsertable({
      if (startedAt != null) 'started_at': startedAt,
      if (kind != null) 'kind': kind,
      if (date != null) 'date': date,
      if (seconds != null) 'seconds': seconds,
      if (metres != null) 'metres': metres,
      if (kcal != null) 'kcal': kcal,
      if (data != null) 'data': data,
    });
  }

  SessionsCompanion copyWith(
      {Value<int>? startedAt,
      Value<String>? kind,
      Value<String>? date,
      Value<int>? seconds,
      Value<double>? metres,
      Value<int>? kcal,
      Value<String>? data}) {
    return SessionsCompanion(
      startedAt: startedAt ?? this.startedAt,
      kind: kind ?? this.kind,
      date: date ?? this.date,
      seconds: seconds ?? this.seconds,
      metres: metres ?? this.metres,
      kcal: kcal ?? this.kcal,
      data: data ?? this.data,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (metres.present) {
      map['metres'] = Variable<double>(metres.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('startedAt: $startedAt, ')
          ..write('kind: $kind, ')
          ..write('date: $date, ')
          ..write('seconds: $seconds, ')
          ..write('metres: $metres, ')
          ..write('kcal: $kcal, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }
}

class $RoutesTable extends Routes with TableInfo<$RoutesTable, RouteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
      'started_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<String> points = GeneratedColumn<String>(
      'points', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [startedAt, points];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routes';
  @override
  VerificationContext validateIntegrity(Insertable<RouteRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    }
    if (data.containsKey('points')) {
      context.handle(_pointsMeta,
          points.isAcceptableOrUnknown(data['points']!, _pointsMeta));
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {startedAt};
  @override
  RouteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RouteRow(
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}started_at'])!,
      points: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}points'])!,
    );
  }

  @override
  $RoutesTable createAlias(String alias) {
    return $RoutesTable(attachedDatabase, alias);
  }
}

class RouteRow extends DataClass implements Insertable<RouteRow> {
  final int startedAt;
  final String points;
  const RouteRow({required this.startedAt, required this.points});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['started_at'] = Variable<int>(startedAt);
    map['points'] = Variable<String>(points);
    return map;
  }

  RoutesCompanion toCompanion(bool nullToAbsent) {
    return RoutesCompanion(
      startedAt: Value(startedAt),
      points: Value(points),
    );
  }

  factory RouteRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RouteRow(
      startedAt: serializer.fromJson<int>(json['startedAt']),
      points: serializer.fromJson<String>(json['points']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'startedAt': serializer.toJson<int>(startedAt),
      'points': serializer.toJson<String>(points),
    };
  }

  RouteRow copyWith({int? startedAt, String? points}) => RouteRow(
        startedAt: startedAt ?? this.startedAt,
        points: points ?? this.points,
      );
  RouteRow copyWithCompanion(RoutesCompanion data) {
    return RouteRow(
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      points: data.points.present ? data.points.value : this.points,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RouteRow(')
          ..write('startedAt: $startedAt, ')
          ..write('points: $points')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(startedAt, points);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RouteRow &&
          other.startedAt == this.startedAt &&
          other.points == this.points);
}

class RoutesCompanion extends UpdateCompanion<RouteRow> {
  final Value<int> startedAt;
  final Value<String> points;
  const RoutesCompanion({
    this.startedAt = const Value.absent(),
    this.points = const Value.absent(),
  });
  RoutesCompanion.insert({
    this.startedAt = const Value.absent(),
    required String points,
  }) : points = Value(points);
  static Insertable<RouteRow> custom({
    Expression<int>? startedAt,
    Expression<String>? points,
  }) {
    return RawValuesInsertable({
      if (startedAt != null) 'started_at': startedAt,
      if (points != null) 'points': points,
    });
  }

  RoutesCompanion copyWith({Value<int>? startedAt, Value<String>? points}) {
    return RoutesCompanion(
      startedAt: startedAt ?? this.startedAt,
      points: points ?? this.points,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (points.present) {
      map['points'] = Variable<String>(points.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutesCompanion(')
          ..write('startedAt: $startedAt, ')
          ..write('points: $points')
          ..write(')'))
        .toString();
  }
}

class $PlaysTable extends Plays with TableInfo<$PlaysTable, Play> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
      'at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
      'artist', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _secondsMeta =
      const VerificationMeta('seconds');
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
      'seconds', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [at, title, artist, seconds];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plays';
  @override
  VerificationContext validateIntegrity(Insertable<Play> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(_artistMeta,
          artist.isAcceptableOrUnknown(data['artist']!, _artistMeta));
    }
    if (data.containsKey('seconds')) {
      context.handle(_secondsMeta,
          seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {at, title};
  @override
  Play map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Play(
      at: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}at'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      artist: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}artist'])!,
      seconds: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seconds'])!,
    );
  }

  @override
  $PlaysTable createAlias(String alias) {
    return $PlaysTable(attachedDatabase, alias);
  }
}

class Play extends DataClass implements Insertable<Play> {
  final int at;
  final String title;
  final String artist;
  final int seconds;
  const Play(
      {required this.at,
      required this.title,
      required this.artist,
      required this.seconds});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['at'] = Variable<int>(at);
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    map['seconds'] = Variable<int>(seconds);
    return map;
  }

  PlaysCompanion toCompanion(bool nullToAbsent) {
    return PlaysCompanion(
      at: Value(at),
      title: Value(title),
      artist: Value(artist),
      seconds: Value(seconds),
    );
  }

  factory Play.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Play(
      at: serializer.fromJson<int>(json['at']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      seconds: serializer.fromJson<int>(json['seconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'at': serializer.toJson<int>(at),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'seconds': serializer.toJson<int>(seconds),
    };
  }

  Play copyWith({int? at, String? title, String? artist, int? seconds}) => Play(
        at: at ?? this.at,
        title: title ?? this.title,
        artist: artist ?? this.artist,
        seconds: seconds ?? this.seconds,
      );
  Play copyWithCompanion(PlaysCompanion data) {
    return Play(
      at: data.at.present ? data.at.value : this.at,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Play(')
          ..write('at: $at, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('seconds: $seconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(at, title, artist, seconds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Play &&
          other.at == this.at &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.seconds == this.seconds);
}

class PlaysCompanion extends UpdateCompanion<Play> {
  final Value<int> at;
  final Value<String> title;
  final Value<String> artist;
  final Value<int> seconds;
  final Value<int> rowid;
  const PlaysCompanion({
    this.at = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaysCompanion.insert({
    required int at,
    required String title,
    this.artist = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : at = Value(at),
        title = Value(title);
  static Insertable<Play> custom({
    Expression<int>? at,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<int>? seconds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (at != null) 'at': at,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (seconds != null) 'seconds': seconds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaysCompanion copyWith(
      {Value<int>? at,
      Value<String>? title,
      Value<String>? artist,
      Value<int>? seconds,
      Value<int>? rowid}) {
    return PlaysCompanion(
      at: at ?? this.at,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      seconds: seconds ?? this.seconds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaysCompanion(')
          ..write('at: $at, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('seconds: $seconds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CheckInsTable checkIns = $CheckInsTable(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $RoutesTable routes = $RoutesTable(this);
  late final $PlaysTable plays = $PlaysTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [checkIns, settingsTable, sessions, routes, plays];
}

typedef $$CheckInsTableCreateCompanionBuilder = CheckInsCompanion Function({
  Value<int> id,
  required String date,
  Value<double?> weightKg,
  Value<String> habitsDone,
  Value<String> extras,
  Value<String> plan,
  Value<int> score,
  Value<int> stepCount,
  Value<double> waterLitres,
  Value<double> sleepHours,
  Value<int?> calories,
  Value<double?> waistCm,
  Value<int> cravingsResistedCount,
  Value<bool> restDay,
  Value<int> mood,
  Value<String?> notes,
  Value<bool> isBootstrapRecord,
  required int createdAt,
  required int updatedAt,
});
typedef $$CheckInsTableUpdateCompanionBuilder = CheckInsCompanion Function({
  Value<int> id,
  Value<String> date,
  Value<double?> weightKg,
  Value<String> habitsDone,
  Value<String> extras,
  Value<String> plan,
  Value<int> score,
  Value<int> stepCount,
  Value<double> waterLitres,
  Value<double> sleepHours,
  Value<int?> calories,
  Value<double?> waistCm,
  Value<int> cravingsResistedCount,
  Value<bool> restDay,
  Value<int> mood,
  Value<String?> notes,
  Value<bool> isBootstrapRecord,
  Value<int> createdAt,
  Value<int> updatedAt,
});

class $$CheckInsTableFilterComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get habitsDone => $composableBuilder(
      column: $table.habitsDone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get extras => $composableBuilder(
      column: $table.extras, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get plan => $composableBuilder(
      column: $table.plan, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stepCount => $composableBuilder(
      column: $table.stepCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get waterLitres => $composableBuilder(
      column: $table.waterLitres, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get calories => $composableBuilder(
      column: $table.calories, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get waistCm => $composableBuilder(
      column: $table.waistCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cravingsResistedCount => $composableBuilder(
      column: $table.cravingsResistedCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get restDay => $composableBuilder(
      column: $table.restDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get mood => $composableBuilder(
      column: $table.mood, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isBootstrapRecord => $composableBuilder(
      column: $table.isBootstrapRecord,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$CheckInsTableOrderingComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get habitsDone => $composableBuilder(
      column: $table.habitsDone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get extras => $composableBuilder(
      column: $table.extras, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get plan => $composableBuilder(
      column: $table.plan, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stepCount => $composableBuilder(
      column: $table.stepCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get waterLitres => $composableBuilder(
      column: $table.waterLitres, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get calories => $composableBuilder(
      column: $table.calories, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get waistCm => $composableBuilder(
      column: $table.waistCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cravingsResistedCount => $composableBuilder(
      column: $table.cravingsResistedCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get restDay => $composableBuilder(
      column: $table.restDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get mood => $composableBuilder(
      column: $table.mood, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isBootstrapRecord => $composableBuilder(
      column: $table.isBootstrapRecord,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$CheckInsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<String> get habitsDone => $composableBuilder(
      column: $table.habitsDone, builder: (column) => column);

  GeneratedColumn<String> get extras =>
      $composableBuilder(column: $table.extras, builder: (column) => column);

  GeneratedColumn<String> get plan =>
      $composableBuilder(column: $table.plan, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get stepCount =>
      $composableBuilder(column: $table.stepCount, builder: (column) => column);

  GeneratedColumn<double> get waterLitres => $composableBuilder(
      column: $table.waterLitres, builder: (column) => column);

  GeneratedColumn<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => column);

  GeneratedColumn<int> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<int> get cravingsResistedCount => $composableBuilder(
      column: $table.cravingsResistedCount, builder: (column) => column);

  GeneratedColumn<bool> get restDay =>
      $composableBuilder(column: $table.restDay, builder: (column) => column);

  GeneratedColumn<int> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isBootstrapRecord => $composableBuilder(
      column: $table.isBootstrapRecord, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CheckInsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CheckInsTable,
    DayLog,
    $$CheckInsTableFilterComposer,
    $$CheckInsTableOrderingComposer,
    $$CheckInsTableAnnotationComposer,
    $$CheckInsTableCreateCompanionBuilder,
    $$CheckInsTableUpdateCompanionBuilder,
    (DayLog, BaseReferences<_$AppDatabase, $CheckInsTable, DayLog>),
    DayLog,
    PrefetchHooks Function()> {
  $$CheckInsTableTableManager(_$AppDatabase db, $CheckInsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CheckInsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CheckInsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CheckInsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<double?> weightKg = const Value.absent(),
            Value<String> habitsDone = const Value.absent(),
            Value<String> extras = const Value.absent(),
            Value<String> plan = const Value.absent(),
            Value<int> score = const Value.absent(),
            Value<int> stepCount = const Value.absent(),
            Value<double> waterLitres = const Value.absent(),
            Value<double> sleepHours = const Value.absent(),
            Value<int?> calories = const Value.absent(),
            Value<double?> waistCm = const Value.absent(),
            Value<int> cravingsResistedCount = const Value.absent(),
            Value<bool> restDay = const Value.absent(),
            Value<int> mood = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isBootstrapRecord = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
          }) =>
              CheckInsCompanion(
            id: id,
            date: date,
            weightKg: weightKg,
            habitsDone: habitsDone,
            extras: extras,
            plan: plan,
            score: score,
            stepCount: stepCount,
            waterLitres: waterLitres,
            sleepHours: sleepHours,
            calories: calories,
            waistCm: waistCm,
            cravingsResistedCount: cravingsResistedCount,
            restDay: restDay,
            mood: mood,
            notes: notes,
            isBootstrapRecord: isBootstrapRecord,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String date,
            Value<double?> weightKg = const Value.absent(),
            Value<String> habitsDone = const Value.absent(),
            Value<String> extras = const Value.absent(),
            Value<String> plan = const Value.absent(),
            Value<int> score = const Value.absent(),
            Value<int> stepCount = const Value.absent(),
            Value<double> waterLitres = const Value.absent(),
            Value<double> sleepHours = const Value.absent(),
            Value<int?> calories = const Value.absent(),
            Value<double?> waistCm = const Value.absent(),
            Value<int> cravingsResistedCount = const Value.absent(),
            Value<bool> restDay = const Value.absent(),
            Value<int> mood = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isBootstrapRecord = const Value.absent(),
            required int createdAt,
            required int updatedAt,
          }) =>
              CheckInsCompanion.insert(
            id: id,
            date: date,
            weightKg: weightKg,
            habitsDone: habitsDone,
            extras: extras,
            plan: plan,
            score: score,
            stepCount: stepCount,
            waterLitres: waterLitres,
            sleepHours: sleepHours,
            calories: calories,
            waistCm: waistCm,
            cravingsResistedCount: cravingsResistedCount,
            restDay: restDay,
            mood: mood,
            notes: notes,
            isBootstrapRecord: isBootstrapRecord,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CheckInsTable, DayLog>(table),
                    BaseReferences<_$AppDatabase, $CheckInsTable, DayLog>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CheckInsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CheckInsTable,
    DayLog,
    $$CheckInsTableFilterComposer,
    $$CheckInsTableOrderingComposer,
    $$CheckInsTableAnnotationComposer,
    $$CheckInsTableCreateCompanionBuilder,
    $$CheckInsTableUpdateCompanionBuilder,
    (DayLog, BaseReferences<_$AppDatabase, $CheckInsTable, DayLog>),
    DayLog,
    PrefetchHooks Function()>;
typedef $$SettingsTableTableCreateCompanionBuilder = SettingsTableCompanion
    Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableTableUpdateCompanionBuilder = SettingsTableCompanion
    Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableAnnotationComposer({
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

class $$SettingsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SettingsTableTable,
    SettingsTableData,
    $$SettingsTableTableFilterComposer,
    $$SettingsTableTableOrderingComposer,
    $$SettingsTableTableAnnotationComposer,
    $$SettingsTableTableCreateCompanionBuilder,
    $$SettingsTableTableUpdateCompanionBuilder,
    (
      SettingsTableData,
      BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsTableData>
    ),
    SettingsTableData,
    PrefetchHooks Function()> {
  $$SettingsTableTableTableManager(_$AppDatabase db, $SettingsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsTableCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsTableCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SettingsTableTable, SettingsTableData>(table),
                    BaseReferences<_$AppDatabase, $SettingsTableTable,
                        SettingsTableData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SettingsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SettingsTableTable,
    SettingsTableData,
    $$SettingsTableTableFilterComposer,
    $$SettingsTableTableOrderingComposer,
    $$SettingsTableTableAnnotationComposer,
    $$SettingsTableTableCreateCompanionBuilder,
    $$SettingsTableTableUpdateCompanionBuilder,
    (
      SettingsTableData,
      BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsTableData>
    ),
    SettingsTableData,
    PrefetchHooks Function()>;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  Value<int> startedAt,
  required String kind,
  required String date,
  Value<int> seconds,
  Value<double> metres,
  Value<int> kcal,
  Value<String> data,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<int> startedAt,
  Value<String> kind,
  Value<String> date,
  Value<int> seconds,
  Value<double> metres,
  Value<int> kcal,
  Value<String> data,
});

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get seconds => $composableBuilder(
      column: $table.seconds, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get metres => $composableBuilder(
      column: $table.metres, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get kcal => $composableBuilder(
      column: $table.kcal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get data => $composableBuilder(
      column: $table.data, builder: (column) => ColumnFilters(column));
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get seconds => $composableBuilder(
      column: $table.seconds, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get metres => $composableBuilder(
      column: $table.metres, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get kcal => $composableBuilder(
      column: $table.kcal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get data => $composableBuilder(
      column: $table.data, builder: (column) => ColumnOrderings(column));
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<double> get metres =>
      $composableBuilder(column: $table.metres, builder: (column) => column);

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);
}

class $$SessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SessionsTable,
    Session,
    $$SessionsTableFilterComposer,
    $$SessionsTableOrderingComposer,
    $$SessionsTableAnnotationComposer,
    $$SessionsTableCreateCompanionBuilder,
    $$SessionsTableUpdateCompanionBuilder,
    (Session, BaseReferences<_$AppDatabase, $SessionsTable, Session>),
    Session,
    PrefetchHooks Function()> {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> startedAt = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<int> seconds = const Value.absent(),
            Value<double> metres = const Value.absent(),
            Value<int> kcal = const Value.absent(),
            Value<String> data = const Value.absent(),
          }) =>
              SessionsCompanion(
            startedAt: startedAt,
            kind: kind,
            date: date,
            seconds: seconds,
            metres: metres,
            kcal: kcal,
            data: data,
          ),
          createCompanionCallback: ({
            Value<int> startedAt = const Value.absent(),
            required String kind,
            required String date,
            Value<int> seconds = const Value.absent(),
            Value<double> metres = const Value.absent(),
            Value<int> kcal = const Value.absent(),
            Value<String> data = const Value.absent(),
          }) =>
              SessionsCompanion.insert(
            startedAt: startedAt,
            kind: kind,
            date: date,
            seconds: seconds,
            metres: metres,
            kcal: kcal,
            data: data,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SessionsTable, Session>(table),
                    BaseReferences<_$AppDatabase, $SessionsTable, Session>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SessionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SessionsTable,
    Session,
    $$SessionsTableFilterComposer,
    $$SessionsTableOrderingComposer,
    $$SessionsTableAnnotationComposer,
    $$SessionsTableCreateCompanionBuilder,
    $$SessionsTableUpdateCompanionBuilder,
    (Session, BaseReferences<_$AppDatabase, $SessionsTable, Session>),
    Session,
    PrefetchHooks Function()>;
typedef $$RoutesTableCreateCompanionBuilder = RoutesCompanion Function({
  Value<int> startedAt,
  required String points,
});
typedef $$RoutesTableUpdateCompanionBuilder = RoutesCompanion Function({
  Value<int> startedAt,
  Value<String> points,
});

class $$RoutesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutesTable> {
  $$RoutesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnFilters(column));
}

class $$RoutesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutesTable> {
  $$RoutesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnOrderings(column));
}

class $$RoutesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutesTable> {
  $$RoutesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);
}

class $$RoutesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RoutesTable,
    RouteRow,
    $$RoutesTableFilterComposer,
    $$RoutesTableOrderingComposer,
    $$RoutesTableAnnotationComposer,
    $$RoutesTableCreateCompanionBuilder,
    $$RoutesTableUpdateCompanionBuilder,
    (RouteRow, BaseReferences<_$AppDatabase, $RoutesTable, RouteRow>),
    RouteRow,
    PrefetchHooks Function()> {
  $$RoutesTableTableManager(_$AppDatabase db, $RoutesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> startedAt = const Value.absent(),
            Value<String> points = const Value.absent(),
          }) =>
              RoutesCompanion(
            startedAt: startedAt,
            points: points,
          ),
          createCompanionCallback: ({
            Value<int> startedAt = const Value.absent(),
            required String points,
          }) =>
              RoutesCompanion.insert(
            startedAt: startedAt,
            points: points,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$RoutesTable, RouteRow>(table),
                    BaseReferences<_$AppDatabase, $RoutesTable, RouteRow>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RoutesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RoutesTable,
    RouteRow,
    $$RoutesTableFilterComposer,
    $$RoutesTableOrderingComposer,
    $$RoutesTableAnnotationComposer,
    $$RoutesTableCreateCompanionBuilder,
    $$RoutesTableUpdateCompanionBuilder,
    (RouteRow, BaseReferences<_$AppDatabase, $RoutesTable, RouteRow>),
    RouteRow,
    PrefetchHooks Function()>;
typedef $$PlaysTableCreateCompanionBuilder = PlaysCompanion Function({
  required int at,
  required String title,
  Value<String> artist,
  Value<int> seconds,
  Value<int> rowid,
});
typedef $$PlaysTableUpdateCompanionBuilder = PlaysCompanion Function({
  Value<int> at,
  Value<String> title,
  Value<String> artist,
  Value<int> seconds,
  Value<int> rowid,
});

class $$PlaysTableFilterComposer extends Composer<_$AppDatabase, $PlaysTable> {
  $$PlaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get at => $composableBuilder(
      column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get artist => $composableBuilder(
      column: $table.artist, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get seconds => $composableBuilder(
      column: $table.seconds, builder: (column) => ColumnFilters(column));
}

class $$PlaysTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaysTable> {
  $$PlaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get at => $composableBuilder(
      column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get artist => $composableBuilder(
      column: $table.artist, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get seconds => $composableBuilder(
      column: $table.seconds, builder: (column) => ColumnOrderings(column));
}

class $$PlaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaysTable> {
  $$PlaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);
}

class $$PlaysTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PlaysTable,
    Play,
    $$PlaysTableFilterComposer,
    $$PlaysTableOrderingComposer,
    $$PlaysTableAnnotationComposer,
    $$PlaysTableCreateCompanionBuilder,
    $$PlaysTableUpdateCompanionBuilder,
    (Play, BaseReferences<_$AppDatabase, $PlaysTable, Play>),
    Play,
    PrefetchHooks Function()> {
  $$PlaysTableTableManager(_$AppDatabase db, $PlaysTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> at = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> artist = const Value.absent(),
            Value<int> seconds = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PlaysCompanion(
            at: at,
            title: title,
            artist: artist,
            seconds: seconds,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int at,
            required String title,
            Value<String> artist = const Value.absent(),
            Value<int> seconds = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PlaysCompanion.insert(
            at: at,
            title: title,
            artist: artist,
            seconds: seconds,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PlaysTable, Play>(table),
                    BaseReferences<_$AppDatabase, $PlaysTable, Play>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PlaysTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PlaysTable,
    Play,
    $$PlaysTableFilterComposer,
    $$PlaysTableOrderingComposer,
    $$PlaysTableAnnotationComposer,
    $$PlaysTableCreateCompanionBuilder,
    $$PlaysTableUpdateCompanionBuilder,
    (Play, BaseReferences<_$AppDatabase, $PlaysTable, Play>),
    Play,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CheckInsTableTableManager get checkIns =>
      $$CheckInsTableTableManager(_db, _db.checkIns);
  $$SettingsTableTableTableManager get settingsTable =>
      $$SettingsTableTableTableManager(_db, _db.settingsTable);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$RoutesTableTableManager get routes =>
      $$RoutesTableTableManager(_db, _db.routes);
  $$PlaysTableTableManager get plays =>
      $$PlaysTableTableManager(_db, _db.plays);
}
