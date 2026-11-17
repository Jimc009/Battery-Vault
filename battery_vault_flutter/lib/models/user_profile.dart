class UserProfile {
  final String id;
  final String username;
  final String welcomeMessage;
  final String avatarUrl;

  const UserProfile({
    required this.id,
    required this.username,
    required this.welcomeMessage,
    required this.avatarUrl,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String? ?? '',
      username: json['username'] as String? ?? 'Operator',
      welcomeMessage: json['welcomeMessage'] as String? ?? 'Welcome',
      avatarUrl: json['avatarUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'welcomeMessage': welcomeMessage,
      'avatarUrl': avatarUrl,
    };
  }

  UserProfile copyWith({
    String? id,
    String? username,
    String? welcomeMessage,
    String? avatarUrl,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      welcomeMessage: welcomeMessage ?? this.welcomeMessage,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  @override
  String toString() => 'UserProfile(id: $id, username: $username)';
}
