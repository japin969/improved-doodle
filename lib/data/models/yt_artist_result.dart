import 'yt_thumbnail.dart';
import 'yt_section.dart';

/// Hasil artist dari browse (header + sections).
class YtArtistResult {
  final String browseId;
  final String? name;
  final String? subscribers;
  final String? monthlyListeners;
  final String? description;
  final String? shuffleId;
  final String? radioId;
  final String? banner;
  final List<YtThumbnail> bannerThumbnails;
  final String? avatar;
  final List<YtThumbnail> avatarThumbnails;
  final List<YtSection> sections;

  const YtArtistResult({
    required this.browseId,
    this.name,
    this.subscribers,
    this.monthlyListeners,
    this.description,
    this.shuffleId,
    this.radioId,
    this.banner,
    this.bannerThumbnails = const <YtThumbnail>[],
    this.avatar,
    this.avatarThumbnails = const <YtThumbnail>[],
    this.sections = const <YtSection>[],
  });

  int get totalSections => sections.length;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'browseId': browseId,
        'name': name,
        'subscribers': subscribers,
        'monthlyListeners': monthlyListeners,
        'description': description,
        'shuffleId': shuffleId,
        'radioId': radioId,
        'banner': banner,
        'avatar': avatar,
        'totalSections': sections.length,
      };
}
