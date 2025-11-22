import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../app/theme.dart';
import '../../../app/theme_provider.dart';
import '../../../app/routes.dart';
import '../services/home_provider.dart';
import '../../events/models/event_model.dart';
import '../../teams/models/team_model.dart';
import '../../streams/models/stream_model.dart';
import '../../auth/services/auth_provider.dart';
import '../../auth/services/daily_login_provider.dart';
import '../../auth/presentation/daily_login_dialog.dart';
import '../../../core/widgets/shimmer_loading.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _hasShownDailyLoginDialog = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasShownDailyLoginDialog) {
        _checkDailyLoginReward();
      }
    });
  }

  Future<void> _checkDailyLoginReward() async {
    final userAsync = ref.read(currentUserProvider);

    userAsync.when(
      data: (user) async {
        if (user != null && user.id != null) {
          final reward = await ref.read(dailyLoginRewardProvider(user.id!).future);

          if (reward != null && mounted) {
            _hasShownDailyLoginDialog = true;
            DailyLoginDialog.show(
              context,
              streak: reward['streak'] as int,
              credits: reward['credits'] as int,
              message: reward['message'] as String,
              isConsecutive: reward['isConsecutive'] as bool,
            );

            ref.invalidate(currentUserProvider);
          }
        }
      },
      loading: () {},
      error: (_, __) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.casino_rounded, size: 20),
            ),
            const SizedBox(width: 12),
            const Text('Next Era'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => _showSearchDialog(context),
          ),
          Consumer(
            builder: (context, ref, child) {
              final themeMode = ref.watch(themeProvider);
              final isDark = themeMode == ThemeMode.dark;
              return IconButton(
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () {
                  ref.read(themeProvider.notifier).toggleTheme();
                },
                tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push(AppRouteEndpoints.notifications),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(ongoingEventsProvider);
          ref.invalidate(trendingTeamsProvider);
          ref.invalidate(liveStreamsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildLiveStreamsSection(context, ref),
              const SizedBox(height: 24),
              _buildOngoingEventsSection(context, ref),
              const SizedBox(height: 24),
              _buildTrendingTeamsSection(context, ref),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiveStreamsSection(BuildContext context, WidgetRef ref) {
    final liveStreams = ref.watch(liveStreamsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.live,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 8, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Now Streaming',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        liveStreams.when(
          data: (streams) {
            if (streams.isEmpty) {
              return _buildEmptyLiveStreams();
            }
            return CarouselSlider.builder(
              itemCount: streams.length,
              itemBuilder: (context, index, _) {
                return _buildLiveStreamCard(context, streams[index]);
              },
              options: CarouselOptions(
                height: 200,
                viewportFraction: 0.85,
                enlargeCenterPage: true,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 5),
              ),
            );
          },
          loading: () => const ShimmerCarousel(),
          error: (_, __) => _buildEmptyLiveStreams(),
        ),
      ],
    );
  }

  Widget _buildEmptyLiveStreams() {
    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceLight),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.live_tv_outlined, size: 48, color: AppTheme.textMuted),
            SizedBox(height: 12),
            Text(
              'No Live Streams',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            Text(
              'Check back later for live content',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveStreamCard(BuildContext context, StreamModel stream) {
    return GestureDetector(
      onTap: () => context.push('/streams/${stream.id}'),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: stream.thumbnailUrl != null
              ? DecorationImage(
                  image: CachedNetworkImageProvider(stream.thumbnailUrl!),
                  fit: BoxFit.cover,
                )
              : null,
          gradient: stream.thumbnailUrl == null ? AppTheme.cardGradient : null,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.8),
              ],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.live,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, size: 6, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(Icons.visibility, size: 14, color: Colors.white70),
                      const SizedBox(width: 4),
                      Text(
                        '${stream.viewerCount ?? 0}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                stream.title ?? 'Live Stream',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (stream.teamName != null) ...[
                const SizedBox(height: 4),
                Text(
                  stream.teamName!,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOngoingEventsSection(BuildContext context, WidgetRef ref) {
    final events = ref.watch(ongoingEventsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ongoing Challenges',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              TextButton(
                onPressed: () {},
                child: const Text('See All'),
              ),
            ],
          ),
        ),
        events.when(
          data: (eventList) {
            if (eventList.isEmpty) {
              return _buildEmptyEvents();
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: eventList.length > 5 ? 5 : eventList.length,
              itemBuilder: (context, index) {
                return _buildEventCard(context, eventList[index]);
              },
            );
          },
          loading: () => const ShimmerList(count: 3),
          error: (_, __) => _buildEmptyEvents(),
        ),
      ],
    );
  }

  Widget _buildEmptyEvents() {
    return Container(
      height: 120,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceLight),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 40, color: AppTheme.textMuted),
            SizedBox(height: 8),
            Text(
              'No Ongoing Events',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, EventModel event) {
    return GestureDetector(
      onTap: () => context.push('/events/${event.id}'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.surfaceLight),
        ),
        child: Row(
          children: [
            // Team A
            Expanded(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppTheme.surfaceLight,
                    backgroundImage: event.teamALogo != null
                        ? CachedNetworkImageProvider(event.teamALogo!)
                        : null,
                    child: event.teamALogo == null
                        ? Text(
                            event.teamAName?.substring(0, 1) ?? 'A',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.teamAName ?? 'Team A',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // VS
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'VS',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            // Team B
            Expanded(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppTheme.surfaceLight,
                    backgroundImage: event.teamBLogo != null
                        ? CachedNetworkImageProvider(event.teamBLogo!)
                        : null,
                    child: event.teamBLogo == null
                        ? Text(
                            event.teamBName?.substring(0, 1) ?? 'B',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.accent,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.teamBName ?? 'Team B',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // Bet Button
            const SizedBox(width: 16),
            Container(
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => context.push('/events/${event.id}'),
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Text(
                      'BET',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendingTeamsSection(BuildContext context, WidgetRef ref) {
    final teams = ref.watch(trendingTeamsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Trending Teams',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              TextButton(
                onPressed: () => context.go(AppRouteEndpoints.teams),
                child: const Text('See All'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 140,
          child: teams.when(
            data: (teamList) {
              if (teamList.isEmpty) {
                return const Center(
                  child: Text(
                    'No teams available',
                    style: TextStyle(color: AppTheme.textMuted),
                  ),
                );
              }
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: teamList.length,
                itemBuilder: (context, index) {
                  return _buildTeamCard(context, teamList[index]);
                },
              );
            },
            loading: () => const ShimmerHorizontalList(),
            error: (_, __) => const Center(
              child: Text(
                'Failed to load teams',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTeamCard(BuildContext context, TeamModel team) {
    return GestureDetector(
      onTap: () => context.push('/teams/${team.id}'),
      child: Container(
        width: 100,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(3),
              child: CircleAvatar(
                backgroundColor: AppTheme.surface,
                backgroundImage: team.logoUrl != null
                    ? CachedNetworkImageProvider(team.logoUrl!)
                    : null,
                child: team.logoUrl == null
                    ? Text(
                        team.name?.substring(0, 1) ?? 'T',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          color: AppTheme.primary,
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              team.name ?? 'Team',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${team.followersCount ?? 0} followers',
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Search',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search events, teams, streams...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onSubmitted: (value) {
                  Navigator.pop(context);
                  // Navigate to teams with search query
                  context.push(AppRouteEndpoints.teams);
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.groups, color: AppTheme.primary),
                ),
                title: const Text('Browse Teams'),
                onTap: () {
                  Navigator.pop(context);
                  context.push(AppRouteEndpoints.teams);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.live.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.live_tv, color: AppTheme.live),
                ),
                title: const Text('Live Streams'),
                onTap: () {
                  Navigator.pop(context);
                  context.push(AppRouteEndpoints.streams);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.emoji_events, color: AppTheme.accentGold),
                ),
                title: const Text('Leaderboard'),
                onTap: () {
                  Navigator.pop(context);
                  context.push(AppRouteEndpoints.leaderboard);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
