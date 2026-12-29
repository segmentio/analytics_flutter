// test/inject_token_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:segment_analytics/analytics.dart';
import 'package:segment_analytics/analytics_platform_interface.dart';
import 'package:segment_analytics/event.dart';
import 'package:segment_analytics/plugins/inject_context.dart';
import 'package:segment_analytics/state.dart';

import '../mocks/mocks.dart';


void main() {
  String writeKey = '123';
  List<RawEvent> batch = [
    TrackEvent("Event 1"),
    TrackEvent("Event 2"),
    TrackEvent("Event 3"),
  ];
  group('InjectContext Tests', () {
    late InjectContext injectContext;

    setUp(() async {
      AnalyticsPlatform.instance = MockPlatform();
    });
 
    test('should inject token into event context', () async {
      final httpClient = Mocks.httpClient();
      when(httpClient.settingsFor(writeKey))
          .thenAnswer((_) => Future.value(SegmentAPISettings({})));
      when(httpClient.startBatchUpload(writeKey, batch))
          .thenAnswer((_) => Future.value(true));
      Analytics analytics = Analytics(
          Configuration("123",
              trackApplicationLifecycleEvents: false,
              appStateStream: () => Mocks.streamSubscription()),
          Mocks.store(),
          httpClient: (_) => httpClient);
      await analytics.init();

      injectContext = InjectContext();
      // ignore: invalid_use_of_protected_member
      injectContext.pAnalytics = analytics;

      final resultEvent = await injectContext.execute(TrackEvent("Test"));

      expect(resultEvent.context!.instanceId, isNotNull);
    });

    test('context.traits follows userInfo across identify and reset',
        () async {
      final httpClient = Mocks.httpClient();
      when(httpClient.settingsFor(writeKey))
          .thenAnswer((_) => Future.value(SegmentAPISettings({})));
      Analytics analytics = Analytics(
          Configuration("123",
              trackApplicationLifecycleEvents: false,
              appStateStream: () => Mocks.streamSubscription()),
          Mocks.store(),
          httpClient: (_) => httpClient);
      await analytics.init();

      injectContext = InjectContext();
      // ignore: invalid_use_of_protected_member
      injectContext.pAnalytics = analytics;

      final anonId = (await analytics.state.userInfo.state).anonymousId;
      analytics.state.userInfo.setState(UserInfo(anonId,
          userId: 'bob', userTraits: UserTraits(email: 'bob@example.com')));
      final afterIdentify = await injectContext.execute(TrackEvent("A"));
      expect(afterIdentify.context!.traits.email, 'bob@example.com');

      await analytics.reset();
      final afterReset = await injectContext.execute(TrackEvent("B"));
      expect(afterReset.context!.traits.email, isNull);
      // Earlier event keeps its own snapshot.
      expect(afterIdentify.context!.traits.email, 'bob@example.com');
    });
  });
}
