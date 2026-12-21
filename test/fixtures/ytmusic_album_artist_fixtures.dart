// Fixture offline untuk Fase 5 (playlist/album/artist/lyrics standalone).
//
// Struktur key sengaja disamakan dengan respons YouTube Music.
// Tidak ada network; semua data statis.

Map<String, dynamic> _track(
  String videoId,
  String title,
  String artist,
) =>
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
                      'watchEndpoint': <String, dynamic>{
                        'videoId': videoId,
                      },
                    },
                  },
                ],
              },
            },
          },
          <String, dynamic>{
            'musicResponsiveListItemFlexColumnRenderer': <String, dynamic>{
              'text': <String, dynamic>{'simpleText': artist},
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

List<Map<String, dynamic>> _tracks(int count, String prefix) =>
    List<Map<String, dynamic>>.generate(
      count,
      (int index) => _track(
        '$prefix$index',
        'Track ${index + 1}',
        'Artist ${index + 1}',
      ),
    );

Map<String, dynamic> _twoRow(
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

Map<String, dynamic> _carousel(String title, List<dynamic> items) =>
    <String, dynamic>{
      'musicCarouselShelfRenderer': <String, dynamic>{
        'header': <String, dynamic>{
          'musicCarouselShelfBasicHeaderRenderer': <String, dynamic>{
            'title': <String, dynamic>{'simpleText': title},
          },
        },
        'contents': items,
      },
    };

Map<String, dynamic> _shelf(String title, List<dynamic> items) =>
    <String, dynamic>{
      'musicShelfRenderer': <String, dynamic>{
        'title': <String, dynamic>{'simpleText': title},
        'contents': items,
      },
    };

Map<String, dynamic> _playlistShelf(
  List<dynamic> contents, {
  String? continuation,
}) =>
    <String, dynamic>{
      'musicPlaylistShelfRenderer': <String, dynamic>{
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

Map<String, dynamic> _header(String title, String subtitle) =>
    <String, dynamic>{
      'musicResponsiveHeaderRenderer': <String, dynamic>{
        'title': <String, dynamic>{'simpleText': title},
        'subtitle': <String, dynamic>{'simpleText': subtitle},
        'thumbnail': <String, dynamic>{
          'thumbnails': <dynamic>[
            <String, dynamic>{
              'url': 'https://i.ytimg.com/header.jpg',
              'width': 168,
              'height': 168,
            },
          ],
        },
      },
    };

Map<String, dynamic> _queueVideo(
  String videoId,
  String title,
  String artist,
) =>
    <String, dynamic>{
      'playlistPanelVideoRenderer': <String, dynamic>{
        'videoId': videoId,
        'title': <String, dynamic>{
          'runs': <dynamic>[
            <String, dynamic>{'text': title}
          ],
        },
        'longBylineText': <String, dynamic>{
          'runs': <dynamic>[
            <String, dynamic>{'text': artist}
          ],
        },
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
    };

Map<String, dynamic> _queueTab(List<dynamic> videos) => <String, dynamic>{
      'tabRenderer': <String, dynamic>{
        'content': <String, dynamic>{
          'musicQueueRenderer': <String, dynamic>{
            'content': <String, dynamic>{
              'playlistPanelRenderer': <String, dynamic>{
                'contents': videos,
              },
            },
          },
        },
      },
    };

Map<String, dynamic> _endpointTab(String browseId) => <String, dynamic>{
      'tabRenderer': <String, dynamic>{
        'endpoint': <String, dynamic>{
          'browseEndpoint': <String, dynamic>{'browseId': browseId},
        },
      },
    };

Map<String, dynamic> _nextResponse(List<dynamic> tabs) => <String, dynamic>{
      'contents': <String, dynamic>{
        'singleColumnMusicWatchNextResultsRenderer': <String, dynamic>{
          'tabbedRenderer': <String, dynamic>{
            'watchNextTabbedResultsRenderer': <String, dynamic>{
              'tabs': tabs,
            },
          },
        },
      },
    };

/// playlistPage1: header + musicPlaylistShelfRenderer 10 track + PL_CONT_1.
final Map<String, dynamic> playlistPage1 = <String, dynamic>{
  'contents': <String, dynamic>{
    'twoColumnBrowseResultsRenderer': <String, dynamic>{
      'tabs': <dynamic>[
        <String, dynamic>{
          'tabRenderer': <String, dynamic>{
            'content': <String, dynamic>{
              'sectionListRenderer': <String, dynamic>{
                'contents': <dynamic>[_header('Chill Mix', 'Playlist')],
              },
            },
          },
        },
      ],
      'secondaryContents': <String, dynamic>{
        'sectionListRenderer': <String, dynamic>{
          'contents': <dynamic>[
            _playlistShelf(_tracks(10, 'P'), continuation: 'PL_CONT_1'),
          ],
        },
      },
    },
  },
};

/// playlistPage2: continuation 5 track + PL_CONT_2.
final Map<String, dynamic> playlistPage2 = <String, dynamic>{
  'continuationContents': <String, dynamic>{
    'musicPlaylistShelfContinuation': <String, dynamic>{
      'contents': _tracks(5, 'C'),
      'continuations': <dynamic>[
        <String, dynamic>{
          'nextContinuationData': <String, dynamic>{
            'continuation': 'PL_CONT_2',
          },
        },
      ],
    },
  },
};

/// playlistPage3: continuation 3 track, tanpa continuation (last page).
final Map<String, dynamic> playlistPage3 = <String, dynamic>{
  'continuationContents': <String, dynamic>{
    'musicPlaylistShelfContinuation': <String, dynamic>{
      'contents': _tracks(3, 'L'),
    },
  },
};

/// albumPage1: album MPREb dengan 8 track, tanpa continuation.
final Map<String, dynamic> albumPage1 = <String, dynamic>{
  'contents': <String, dynamic>{
    'twoColumnBrowseResultsRenderer': <String, dynamic>{
      'tabs': <dynamic>[
        <String, dynamic>{
          'tabRenderer': <String, dynamic>{
            'content': <String, dynamic>{
              'sectionListRenderer': <String, dynamic>{
                'contents': <dynamic>[_header('Album One', 'Album')],
              },
            },
          },
        },
      ],
      'secondaryContents': <String, dynamic>{
        'sectionListRenderer': <String, dynamic>{
          'contents': <dynamic>[_shelf('Lagu', _tracks(8, 'A'))],
        },
      },
    },
  },
};

/// artistPage1: header immersive + 2 carousel (5 track + 4 two-row album).
final Map<String, dynamic> artistPage1 = <String, dynamic>{
  'header': <String, dynamic>{
    'musicImmersiveHeaderRenderer': <String, dynamic>{
      'title': <String, dynamic>{
        'runs': <dynamic>[
          <String, dynamic>{'text': 'Tulus'}
        ],
      },
      'description': <String, dynamic>{'simpleText': 'Penulis lagu Indonesia'},
      'subscriptionButton': <String, dynamic>{
        'subscribeButtonRenderer': <String, dynamic>{
          'subscriberCountText': <String, dynamic>{
            'simpleText': '1,2 jt subscriber'
          },
        },
      },
      'monthlyListenerCount': <String, dynamic>{'simpleText': '10 jt listener'},
      'thumbnail': <String, dynamic>{
        'thumbnails': <dynamic>[
          <String, dynamic>{
            'url': 'https://i.ytimg.com/artist_banner.jpg',
            'width': 168,
            'height': 168,
          },
        ],
      },
      'foregroundThumbnail': <String, dynamic>{
        'thumbnails': <dynamic>[
          <String, dynamic>{
            'url': 'https://i.ytimg.com/artist_avatar.jpg',
            'width': 48,
            'height': 48,
          },
        ],
      },
      'playButton': <String, dynamic>{
        'buttonRenderer': <String, dynamic>{
          'navigationEndpoint': <String, dynamic>{
            'watchEndpoint': <String, dynamic>{'playlistId': 'RDEM_xxx'},
          },
        },
      },
      'startRadioButton': <String, dynamic>{
        'buttonRenderer': <String, dynamic>{
          'navigationEndpoint': <String, dynamic>{
            'watchEndpoint': <String, dynamic>{'playlistId': 'RDAMVM_xxx'},
          },
        },
      },
    },
  },
  'contents': <String, dynamic>{
    'singleColumnBrowseResultsRenderer': <String, dynamic>{
      'tabs': <dynamic>[
        <String, dynamic>{
          'tabRenderer': <String, dynamic>{
            'content': <String, dynamic>{
              'sectionListRenderer': <String, dynamic>{
                'contents': <dynamic>[
                  _carousel('Top songs', _tracks(5, 'S')),
                  _carousel(
                    'Albums',
                    List<dynamic>.generate(
                      4,
                      (int index) => _twoRow(
                        'MPREb_ARTIST_$index',
                        'Album $index',
                        'Artist $index',
                      ),
                    ),
                  ),
                ],
              },
            },
          },
        },
      ],
    },
  },
};

/// artistEmpty: header minimal, tanpa sections.
final Map<String, dynamic> artistEmpty = <String, dynamic>{
  'header': <String, dynamic>{},
  'contents': <String, dynamic>{},
};

/// lyricsNextFixture: next dengan queue 1 + tab lyrics MPLYt_lyrics_test.
final Map<String, dynamic> lyricsNextFixture = _nextResponse(
  <dynamic>[
    _queueTab(
      <dynamic>[_queueVideo('testVid', 'Hati-Hati', 'Tulus')],
    ),
    _endpointTab('MPLYt_lyrics_test'),
  ],
);

/// lyricsNextNoLyricsTab: next hanya dengan tab queue.
final Map<String, dynamic> lyricsNextNoLyricsTab = _nextResponse(
  <dynamic>[
    _queueTab(
      <dynamic>[_queueVideo('testVid', 'Hati-Hati', 'Tulus')],
    ),
  ],
);
