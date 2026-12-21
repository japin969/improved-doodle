import 'unified_track.dart';

/// Shelf hasil search terpadu.
class UnifiedSearchShelf {
  final String category;
  final List<UnifiedTrack> items;

  const UnifiedSearchShelf({required this.category, required this.items});

  int get count => items.length;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'category': category,
        'count': count,
        'items': items.map((UnifiedTrack item) => item.toJson()).toList(),
      };
}
