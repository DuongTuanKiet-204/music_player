class PlaylistModel {
  final String playlistId;
  final String title;
  final List<int> trackIds;

  const PlaylistModel({
    required this.playlistId,
    required this.title,
    required this.trackIds,
  });

  PlaylistModel copyWith({
    String? playlistId,
    String? title,
    List<int>? trackIds,
  }) {
    return PlaylistModel(
      playlistId: playlistId ?? this.playlistId,
      title: title ?? this.title,
      trackIds: trackIds ?? this.trackIds,
    );
  }

  Map<String, dynamic> toJson() => {
    'playlistId': playlistId,
    'title': title,
    'trackIds': trackIds,
  };

  factory PlaylistModel.fromJson(Map<String, dynamic> json) {
    return PlaylistModel(
      playlistId: (json['playlistId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      trackIds: (json['trackIds'] as List? ?? const []).map((e) => (e as num).toInt()).toList(),
    );
  }
}
