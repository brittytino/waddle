// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkin_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CheckinNotifier)
final checkinProvider = CheckinNotifierFamily._();

final class CheckinNotifierProvider
    extends $NotifierProvider<CheckinNotifier, CheckinFormState> {
  CheckinNotifierProvider._(
      {required CheckinNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'checkinProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$checkinNotifierHash();

  @override
  String toString() {
    return r'checkinProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CheckinNotifier create() => CheckinNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CheckinFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CheckinFormState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CheckinNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$checkinNotifierHash() => r'84292a1f8bf9771e94b250c0df2801b30176d402';

final class CheckinNotifierFamily extends $Family
    with
        $ClassFamilyOverride<CheckinNotifier, CheckinFormState,
            CheckinFormState, CheckinFormState, String> {
  CheckinNotifierFamily._()
      : super(
          retry: null,
          name: r'checkinProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  CheckinNotifierProvider call(
    String dateIso,
  ) =>
      CheckinNotifierProvider._(argument: dateIso, from: this);

  @override
  String toString() => r'checkinProvider';
}

abstract class _$CheckinNotifier extends $Notifier<CheckinFormState> {
  late final _$args = ref.$arg as String;
  String get dateIso => _$args;

  CheckinFormState build(
    String dateIso,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CheckinFormState, CheckinFormState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<CheckinFormState, CheckinFormState>,
        CheckinFormState,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
