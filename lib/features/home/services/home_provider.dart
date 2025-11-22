import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'home_service.dart';
import '../../events/models/event_model.dart';
import '../../teams/models/team_model.dart';
import '../../streams/models/stream_model.dart';
import '../../../core/services/mock_mode.dart';
import '../../../core/services/mock_data.dart';

final homeServiceProvider = Provider<HomeService>((ref) => HomeService());

final ongoingEventsProvider = StreamProvider<List<EventModel>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(
      MockData.events.where((e) => e.status == EventStatus.ongoing).toList(),
    );
  }
  return ref.watch(homeServiceProvider).getOngoingEvents();
});

final trendingTeamsProvider = StreamProvider<List<TeamModel>>((ref) {
  if (MockMode.enabled) {
    final teams = List<TeamModel>.from(MockData.teams);
    teams.sort((a, b) => (b.followersCount ?? 0).compareTo(a.followersCount ?? 0));
    return Stream.value(teams.take(10).toList());
  }
  return ref.watch(homeServiceProvider).getTrendingTeams();
});

final liveStreamsProvider = StreamProvider<List<StreamModel>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(
      MockData.streams.where((s) => s.isLive == true).toList(),
    );
  }
  return ref.watch(homeServiceProvider).getLiveStreams();
});

final upcomingEventsProvider = FutureProvider<List<EventModel>>((ref) async {
  if (MockMode.enabled) {
    return MockData.events.where((e) => e.status == EventStatus.upcoming).toList();
  }
  return ref.watch(homeServiceProvider).getUpcomingEvents();
});
