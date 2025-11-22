import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../events/models/event_model.dart';
import '../services/betting_provider.dart';
import 'bet_result_screen.dart';

class BettingSheet extends ConsumerStatefulWidget {
  final EventModel event;

  const BettingSheet({super.key, required this.event});

  @override
  ConsumerState<BettingSheet> createState() => _BettingSheetState();
}

class _BettingSheetState extends ConsumerState<BettingSheet> {
  String? _selectedTeamId;
  String? _selectedTeamName;
  double _stake = 100;
  final double _minStake = 10;
  final double _maxStake = 1000;

  double get _selectedOdds {
    if (_selectedTeamId == widget.event.teamAId) {
      return widget.event.oddsTeamA ?? 1.5;
    } else if (_selectedTeamId == widget.event.teamBId) {
      return widget.event.oddsTeamB ?? 1.5;
    }
    return 1.5;
  }

  int get _potentialReward => (_stake * _selectedOdds).round();

  @override
  Widget build(BuildContext context) {
    final bettingState = ref.watch(bettingNotifierProvider);

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: AppTheme.goldGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.casino,
                          color: Colors.black,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Place Your Bet',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'No loss betting - You only gain!',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Select Team
                  Text(
                    'Select Team',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildTeamOption(
                          teamId: widget.event.teamAId,
                          teamName: widget.event.teamAName ?? 'Team A',
                          odds: widget.event.oddsTeamA ?? 1.5,
                          color: AppTheme.primary,
                          isSelected: _selectedTeamId == widget.event.teamAId,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTeamOption(
                          teamId: widget.event.teamBId,
                          teamName: widget.event.teamBName ?? 'Team B',
                          odds: widget.event.oddsTeamB ?? 1.5,
                          color: AppTheme.accent,
                          isSelected: _selectedTeamId == widget.event.teamBId,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Stake Slider
                  Text(
                    'Stake Amount',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppTheme.cardGradient,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.surfaceLight),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${_stake.round()}',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.accentGold,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'Credits',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: AppTheme.primary,
                            inactiveTrackColor: AppTheme.surfaceLight,
                            thumbColor: AppTheme.accentGold,
                            overlayColor: AppTheme.accentGold.withValues(alpha: 0.2),
                            trackHeight: 8,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
                          ),
                          child: Slider(
                            value: _stake,
                            min: _minStake,
                            max: _maxStake,
                            divisions: ((_maxStake - _minStake) / 10).round(),
                            onChanged: (value) {
                              setState(() => _stake = value);
                            },
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_minStake.round()}',
                              style: const TextStyle(color: AppTheme.textMuted),
                            ),
                            Text(
                              '${_maxStake.round()}',
                              style: const TextStyle(color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Quick Stakes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [50, 100, 250, 500].map((amount) {
                      return GestureDetector(
                        onTap: () => setState(() => _stake = amount.toDouble()),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _stake == amount
                                ? AppTheme.primary.withValues(alpha: 0.2)
                                : AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(20),
                            border: _stake == amount
                                ? Border.all(color: AppTheme.primary)
                                : null,
                          ),
                          child: Text(
                            '$amount',
                            style: TextStyle(
                              color: _stake == amount
                                  ? AppTheme.primary
                                  : AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // Potential Winnings
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.success.withValues(alpha: 0.1),
                          AppTheme.success.withValues(alpha: 0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Potential Winnings',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.emoji_events,
                                  color: AppTheme.accentGold,
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '+$_potentialReward Credits',
                                  style: const TextStyle(
                                    color: AppTheme.success,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.success.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${_selectedOdds}x',
                            style: const TextStyle(
                              color: AppTheme.success,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Confirm Button
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: _selectedTeamId != null
                            ? AppTheme.goldGradient
                            : null,
                        color: _selectedTeamId == null
                            ? AppTheme.surfaceLight
                            : null,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: _selectedTeamId != null
                            ? [
                                BoxShadow(
                                  color: AppTheme.accentGold.withValues(alpha: 0.4),
                                  blurRadius: 12,
                                ),
                              ]
                            : null,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _selectedTeamId == null || bettingState.isLoading
                              ? null
                              : () => _placeBet(),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: bettingState.isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.black,
                                      ),
                                    )
                                  : Text(
                                      _selectedTeamId == null
                                          ? 'SELECT A TEAM'
                                          : 'CONFIRM BET',
                                      style: TextStyle(
                                        color: _selectedTeamId != null
                                            ? Colors.black
                                            : AppTheme.textMuted,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // No Loss Disclaimer
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shield,
                          size: 14,
                          color: AppTheme.success,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'No credits deducted - Risk free betting!',
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamOption({
    required String? teamId,
    required String teamName,
    required double odds,
    required Color color,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTeamId = teamId;
          _selectedTeamName = teamName;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : AppTheme.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : AppTheme.surfaceLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.2),
              ),
              child: Center(
                child: Text(
                  teamName.substring(0, 1),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              teamName,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${odds}x',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            if (isSelected) ...[
              const SizedBox(height: 8),
              Icon(Icons.check_circle, color: color, size: 20),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _placeBet() async {
    if (_selectedTeamId == null) return;

    await ref.read(bettingNotifierProvider.notifier).placeBet(
      eventId: widget.event.id!,
      eventTitle: widget.event.title ?? 'Event',
      teamId: _selectedTeamId!,
      teamName: _selectedTeamName ?? 'Team',
      stake: _stake.round(),
      odds: _selectedOdds,
      potentialReward: _potentialReward,
    );

    final bettingState = ref.read(bettingNotifierProvider);
    if (bettingState.hasValue && mounted) {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BetResultScreen(
            isWin: true,
            teamName: _selectedTeamName ?? 'Team',
            stake: _stake.round(),
            potentialReward: _potentialReward,
            isPending: true,
          ),
        ),
      );
    } else if (bettingState.hasError && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to place bet: ${bettingState.error}'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }
}
