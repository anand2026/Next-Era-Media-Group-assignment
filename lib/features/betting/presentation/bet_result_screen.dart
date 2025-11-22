import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:math';

import '../../../app/theme.dart';

class BetResultScreen extends StatefulWidget {
  final bool isWin;
  final String teamName;
  final int stake;
  final int potentialReward;
  final bool isPending;

  const BetResultScreen({
    super.key,
    required this.isWin,
    required this.teamName,
    required this.stake,
    required this.potentialReward,
    this.isPending = false,
  });

  @override
  State<BetResultScreen> createState() => _BetResultScreenState();
}

class _BetResultScreenState extends State<BetResultScreen>
    with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
      ),
    );

    _animationController.forward();
    if (widget.isWin || widget.isPending) {
      _confettiController.play();
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: widget.isPending
                    ? [
                        AppTheme.accentGold.withValues(alpha: 0.2),
                        AppTheme.background,
                      ]
                    : widget.isWin
                        ? [
                            AppTheme.success.withValues(alpha: 0.2),
                            AppTheme.background,
                          ]
                        : [
                            AppTheme.error.withValues(alpha: 0.1),
                            AppTheme.background,
                          ],
              ),
            ),
          ),

          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              blastDirectionality: BlastDirectionality.explosive,
              maxBlastForce: 20,
              minBlastForce: 8,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.2,
              colors: const [
                AppTheme.primary,
                AppTheme.accent,
                AppTheme.accentGold,
                AppTheme.success,
                Colors.white,
              ],
            ),
          ),

          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Close button
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      style: IconButton.styleFrom(
                        backgroundColor: AppTheme.surfaceLight,
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Result Icon
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: widget.isPending
                            ? AppTheme.goldGradient
                            : widget.isWin
                                ? LinearGradient(
                                    colors: [AppTheme.success, AppTheme.accent],
                                  )
                                : LinearGradient(
                                    colors: [AppTheme.error, AppTheme.warning],
                                  ),
                        boxShadow: [
                          BoxShadow(
                            color: (widget.isPending
                                    ? AppTheme.accentGold
                                    : widget.isWin
                                        ? AppTheme.success
                                        : AppTheme.error)
                                .withValues(alpha: 0.5),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.isPending
                            ? Icons.hourglass_top_rounded
                            : widget.isWin
                                ? Icons.emoji_events_rounded
                                : Icons.sentiment_dissatisfied_rounded,
                        size: 80,
                        color: widget.isPending ? Colors.black : Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Title
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Text(
                      widget.isPending
                          ? 'Bet Placed!'
                          : widget.isWin
                              ? 'You Won!'
                              : 'Better Luck Next Time!',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: widget.isPending
                            ? AppTheme.accentGold
                            : widget.isWin
                                ? AppTheme.success
                                : AppTheme.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 12),

                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Text(
                      widget.isPending
                          ? 'Good luck with your bet on ${widget.teamName}!'
                          : widget.isWin
                              ? 'Congratulations! ${widget.teamName} won!'
                              : 'No worries - no credits were deducted!',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Stats Card
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: AppTheme.cardGradient,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.surfaceLight),
                      ),
                      child: Column(
                        children: [
                          _buildStatRow(
                            'Team Selected',
                            widget.teamName,
                            Icons.groups,
                          ),
                          const Divider(color: AppTheme.surfaceLight, height: 24),
                          _buildStatRow(
                            'Stake',
                            '${widget.stake} Credits',
                            Icons.monetization_on,
                          ),
                          if (widget.isPending || widget.isWin) ...[
                            const Divider(color: AppTheme.surfaceLight, height: 24),
                            _buildStatRow(
                              widget.isPending ? 'Potential Reward' : 'Won',
                              '+${widget.potentialReward} Credits',
                              Icons.emoji_events,
                              valueColor: AppTheme.success,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Action Button
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.isPending
                              ? AppTheme.accentGold
                              : widget.isWin
                                  ? AppTheme.success
                                  : AppTheme.primary,
                          foregroundColor: widget.isPending ? Colors.black : Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          widget.isPending ? 'View My Bets' : 'Continue',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),

                  if (!widget.isWin && !widget.isPending) ...[
                    const SizedBox(height: 16),
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shield,
                            size: 16,
                            color: AppTheme.success,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Zero credits lost - Keep playing!',
                            style: TextStyle(
                              color: AppTheme.success,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon, {Color? valueColor}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: valueColor ?? AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
