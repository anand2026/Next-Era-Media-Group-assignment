import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'betting_service.dart';
import '../models/bet_model.dart';
import '../../../core/services/mock_mode.dart';
import '../../../core/services/mock_data.dart';

final bettingServiceProvider = Provider<BettingService>((ref) => BettingService());

final userBetsProvider = StreamProvider<List<BetModel>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(MockData.userBets);
  }
  return ref.watch(bettingServiceProvider).getUserBets();
});

final activeBetsProvider = FutureProvider<List<BetModel>>((ref) async {
  if (MockMode.enabled) {
    return MockData.userBets.where((b) => b.status == BetStatus.active).toList();
  }
  return ref.watch(bettingServiceProvider).getActiveBets();
});

class BettingNotifier extends StateNotifier<AsyncValue<BetModel?>> {
  final BettingService _bettingService;

  BettingNotifier(this._bettingService) : super(const AsyncValue.data(null));

  Future<void> placeBet({
    required String eventId,
    required String eventTitle,
    required String teamId,
    required String teamName,
    required int stake,
    required double odds,
    required int potentialReward,
  }) async {
    state = const AsyncValue.loading();

    if (MockMode.enabled) {
      // Simulate a short delay for mock mode
      await Future.delayed(const Duration(milliseconds: 500));
      final mockBet = BetModel(
        id: 'mock_bet_${DateTime.now().millisecondsSinceEpoch}',
        eventId: eventId,
        eventTitle: eventTitle,
        teamId: teamId,
        teamName: teamName,
        stake: stake,
        odds: odds,
        potentialReward: potentialReward,
        status: BetStatus.active,
        placedAt: DateTime.now(),
      );
      state = AsyncValue.data(mockBet);
      return;
    }

    state = await AsyncValue.guard(() => _bettingService.placeBet(
      eventId: eventId,
      eventTitle: eventTitle,
      teamId: teamId,
      teamName: teamName,
      stake: stake,
      odds: odds,
      potentialReward: potentialReward,
    ));
  }

  Future<void> settleBet({
    required String betId,
    required bool isWinner,
    required int reward,
  }) async {
    if (MockMode.enabled) return;
    await _bettingService.settleBet(
      betId: betId,
      isWinner: isWinner,
      reward: reward,
    );
  }
}

final bettingNotifierProvider = StateNotifierProvider<BettingNotifier, AsyncValue<BetModel?>>((ref) {
  return BettingNotifier(ref.watch(bettingServiceProvider));
});
