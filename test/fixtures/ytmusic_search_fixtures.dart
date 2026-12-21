// Fixture offline untuk YtMusicApi search (Fase 3).
//
// Struktur key sengaja disamakan dengan respons YouTube Music.
// Tidak ada network; semua data statis.

Map<String, dynamic> _responsiveTrack(
  String videoId,
  String title, {
  String subtitle = 'Artist',
}) =>
    <String, dynamic>{
      'musicResponsiveListItemRenderer': <String, dynamic>{
        'flexColumns': <dynamic>[
          <String, dynamic>{
            'musicResponsiveListItemFlexColumnRenderer': <String, dynamic>{
              'text': <String, dynamic>{
                'runs': <dynamic>[
                  <String, dynamic>{
                    'text': title,
                    'navigationEndpoint': <String, dynamic>{
                      'watchEndpoint': <String, dynamic>{'videoId': videoId},
                    },
                  },
                ],
              },
            },
          },
          <String, dynamic>{
            'musicResponsiveListItemFlexColumnRenderer': <String, dynamic>{
              'text': <String, dynamic>{'simpleText': subtitle},
            },
          },
        ],
        'thumbnail': <String, dynamic>{
          'musicThumbnailRenderer': <String, dynamic>{
            'thumbnail': <String, dynamic>{
              'thumbnails': <dynamic>[
                <String, dynamic>{
                  'url': 'https://i.ytimg.com/$videoId.jpg',
                  'width': 48,
                  'height': 48,
                },
              ],
            },
          },
        },
      },
    };

Map<String, dynamic> _twoRowAlbum(
  String browseId,
  String title,
  String artist,
) =>
    <String, dynamic>{
      'musicTwoRowItemRenderer': <String, dynamic>{
        'text': <String, dynamic>{
          'runs': <dynamic>[
            <String, dynamic>{
              'text': title,
              'navigationEndpoint': <String, dynamic>{
                'browseEndpoint': <String, dynamic>{'browseId': browseId},
              },
            },
          ],
        },
        'subtitle': <String, dynamic>{'simpleText': artist},
        'thumbnailRenderer': <String, dynamic>{
          'musicThumbnailRenderer': <String, dynamic>{
            'thumbnail': <String, dynamic>{
              'thumbnails': <dynamic>[
                <String, dynamic>{
                  'url': 'https://i.ytimg.com/$browseId.jpg',
                  'width': 168,
                  'height': 168,
                },
              ],
            },
          },
        },
        'navigationEndpoint': <String, dynamic>{
          'browseEndpoint': <String, dynamic>{'browseId': browseId},
        },
      },
    };

Map<String, dynamic> _musicShelf(String category, List<dynamic> items) =>
    <String, dynamic>{
      'musicShelfRenderer': <String, dynamic>{
        'title': <String, dynamic>{'simpleText': category},
        'contents': items,
      },
    };

Map<String, dynamic> _musicCardShelf(
  String title,
  String subtitle,
  String browseId,
  List<dynamic> contents, {
  List<String>? thumbnailUrls,
}) =>
    <String, dynamic>{
      'musicCardShelfRenderer': <String, dynamic>{
        'title': <String, dynamic>{
          'runs': <dynamic>[
            <String, dynamic>{
              'text': title,
              'navigationEndpoint': <String, dynamic>{
                'browseEndpoint': <String, dynamic>{'browseId': browseId},
              },
            },
          ],
        },
        'subtitle': <String, dynamic>{'simpleText': subtitle},
        'thumbnail': <String, dynamic>{
          'musicThumbnailRenderer': <String, dynamic>{
            'thumbnail': <String, dynamic>{
              'thumbnails': (thumbnailUrls ??
                      <String>[
                        'https://i.ytimg.com/top1.jpg',
                        'https://i.ytimg.com/top2.jpg',
                        'https://i.ytimg.com/top3.jpg',
                      ])
                  .map((String url) => <String, dynamic>{
                        'url': url,
                        'width': 168,
                        'height': 168,
                      })
                  .toList(),
            },
          },
        },
        'contents': contents,
        'onTap': <String, dynamic>{
          'browseEndpoint': <String, dynamic>{'browseId': browseId},
        },
      },
    };

Map<String, dynamic> _sectionList(
  List<dynamic> contents, {
  String? continuation,
}) =>
    <String, dynamic>{
      'sectionListRenderer': <String, dynamic>{
        'contents': contents,
        if (continuation != null)
          'continuations': <dynamic>[
            <String, dynamic>{
              'nextContinuationData': <String, dynamic>{
                'continuation': continuation,
              },
            },
          ],
      },
    };

Map<String, dynamic> _searchResponse(
  List<dynamic> contents, {
  String? continuation,
}) =>
    <String, dynamic>{
      'contents': <String, dynamic>{
        'tabbedSearchResultsRenderer': <String, dynamic>{
          'tabs': <dynamic>[
            <String, dynamic>{
              'tabRenderer': <String, dynamic>{
                'content': _sectionList(contents, continuation: continuation),
              },
            },
          ],
        },
      },
    };

/// searchAllPage1: top result "Tulus" + shelf "Lagu" (3 track) + shelf "Album"
/// (2 album dua-baris) + continuation SEARCH_CONT_1.
final Map<String, dynamic> searchAllPage1 = _searchResponse(
  <dynamic>[
    _musicCardShelf(
      'Tulus',
      'Artis',
      'UC_TEST_ARTIST',
      <dynamic>[_responsiveTrack('V_TULUS', 'Tulus - Mon Amour')],
    ),
    _musicShelf('Lagu', <dynamic>[
      _responsiveTrack('V1', 'Song One'),
      _responsiveTrack('V2', 'Song Two'),
      _responsiveTrack('V3', 'Song Three'),
    ]),
    _musicShelf('Album', <dynamic>[
      _twoRowAlbum('MPREb_ALBUM_1', 'Album One', 'Artist One'),
      _twoRowAlbum('MPREb_ALBUM_2', 'Album Two', 'Artist Two'),
    ]),
  ],
  continuation: 'SEARCH_CONT_1',
);

/// searchSongsPage1: satu shelf "Lagu" 5 track + continuation SEARCH_CONT_2.
final Map<String, dynamic> searchSongsPage1 = _searchResponse(
  <dynamic>[
    _musicShelf('Lagu', <dynamic>[
      _responsiveTrack('S1', 'Song One'),
      _responsiveTrack('S2', 'Song Two'),
      _responsiveTrack('S3', 'Song Three'),
      _responsiveTrack('S4', 'Song Four'),
      _responsiveTrack('S5', 'Song Five'),
    ]),
  ],
  continuation: 'SEARCH_CONT_2',
);

/// searchEmpty: sectionListRenderer.contents kosong.
final Map<String, dynamic> searchEmpty = _searchResponse(<dynamic>[]);

/// searchContinuationShelf: continuation sectionListContinuation dengan 1 shelf
/// "Results" 3 track + continuation SEARCH_CONT_3.
final Map<String, dynamic> searchContinuationShelf = <String, dynamic>{
  'continuationContents': <String, dynamic>{
    'sectionListContinuation': <String, dynamic>{
      'contents': <dynamic>[
        _musicShelf('Results', <dynamic>[
          _responsiveTrack('C1', 'Continued One'),
          _responsiveTrack('C2', 'Continued Two'),
          _responsiveTrack('C3', 'Continued Three'),
        ]),
      ],
      'continuations': <dynamic>[
        <String, dynamic>{
          'nextContinuationData': <String, dynamic>{
            'continuation': 'SEARCH_CONT_3',
          },
        },
      ],
    },
  },
};

/// searchContinuationMusicShelf: continuation musicShelfContinuation 2 track
/// (edge case untuk filter spesifik).
final Map<String, dynamic> searchContinuationMusicShelf = <String, dynamic>{
  'continuationContents': <String, dynamic>{
    'musicShelfContinuation': <String, dynamic>{
      'contents': <dynamic>[
        _responsiveTrack('M1', 'Music Shelf One'),
        _responsiveTrack('M2', 'Music Shelf Two'),
      ],
      'continuations': <dynamic>[
        <String, dynamic>{
          'nextContinuationData': <String, dynamic>{
            'continuation': 'SEARCH_CONT_4',
          },
        },
      ],
    },
  },
};

/// suggestFixture: 1 section berisi 2 text suggestions + 1 entity (track).
final Map<String, dynamic> suggestFixture = <String, dynamic>{
  'contents': <dynamic>[
    <String, dynamic>{
      'searchSuggestionsSectionRenderer': <String, dynamic>{
        'contents': <dynamic>[
          <String, dynamic>{
            'searchSuggestionRenderer': <String, dynamic>{
              'suggestion': <String, dynamic>{'simpleText': 'Tulus'},
            },
          },
          <String, dynamic>{
            'searchSuggestionRenderer': <String, dynamic>{
              'suggestion': <String, dynamic>{
                'runs': <dynamic>[
                  <String, dynamic>{'text': 'Tulus - Mon Amour'},
                ],
              },
            },
          },
          _responsiveTrack('V_ENTITY', 'Tulus - Mon Amour'),
        ],
      },
    },
  ],
};

/// suggestEmpty: contents kosong.
final Map<String, dynamic> suggestEmpty = <String, dynamic>{
  'contents': <dynamic>[],
};
