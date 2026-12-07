
class MusicArtist {
  final String id;
  final String name;
  final String? website;
  final String? joinDate;
  final String? image;
  final String? shortUrl;
  final String? shareUrl;

  const MusicArtist({
    required this.id,
    required this.name,
    this.website,
    this.joinDate,
    this.image,
    this.shortUrl,
    this.shareUrl,
  });

  factory MusicArtist.fromJson(Map<String, dynamic> json) {
    return MusicArtist(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown Artist',
      website: json['website']?.toString(),
      joinDate: json['joindate']?.toString(),
      image: json['image']?.toString(),
      shortUrl: json['shorturl']?.toString(),
      shareUrl: json['shareurl']?.toString(),
    );
  }
}
