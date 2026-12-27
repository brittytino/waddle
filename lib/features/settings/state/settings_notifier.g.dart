// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SettingsNotifier)
final settingsProvider = SettingsNotifierProvider._();

final class SettingsNotifierProvider
    extends $AsyncNotifierProvider<SettingsNotifier, SettingsScreenState> {
  SettingsNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'settingsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$settingsNotifierHash();

  @$internal
  @override
  SettingsNotifier create() => SettingsNotifier();
}

String _$settingsNotifierHash() => r'f2bb8ce8e50549332672d22117a86b3293a512c8';

abstract class _$SettingsNotifier extends $AsyncNotifier<SettingsScreenState> {
  FutureOr<SettingsScreenState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<SettingsScreenState>, SettingsScreenState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<SettingsScreenState>, SettingsScreenState>,
        AsyncValue<SettingsScreenState>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
