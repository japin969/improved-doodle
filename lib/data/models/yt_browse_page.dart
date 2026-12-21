import '../models/yt_thumbnail.dart';
import '../models/yt_section.dart';

class YtBrowsePage {
  final List<YtSection> sections;
  final String? nextContinuation;
  final String? banner;
  final List<YtThumbnail> bannerThumbnails;

  const YtBrowsePage({
    required this.sections,
    this.nextContinuation,
    this.banner,
    this.bannerThumbnails = const <YtThumbnail>[],
  });

  bool get hasMore => nextContinuation != null && nextContinuation!.isNotEmpty;

  int get totalItems => sections.fold(0, (sum, section) => sum + section.count);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'sections':
            sections.map((YtSection section) => section.toJson()).toList(),
        'nextContinuation': nextContinuation,
        'banner': banner,
      };
}
