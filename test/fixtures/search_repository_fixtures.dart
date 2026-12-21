import 'package:jaylircy/data/models/deezer_track.dart';
import 'package:jaylircy/data/models/yt_search_page.dart';
import 'package:jaylircy/data/models/yt_search_shelf.dart';
import 'package:jaylircy/data/models/yt_thumbnail.dart';
import 'package:jaylircy/data/models/yt_top_result.dart';
import 'package:jaylircy/data/models/yt_track.dart';
import 'package:jaylircy/data/spotify_meta/spotify_meta_constants.dart';

YtTrack ytTrackBuilder({
  String? videoId,
  required String title,
  required String subtitle,
  String? extra,
  List<YtArtistRef>? artists,
  YtAlbumRef? album,
  List<YtThumbnail>? thumbnails,
  String? browseId,
  String? playlistId,
}) {
  return YtTrack(
    videoId: videoId,
    browseId: browseId,
    playlistId: playlistId,
    title: title,
    subtitle: subtitle,
    extra: extra,
    artists: artists ?? const <YtArtistRef>[],
    album: album,
    thumbnails: thumbnails ?? const <YtThumbnail>[],
  );
}

DeezerTrack deezerTrackBuilder({
  required String id,
  required String title,
  required String artist,
  String? album,
  int durationSeconds = 240,
  String? thumbnail,
}) {
  return DeezerTrack(
    id: id,
    title: title,
    artist: artist,
    album: album,
    duration: SpotifyMetaConstants.formatDuration(durationSeconds),
    durationSeconds: durationSeconds,
    thumbnail: thumbnail,
    spotifyUrl: 'https://open.spotify.com/search/'
        '${Uri.encodeComponent('$title $artist')}',
    source: 'deezer',
  );
}

final YtTopResult sampleTopResult = const YtTopResult(
  title: 'Tulus',
  subtitle: 'Artis',
  browseId: 'UC_TEST_ARTIST',
);

/// Urutan disesuaikan dengan asersi test: items[1] = Coldplay, [2] = Raim.
final YtSearchPage sampleYtPage = YtSearchPage(
  query: 'Tulus',
  filter: 'all',
  topResult: sampleTopResult,
  shelves: [
    YtSearchShelf(
      category: 'Lagu',
      items: [
        ytTrackBuilder(
          videoId: 'V1',
          title: 'Hati-Hati',
          subtitle: 'Tulus',
          extra: '04:12',
          artists: const <YtArtistRef>[YtArtistRef(name: 'Tulus')],
        ),
        ytTrackBuilder(
          videoId: 'V2',
          title: 'Yellow',
          subtitle: 'Coldplay',
          extra: '04:26',
          artists: const <YtArtistRef>[YtArtistRef(name: 'Coldplay')],
        ),
        ytTrackBuilder(
          videoId: 'V3',
          title: 'Komang',
          subtitle: 'Raim Laode',
          extra: '04:00',
          artists: const <YtArtistRef>[YtArtistRef(name: 'Raim Laode')],
        ),
      ],
    ),
  ],
  items: const <YtTrack>[],
  totalResults: 3,
);

final List<DeezerTrack> sampleDeezerTracks = [
  deezerTrackBuilder(
    id: 'sp_111',
    title: 'Hati-Hati',
    artist: 'Tulus',
    album: 'Monokrom',
    durationSeconds: 252,
    thumbnail: 'https://cdn.example.com/hati.jpg',
  ),
  deezerTrackBuilder(
    id: 'sp_222',
    title: 'Yellow',
    artist: 'Coldplay',
    album: 'Parachutes',
    durationSeconds: 266,
    thumbnail: 'https://cdn.example.com/yellow.jpg',
  ),
  deezerTrackBuilder(
    id: 'sp_333',
    title: 'Random Song',
    artist: 'Unknown',
    durationSeconds: 180,
    thumbnail: 'https://cdn.example.com/random.jpg',
  ),
];
