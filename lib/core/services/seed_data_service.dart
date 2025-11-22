import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SeedDataService {
  static const String _seedKey = 'data_seeded_v2';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> needsSeeding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_seedKey) != true;
  }

  Future<void> seedIfNeeded() async {
    print('SeedDataService: Checking if seeding needed...');
    if (!await needsSeeding()) {
      print('SeedDataService: Already seeded, skipping');
      return;
    }

    try {
      print('SeedDataService: Checking Firestore for existing data...');
      // Check if data already exists
      final teamsSnapshot = await _firestore.collection('teams').limit(1).get();
      if (teamsSnapshot.docs.isNotEmpty) {
        print('SeedDataService: Data already exists in Firestore, marking as seeded');
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_seedKey, true);
        return;
      }

      print('SeedDataService: No data found, seeding now...');
      await seedAllData();
      print('SeedDataService: Seeding completed!');

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_seedKey, true);
    } catch (e) {
      print('SeedDataService: Error seeding data: $e');
    }
  }

  Future<void> seedAllData() async {
    await _seedTeams();
    await _seedEvents();
    await _seedStreams();
    await _seedLeaderboard();
  }

  Future<void> _seedTeams() async {
    final teams = [
      {
        'name': 'TechStars Pro',
        'category': 'Technology',
        'description': 'Leading tech sales team known for closing enterprise deals.',
        'followersCount': 2450,
        'wins': 28,
        'losses': 12,
        'winRate': 0.7,
        'logoUrl': null,
        'bannerUrl': null,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Sales Ninjas',
        'category': 'SaaS',
        'description': 'Elite B2B sales team specializing in SaaS products.',
        'followersCount': 1890,
        'wins': 22,
        'losses': 8,
        'winRate': 0.73,
        'logoUrl': null,
        'bannerUrl': null,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Revenue Rockets',
        'category': 'Finance',
        'description': 'Top-performing financial services sales team.',
        'followersCount': 3200,
        'wins': 35,
        'losses': 15,
        'winRate': 0.7,
        'logoUrl': null,
        'bannerUrl': null,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Cloud Champions',
        'category': 'Cloud Services',
        'description': 'Cloud infrastructure sales experts.',
        'followersCount': 1650,
        'wins': 19,
        'losses': 11,
        'winRate': 0.63,
        'logoUrl': null,
        'bannerUrl': null,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Deal Closers',
        'category': 'Enterprise',
        'description': 'Enterprise deal specialists with stellar track record.',
        'followersCount': 2100,
        'wins': 31,
        'losses': 9,
        'winRate': 0.775,
        'logoUrl': null,
        'bannerUrl': null,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Growth Hackers',
        'category': 'Startup',
        'description': 'Innovative startup sales team driving rapid growth.',
        'followersCount': 1420,
        'wins': 18,
        'losses': 12,
        'winRate': 0.6,
        'logoUrl': null,
        'bannerUrl': null,
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (var team in teams) {
      await _firestore.collection('teams').add(team);
    }
  }

  Future<void> _seedEvents() async {
    // Get team IDs first
    final teamsSnapshot = await _firestore.collection('teams').get();
    final teamIds = teamsSnapshot.docs.map((d) => d.id).toList();
    final teamNames = teamsSnapshot.docs.map((d) => d.data()['name'] as String).toList();

    if (teamIds.length < 2) return;

    final events = [
      {
        'title': 'Q4 Sales Championship',
        'description': 'The ultimate showdown between top sales teams for Q4 supremacy.',
        'status': 'ongoing',
        'teamAId': teamIds[0],
        'teamAName': teamNames[0],
        'teamBId': teamIds[1],
        'teamBName': teamNames[1],
        'oddsTeamA': 1.8,
        'oddsTeamB': 2.1,
        'totalBets': 156,
        'startTime': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 2))),
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'title': 'Enterprise Deal Battle',
        'description': 'Two enterprise giants compete for the biggest deal of the quarter.',
        'status': 'ongoing',
        'teamAId': teamIds[2],
        'teamAName': teamNames[2],
        'teamBId': teamIds[3],
        'teamBName': teamNames[3],
        'oddsTeamA': 1.5,
        'oddsTeamB': 2.5,
        'totalBets': 89,
        'startTime': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 1))),
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'title': 'Startup Sales Showdown',
        'description': 'Fast-paced competition between agile startup teams.',
        'status': 'ongoing',
        'teamAId': teamIds[4],
        'teamAName': teamNames[4],
        'teamBId': teamIds[5],
        'teamBName': teamNames[5],
        'oddsTeamA': 1.65,
        'oddsTeamB': 2.2,
        'totalBets': 67,
        'startTime': Timestamp.fromDate(DateTime.now().subtract(const Duration(minutes: 30))),
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'title': 'Cloud Wars 2024',
        'description': 'The ultimate cloud services sales competition.',
        'status': 'upcoming',
        'teamAId': teamIds[1],
        'teamAName': teamNames[1],
        'teamBId': teamIds[3],
        'teamBName': teamNames[3],
        'oddsTeamA': 1.9,
        'oddsTeamB': 1.9,
        'totalBets': 0,
        'startTime': Timestamp.fromDate(DateTime.now().add(const Duration(hours: 3))),
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (var event in events) {
      await _firestore.collection('events').add(event);
    }
  }

  Future<void> _seedStreams() async {
    // Get team IDs first
    final teamsSnapshot = await _firestore.collection('teams').get();
    final teamIds = teamsSnapshot.docs.map((d) => d.id).toList();
    final teamNames = teamsSnapshot.docs.map((d) => d.data()['name'] as String).toList();

    // Get event IDs
    final eventsSnapshot = await _firestore.collection('events').limit(2).get();
    final eventIds = eventsSnapshot.docs.map((d) => d.id).toList();

    if (teamIds.isEmpty) return;

    final streams = [
      {
        'title': 'Live: Q4 Championship Commentary',
        'teamId': teamIds[0],
        'teamName': teamNames[0],
        'eventId': eventIds.isNotEmpty ? eventIds[0] : null,
        'isLive': true,
        'viewerCount': 1245,
        'thumbnailUrl': null,
        'videoUrl': 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
        'startedAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 1))),
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'title': 'Sales Strategy Breakdown',
        'teamId': teamIds[1],
        'teamName': teamNames[1],
        'eventId': null,
        'isLive': true,
        'viewerCount': 876,
        'thumbnailUrl': null,
        'videoUrl': 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
        'startedAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(minutes: 45))),
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'title': 'Deal Closing Masterclass',
        'teamId': teamIds[2],
        'teamName': teamNames[2],
        'eventId': null,
        'isLive': false,
        'viewerCount': 0,
        'thumbnailUrl': null,
        'videoUrl': null,
        'scheduledTime': Timestamp.fromDate(DateTime.now().add(const Duration(hours: 2))),
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'title': 'Enterprise Sales Tips',
        'teamId': teamIds[3],
        'teamName': teamNames[3],
        'eventId': null,
        'isLive': false,
        'viewerCount': 0,
        'thumbnailUrl': null,
        'videoUrl': null,
        'scheduledTime': Timestamp.fromDate(DateTime.now().add(const Duration(hours: 5))),
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (var stream in streams) {
      await _firestore.collection('streams').add(stream);
    }
  }

  Future<void> _seedLeaderboard() async {
    // Seed top users
    final users = [
      {
        'name': 'Alex Champion',
        'totalEarnings': 15420,
        'totalWins': 45,
        'rank': 1,
        'photoUrl': null,
      },
      {
        'name': 'Sarah Winner',
        'totalEarnings': 12890,
        'totalWins': 38,
        'rank': 2,
        'photoUrl': null,
      },
      {
        'name': 'Mike Trader',
        'totalEarnings': 10250,
        'totalWins': 32,
        'rank': 3,
        'photoUrl': null,
      },
      {
        'name': 'Emma Bets',
        'totalEarnings': 8900,
        'totalWins': 28,
        'rank': 4,
        'photoUrl': null,
      },
      {
        'name': 'John Pro',
        'totalEarnings': 7650,
        'totalWins': 25,
        'rank': 5,
        'photoUrl': null,
      },
    ];

    for (var user in users) {
      await _firestore.collection('leaderboard_users').add(user);
    }

    // Get teams for team leaderboard
    final teamsSnapshot = await _firestore.collection('teams').get();
    int rank = 1;
    for (var teamDoc in teamsSnapshot.docs) {
      final team = teamDoc.data();
      await _firestore.collection('leaderboard_teams').add({
        'id': teamDoc.id,
        'name': team['name'],
        'logoUrl': team['logoUrl'],
        'wins': team['wins'],
        'winRate': team['winRate'],
        'followers': team['followersCount'],
        'rank': rank++,
      });
    }
  }
}
