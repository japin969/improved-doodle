import 'yt_track.dart';

/// Satu shelf (kategori) hasil search, misalnya "Lagu" atau "Album".
class YtSearchShelf {
  final String category;
  final List<YtTrack> items;

  const YtSearchShelf({required this.category, required this.items});

  int get count => items.length;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'category': category,
        'count': count,
        'items': items.map((YtTrack item) => item.toJson()).toList(),
      };
}
