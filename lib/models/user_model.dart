import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String tel;
  final String bio;
  final String role;
  final String status;
  final String profileImgUrl;
  final double coinsBalance;
  final double rating;
  final Map<String, dynamic> location;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? faculty;
  final String? academicYear;
  final bool isStudent;
  final List<String> wishlist;
  // Set by an admin (status == 'banned'); bannedUntil null = permanent.
  final String banReason;
  final DateTime? bannedUntil;
  // Push preferences (users.notification_prefs); missing = on.
  final bool notifyOffers;
  final bool notifyMatches;
  final bool notifyChats;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.tel,
    required this.bio,
    this.role = 'user',
    this.status = 'active',
    required this.profileImgUrl,
    required this.coinsBalance,
    this.rating = 0.0,
    this.location = const {},
    required this.isEmailVerified,
    required this.isPhoneVerified,
    this.createdAt,
    this.updatedAt,
    this.faculty,
    this.academicYear,
    this.isStudent = false,
    this.wishlist = const [],
    this.banReason = '',
    this.bannedUntil,
    this.notifyOffers = true,
    this.notifyMatches = true,
    this.notifyChats = true,
  });

  /// Same test as isBanned() in firestore.rules: a temporary ban stops
  /// counting once its end time passes, even before the hourly job clears it.
  bool get isBanned =>
      status == 'banned' &&
      (bannedUntil == null || bannedUntil!.isAfter(DateTime.now()));

  factory UserModel.fromJson(Map<String, dynamic> json, String documentId) {
    return UserModel(
      uid: documentId,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      tel: json['tel'] ?? '',
      bio: json['bio'] ?? '',
      role: json['role'] ?? 'user',
      status: json['status'] ?? 'active',
      profileImgUrl: json['profile_img_url'] ?? '',
      coinsBalance: (json['coins_balance'] ?? 0).toDouble(),
      // submitTradeReview keeps the running average in owner_rating_scores;
      // the plain `rating` field is only the 0 written at sign-up.
      rating: (json['owner_rating_scores'] ??
              json['rating'] ??
              json['rating_scores'] ??
              0)
          .toDouble(),
      location: json['location'] ?? {},
      isEmailVerified: json['is_email_verified'] ?? false,
      isPhoneVerified: json['is_phone_verified'] ?? false,
      createdAt: json['created_at'] != null
          ? (json['created_at'] as Timestamp).toDate()
          : null,
      updatedAt: json['updated_at'] != null
          ? (json['updated_at'] as Timestamp).toDate()
          : null,
      faculty: json['faculty'],
      academicYear: json['academic_year'],
      isStudent: json['is_student'] ?? false,
      wishlist: List<String>.from(json['wishlist'] ?? []),
      banReason: json['ban_reason'] ?? '',
      bannedUntil: (json['banned_until'] as Timestamp?)?.toDate(),
      notifyOffers: (json['notification_prefs'] as Map?)?['offers'] != false,
      notifyMatches: (json['notification_prefs'] as Map?)?['matches'] != false,
      notifyChats: (json['notification_prefs'] as Map?)?['chats'] != false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'tel': tel,
      'bio': bio,
      'role': role,
      'status': status,
      'profile_img_url': profileImgUrl,
      'coins_balance': coinsBalance,
      'rating': rating,
      'location': location,
      'is_email_verified': isEmailVerified,
      'is_phone_verified': isPhoneVerified,
      if (createdAt != null) 'created_at': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updated_at': Timestamp.fromDate(updatedAt!),
      'faculty': faculty ?? '',
      'academic_year': academicYear ?? '',
      'is_student': isStudent,
      'wishlist': wishlist,
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? tel,
    String? bio,
    String? role,
    String? status,
    String? profileImgUrl,
    double? coinsBalance,
    double? rating,
    Map<String, dynamic>? location,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? faculty,
    String? academicYear,
    bool? isStudent,
    List<String>? wishlist,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      tel: tel ?? this.tel,
      bio: bio ?? this.bio,
      role: role ?? this.role,
      status: status ?? this.status,
      profileImgUrl: profileImgUrl ?? this.profileImgUrl,
      coinsBalance: coinsBalance ?? this.coinsBalance,
      rating: rating ?? this.rating,
      location: location ?? this.location,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      faculty: faculty ?? this.faculty,
      academicYear: academicYear ?? this.academicYear,
      isStudent: isStudent ?? this.isStudent,
      wishlist: wishlist ?? this.wishlist,
      // Admin-only fields: carried over, never set by the app.
      banReason: banReason,
      bannedUntil: bannedUntil,
      notifyOffers: notifyOffers,
      notifyMatches: notifyMatches,
      notifyChats: notifyChats,
    );
  }
}
