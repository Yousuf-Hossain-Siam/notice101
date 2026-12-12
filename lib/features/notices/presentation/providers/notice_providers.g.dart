// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_providers.dart';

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
        isAutoDispose: false,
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

String _$mockNoticeApiHash() => r'a62d12d3761420cad1c93d707fff186598858dba';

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
        isAutoDispose: false,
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

String _$noticeRepositoryHash() => r'aad34b926b6dc7164a6df30b028c4a33aeec9617';
