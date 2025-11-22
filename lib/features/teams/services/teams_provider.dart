import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'teams_service.dart';
import '../models/team_model.dart';
import '../../auth/services/auth_provider.dart';
import '../../../core/services/mock_mode.dart';
import '../../../core/services/mock_data.dart';

final teamsServiceProvider = Provider<TeamsService>((ref) => TeamsService());

final allTeamsProvider = StreamProvider<List<TeamModel>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(MockData.teams);
  }
  return ref.watch(teamsServiceProvider).getAllTeams();
});

final teamByIdProvider = StreamProvider.family<TeamModel?, String>((ref, teamId) {
  if (MockMode.enabled) {
    final team = MockData.teams.where((t) => t.id == teamId).firstOrNull;
    return Stream.value(team);
  }
  return ref.watch(teamsServiceProvider).getTeamById(teamId);
});

final searchTeamsProvider = FutureProvider.family<List<TeamModel>, String>((ref, query) async {
  if (query.isEmpty) return [];
  if (MockMode.enabled) {
    return MockData.teams
        .where((t) => t.name?.toLowerCase().contains(query.toLowerCase()) ?? false)
        .toList();
  }
  return ref.watch(teamsServiceProvider).searchTeams(query);
});

class FollowNotifier extends StateNotifier<Set<String>> {
  final TeamsService _service;
  final String? _userId;

  FollowNotifier(this._service, this._userId) : super({}) {
    if (MockMode.enabled) {
      state = {'team_1', 'team_2'}; // Default followed teams in mock mode
    }
  }

  Future<void> loadFollowing() async {
    if (MockMode.enabled) return;
    if (_userId == null) return;
    final firestore = FirebaseFirestore.instance;
    final doc = await firestore.collection('users').doc(_userId).get();
    if (doc.exists) {
      final following = (doc.data()?['following'] as List<dynamic>?) ?? [];
      state = following.cast<String>().toSet();
    }
  }

  Future<void> toggleFollow(String teamId) async {
    if (MockMode.enabled) {
      if (state.contains(teamId)) {
        state = {...state}..remove(teamId);
      } else {
        state = {...state, teamId};
      }
      return;
    }

    if (_userId == null) return;

    if (state.contains(teamId)) {
      await _service.unfollowTeam(_userId, teamId);
      state = {...state}..remove(teamId);
    } else {
      await _service.followTeam(_userId, teamId);
      state = {...state, teamId};
    }
  }

  bool isFollowing(String teamId) => state.contains(teamId);
}

final followNotifierProvider = StateNotifierProvider<FollowNotifier, Set<String>>((ref) {
  final service = ref.watch(teamsServiceProvider);
  final authState = ref.watch(authStateProvider);
  final userId = MockMode.enabled ? 'mock_user_123' : authState.valueOrNull?.uid;
  final notifier = FollowNotifier(service, userId);
  if (!MockMode.enabled) {
    notifier.loadFollowing();
  }
  return notifier;
});
