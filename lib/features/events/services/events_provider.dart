import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'events_service.dart';
import '../models/event_model.dart';
import '../../../core/services/mock_mode.dart';
import '../../../core/services/mock_data.dart';

final eventsServiceProvider = Provider<EventsService>((ref) => EventsService());

final allEventsProvider = StreamProvider<List<EventModel>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(MockData.events);
  }
  return ref.watch(eventsServiceProvider).getAllEvents();
});

final ongoingEventsListProvider = StreamProvider<List<EventModel>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(
      MockData.events.where((e) => e.status == EventStatus.ongoing).toList(),
    );
  }
  return ref.watch(eventsServiceProvider).getOngoingEvents();
});

final upcomingEventsListProvider = StreamProvider<List<EventModel>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(
      MockData.events.where((e) => e.status == EventStatus.upcoming).toList(),
    );
  }
  return ref.watch(eventsServiceProvider).getUpcomingEvents();
});

final eventByIdProvider = StreamProvider.family<EventModel?, String>((ref, eventId) {
  if (MockMode.enabled) {
    final event = MockData.events.where((e) => e.id == eventId).firstOrNull;
    return Stream.value(event);
  }
  return ref.watch(eventsServiceProvider).getEventById(eventId);
});

final teamEventsProvider = StreamProvider.family<List<EventModel>, String>((ref, teamId) {
  if (MockMode.enabled) {
    return Stream.value(
      MockData.events.where((e) => e.teamAId == teamId || e.teamBId == teamId).toList(),
    );
  }
  return ref.watch(eventsServiceProvider).getTeamEvents(teamId);
});
