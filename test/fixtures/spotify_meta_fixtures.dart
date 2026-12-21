// Fixture offline untuk modul metadata Spotify (Fase 6).
//
// Struktur JSON disamakan dengan respons Deezer/iTunes/oEmbed/embed.
// Tidak ada network; semua data statis.

final Map<String, dynamic> deezerSearchFixture = <String, dynamic>{
  'data': <dynamic>[
    <String, dynamic>{
      'id': 12345,
      'title': 'Hati-Hati',
      'duration': 252,
      'preview': 'https://example.com/preview.mp3',
      'artist': <String, dynamic>{'name': 'Tulus'},
      'album': <String, dynamic>{
        'title': 'Monokrom',
        'cover_big': 'https://example.com/cover_big.jpg',
        'cover_medium': 'https://example.com/cover_med.jpg',
        'cover': 'https://example.com/cover.jpg',
      },
    },
    <String, dynamic>{
      'id': 67890,
      'title': 'Komang',
      'duration': 240,
      'preview': 'https://example.com/p2.mp3',
      'artist': <String, dynamic>{'name': 'Raim Laode'},
      'album': <String, dynamic>{
        'title': 'Komang',
        'cover_big': 'https://example.com/c2.jpg',
      },
    },
  ],
};

final Map<String, dynamic> deezerEmptyFixture = <String, dynamic>{
  'data': <dynamic>[],
};

final Map<String, dynamic> itunesSearchFixture = <String, dynamic>{
  'results': <dynamic>[
    <String, dynamic>{
      'trackId': 999,
      'trackName': 'Yellow',
      'artistName': 'Coldplay',
      'collectionName': 'Parachutes',
      'trackTimeMillis': 266000,
      'artworkUrl100': 'https://example.com/art/100x100bb.jpg',
      'previewUrl': 'https://example.com/yellow_preview.m4a',
      'releaseDate': '2000-07-10T07:00:00Z',
    },
  ],
};

final Map<String, dynamic> oembedFixture = <String, dynamic>{
  'title': 'Tulus - Hati-Hati',
  'thumbnail_url': 'https://i.scdn.co/image/abc123',
};

const String embedHtmlFixture = '<html><body>'
    '<script id="__NEXT_DATA__" type="application/json">'
    '{"props":{"pageProps":{"state":{"data":{"entity":'
    '{"name":"Hati-Hati","duration":252000,"artists":['
    '{"name":"Tulus"}]}}}}}}</script>'
    '</body></html>';

const String embedHtmlNoScriptFixture =
    '<html><body><p>no next data</p></body></html>';
