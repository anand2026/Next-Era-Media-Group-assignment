import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../models/leaderboard_model.dart';
import '../services/leaderboard_provider.dart';

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: AppTheme.textSecondary,
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'Top Users'),
                Tab(text: 'Top Teams'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUsersLeaderboard(),
          _buildTeamsLeaderboard(),
        ],
      ),
    );
  }

  Widget _buildUsersLeaderboard() {
    final usersAsync = ref.watch(topUsersProvider);

    return usersAsync.when(
      data: (users) {
        if (users.isEmpty) {
          return _buildEmptyState('No users yet');
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(topUsersProvider);
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildTopThreeUsers(users.take(3).toList());
              }
              if (index - 1 < users.length && index > 3) {
                return _buildUserListItem(users[index - 1]);
              }
              return const SizedBox.shrink();
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => _buildEmptyState('Failed to load leaderboard'),
    );
  }

  Widget _buildTeamsLeaderboard() {
    final teamsAsync = ref.watch(topTeamsProvider);

    return teamsAsync.when(
      data: (teams) {
        if (teams.isEmpty) {
          return _buildEmptyState('No teams yet');
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(topTeamsProvider);
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: teams.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildTopThreeTeams(teams.take(3).toList());
              }
              if (index - 1 < teams.length && index > 3) {
                return _buildTeamListItem(teams[index - 1]);
              }
              return const SizedBox.shrink();
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => _buildEmptyState('Failed to load leaderboard'),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.leaderboard_outlined,
            size: 64,
            color: AppTheme.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildTopThreeUsers(List<LeaderboardEntrySupporting> users) {
    if (users.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd Place
          if (users.length > 1)
            _buildPodiumUser(users[1], 2)
          else
            const SizedBox(width: 100),

          // 1st Place
          if (users.isNotEmpty)
            _buildPodiumUser(users[0], 1)
          else
            const SizedBox(width: 120),

          // 3rd Place
          if (users.length > 2)
            _buildPodiumUser(users[2], 3)
          else
            const SizedBox(width: 100),
        ],
      ),
    );
  }

  Widget _buildPodiumUser(LeaderboardEntrySupporting user, int rank) {
    final isFirst = rank == 1;
    final color = rank == 1
        ? AppTheme.accentGold
        : rank == 2
            ? Colors.grey[400]!
            : const Color(0xFFCD7F32);

    return Column(
      children: [
        Container(
          width: isFirst ? 80 : 64,
          height: isFirst ? 80 : 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 3),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: isFirst ? 20 : 12,
              ),
            ],
          ),
          child: CircleAvatar(
            backgroundColor: AppTheme.surface,
            backgroundImage: user.photoUrl != null
                ? CachedNetworkImageProvider(user.photoUrl!)
                : null,
            child: user.photoUrl == null
                ? Text(
                    user.name?.substring(0, 1) ?? 'U',
                    style: TextStyle(
                      fontSize: isFirst ? 28 : 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            gradient: rank == 1
                ? AppTheme.goldGradient
                : LinearGradient(colors: [color, color.withValues(alpha: 0.8)]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                rank == 1
                    ? Icons.emoji_events
                    : rank == 2
                        ? Icons.workspace_premium
                        : Icons.military_tech,
                size: 14,
                color: rank == 1 ? Colors.black : Colors.white,
              ),
              const SizedBox(width: 4),
              Text(
                '#$rank',
                style: TextStyle(
                  color: rank == 1 ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: isFirst ? 100 : 80,
          child: Text(
            user.name ?? 'User',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: isFirst ? 14 : 12,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          '${user.totalEarnings ?? 0} credits',
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: isFirst ? 0 : 20),
      ],
    );
  }

  Widget _buildUserListItem(LeaderboardEntrySupporting user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.surfaceLight),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '#${user.rank}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.textMuted,
              ),
            ),
          ),
          CircleAvatar(
            radius: 20,
            backgroundColor: AppTheme.surfaceLight,
            backgroundImage: user.photoUrl != null
                ? CachedNetworkImageProvider(user.photoUrl!)
                : null,
            child: user.photoUrl == null
                ? Text(
                    user.name?.substring(0, 1) ?? 'U',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name ?? 'User',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${user.totalWins ?? 0} wins',
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${user.totalEarnings ?? 0}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentGold,
                ),
              ),
              const Text(
                'credits',
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopThreeTeams(List<TeamLeaderboardEntrySupporting> teams) {
    if (teams.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (teams.length > 1)
            _buildPodiumTeam(teams[1], 2)
          else
            const SizedBox(width: 100),

          if (teams.isNotEmpty)
            _buildPodiumTeam(teams[0], 1)
          else
            const SizedBox(width: 120),

          if (teams.length > 2)
            _buildPodiumTeam(teams[2], 3)
          else
            const SizedBox(width: 100),
        ],
      ),
    );
  }

  Widget _buildPodiumTeam(TeamLeaderboardEntrySupporting team, int rank) {
    final isFirst = rank == 1;
    final color = rank == 1
        ? AppTheme.accentGold
        : rank == 2
            ? Colors.grey[400]!
            : const Color(0xFFCD7F32);

    return GestureDetector(
      onTap: () {
        if (team.id != null) {
          context.push('/teams/${team.id}');
        }
      },
      child: Column(
        children: [
          Container(
            width: isFirst ? 80 : 64,
            height: isFirst ? 80 : 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 3),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.5),
                  blurRadius: isFirst ? 20 : 12,
                ),
              ],
            ),
            child: CircleAvatar(
              backgroundColor: AppTheme.surface,
              backgroundImage: team.logoUrl != null
                  ? CachedNetworkImageProvider(team.logoUrl!)
                  : null,
              child: team.logoUrl == null
                  ? Text(
                      team.name?.substring(0, 1) ?? 'T',
                      style: TextStyle(
                        fontSize: isFirst ? 28 : 22,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              gradient: rank == 1
                  ? AppTheme.goldGradient
                  : LinearGradient(colors: [color, color.withValues(alpha: 0.8)]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  rank == 1
                      ? Icons.emoji_events
                      : rank == 2
                          ? Icons.workspace_premium
                          : Icons.military_tech,
                  size: 14,
                  color: rank == 1 ? Colors.black : Colors.white,
                ),
                const SizedBox(width: 4),
                Text(
                  '#$rank',
                  style: TextStyle(
                    color: rank == 1 ? Colors.black : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: isFirst ? 100 : 80,
            child: Text(
              team.name ?? 'Team',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: isFirst ? 14 : 12,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${team.wins ?? 0} wins',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: isFirst ? 0 : 20),
        ],
      ),
    );
  }

  Widget _buildTeamListItem(TeamLeaderboardEntrySupporting team) {
    return GestureDetector(
      onTap: () {
        if (team.id != null) {
          context.push('/teams/${team.id}');
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.surfaceLight),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: Text(
                '#${team.rank}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMuted,
                ),
              ),
            ),
            CircleAvatar(
              radius: 20,
              backgroundColor: AppTheme.surfaceLight,
              backgroundImage: team.logoUrl != null
                  ? CachedNetworkImageProvider(team.logoUrl!)
                  : null,
              child: team.logoUrl == null
                  ? Text(
                      team.name?.substring(0, 1) ?? 'T',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    team.name ?? 'Team',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${team.followers ?? 0} followers',
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    const Icon(Icons.emoji_events, size: 14, color: AppTheme.success),
                    const SizedBox(width: 4),
                    Text(
                      '${team.wins ?? 0}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.success,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${((team.winRate ?? 0) * 100).toStringAsFixed(0)}% win',
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
