import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'streams_service.dart';
import '../models/stream_model.dart';
import '../../../core/services/mock_mode.dart';
import '../../../core/services/mock_data.dart';

final streamsServiceProvider = Provider<StreamsService>((ref) => StreamsService());

final allStreamsProvider = StreamProvider<List<StreamModel>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(MockData.streams);
  }
  return ref.watch(streamsServiceProvider).getAllStreams();
});

final liveStreamsListProvider = StreamProvider<List<StreamModel>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(
      MockData.streams.where((s) => s.isLive == true).toList(),
    );
  }
  return ref.watch(streamsServiceProvider).getLiveStreams();
});

final upcomingStreamsProvider = StreamProvider<List<StreamModel>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(
      MockData.streams.where((s) => s.isLive != true).toList(),
    );
  }
  return ref.watch(streamsServiceProvider).getUpcomingStreams();
});

final streamByIdProvider = StreamProvider.family<StreamModel?, String>((ref, streamId) {
  if (MockMode.enabled) {
    final stream = MockData.streams.where((s) => s.id == streamId).firstOrNull;
    return Stream.value(stream);
  }
  return ref.watch(streamsServiceProvider).getStreamById(streamId);
});

final teamStreamsProvider = StreamProvider.family<List<StreamModel>, String>((ref, teamId) {
  if (MockMode.enabled) {
    return Stream.value(
      MockData.streams.where((s) => s.teamId == teamId).toList(),
    );
  }
  return ref.watch(streamsServiceProvider).getTeamStreams(teamId);
});

final streamChatProvider = StreamProvider.family<List<ChatMessage>, String>((ref, streamId) {
  if (MockMode.enabled) {
    return Stream.value(MockData.chatMessages);
  }
  return ref.watch(streamsServiceProvider).getStreamChat(streamId);
});
