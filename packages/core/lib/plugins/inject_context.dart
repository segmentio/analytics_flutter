import 'package:segment_analytics/analytics.dart';
import 'package:segment_analytics/event.dart';
import 'package:segment_analytics/plugin.dart';
import 'package:uuid/uuid.dart';

class InjectContext extends PlatformPlugin {
  InjectContext() : super(PluginType.before);

  final instanceId = const Uuid().v4();

  @override
  Future<RawEvent> execute(RawEvent event) async {
    // We need to get the Context in a concurrency safe mode to permit changes to make it in before we retrieve it
    final base = (await analytics!.state.context.state)!;
    // InjectUserInfo runs first, so userInfo already reflects this event's
    // identify() and any reset(). Traits are derived from it on every event
    // instead of using the startup snapshot.
    final userInfo = await analytics!.state.userInfo.state;
    // Copy so queued events don't share (and later mutate) one Context.
    final context = Context(
        base.app,
        base.device,
        ContextLibrary("analytics-flutter", Analytics.version()),
        base.locale,
        base.network,
        base.os,
        base.screen,
        base.timezone,
        userInfo.userTraits ?? UserTraits(),
        instanceId: instanceId,
        custom: Map<String, dynamic>.of(base.custom));
    event.context = context;
    return event;
  }
}
