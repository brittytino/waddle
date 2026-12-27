// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ProgressNotifier)
final progressProvider = ProgressNotifierProvider._();

final class ProgressNotifierProvider
    extends $AsyncNotifierProvider<ProgressNotifier, ProgressScreenState> {
  ProgressNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'progressProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$progressNotifierHash();

  @$internal
  @override
  ProgressNotifier create() => ProgressNotifier();
}

String _$progressNotifierHash() => r'7c63615f7bdf92a90f48b2abce30376ca64a266f';

abstract class _$ProgressNotifier extends $AsyncNotifier<ProgressScreenState> {
  FutureOr<ProgressScreenState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ProgressScreenState>, ProgressScreenState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<ProgressScreenState>, ProgressScreenState>,
        AsyncValue<ProgressScreenState>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
