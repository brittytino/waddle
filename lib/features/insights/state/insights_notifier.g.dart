// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insights_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(InsightsNotifier)
final insightsProvider = InsightsNotifierProvider._();

final class InsightsNotifierProvider
    extends $AsyncNotifierProvider<InsightsNotifier, InsightsScreenState> {
  InsightsNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'insightsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$insightsNotifierHash();

  @$internal
  @override
  InsightsNotifier create() => InsightsNotifier();
}

String _$insightsNotifierHash() => r'767d835460375c01dad34dafe52bb19e2d02ba2a';

abstract class _$InsightsNotifier extends $AsyncNotifier<InsightsScreenState> {
  FutureOr<InsightsScreenState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<InsightsScreenState>, InsightsScreenState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<InsightsScreenState>, InsightsScreenState>,
        AsyncValue<InsightsScreenState>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
