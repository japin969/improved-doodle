import 'yt_thumbnail.dart';
import 'yt_track.dart';

class YtSection {
  final String title;
  final String? seeAllBrowseId;
  final String? banner;
  final List<YtThumbnail> bannerThumbnails;
  final List<YtTrack> items;

  const YtSection({
    required this.title,
    this.seeAllBrowseId,
    this.banner,
    this.bannerThumbnails = const <YtThumbnail>[],
    required this.items,
  });

  int get count => items.length;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'seeAllBrowseId': seeAllBrowseId,
        'banner': banner,
        'bannerThumbnails': bannerThumbnails
            .map((YtThumbnail thumb) => thumb.toJson())
            .toList(),
        'items': items.map((YtTrack item) => item.toJson()).toList(),
        'count': count,
      };
}
