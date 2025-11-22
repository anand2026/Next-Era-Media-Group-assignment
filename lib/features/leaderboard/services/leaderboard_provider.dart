import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'leaderboard_service.dart';
import '../models/leaderboard_model.dart';
import '../../../core/services/mock_mode.dart';
import '../../../core/services/mock_data.dart';

final leaderboardServiceProvider = Provider<LeaderboardService>((ref) {
  return LeaderboardService();
});

final topUsersProvider = StreamProvider<List<LeaderboardEntrySupporting>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(MockData.topUsers);
  }
  return ref.watch(leaderboardServiceProvider).getTopUsersStream(limit: 20);
});

final topTeamsProvider = StreamProvider<List<TeamLeaderboardEntrySupporting>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(MockData.topTeams);
  }
  return ref.watch(leaderboardServiceProvider).getTopTeamsStream(limit: 20);
});
