// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(mockNoticeApi)
final mockNoticeApiProvider = MockNoticeApiProvider._();

final class MockNoticeApiProvider
    extends $FunctionalProvider<MockNoticeApi, MockNoticeApi, MockNoticeApi>
    with $Provider<MockNoticeApi> {
  MockNoticeApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockNoticeApiProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockNoticeApiHash();

  @$internal
  @override
  $ProviderElement<MockNoticeApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MockNoticeApi create(Ref ref) {
    return mockNoticeApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockNoticeApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockNoticeApi>(value),
    );
  }
}

String _$mockNoticeApiHash() => r'14ceb402eb66da5c2fdee6f0e2f57f6d44d48e45';

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

final class NoticeRepositoryProvider
    extends
        $FunctionalProvider<
          NoticeRepository,
          NoticeRepository,
          NoticeRepository
        >
    with $Provider<NoticeRepository> {
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeRepository create(Ref ref) {
    return noticeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeRepository>(value),
    );
  }
}

String _$noticeRepositoryHash() => r'7573b6987df2c52a4b3bee850857936d77b7e537';

@ProviderFor(NoticeController)
final noticeControllerProvider = NoticeControllerProvider._();

final class NoticeControllerProvider
    extends $AsyncNotifierProvider<NoticeController, List<Notice>> {
  NoticeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeControllerHash();

  @$internal
  @override
  NoticeController create() => NoticeController();
}

String _$noticeControllerHash() => r'84a942253ea0574ed874fc96891ed704e0decb43';

abstract class _$NoticeController extends $AsyncNotifier<List<Notice>> {
  FutureOr<List<Notice>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Notice>>, List<Notice>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Notice>>, List<Notice>>,
              AsyncValue<List<Notice>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NoticeFilter)
final noticeFilterProvider = NoticeFilterProvider._();

final class NoticeFilterProvider
    extends $NotifierProvider<NoticeFilter, String> {
  NoticeFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeFilterHash();

  @$internal
  @override
  NoticeFilter create() => NoticeFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$noticeFilterHash() => r'9dac6d3b4a80e46167a05760bffced8f469773c6';

abstract class _$NoticeFilter extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ExpandedNotice)
final expandedNoticeProvider = ExpandedNoticeProvider._();

final class ExpandedNoticeProvider
    extends $NotifierProvider<ExpandedNotice, String?> {
  ExpandedNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expandedNoticeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expandedNoticeHash();

  @$internal
  @override
  ExpandedNotice create() => ExpandedNotice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$expandedNoticeHash() => r'5f8a7a6b1d2f64b98d88dd1354ed7f2b0dc0b857';

abstract class _$ExpandedNotice extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
