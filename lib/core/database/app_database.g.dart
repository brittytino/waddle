// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CheckInsTable extends CheckIns with TableInfo<$CheckInsTable, CheckIn> {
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
  static const VerificationMeta _gymAttendedMeta =
      const VerificationMeta('gymAttended');
  @override
  late final GeneratedColumn<String> gymAttended = GeneratedColumn<String>(
      'gym_attended', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('yes'));
  static const VerificationMeta _workoutTypeMeta =
      const VerificationMeta('workoutType');
  @override
  late final GeneratedColumn<String> workoutType = GeneratedColumn<String>(
      'workout_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Push Day'));
  static const VerificationMeta _cardioDoneMeta =
      const VerificationMeta('cardioDone');
  @override
  late final GeneratedColumn<bool> cardioDone = GeneratedColumn<bool>(
      'cardio_done', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("cardio_done" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _stepCountMeta =
      const VerificationMeta('stepCount');
  @override
  late final GeneratedColumn<int> stepCount = GeneratedColumn<int>(
      'step_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(8000));
  static const VerificationMeta _workoutDoneMeta =
      const VerificationMeta('workoutDone');
  @override
  late final GeneratedColumn<bool> workoutDone = GeneratedColumn<bool>(
      'workout_done', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("workout_done" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _avoidedSugarMeta =
      const VerificationMeta('avoidedSugar');
  @override
  late final GeneratedColumn<bool> avoidedSugar = GeneratedColumn<bool>(
      'avoided_sugar', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("avoided_sugar" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _avoidedJunkMeta =
      const VerificationMeta('avoidedJunk');
  @override
  late final GeneratedColumn<bool> avoidedJunk = GeneratedColumn<bool>(
      'avoided_junk', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("avoided_junk" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _avoidedBiryaniFastFoodMeta =
      const VerificationMeta('avoidedBiryaniFastFood');
  @override
  late final GeneratedColumn<bool> avoidedBiryaniFastFood =
      GeneratedColumn<bool>('avoided_biryani_fast_food', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("avoided_biryani_fast_food" IN (0, 1))'),
          defaultValue: const Constant(false));
  static const VerificationMeta _avoidedPornoMeta =
      const VerificationMeta('avoidedPorno');
  @override
  late final GeneratedColumn<bool> avoidedPorno = GeneratedColumn<bool>(
      'avoided_porno', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("avoided_porno" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _noInstagramMeta =
      const VerificationMeta('noInstagram');
  @override
  late final GeneratedColumn<bool> noInstagram = GeneratedColumn<bool>(
      'no_instagram', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("no_instagram" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _noReelsShortsMeta =
      const VerificationMeta('noReelsShorts');
  @override
  late final GeneratedColumn<bool> noReelsShorts = GeneratedColumn<bool>(
      'no_reels_shorts', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("no_reels_shorts" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _noDoomScrollingMeta =
      const VerificationMeta('noDoomScrolling');
  @override
  late final GeneratedColumn<bool> noDoomScrolling = GeneratedColumn<bool>(
      'no_doom_scrolling', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("no_doom_scrolling" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _studyHoursMeta =
      const VerificationMeta('studyHours');
  @override
  late final GeneratedColumn<double> studyHours = GeneratedColumn<double>(
      'study_hours', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _ddiaMinsMeta =
      const VerificationMeta('ddiaMins');
  @override
  late final GeneratedColumn<int> ddiaMins = GeneratedColumn<int>(
      'ddia_mins', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _leetcodeCompletedMeta =
      const VerificationMeta('leetcodeCompleted');
  @override
  late final GeneratedColumn<bool> leetcodeCompleted = GeneratedColumn<bool>(
      'leetcode_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("leetcode_completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _integrityScoreMeta =
      const VerificationMeta('integrityScore');
  @override
  late final GeneratedColumn<int> integrityScore = GeneratedColumn<int>(
      'integrity_score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(85));
  static const VerificationMeta _inRecoveryModeMeta =
      const VerificationMeta('inRecoveryMode');
  @override
  late final GeneratedColumn<bool> inRecoveryMode = GeneratedColumn<bool>(
      'in_recovery_mode', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("in_recovery_mode" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _recoveryReasonMeta =
      const VerificationMeta('recoveryReason');
  @override
  late final GeneratedColumn<String> recoveryReason = GeneratedColumn<String>(
      'recovery_reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cravingsResistedCountMeta =
      const VerificationMeta('cravingsResistedCount');
  @override
  late final GeneratedColumn<int> cravingsResistedCount = GeneratedColumn<int>(
      'cravings_resisted_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _dailyConversationPromptMeta =
      const VerificationMeta('dailyConversationPrompt');
  @override
  late final GeneratedColumn<String> dailyConversationPrompt =
      GeneratedColumn<String>('daily_conversation_prompt', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dailyConversationAnswerMeta =
      const VerificationMeta('dailyConversationAnswer');
  @override
  late final GeneratedColumn<String> dailyConversationAnswer =
      GeneratedColumn<String>('daily_conversation_answer', aliasedName, true,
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
  static const VerificationMeta _productivityMeta =
      const VerificationMeta('productivity');
  @override
  late final GeneratedColumn<int> productivity = GeneratedColumn<int>(
      'productivity', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _waterLitresMeta =
      const VerificationMeta('waterLitres');
  @override
  late final GeneratedColumn<double> waterLitres = GeneratedColumn<double>(
      'water_litres', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(2.0));
  static const VerificationMeta _sleepHoursMeta =
      const VerificationMeta('sleepHours');
  @override
  late final GeneratedColumn<double> sleepHours = GeneratedColumn<double>(
      'sleep_hours', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(7.0));
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<int> mood = GeneratedColumn<int>(
      'mood', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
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
        gymAttended,
        workoutType,
        cardioDone,
        stepCount,
        workoutDone,
        avoidedSugar,
        avoidedJunk,
        avoidedBiryaniFastFood,
        avoidedPorno,
        noInstagram,
        noReelsShorts,
        noDoomScrolling,
        studyHours,
        ddiaMins,
        leetcodeCompleted,
        integrityScore,
        inRecoveryMode,
        recoveryReason,
        cravingsResistedCount,
        dailyConversationPrompt,
        dailyConversationAnswer,
        isBootstrapRecord,
        productivity,
        waterLitres,
        sleepHours,
        mood,
        notes,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'check_ins';
  @override
  VerificationContext validateIntegrity(Insertable<CheckIn> instance,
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
    if (data.containsKey('gym_attended')) {
      context.handle(
          _gymAttendedMeta,
          gymAttended.isAcceptableOrUnknown(
              data['gym_attended']!, _gymAttendedMeta));
    }
    if (data.containsKey('workout_type')) {
      context.handle(
          _workoutTypeMeta,
          workoutType.isAcceptableOrUnknown(
              data['workout_type']!, _workoutTypeMeta));
    }
    if (data.containsKey('cardio_done')) {
      context.handle(
          _cardioDoneMeta,
          cardioDone.isAcceptableOrUnknown(
              data['cardio_done']!, _cardioDoneMeta));
    }
    if (data.containsKey('step_count')) {
      context.handle(_stepCountMeta,
          stepCount.isAcceptableOrUnknown(data['step_count']!, _stepCountMeta));
    }
    if (data.containsKey('workout_done')) {
      context.handle(
          _workoutDoneMeta,
          workoutDone.isAcceptableOrUnknown(
              data['workout_done']!, _workoutDoneMeta));
    }
    if (data.containsKey('avoided_sugar')) {
      context.handle(
          _avoidedSugarMeta,
          avoidedSugar.isAcceptableOrUnknown(
              data['avoided_sugar']!, _avoidedSugarMeta));
    }
    if (data.containsKey('avoided_junk')) {
      context.handle(
          _avoidedJunkMeta,
          avoidedJunk.isAcceptableOrUnknown(
              data['avoided_junk']!, _avoidedJunkMeta));
    }
    if (data.containsKey('avoided_biryani_fast_food')) {
      context.handle(
          _avoidedBiryaniFastFoodMeta,
          avoidedBiryaniFastFood.isAcceptableOrUnknown(
              data['avoided_biryani_fast_food']!, _avoidedBiryaniFastFoodMeta));
    }
    if (data.containsKey('avoided_porno')) {
      context.handle(
          _avoidedPornoMeta,
          avoidedPorno.isAcceptableOrUnknown(
              data['avoided_porno']!, _avoidedPornoMeta));
    }
    if (data.containsKey('no_instagram')) {
      context.handle(
          _noInstagramMeta,
          noInstagram.isAcceptableOrUnknown(
              data['no_instagram']!, _noInstagramMeta));
    }
    if (data.containsKey('no_reels_shorts')) {
      context.handle(
          _noReelsShortsMeta,
          noReelsShorts.isAcceptableOrUnknown(
              data['no_reels_shorts']!, _noReelsShortsMeta));
    }
    if (data.containsKey('no_doom_scrolling')) {
      context.handle(
          _noDoomScrollingMeta,
          noDoomScrolling.isAcceptableOrUnknown(
              data['no_doom_scrolling']!, _noDoomScrollingMeta));
    }
    if (data.containsKey('study_hours')) {
      context.handle(
          _studyHoursMeta,
          studyHours.isAcceptableOrUnknown(
              data['study_hours']!, _studyHoursMeta));
    }
    if (data.containsKey('ddia_mins')) {
      context.handle(_ddiaMinsMeta,
          ddiaMins.isAcceptableOrUnknown(data['ddia_mins']!, _ddiaMinsMeta));
    }
    if (data.containsKey('leetcode_completed')) {
      context.handle(
          _leetcodeCompletedMeta,
          leetcodeCompleted.isAcceptableOrUnknown(
              data['leetcode_completed']!, _leetcodeCompletedMeta));
    }
    if (data.containsKey('integrity_score')) {
      context.handle(
          _integrityScoreMeta,
          integrityScore.isAcceptableOrUnknown(
              data['integrity_score']!, _integrityScoreMeta));
    }
    if (data.containsKey('in_recovery_mode')) {
      context.handle(
          _inRecoveryModeMeta,
          inRecoveryMode.isAcceptableOrUnknown(
              data['in_recovery_mode']!, _inRecoveryModeMeta));
    }
    if (data.containsKey('recovery_reason')) {
      context.handle(
          _recoveryReasonMeta,
          recoveryReason.isAcceptableOrUnknown(
              data['recovery_reason']!, _recoveryReasonMeta));
    }
    if (data.containsKey('cravings_resisted_count')) {
      context.handle(
          _cravingsResistedCountMeta,
          cravingsResistedCount.isAcceptableOrUnknown(
              data['cravings_resisted_count']!, _cravingsResistedCountMeta));
    }
    if (data.containsKey('daily_conversation_prompt')) {
      context.handle(
          _dailyConversationPromptMeta,
          dailyConversationPrompt.isAcceptableOrUnknown(
              data['daily_conversation_prompt']!,
              _dailyConversationPromptMeta));
    }
    if (data.containsKey('daily_conversation_answer')) {
      context.handle(
          _dailyConversationAnswerMeta,
          dailyConversationAnswer.isAcceptableOrUnknown(
              data['daily_conversation_answer']!,
              _dailyConversationAnswerMeta));
    }
    if (data.containsKey('is_bootstrap_record')) {
      context.handle(
          _isBootstrapRecordMeta,
          isBootstrapRecord.isAcceptableOrUnknown(
              data['is_bootstrap_record']!, _isBootstrapRecordMeta));
    }
    if (data.containsKey('productivity')) {
      context.handle(
          _productivityMeta,
          productivity.isAcceptableOrUnknown(
              data['productivity']!, _productivityMeta));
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
    if (data.containsKey('mood')) {
      context.handle(
          _moodMeta, mood.isAcceptableOrUnknown(data['mood']!, _moodMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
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
  CheckIn map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CheckIn(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      weightKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}weight_kg']),
      gymAttended: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gym_attended'])!,
      workoutType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}workout_type'])!,
      cardioDone: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}cardio_done'])!,
      stepCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}step_count'])!,
      workoutDone: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}workout_done'])!,
      avoidedSugar: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}avoided_sugar'])!,
      avoidedJunk: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}avoided_junk'])!,
      avoidedBiryaniFastFood: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}avoided_biryani_fast_food'])!,
      avoidedPorno: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}avoided_porno'])!,
      noInstagram: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}no_instagram'])!,
      noReelsShorts: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}no_reels_shorts'])!,
      noDoomScrolling: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}no_doom_scrolling'])!,
      studyHours: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}study_hours'])!,
      ddiaMins: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ddia_mins'])!,
      leetcodeCompleted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}leetcode_completed'])!,
      integrityScore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}integrity_score'])!,
      inRecoveryMode: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}in_recovery_mode'])!,
      recoveryReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recovery_reason']),
      cravingsResistedCount: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}cravings_resisted_count'])!,
      dailyConversationPrompt: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}daily_conversation_prompt']),
      dailyConversationAnswer: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}daily_conversation_answer']),
      isBootstrapRecord: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_bootstrap_record'])!,
      productivity: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}productivity'])!,
      waterLitres: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}water_litres'])!,
      sleepHours: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}sleep_hours'])!,
      mood: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}mood'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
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

class CheckIn extends DataClass implements Insertable<CheckIn> {
  final int id;
  final String date;
  final double? weightKg;
  final String gymAttended;
  final String workoutType;
  final bool cardioDone;
  final int stepCount;
  final bool workoutDone;
  final bool avoidedSugar;
  final bool avoidedJunk;
  final bool avoidedBiryaniFastFood;
  final bool avoidedPorno;
  final bool noInstagram;
  final bool noReelsShorts;
  final bool noDoomScrolling;
  final double studyHours;
  final int ddiaMins;
  final bool leetcodeCompleted;
  final int integrityScore;
  final bool inRecoveryMode;
  final String? recoveryReason;
  final int cravingsResistedCount;
  final String? dailyConversationPrompt;
  final String? dailyConversationAnswer;
  final bool isBootstrapRecord;
  final int productivity;
  final double waterLitres;
  final double sleepHours;
  final int mood;
  final String? notes;
  final int createdAt;
  final int updatedAt;
  const CheckIn(
      {required this.id,
      required this.date,
      this.weightKg,
      required this.gymAttended,
      required this.workoutType,
      required this.cardioDone,
      required this.stepCount,
      required this.workoutDone,
      required this.avoidedSugar,
      required this.avoidedJunk,
      required this.avoidedBiryaniFastFood,
      required this.avoidedPorno,
      required this.noInstagram,
      required this.noReelsShorts,
      required this.noDoomScrolling,
      required this.studyHours,
      required this.ddiaMins,
      required this.leetcodeCompleted,
      required this.integrityScore,
      required this.inRecoveryMode,
      this.recoveryReason,
      required this.cravingsResistedCount,
      this.dailyConversationPrompt,
      this.dailyConversationAnswer,
      required this.isBootstrapRecord,
      required this.productivity,
      required this.waterLitres,
      required this.sleepHours,
      required this.mood,
      this.notes,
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
    map['gym_attended'] = Variable<String>(gymAttended);
    map['workout_type'] = Variable<String>(workoutType);
    map['cardio_done'] = Variable<bool>(cardioDone);
    map['step_count'] = Variable<int>(stepCount);
    map['workout_done'] = Variable<bool>(workoutDone);
    map['avoided_sugar'] = Variable<bool>(avoidedSugar);
    map['avoided_junk'] = Variable<bool>(avoidedJunk);
    map['avoided_biryani_fast_food'] = Variable<bool>(avoidedBiryaniFastFood);
    map['avoided_porno'] = Variable<bool>(avoidedPorno);
    map['no_instagram'] = Variable<bool>(noInstagram);
    map['no_reels_shorts'] = Variable<bool>(noReelsShorts);
    map['no_doom_scrolling'] = Variable<bool>(noDoomScrolling);
    map['study_hours'] = Variable<double>(studyHours);
    map['ddia_mins'] = Variable<int>(ddiaMins);
    map['leetcode_completed'] = Variable<bool>(leetcodeCompleted);
    map['integrity_score'] = Variable<int>(integrityScore);
    map['in_recovery_mode'] = Variable<bool>(inRecoveryMode);
    if (!nullToAbsent || recoveryReason != null) {
      map['recovery_reason'] = Variable<String>(recoveryReason);
    }
    map['cravings_resisted_count'] = Variable<int>(cravingsResistedCount);
    if (!nullToAbsent || dailyConversationPrompt != null) {
      map['daily_conversation_prompt'] =
          Variable<String>(dailyConversationPrompt);
    }
    if (!nullToAbsent || dailyConversationAnswer != null) {
      map['daily_conversation_answer'] =
          Variable<String>(dailyConversationAnswer);
    }
    map['is_bootstrap_record'] = Variable<bool>(isBootstrapRecord);
    map['productivity'] = Variable<int>(productivity);
    map['water_litres'] = Variable<double>(waterLitres);
    map['sleep_hours'] = Variable<double>(sleepHours);
    map['mood'] = Variable<int>(mood);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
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
      gymAttended: Value(gymAttended),
      workoutType: Value(workoutType),
      cardioDone: Value(cardioDone),
      stepCount: Value(stepCount),
      workoutDone: Value(workoutDone),
      avoidedSugar: Value(avoidedSugar),
      avoidedJunk: Value(avoidedJunk),
      avoidedBiryaniFastFood: Value(avoidedBiryaniFastFood),
      avoidedPorno: Value(avoidedPorno),
      noInstagram: Value(noInstagram),
      noReelsShorts: Value(noReelsShorts),
      noDoomScrolling: Value(noDoomScrolling),
      studyHours: Value(studyHours),
      ddiaMins: Value(ddiaMins),
      leetcodeCompleted: Value(leetcodeCompleted),
      integrityScore: Value(integrityScore),
      inRecoveryMode: Value(inRecoveryMode),
      recoveryReason: recoveryReason == null && nullToAbsent
          ? const Value.absent()
          : Value(recoveryReason),
      cravingsResistedCount: Value(cravingsResistedCount),
      dailyConversationPrompt: dailyConversationPrompt == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyConversationPrompt),
      dailyConversationAnswer: dailyConversationAnswer == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyConversationAnswer),
      isBootstrapRecord: Value(isBootstrapRecord),
      productivity: Value(productivity),
      waterLitres: Value(waterLitres),
      sleepHours: Value(sleepHours),
      mood: Value(mood),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CheckIn.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CheckIn(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      gymAttended: serializer.fromJson<String>(json['gymAttended']),
      workoutType: serializer.fromJson<String>(json['workoutType']),
      cardioDone: serializer.fromJson<bool>(json['cardioDone']),
      stepCount: serializer.fromJson<int>(json['stepCount']),
      workoutDone: serializer.fromJson<bool>(json['workoutDone']),
      avoidedSugar: serializer.fromJson<bool>(json['avoidedSugar']),
      avoidedJunk: serializer.fromJson<bool>(json['avoidedJunk']),
      avoidedBiryaniFastFood:
          serializer.fromJson<bool>(json['avoidedBiryaniFastFood']),
      avoidedPorno: serializer.fromJson<bool>(json['avoidedPorno']),
      noInstagram: serializer.fromJson<bool>(json['noInstagram']),
      noReelsShorts: serializer.fromJson<bool>(json['noReelsShorts']),
      noDoomScrolling: serializer.fromJson<bool>(json['noDoomScrolling']),
      studyHours: serializer.fromJson<double>(json['studyHours']),
      ddiaMins: serializer.fromJson<int>(json['ddiaMins']),
      leetcodeCompleted: serializer.fromJson<bool>(json['leetcodeCompleted']),
      integrityScore: serializer.fromJson<int>(json['integrityScore']),
      inRecoveryMode: serializer.fromJson<bool>(json['inRecoveryMode']),
      recoveryReason: serializer.fromJson<String?>(json['recoveryReason']),
      cravingsResistedCount:
          serializer.fromJson<int>(json['cravingsResistedCount']),
      dailyConversationPrompt:
          serializer.fromJson<String?>(json['dailyConversationPrompt']),
      dailyConversationAnswer:
          serializer.fromJson<String?>(json['dailyConversationAnswer']),
      isBootstrapRecord: serializer.fromJson<bool>(json['isBootstrapRecord']),
      productivity: serializer.fromJson<int>(json['productivity']),
      waterLitres: serializer.fromJson<double>(json['waterLitres']),
      sleepHours: serializer.fromJson<double>(json['sleepHours']),
      mood: serializer.fromJson<int>(json['mood']),
      notes: serializer.fromJson<String?>(json['notes']),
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
      'gymAttended': serializer.toJson<String>(gymAttended),
      'workoutType': serializer.toJson<String>(workoutType),
      'cardioDone': serializer.toJson<bool>(cardioDone),
      'stepCount': serializer.toJson<int>(stepCount),
      'workoutDone': serializer.toJson<bool>(workoutDone),
      'avoidedSugar': serializer.toJson<bool>(avoidedSugar),
      'avoidedJunk': serializer.toJson<bool>(avoidedJunk),
      'avoidedBiryaniFastFood': serializer.toJson<bool>(avoidedBiryaniFastFood),
      'avoidedPorno': serializer.toJson<bool>(avoidedPorno),
      'noInstagram': serializer.toJson<bool>(noInstagram),
      'noReelsShorts': serializer.toJson<bool>(noReelsShorts),
      'noDoomScrolling': serializer.toJson<bool>(noDoomScrolling),
      'studyHours': serializer.toJson<double>(studyHours),
      'ddiaMins': serializer.toJson<int>(ddiaMins),
      'leetcodeCompleted': serializer.toJson<bool>(leetcodeCompleted),
      'integrityScore': serializer.toJson<int>(integrityScore),
      'inRecoveryMode': serializer.toJson<bool>(inRecoveryMode),
      'recoveryReason': serializer.toJson<String?>(recoveryReason),
      'cravingsResistedCount': serializer.toJson<int>(cravingsResistedCount),
      'dailyConversationPrompt':
          serializer.toJson<String?>(dailyConversationPrompt),
      'dailyConversationAnswer':
          serializer.toJson<String?>(dailyConversationAnswer),
      'isBootstrapRecord': serializer.toJson<bool>(isBootstrapRecord),
      'productivity': serializer.toJson<int>(productivity),
      'waterLitres': serializer.toJson<double>(waterLitres),
      'sleepHours': serializer.toJson<double>(sleepHours),
      'mood': serializer.toJson<int>(mood),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  CheckIn copyWith(
          {int? id,
          String? date,
          Value<double?> weightKg = const Value.absent(),
          String? gymAttended,
          String? workoutType,
          bool? cardioDone,
          int? stepCount,
          bool? workoutDone,
          bool? avoidedSugar,
          bool? avoidedJunk,
          bool? avoidedBiryaniFastFood,
          bool? avoidedPorno,
          bool? noInstagram,
          bool? noReelsShorts,
          bool? noDoomScrolling,
          double? studyHours,
          int? ddiaMins,
          bool? leetcodeCompleted,
          int? integrityScore,
          bool? inRecoveryMode,
          Value<String?> recoveryReason = const Value.absent(),
          int? cravingsResistedCount,
          Value<String?> dailyConversationPrompt = const Value.absent(),
          Value<String?> dailyConversationAnswer = const Value.absent(),
          bool? isBootstrapRecord,
          int? productivity,
          double? waterLitres,
          double? sleepHours,
          int? mood,
          Value<String?> notes = const Value.absent(),
          int? createdAt,
          int? updatedAt}) =>
      CheckIn(
        id: id ?? this.id,
        date: date ?? this.date,
        weightKg: weightKg.present ? weightKg.value : this.weightKg,
        gymAttended: gymAttended ?? this.gymAttended,
        workoutType: workoutType ?? this.workoutType,
        cardioDone: cardioDone ?? this.cardioDone,
        stepCount: stepCount ?? this.stepCount,
        workoutDone: workoutDone ?? this.workoutDone,
        avoidedSugar: avoidedSugar ?? this.avoidedSugar,
        avoidedJunk: avoidedJunk ?? this.avoidedJunk,
        avoidedBiryaniFastFood:
            avoidedBiryaniFastFood ?? this.avoidedBiryaniFastFood,
        avoidedPorno: avoidedPorno ?? this.avoidedPorno,
        noInstagram: noInstagram ?? this.noInstagram,
        noReelsShorts: noReelsShorts ?? this.noReelsShorts,
        noDoomScrolling: noDoomScrolling ?? this.noDoomScrolling,
        studyHours: studyHours ?? this.studyHours,
        ddiaMins: ddiaMins ?? this.ddiaMins,
        leetcodeCompleted: leetcodeCompleted ?? this.leetcodeCompleted,
        integrityScore: integrityScore ?? this.integrityScore,
        inRecoveryMode: inRecoveryMode ?? this.inRecoveryMode,
        recoveryReason:
            recoveryReason.present ? recoveryReason.value : this.recoveryReason,
        cravingsResistedCount:
            cravingsResistedCount ?? this.cravingsResistedCount,
        dailyConversationPrompt: dailyConversationPrompt.present
            ? dailyConversationPrompt.value
            : this.dailyConversationPrompt,
        dailyConversationAnswer: dailyConversationAnswer.present
            ? dailyConversationAnswer.value
            : this.dailyConversationAnswer,
        isBootstrapRecord: isBootstrapRecord ?? this.isBootstrapRecord,
        productivity: productivity ?? this.productivity,
        waterLitres: waterLitres ?? this.waterLitres,
        sleepHours: sleepHours ?? this.sleepHours,
        mood: mood ?? this.mood,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  CheckIn copyWithCompanion(CheckInsCompanion data) {
    return CheckIn(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      gymAttended:
          data.gymAttended.present ? data.gymAttended.value : this.gymAttended,
      workoutType:
          data.workoutType.present ? data.workoutType.value : this.workoutType,
      cardioDone:
          data.cardioDone.present ? data.cardioDone.value : this.cardioDone,
      stepCount: data.stepCount.present ? data.stepCount.value : this.stepCount,
      workoutDone:
          data.workoutDone.present ? data.workoutDone.value : this.workoutDone,
      avoidedSugar: data.avoidedSugar.present
          ? data.avoidedSugar.value
          : this.avoidedSugar,
      avoidedJunk:
          data.avoidedJunk.present ? data.avoidedJunk.value : this.avoidedJunk,
      avoidedBiryaniFastFood: data.avoidedBiryaniFastFood.present
          ? data.avoidedBiryaniFastFood.value
          : this.avoidedBiryaniFastFood,
      avoidedPorno: data.avoidedPorno.present
          ? data.avoidedPorno.value
          : this.avoidedPorno,
      noInstagram:
          data.noInstagram.present ? data.noInstagram.value : this.noInstagram,
      noReelsShorts: data.noReelsShorts.present
          ? data.noReelsShorts.value
          : this.noReelsShorts,
      noDoomScrolling: data.noDoomScrolling.present
          ? data.noDoomScrolling.value
          : this.noDoomScrolling,
      studyHours:
          data.studyHours.present ? data.studyHours.value : this.studyHours,
      ddiaMins: data.ddiaMins.present ? data.ddiaMins.value : this.ddiaMins,
      leetcodeCompleted: data.leetcodeCompleted.present
          ? data.leetcodeCompleted.value
          : this.leetcodeCompleted,
      integrityScore: data.integrityScore.present
          ? data.integrityScore.value
          : this.integrityScore,
      inRecoveryMode: data.inRecoveryMode.present
          ? data.inRecoveryMode.value
          : this.inRecoveryMode,
      recoveryReason: data.recoveryReason.present
          ? data.recoveryReason.value
          : this.recoveryReason,
      cravingsResistedCount: data.cravingsResistedCount.present
          ? data.cravingsResistedCount.value
          : this.cravingsResistedCount,
      dailyConversationPrompt: data.dailyConversationPrompt.present
          ? data.dailyConversationPrompt.value
          : this.dailyConversationPrompt,
      dailyConversationAnswer: data.dailyConversationAnswer.present
          ? data.dailyConversationAnswer.value
          : this.dailyConversationAnswer,
      isBootstrapRecord: data.isBootstrapRecord.present
          ? data.isBootstrapRecord.value
          : this.isBootstrapRecord,
      productivity: data.productivity.present
          ? data.productivity.value
          : this.productivity,
      waterLitres:
          data.waterLitres.present ? data.waterLitres.value : this.waterLitres,
      sleepHours:
          data.sleepHours.present ? data.sleepHours.value : this.sleepHours,
      mood: data.mood.present ? data.mood.value : this.mood,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CheckIn(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('weightKg: $weightKg, ')
          ..write('gymAttended: $gymAttended, ')
          ..write('workoutType: $workoutType, ')
          ..write('cardioDone: $cardioDone, ')
          ..write('stepCount: $stepCount, ')
          ..write('workoutDone: $workoutDone, ')
          ..write('avoidedSugar: $avoidedSugar, ')
          ..write('avoidedJunk: $avoidedJunk, ')
          ..write('avoidedBiryaniFastFood: $avoidedBiryaniFastFood, ')
          ..write('avoidedPorno: $avoidedPorno, ')
          ..write('noInstagram: $noInstagram, ')
          ..write('noReelsShorts: $noReelsShorts, ')
          ..write('noDoomScrolling: $noDoomScrolling, ')
          ..write('studyHours: $studyHours, ')
          ..write('ddiaMins: $ddiaMins, ')
          ..write('leetcodeCompleted: $leetcodeCompleted, ')
          ..write('integrityScore: $integrityScore, ')
          ..write('inRecoveryMode: $inRecoveryMode, ')
          ..write('recoveryReason: $recoveryReason, ')
          ..write('cravingsResistedCount: $cravingsResistedCount, ')
          ..write('dailyConversationPrompt: $dailyConversationPrompt, ')
          ..write('dailyConversationAnswer: $dailyConversationAnswer, ')
          ..write('isBootstrapRecord: $isBootstrapRecord, ')
          ..write('productivity: $productivity, ')
          ..write('waterLitres: $waterLitres, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('mood: $mood, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        date,
        weightKg,
        gymAttended,
        workoutType,
        cardioDone,
        stepCount,
        workoutDone,
        avoidedSugar,
        avoidedJunk,
        avoidedBiryaniFastFood,
        avoidedPorno,
        noInstagram,
        noReelsShorts,
        noDoomScrolling,
        studyHours,
        ddiaMins,
        leetcodeCompleted,
        integrityScore,
        inRecoveryMode,
        recoveryReason,
        cravingsResistedCount,
        dailyConversationPrompt,
        dailyConversationAnswer,
        isBootstrapRecord,
        productivity,
        waterLitres,
        sleepHours,
        mood,
        notes,
        createdAt,
        updatedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CheckIn &&
          other.id == this.id &&
          other.date == this.date &&
          other.weightKg == this.weightKg &&
          other.gymAttended == this.gymAttended &&
          other.workoutType == this.workoutType &&
          other.cardioDone == this.cardioDone &&
          other.stepCount == this.stepCount &&
          other.workoutDone == this.workoutDone &&
          other.avoidedSugar == this.avoidedSugar &&
          other.avoidedJunk == this.avoidedJunk &&
          other.avoidedBiryaniFastFood == this.avoidedBiryaniFastFood &&
          other.avoidedPorno == this.avoidedPorno &&
          other.noInstagram == this.noInstagram &&
          other.noReelsShorts == this.noReelsShorts &&
          other.noDoomScrolling == this.noDoomScrolling &&
          other.studyHours == this.studyHours &&
          other.ddiaMins == this.ddiaMins &&
          other.leetcodeCompleted == this.leetcodeCompleted &&
          other.integrityScore == this.integrityScore &&
          other.inRecoveryMode == this.inRecoveryMode &&
          other.recoveryReason == this.recoveryReason &&
          other.cravingsResistedCount == this.cravingsResistedCount &&
          other.dailyConversationPrompt == this.dailyConversationPrompt &&
          other.dailyConversationAnswer == this.dailyConversationAnswer &&
          other.isBootstrapRecord == this.isBootstrapRecord &&
          other.productivity == this.productivity &&
          other.waterLitres == this.waterLitres &&
          other.sleepHours == this.sleepHours &&
          other.mood == this.mood &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CheckInsCompanion extends UpdateCompanion<CheckIn> {
  final Value<int> id;
  final Value<String> date;
  final Value<double?> weightKg;
  final Value<String> gymAttended;
  final Value<String> workoutType;
  final Value<bool> cardioDone;
  final Value<int> stepCount;
  final Value<bool> workoutDone;
  final Value<bool> avoidedSugar;
  final Value<bool> avoidedJunk;
  final Value<bool> avoidedBiryaniFastFood;
  final Value<bool> avoidedPorno;
  final Value<bool> noInstagram;
  final Value<bool> noReelsShorts;
  final Value<bool> noDoomScrolling;
  final Value<double> studyHours;
  final Value<int> ddiaMins;
  final Value<bool> leetcodeCompleted;
  final Value<int> integrityScore;
  final Value<bool> inRecoveryMode;
  final Value<String?> recoveryReason;
  final Value<int> cravingsResistedCount;
  final Value<String?> dailyConversationPrompt;
  final Value<String?> dailyConversationAnswer;
  final Value<bool> isBootstrapRecord;
  final Value<int> productivity;
  final Value<double> waterLitres;
  final Value<double> sleepHours;
  final Value<int> mood;
  final Value<String?> notes;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const CheckInsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.gymAttended = const Value.absent(),
    this.workoutType = const Value.absent(),
    this.cardioDone = const Value.absent(),
    this.stepCount = const Value.absent(),
    this.workoutDone = const Value.absent(),
    this.avoidedSugar = const Value.absent(),
    this.avoidedJunk = const Value.absent(),
    this.avoidedBiryaniFastFood = const Value.absent(),
    this.avoidedPorno = const Value.absent(),
    this.noInstagram = const Value.absent(),
    this.noReelsShorts = const Value.absent(),
    this.noDoomScrolling = const Value.absent(),
    this.studyHours = const Value.absent(),
    this.ddiaMins = const Value.absent(),
    this.leetcodeCompleted = const Value.absent(),
    this.integrityScore = const Value.absent(),
    this.inRecoveryMode = const Value.absent(),
    this.recoveryReason = const Value.absent(),
    this.cravingsResistedCount = const Value.absent(),
    this.dailyConversationPrompt = const Value.absent(),
    this.dailyConversationAnswer = const Value.absent(),
    this.isBootstrapRecord = const Value.absent(),
    this.productivity = const Value.absent(),
    this.waterLitres = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.mood = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CheckInsCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    this.weightKg = const Value.absent(),
    this.gymAttended = const Value.absent(),
    this.workoutType = const Value.absent(),
    this.cardioDone = const Value.absent(),
    this.stepCount = const Value.absent(),
    this.workoutDone = const Value.absent(),
    this.avoidedSugar = const Value.absent(),
    this.avoidedJunk = const Value.absent(),
    this.avoidedBiryaniFastFood = const Value.absent(),
    this.avoidedPorno = const Value.absent(),
    this.noInstagram = const Value.absent(),
    this.noReelsShorts = const Value.absent(),
    this.noDoomScrolling = const Value.absent(),
    this.studyHours = const Value.absent(),
    this.ddiaMins = const Value.absent(),
    this.leetcodeCompleted = const Value.absent(),
    this.integrityScore = const Value.absent(),
    this.inRecoveryMode = const Value.absent(),
    this.recoveryReason = const Value.absent(),
    this.cravingsResistedCount = const Value.absent(),
    this.dailyConversationPrompt = const Value.absent(),
    this.dailyConversationAnswer = const Value.absent(),
    this.isBootstrapRecord = const Value.absent(),
    this.productivity = const Value.absent(),
    this.waterLitres = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.mood = const Value.absent(),
    this.notes = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  })  : date = Value(date),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<CheckIn> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<double>? weightKg,
    Expression<String>? gymAttended,
    Expression<String>? workoutType,
    Expression<bool>? cardioDone,
    Expression<int>? stepCount,
    Expression<bool>? workoutDone,
    Expression<bool>? avoidedSugar,
    Expression<bool>? avoidedJunk,
    Expression<bool>? avoidedBiryaniFastFood,
    Expression<bool>? avoidedPorno,
    Expression<bool>? noInstagram,
    Expression<bool>? noReelsShorts,
    Expression<bool>? noDoomScrolling,
    Expression<double>? studyHours,
    Expression<int>? ddiaMins,
    Expression<bool>? leetcodeCompleted,
    Expression<int>? integrityScore,
    Expression<bool>? inRecoveryMode,
    Expression<String>? recoveryReason,
    Expression<int>? cravingsResistedCount,
    Expression<String>? dailyConversationPrompt,
    Expression<String>? dailyConversationAnswer,
    Expression<bool>? isBootstrapRecord,
    Expression<int>? productivity,
    Expression<double>? waterLitres,
    Expression<double>? sleepHours,
    Expression<int>? mood,
    Expression<String>? notes,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (weightKg != null) 'weight_kg': weightKg,
      if (gymAttended != null) 'gym_attended': gymAttended,
      if (workoutType != null) 'workout_type': workoutType,
      if (cardioDone != null) 'cardio_done': cardioDone,
      if (stepCount != null) 'step_count': stepCount,
      if (workoutDone != null) 'workout_done': workoutDone,
      if (avoidedSugar != null) 'avoided_sugar': avoidedSugar,
      if (avoidedJunk != null) 'avoided_junk': avoidedJunk,
      if (avoidedBiryaniFastFood != null)
        'avoided_biryani_fast_food': avoidedBiryaniFastFood,
      if (avoidedPorno != null) 'avoided_porno': avoidedPorno,
      if (noInstagram != null) 'no_instagram': noInstagram,
      if (noReelsShorts != null) 'no_reels_shorts': noReelsShorts,
      if (noDoomScrolling != null) 'no_doom_scrolling': noDoomScrolling,
      if (studyHours != null) 'study_hours': studyHours,
      if (ddiaMins != null) 'ddia_mins': ddiaMins,
      if (leetcodeCompleted != null) 'leetcode_completed': leetcodeCompleted,
      if (integrityScore != null) 'integrity_score': integrityScore,
      if (inRecoveryMode != null) 'in_recovery_mode': inRecoveryMode,
      if (recoveryReason != null) 'recovery_reason': recoveryReason,
      if (cravingsResistedCount != null)
        'cravings_resisted_count': cravingsResistedCount,
      if (dailyConversationPrompt != null)
        'daily_conversation_prompt': dailyConversationPrompt,
      if (dailyConversationAnswer != null)
        'daily_conversation_answer': dailyConversationAnswer,
      if (isBootstrapRecord != null) 'is_bootstrap_record': isBootstrapRecord,
      if (productivity != null) 'productivity': productivity,
      if (waterLitres != null) 'water_litres': waterLitres,
      if (sleepHours != null) 'sleep_hours': sleepHours,
      if (mood != null) 'mood': mood,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CheckInsCompanion copyWith(
      {Value<int>? id,
      Value<String>? date,
      Value<double?>? weightKg,
      Value<String>? gymAttended,
      Value<String>? workoutType,
      Value<bool>? cardioDone,
      Value<int>? stepCount,
      Value<bool>? workoutDone,
      Value<bool>? avoidedSugar,
      Value<bool>? avoidedJunk,
      Value<bool>? avoidedBiryaniFastFood,
      Value<bool>? avoidedPorno,
      Value<bool>? noInstagram,
      Value<bool>? noReelsShorts,
      Value<bool>? noDoomScrolling,
      Value<double>? studyHours,
      Value<int>? ddiaMins,
      Value<bool>? leetcodeCompleted,
      Value<int>? integrityScore,
      Value<bool>? inRecoveryMode,
      Value<String?>? recoveryReason,
      Value<int>? cravingsResistedCount,
      Value<String?>? dailyConversationPrompt,
      Value<String?>? dailyConversationAnswer,
      Value<bool>? isBootstrapRecord,
      Value<int>? productivity,
      Value<double>? waterLitres,
      Value<double>? sleepHours,
      Value<int>? mood,
      Value<String?>? notes,
      Value<int>? createdAt,
      Value<int>? updatedAt}) {
    return CheckInsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      weightKg: weightKg ?? this.weightKg,
      gymAttended: gymAttended ?? this.gymAttended,
      workoutType: workoutType ?? this.workoutType,
      cardioDone: cardioDone ?? this.cardioDone,
      stepCount: stepCount ?? this.stepCount,
      workoutDone: workoutDone ?? this.workoutDone,
      avoidedSugar: avoidedSugar ?? this.avoidedSugar,
      avoidedJunk: avoidedJunk ?? this.avoidedJunk,
      avoidedBiryaniFastFood:
          avoidedBiryaniFastFood ?? this.avoidedBiryaniFastFood,
      avoidedPorno: avoidedPorno ?? this.avoidedPorno,
      noInstagram: noInstagram ?? this.noInstagram,
      noReelsShorts: noReelsShorts ?? this.noReelsShorts,
      noDoomScrolling: noDoomScrolling ?? this.noDoomScrolling,
      studyHours: studyHours ?? this.studyHours,
      ddiaMins: ddiaMins ?? this.ddiaMins,
      leetcodeCompleted: leetcodeCompleted ?? this.leetcodeCompleted,
      integrityScore: integrityScore ?? this.integrityScore,
      inRecoveryMode: inRecoveryMode ?? this.inRecoveryMode,
      recoveryReason: recoveryReason ?? this.recoveryReason,
      cravingsResistedCount:
          cravingsResistedCount ?? this.cravingsResistedCount,
      dailyConversationPrompt:
          dailyConversationPrompt ?? this.dailyConversationPrompt,
      dailyConversationAnswer:
          dailyConversationAnswer ?? this.dailyConversationAnswer,
      isBootstrapRecord: isBootstrapRecord ?? this.isBootstrapRecord,
      productivity: productivity ?? this.productivity,
      waterLitres: waterLitres ?? this.waterLitres,
      sleepHours: sleepHours ?? this.sleepHours,
      mood: mood ?? this.mood,
      notes: notes ?? this.notes,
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
    if (gymAttended.present) {
      map['gym_attended'] = Variable<String>(gymAttended.value);
    }
    if (workoutType.present) {
      map['workout_type'] = Variable<String>(workoutType.value);
    }
    if (cardioDone.present) {
      map['cardio_done'] = Variable<bool>(cardioDone.value);
    }
    if (stepCount.present) {
      map['step_count'] = Variable<int>(stepCount.value);
    }
    if (workoutDone.present) {
      map['workout_done'] = Variable<bool>(workoutDone.value);
    }
    if (avoidedSugar.present) {
      map['avoided_sugar'] = Variable<bool>(avoidedSugar.value);
    }
    if (avoidedJunk.present) {
      map['avoided_junk'] = Variable<bool>(avoidedJunk.value);
    }
    if (avoidedBiryaniFastFood.present) {
      map['avoided_biryani_fast_food'] =
          Variable<bool>(avoidedBiryaniFastFood.value);
    }
    if (avoidedPorno.present) {
      map['avoided_porno'] = Variable<bool>(avoidedPorno.value);
    }
    if (noInstagram.present) {
      map['no_instagram'] = Variable<bool>(noInstagram.value);
    }
    if (noReelsShorts.present) {
      map['no_reels_shorts'] = Variable<bool>(noReelsShorts.value);
    }
    if (noDoomScrolling.present) {
      map['no_doom_scrolling'] = Variable<bool>(noDoomScrolling.value);
    }
    if (studyHours.present) {
      map['study_hours'] = Variable<double>(studyHours.value);
    }
    if (ddiaMins.present) {
      map['ddia_mins'] = Variable<int>(ddiaMins.value);
    }
    if (leetcodeCompleted.present) {
      map['leetcode_completed'] = Variable<bool>(leetcodeCompleted.value);
    }
    if (integrityScore.present) {
      map['integrity_score'] = Variable<int>(integrityScore.value);
    }
    if (inRecoveryMode.present) {
      map['in_recovery_mode'] = Variable<bool>(inRecoveryMode.value);
    }
    if (recoveryReason.present) {
      map['recovery_reason'] = Variable<String>(recoveryReason.value);
    }
    if (cravingsResistedCount.present) {
      map['cravings_resisted_count'] =
          Variable<int>(cravingsResistedCount.value);
    }
    if (dailyConversationPrompt.present) {
      map['daily_conversation_prompt'] =
          Variable<String>(dailyConversationPrompt.value);
    }
    if (dailyConversationAnswer.present) {
      map['daily_conversation_answer'] =
          Variable<String>(dailyConversationAnswer.value);
    }
    if (isBootstrapRecord.present) {
      map['is_bootstrap_record'] = Variable<bool>(isBootstrapRecord.value);
    }
    if (productivity.present) {
      map['productivity'] = Variable<int>(productivity.value);
    }
    if (waterLitres.present) {
      map['water_litres'] = Variable<double>(waterLitres.value);
    }
    if (sleepHours.present) {
      map['sleep_hours'] = Variable<double>(sleepHours.value);
    }
    if (mood.present) {
      map['mood'] = Variable<int>(mood.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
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
          ..write('gymAttended: $gymAttended, ')
          ..write('workoutType: $workoutType, ')
          ..write('cardioDone: $cardioDone, ')
          ..write('stepCount: $stepCount, ')
          ..write('workoutDone: $workoutDone, ')
          ..write('avoidedSugar: $avoidedSugar, ')
          ..write('avoidedJunk: $avoidedJunk, ')
          ..write('avoidedBiryaniFastFood: $avoidedBiryaniFastFood, ')
          ..write('avoidedPorno: $avoidedPorno, ')
          ..write('noInstagram: $noInstagram, ')
          ..write('noReelsShorts: $noReelsShorts, ')
          ..write('noDoomScrolling: $noDoomScrolling, ')
          ..write('studyHours: $studyHours, ')
          ..write('ddiaMins: $ddiaMins, ')
          ..write('leetcodeCompleted: $leetcodeCompleted, ')
          ..write('integrityScore: $integrityScore, ')
          ..write('inRecoveryMode: $inRecoveryMode, ')
          ..write('recoveryReason: $recoveryReason, ')
          ..write('cravingsResistedCount: $cravingsResistedCount, ')
          ..write('dailyConversationPrompt: $dailyConversationPrompt, ')
          ..write('dailyConversationAnswer: $dailyConversationAnswer, ')
          ..write('isBootstrapRecord: $isBootstrapRecord, ')
          ..write('productivity: $productivity, ')
          ..write('waterLitres: $waterLitres, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('mood: $mood, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AiCacheTable extends AiCache with TableInfo<$AiCacheTable, AiCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _reportTypeMeta =
      const VerificationMeta('reportType');
  @override
  late final GeneratedColumn<String> reportType = GeneratedColumn<String>(
      'report_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _reportDateMeta =
      const VerificationMeta('reportDate');
  @override
  late final GeneratedColumn<String> reportDate = GeneratedColumn<String>(
      'report_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _generatedAtMeta =
      const VerificationMeta('generatedAt');
  @override
  late final GeneratedColumn<int> generatedAt = GeneratedColumn<int>(
      'generated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, reportType, reportDate, content, generatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_cache';
  @override
  VerificationContext validateIntegrity(Insertable<AiCacheData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('report_type')) {
      context.handle(
          _reportTypeMeta,
          reportType.isAcceptableOrUnknown(
              data['report_type']!, _reportTypeMeta));
    } else if (isInserting) {
      context.missing(_reportTypeMeta);
    }
    if (data.containsKey('report_date')) {
      context.handle(
          _reportDateMeta,
          reportDate.isAcceptableOrUnknown(
              data['report_date']!, _reportDateMeta));
    } else if (isInserting) {
      context.missing(_reportDateMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('generated_at')) {
      context.handle(
          _generatedAtMeta,
          generatedAt.isAcceptableOrUnknown(
              data['generated_at']!, _generatedAtMeta));
    } else if (isInserting) {
      context.missing(_generatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiCacheData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      reportType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}report_type'])!,
      reportDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}report_date'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      generatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}generated_at'])!,
    );
  }

  @override
  $AiCacheTable createAlias(String alias) {
    return $AiCacheTable(attachedDatabase, alias);
  }
}

class AiCacheData extends DataClass implements Insertable<AiCacheData> {
  final int id;
  final String reportType;
  final String reportDate;
  final String content;
  final int generatedAt;
  const AiCacheData(
      {required this.id,
      required this.reportType,
      required this.reportDate,
      required this.content,
      required this.generatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['report_type'] = Variable<String>(reportType);
    map['report_date'] = Variable<String>(reportDate);
    map['content'] = Variable<String>(content);
    map['generated_at'] = Variable<int>(generatedAt);
    return map;
  }

  AiCacheCompanion toCompanion(bool nullToAbsent) {
    return AiCacheCompanion(
      id: Value(id),
      reportType: Value(reportType),
      reportDate: Value(reportDate),
      content: Value(content),
      generatedAt: Value(generatedAt),
    );
  }

  factory AiCacheData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiCacheData(
      id: serializer.fromJson<int>(json['id']),
      reportType: serializer.fromJson<String>(json['reportType']),
      reportDate: serializer.fromJson<String>(json['reportDate']),
      content: serializer.fromJson<String>(json['content']),
      generatedAt: serializer.fromJson<int>(json['generatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'reportType': serializer.toJson<String>(reportType),
      'reportDate': serializer.toJson<String>(reportDate),
      'content': serializer.toJson<String>(content),
      'generatedAt': serializer.toJson<int>(generatedAt),
    };
  }

  AiCacheData copyWith(
          {int? id,
          String? reportType,
          String? reportDate,
          String? content,
          int? generatedAt}) =>
      AiCacheData(
        id: id ?? this.id,
        reportType: reportType ?? this.reportType,
        reportDate: reportDate ?? this.reportDate,
        content: content ?? this.content,
        generatedAt: generatedAt ?? this.generatedAt,
      );
  AiCacheData copyWithCompanion(AiCacheCompanion data) {
    return AiCacheData(
      id: data.id.present ? data.id.value : this.id,
      reportType:
          data.reportType.present ? data.reportType.value : this.reportType,
      reportDate:
          data.reportDate.present ? data.reportDate.value : this.reportDate,
      content: data.content.present ? data.content.value : this.content,
      generatedAt:
          data.generatedAt.present ? data.generatedAt.value : this.generatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiCacheData(')
          ..write('id: $id, ')
          ..write('reportType: $reportType, ')
          ..write('reportDate: $reportDate, ')
          ..write('content: $content, ')
          ..write('generatedAt: $generatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, reportType, reportDate, content, generatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiCacheData &&
          other.id == this.id &&
          other.reportType == this.reportType &&
          other.reportDate == this.reportDate &&
          other.content == this.content &&
          other.generatedAt == this.generatedAt);
}

class AiCacheCompanion extends UpdateCompanion<AiCacheData> {
  final Value<int> id;
  final Value<String> reportType;
  final Value<String> reportDate;
  final Value<String> content;
  final Value<int> generatedAt;
  const AiCacheCompanion({
    this.id = const Value.absent(),
    this.reportType = const Value.absent(),
    this.reportDate = const Value.absent(),
    this.content = const Value.absent(),
    this.generatedAt = const Value.absent(),
  });
  AiCacheCompanion.insert({
    this.id = const Value.absent(),
    required String reportType,
    required String reportDate,
    required String content,
    required int generatedAt,
  })  : reportType = Value(reportType),
        reportDate = Value(reportDate),
        content = Value(content),
        generatedAt = Value(generatedAt);
  static Insertable<AiCacheData> custom({
    Expression<int>? id,
    Expression<String>? reportType,
    Expression<String>? reportDate,
    Expression<String>? content,
    Expression<int>? generatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reportType != null) 'report_type': reportType,
      if (reportDate != null) 'report_date': reportDate,
      if (content != null) 'content': content,
      if (generatedAt != null) 'generated_at': generatedAt,
    });
  }

  AiCacheCompanion copyWith(
      {Value<int>? id,
      Value<String>? reportType,
      Value<String>? reportDate,
      Value<String>? content,
      Value<int>? generatedAt}) {
    return AiCacheCompanion(
      id: id ?? this.id,
      reportType: reportType ?? this.reportType,
      reportDate: reportDate ?? this.reportDate,
      content: content ?? this.content,
      generatedAt: generatedAt ?? this.generatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (reportType.present) {
      map['report_type'] = Variable<String>(reportType.value);
    }
    if (reportDate.present) {
      map['report_date'] = Variable<String>(reportDate.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (generatedAt.present) {
      map['generated_at'] = Variable<int>(generatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiCacheCompanion(')
          ..write('id: $id, ')
          ..write('reportType: $reportType, ')
          ..write('reportDate: $reportDate, ')
          ..write('content: $content, ')
          ..write('generatedAt: $generatedAt')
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CheckInsTable checkIns = $CheckInsTable(this);
  late final $AiCacheTable aiCache = $AiCacheTable(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [checkIns, aiCache, settingsTable];
}

typedef $$CheckInsTableCreateCompanionBuilder = CheckInsCompanion Function({
  Value<int> id,
  required String date,
  Value<double?> weightKg,
  Value<String> gymAttended,
  Value<String> workoutType,
  Value<bool> cardioDone,
  Value<int> stepCount,
  Value<bool> workoutDone,
  Value<bool> avoidedSugar,
  Value<bool> avoidedJunk,
  Value<bool> avoidedBiryaniFastFood,
  Value<bool> avoidedPorno,
  Value<bool> noInstagram,
  Value<bool> noReelsShorts,
  Value<bool> noDoomScrolling,
  Value<double> studyHours,
  Value<int> ddiaMins,
  Value<bool> leetcodeCompleted,
  Value<int> integrityScore,
  Value<bool> inRecoveryMode,
  Value<String?> recoveryReason,
  Value<int> cravingsResistedCount,
  Value<String?> dailyConversationPrompt,
  Value<String?> dailyConversationAnswer,
  Value<bool> isBootstrapRecord,
  Value<int> productivity,
  Value<double> waterLitres,
  Value<double> sleepHours,
  Value<int> mood,
  Value<String?> notes,
  required int createdAt,
  required int updatedAt,
});
typedef $$CheckInsTableUpdateCompanionBuilder = CheckInsCompanion Function({
  Value<int> id,
  Value<String> date,
  Value<double?> weightKg,
  Value<String> gymAttended,
  Value<String> workoutType,
  Value<bool> cardioDone,
  Value<int> stepCount,
  Value<bool> workoutDone,
  Value<bool> avoidedSugar,
  Value<bool> avoidedJunk,
  Value<bool> avoidedBiryaniFastFood,
  Value<bool> avoidedPorno,
  Value<bool> noInstagram,
  Value<bool> noReelsShorts,
  Value<bool> noDoomScrolling,
  Value<double> studyHours,
  Value<int> ddiaMins,
  Value<bool> leetcodeCompleted,
  Value<int> integrityScore,
  Value<bool> inRecoveryMode,
  Value<String?> recoveryReason,
  Value<int> cravingsResistedCount,
  Value<String?> dailyConversationPrompt,
  Value<String?> dailyConversationAnswer,
  Value<bool> isBootstrapRecord,
  Value<int> productivity,
  Value<double> waterLitres,
  Value<double> sleepHours,
  Value<int> mood,
  Value<String?> notes,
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

  ColumnFilters<String> get gymAttended => $composableBuilder(
      column: $table.gymAttended, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get workoutType => $composableBuilder(
      column: $table.workoutType, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get cardioDone => $composableBuilder(
      column: $table.cardioDone, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stepCount => $composableBuilder(
      column: $table.stepCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get workoutDone => $composableBuilder(
      column: $table.workoutDone, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get avoidedSugar => $composableBuilder(
      column: $table.avoidedSugar, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get avoidedJunk => $composableBuilder(
      column: $table.avoidedJunk, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get avoidedBiryaniFastFood => $composableBuilder(
      column: $table.avoidedBiryaniFastFood,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get avoidedPorno => $composableBuilder(
      column: $table.avoidedPorno, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get noInstagram => $composableBuilder(
      column: $table.noInstagram, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get noReelsShorts => $composableBuilder(
      column: $table.noReelsShorts, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get noDoomScrolling => $composableBuilder(
      column: $table.noDoomScrolling,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get studyHours => $composableBuilder(
      column: $table.studyHours, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ddiaMins => $composableBuilder(
      column: $table.ddiaMins, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get leetcodeCompleted => $composableBuilder(
      column: $table.leetcodeCompleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get integrityScore => $composableBuilder(
      column: $table.integrityScore,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get inRecoveryMode => $composableBuilder(
      column: $table.inRecoveryMode,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recoveryReason => $composableBuilder(
      column: $table.recoveryReason,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cravingsResistedCount => $composableBuilder(
      column: $table.cravingsResistedCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dailyConversationPrompt => $composableBuilder(
      column: $table.dailyConversationPrompt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dailyConversationAnswer => $composableBuilder(
      column: $table.dailyConversationAnswer,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isBootstrapRecord => $composableBuilder(
      column: $table.isBootstrapRecord,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get productivity => $composableBuilder(
      column: $table.productivity, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get waterLitres => $composableBuilder(
      column: $table.waterLitres, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get mood => $composableBuilder(
      column: $table.mood, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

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

  ColumnOrderings<String> get gymAttended => $composableBuilder(
      column: $table.gymAttended, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get workoutType => $composableBuilder(
      column: $table.workoutType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get cardioDone => $composableBuilder(
      column: $table.cardioDone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stepCount => $composableBuilder(
      column: $table.stepCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get workoutDone => $composableBuilder(
      column: $table.workoutDone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get avoidedSugar => $composableBuilder(
      column: $table.avoidedSugar,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get avoidedJunk => $composableBuilder(
      column: $table.avoidedJunk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get avoidedBiryaniFastFood => $composableBuilder(
      column: $table.avoidedBiryaniFastFood,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get avoidedPorno => $composableBuilder(
      column: $table.avoidedPorno,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get noInstagram => $composableBuilder(
      column: $table.noInstagram, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get noReelsShorts => $composableBuilder(
      column: $table.noReelsShorts,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get noDoomScrolling => $composableBuilder(
      column: $table.noDoomScrolling,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get studyHours => $composableBuilder(
      column: $table.studyHours, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ddiaMins => $composableBuilder(
      column: $table.ddiaMins, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get leetcodeCompleted => $composableBuilder(
      column: $table.leetcodeCompleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get integrityScore => $composableBuilder(
      column: $table.integrityScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get inRecoveryMode => $composableBuilder(
      column: $table.inRecoveryMode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recoveryReason => $composableBuilder(
      column: $table.recoveryReason,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cravingsResistedCount => $composableBuilder(
      column: $table.cravingsResistedCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dailyConversationPrompt => $composableBuilder(
      column: $table.dailyConversationPrompt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dailyConversationAnswer => $composableBuilder(
      column: $table.dailyConversationAnswer,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isBootstrapRecord => $composableBuilder(
      column: $table.isBootstrapRecord,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get productivity => $composableBuilder(
      column: $table.productivity,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get waterLitres => $composableBuilder(
      column: $table.waterLitres, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get mood => $composableBuilder(
      column: $table.mood, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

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

  GeneratedColumn<String> get gymAttended => $composableBuilder(
      column: $table.gymAttended, builder: (column) => column);

  GeneratedColumn<String> get workoutType => $composableBuilder(
      column: $table.workoutType, builder: (column) => column);

  GeneratedColumn<bool> get cardioDone => $composableBuilder(
      column: $table.cardioDone, builder: (column) => column);

  GeneratedColumn<int> get stepCount =>
      $composableBuilder(column: $table.stepCount, builder: (column) => column);

  GeneratedColumn<bool> get workoutDone => $composableBuilder(
      column: $table.workoutDone, builder: (column) => column);

  GeneratedColumn<bool> get avoidedSugar => $composableBuilder(
      column: $table.avoidedSugar, builder: (column) => column);

  GeneratedColumn<bool> get avoidedJunk => $composableBuilder(
      column: $table.avoidedJunk, builder: (column) => column);

  GeneratedColumn<bool> get avoidedBiryaniFastFood => $composableBuilder(
      column: $table.avoidedBiryaniFastFood, builder: (column) => column);

  GeneratedColumn<bool> get avoidedPorno => $composableBuilder(
      column: $table.avoidedPorno, builder: (column) => column);

  GeneratedColumn<bool> get noInstagram => $composableBuilder(
      column: $table.noInstagram, builder: (column) => column);

  GeneratedColumn<bool> get noReelsShorts => $composableBuilder(
      column: $table.noReelsShorts, builder: (column) => column);

  GeneratedColumn<bool> get noDoomScrolling => $composableBuilder(
      column: $table.noDoomScrolling, builder: (column) => column);

  GeneratedColumn<double> get studyHours => $composableBuilder(
      column: $table.studyHours, builder: (column) => column);

  GeneratedColumn<int> get ddiaMins =>
      $composableBuilder(column: $table.ddiaMins, builder: (column) => column);

  GeneratedColumn<bool> get leetcodeCompleted => $composableBuilder(
      column: $table.leetcodeCompleted, builder: (column) => column);

  GeneratedColumn<int> get integrityScore => $composableBuilder(
      column: $table.integrityScore, builder: (column) => column);

  GeneratedColumn<bool> get inRecoveryMode => $composableBuilder(
      column: $table.inRecoveryMode, builder: (column) => column);

  GeneratedColumn<String> get recoveryReason => $composableBuilder(
      column: $table.recoveryReason, builder: (column) => column);

  GeneratedColumn<int> get cravingsResistedCount => $composableBuilder(
      column: $table.cravingsResistedCount, builder: (column) => column);

  GeneratedColumn<String> get dailyConversationPrompt => $composableBuilder(
      column: $table.dailyConversationPrompt, builder: (column) => column);

  GeneratedColumn<String> get dailyConversationAnswer => $composableBuilder(
      column: $table.dailyConversationAnswer, builder: (column) => column);

  GeneratedColumn<bool> get isBootstrapRecord => $composableBuilder(
      column: $table.isBootstrapRecord, builder: (column) => column);

  GeneratedColumn<int> get productivity => $composableBuilder(
      column: $table.productivity, builder: (column) => column);

  GeneratedColumn<double> get waterLitres => $composableBuilder(
      column: $table.waterLitres, builder: (column) => column);

  GeneratedColumn<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => column);

  GeneratedColumn<int> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CheckInsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CheckInsTable,
    CheckIn,
    $$CheckInsTableFilterComposer,
    $$CheckInsTableOrderingComposer,
    $$CheckInsTableAnnotationComposer,
    $$CheckInsTableCreateCompanionBuilder,
    $$CheckInsTableUpdateCompanionBuilder,
    (CheckIn, BaseReferences<_$AppDatabase, $CheckInsTable, CheckIn>),
    CheckIn,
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
            Value<String> gymAttended = const Value.absent(),
            Value<String> workoutType = const Value.absent(),
            Value<bool> cardioDone = const Value.absent(),
            Value<int> stepCount = const Value.absent(),
            Value<bool> workoutDone = const Value.absent(),
            Value<bool> avoidedSugar = const Value.absent(),
            Value<bool> avoidedJunk = const Value.absent(),
            Value<bool> avoidedBiryaniFastFood = const Value.absent(),
            Value<bool> avoidedPorno = const Value.absent(),
            Value<bool> noInstagram = const Value.absent(),
            Value<bool> noReelsShorts = const Value.absent(),
            Value<bool> noDoomScrolling = const Value.absent(),
            Value<double> studyHours = const Value.absent(),
            Value<int> ddiaMins = const Value.absent(),
            Value<bool> leetcodeCompleted = const Value.absent(),
            Value<int> integrityScore = const Value.absent(),
            Value<bool> inRecoveryMode = const Value.absent(),
            Value<String?> recoveryReason = const Value.absent(),
            Value<int> cravingsResistedCount = const Value.absent(),
            Value<String?> dailyConversationPrompt = const Value.absent(),
            Value<String?> dailyConversationAnswer = const Value.absent(),
            Value<bool> isBootstrapRecord = const Value.absent(),
            Value<int> productivity = const Value.absent(),
            Value<double> waterLitres = const Value.absent(),
            Value<double> sleepHours = const Value.absent(),
            Value<int> mood = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
          }) =>
              CheckInsCompanion(
            id: id,
            date: date,
            weightKg: weightKg,
            gymAttended: gymAttended,
            workoutType: workoutType,
            cardioDone: cardioDone,
            stepCount: stepCount,
            workoutDone: workoutDone,
            avoidedSugar: avoidedSugar,
            avoidedJunk: avoidedJunk,
            avoidedBiryaniFastFood: avoidedBiryaniFastFood,
            avoidedPorno: avoidedPorno,
            noInstagram: noInstagram,
            noReelsShorts: noReelsShorts,
            noDoomScrolling: noDoomScrolling,
            studyHours: studyHours,
            ddiaMins: ddiaMins,
            leetcodeCompleted: leetcodeCompleted,
            integrityScore: integrityScore,
            inRecoveryMode: inRecoveryMode,
            recoveryReason: recoveryReason,
            cravingsResistedCount: cravingsResistedCount,
            dailyConversationPrompt: dailyConversationPrompt,
            dailyConversationAnswer: dailyConversationAnswer,
            isBootstrapRecord: isBootstrapRecord,
            productivity: productivity,
            waterLitres: waterLitres,
            sleepHours: sleepHours,
            mood: mood,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String date,
            Value<double?> weightKg = const Value.absent(),
            Value<String> gymAttended = const Value.absent(),
            Value<String> workoutType = const Value.absent(),
            Value<bool> cardioDone = const Value.absent(),
            Value<int> stepCount = const Value.absent(),
            Value<bool> workoutDone = const Value.absent(),
            Value<bool> avoidedSugar = const Value.absent(),
            Value<bool> avoidedJunk = const Value.absent(),
            Value<bool> avoidedBiryaniFastFood = const Value.absent(),
            Value<bool> avoidedPorno = const Value.absent(),
            Value<bool> noInstagram = const Value.absent(),
            Value<bool> noReelsShorts = const Value.absent(),
            Value<bool> noDoomScrolling = const Value.absent(),
            Value<double> studyHours = const Value.absent(),
            Value<int> ddiaMins = const Value.absent(),
            Value<bool> leetcodeCompleted = const Value.absent(),
            Value<int> integrityScore = const Value.absent(),
            Value<bool> inRecoveryMode = const Value.absent(),
            Value<String?> recoveryReason = const Value.absent(),
            Value<int> cravingsResistedCount = const Value.absent(),
            Value<String?> dailyConversationPrompt = const Value.absent(),
            Value<String?> dailyConversationAnswer = const Value.absent(),
            Value<bool> isBootstrapRecord = const Value.absent(),
            Value<int> productivity = const Value.absent(),
            Value<double> waterLitres = const Value.absent(),
            Value<double> sleepHours = const Value.absent(),
            Value<int> mood = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required int createdAt,
            required int updatedAt,
          }) =>
              CheckInsCompanion.insert(
            id: id,
            date: date,
            weightKg: weightKg,
            gymAttended: gymAttended,
            workoutType: workoutType,
            cardioDone: cardioDone,
            stepCount: stepCount,
            workoutDone: workoutDone,
            avoidedSugar: avoidedSugar,
            avoidedJunk: avoidedJunk,
            avoidedBiryaniFastFood: avoidedBiryaniFastFood,
            avoidedPorno: avoidedPorno,
            noInstagram: noInstagram,
            noReelsShorts: noReelsShorts,
            noDoomScrolling: noDoomScrolling,
            studyHours: studyHours,
            ddiaMins: ddiaMins,
            leetcodeCompleted: leetcodeCompleted,
            integrityScore: integrityScore,
            inRecoveryMode: inRecoveryMode,
            recoveryReason: recoveryReason,
            cravingsResistedCount: cravingsResistedCount,
            dailyConversationPrompt: dailyConversationPrompt,
            dailyConversationAnswer: dailyConversationAnswer,
            isBootstrapRecord: isBootstrapRecord,
            productivity: productivity,
            waterLitres: waterLitres,
            sleepHours: sleepHours,
            mood: mood,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CheckInsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CheckInsTable,
    CheckIn,
    $$CheckInsTableFilterComposer,
    $$CheckInsTableOrderingComposer,
    $$CheckInsTableAnnotationComposer,
    $$CheckInsTableCreateCompanionBuilder,
    $$CheckInsTableUpdateCompanionBuilder,
    (CheckIn, BaseReferences<_$AppDatabase, $CheckInsTable, CheckIn>),
    CheckIn,
    PrefetchHooks Function()>;
typedef $$AiCacheTableCreateCompanionBuilder = AiCacheCompanion Function({
  Value<int> id,
  required String reportType,
  required String reportDate,
  required String content,
  required int generatedAt,
});
typedef $$AiCacheTableUpdateCompanionBuilder = AiCacheCompanion Function({
  Value<int> id,
  Value<String> reportType,
  Value<String> reportDate,
  Value<String> content,
  Value<int> generatedAt,
});

class $$AiCacheTableFilterComposer
    extends Composer<_$AppDatabase, $AiCacheTable> {
  $$AiCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reportType => $composableBuilder(
      column: $table.reportType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reportDate => $composableBuilder(
      column: $table.reportDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get generatedAt => $composableBuilder(
      column: $table.generatedAt, builder: (column) => ColumnFilters(column));
}

class $$AiCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $AiCacheTable> {
  $$AiCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reportType => $composableBuilder(
      column: $table.reportType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reportDate => $composableBuilder(
      column: $table.reportDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get generatedAt => $composableBuilder(
      column: $table.generatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AiCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiCacheTable> {
  $$AiCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get reportType => $composableBuilder(
      column: $table.reportType, builder: (column) => column);

  GeneratedColumn<String> get reportDate => $composableBuilder(
      column: $table.reportDate, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<int> get generatedAt => $composableBuilder(
      column: $table.generatedAt, builder: (column) => column);
}

class $$AiCacheTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AiCacheTable,
    AiCacheData,
    $$AiCacheTableFilterComposer,
    $$AiCacheTableOrderingComposer,
    $$AiCacheTableAnnotationComposer,
    $$AiCacheTableCreateCompanionBuilder,
    $$AiCacheTableUpdateCompanionBuilder,
    (AiCacheData, BaseReferences<_$AppDatabase, $AiCacheTable, AiCacheData>),
    AiCacheData,
    PrefetchHooks Function()> {
  $$AiCacheTableTableManager(_$AppDatabase db, $AiCacheTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> reportType = const Value.absent(),
            Value<String> reportDate = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<int> generatedAt = const Value.absent(),
          }) =>
              AiCacheCompanion(
            id: id,
            reportType: reportType,
            reportDate: reportDate,
            content: content,
            generatedAt: generatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String reportType,
            required String reportDate,
            required String content,
            required int generatedAt,
          }) =>
              AiCacheCompanion.insert(
            id: id,
            reportType: reportType,
            reportDate: reportDate,
            content: content,
            generatedAt: generatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AiCacheTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AiCacheTable,
    AiCacheData,
    $$AiCacheTableFilterComposer,
    $$AiCacheTableOrderingComposer,
    $$AiCacheTableAnnotationComposer,
    $$AiCacheTableCreateCompanionBuilder,
    $$AiCacheTableUpdateCompanionBuilder,
    (AiCacheData, BaseReferences<_$AppDatabase, $AiCacheTable, AiCacheData>),
    AiCacheData,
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
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CheckInsTableTableManager get checkIns =>
      $$CheckInsTableTableManager(_db, _db.checkIns);
  $$AiCacheTableTableManager get aiCache =>
      $$AiCacheTableTableManager(_db, _db.aiCache);
  $$SettingsTableTableTableManager get settingsTable =>
      $$SettingsTableTableTableManager(_db, _db.settingsTable);
}

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'appDatabaseProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'59cce38d45eeaba199eddd097d8e149d66f9f3e1';
