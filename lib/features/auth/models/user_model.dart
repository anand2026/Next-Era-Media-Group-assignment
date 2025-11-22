class UserModel {
  final String? id;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final int? credits;
  final List<String>? following;
  final bool? seenOnboarding;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLoginDate;
  final int? loginStreak;
  final int? totalLogins;
  final int? totalBets;
  final int? totalWins;
  final int? totalLosses;
  final int? totalEarnings;
  final String? referralCode;
  final String? referredBy;
  final int? totalReferrals;

  UserModel({
    this.id,
    this.email,
    this.displayName,
    this.photoUrl,
    this.credits,
    this.following,
    this.seenOnboarding,
    this.createdAt,
    this.updatedAt,
    this.lastLoginDate,
    this.loginStreak,
    this.totalLogins,
    this.totalBets,
    this.totalWins,
    this.totalLosses,
    this.totalEarnings,
    this.referralCode,
    this.referredBy,
    this.totalReferrals,
  });

  double get winRate {
    if (totalBets == null || totalBets == 0) return 0.0;
    return (totalWins ?? 0) / totalBets!;
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String?,
      email: map['email'] as String?,
      displayName: map['displayName'] as String?,
      photoUrl: map['photoUrl'] as String?,
      credits: map['credits'] as int?,
      following: (map['following'] as List<dynamic>?)?.cast<String>(),
      seenOnboarding: map['seenOnboarding'] as bool?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'].toString())
          : null,
      lastLoginDate: map['lastLoginDate'] != null
          ? DateTime.tryParse(map['lastLoginDate'].toString())
          : null,
      loginStreak: map['loginStreak'] as int?,
      totalLogins: map['totalLogins'] as int?,
      totalBets: map['totalBets'] as int?,
      totalWins: map['totalWins'] as int?,
      totalLosses: map['totalLosses'] as int?,
      totalEarnings: map['totalEarnings'] as int?,
      referralCode: map['referralCode'] as String?,
      referredBy: map['referredBy'] as String?,
      totalReferrals: map['totalReferrals'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'credits': credits ?? 1000,
      'following': following ?? [],
      'seenOnboarding': seenOnboarding ?? false,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
      'lastLoginDate': lastLoginDate?.toIso8601String(),
      'loginStreak': loginStreak ?? 0,
      'totalLogins': totalLogins ?? 0,
      'totalBets': totalBets ?? 0,
      'totalWins': totalWins ?? 0,
      'totalLosses': totalLosses ?? 0,
      'totalEarnings': totalEarnings ?? 0,
      'referralCode': referralCode,
      'referredBy': referredBy,
      'totalReferrals': totalReferrals ?? 0,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    int? credits,
    List<String>? following,
    bool? seenOnboarding,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLoginDate,
    int? loginStreak,
    int? totalLogins,
    int? totalBets,
    int? totalWins,
    int? totalLosses,
    int? totalEarnings,
    String? referralCode,
    String? referredBy,
    int? totalReferrals,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      credits: credits ?? this.credits,
      following: following ?? this.following,
      seenOnboarding: seenOnboarding ?? this.seenOnboarding,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginDate: lastLoginDate ?? this.lastLoginDate,
      loginStreak: loginStreak ?? this.loginStreak,
      totalLogins: totalLogins ?? this.totalLogins,
      totalBets: totalBets ?? this.totalBets,
      totalWins: totalWins ?? this.totalWins,
      totalLosses: totalLosses ?? this.totalLosses,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      referralCode: referralCode ?? this.referralCode,
      referredBy: referredBy ?? this.referredBy,
      totalReferrals: totalReferrals ?? this.totalReferrals,
    );
  }
}
