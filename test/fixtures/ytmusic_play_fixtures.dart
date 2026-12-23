// Fixture offline untuk YtMusicApi.playTrack (Fase 4).
//
// Struktur key sengaja disamakan dengan respons YouTube Music.
// Tidak ada network; semua data statis.

final List<Map<String, dynamic>> _thumbnails120 = <Map<String, dynamic>>[
  <String, dynamic>{
    'url': 'https://i.ytimg.com/120.jpg',
    'width': 120,
    'height': 120,
  },
  <String, dynamic>{
    'url': 'https://i.ytimg.com/320.jpg',
    'width': 320,
    'height': 320,
  },
];

Map<String, dynamic> _queueVideo(
  String videoId,
  String title,
  String artist,
  String duration,
  List<Map<String, dynamic>> thumbnails,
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
        'lengthText': <String, dynamic>{'simpleText': duration},
        'thumbnail': <String, dynamic>{'thumbnails': thumbnails},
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

Map<String, dynamic> _audioFormat(
  int itag,
  String mimeType,
  String codecs,
  int bitrate,
  String url,
) =>
    <String, dynamic>{
      'itag': itag,
      'mimeType': mimeType,
      'codecs': codecs,
      'bitrate': bitrate,
      'contentLength': '123456',
      'url': url,
    };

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

Map<String, dynamic> _carouselShelf(String title, List<dynamic> items) =>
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

/// nextFixture: queue 3 (current + 2 next), tab lyrics dan tab related.
final Map<String, dynamic> nextFixture = _nextResponse(
  <dynamic>[
    _queueTab(
      <dynamic>[
        _queueVideo(
            'testVideoId', 'Hati-Hati', 'Tulus', '04:12', _thumbnails120),
        _queueVideo('V2', 'Lagu Two', 'Artist Two', '03:00', _thumbnails120),
        _queueVideo(
            'V3', 'Lagu Three', 'Artist Three', '03:30', _thumbnails120),
      ],
    ),
    _endpointTab('MPLYt_lyrics_tok'),
    _endpointTab('MPLYt_related_tok'),
  ],
);

/// nextFixtureSingleTab: hanya tab queue (tanpa lyrics/related).
final Map<String, dynamic> nextFixtureSingleTab = _nextResponse(
  <dynamic>[
    _queueTab(
      <dynamic>[
        _queueVideo(
            'testVideoId', 'Hati-Hati', 'Tulus', '04:12', _thumbnails120),
      ],
    ),
  ],
);

/// playerFixture: 4 adaptive format (3 m4a + 1 webm); m4a-high menang.
final Map<String, dynamic> playerFixture = <String, dynamic>{
  'videoDetails': <String, dynamic>{
    'title': 'Hati-Hati',
    'author': 'Tulus',
    'lengthSeconds': '252',
    'thumbnail': <String, dynamic>{'thumbnails': _thumbnails120},
  },
  'streamingData': <String, dynamic>{
    'adaptiveFormats': <dynamic>[
      _audioFormat(
          139, 'audio/mp4', 'mp4a.40.5', 48000, 'https://example.com/m4a-low'),
      _audioFormat(
          140, 'audio/mp4', 'mp4a.40.2', 130000, 'https://example.com/m4a-mid'),
      _audioFormat(141, 'audio/mp4', 'mp4a.40.2', 256000,
          'https://example.com/m4a-high'),
      _audioFormat(
          251, 'audio/webm', 'opus', 160000, 'https://example.com/webm-opus'),
    ],
  },
};

/// playerFixtureNoM4a: hanya webm 160k.
final Map<String, dynamic> playerFixtureNoM4a = <String, dynamic>{
  'videoDetails': <String, dynamic>{
    'title': 'Hati-Hati',
    'author': 'Tulus',
    'lengthSeconds': '252',
    'thumbnail': <String, dynamic>{'thumbnails': _thumbnails120},
  },
  'streamingData': <String, dynamic>{
    'adaptiveFormats': <dynamic>[
      _audioFormat(
          251, 'audio/webm', 'opus', 160000, 'https://example.com/webm-opus'),
    ],
  },
};

/// playerFixtureEmpty: tanpa streamingData/adaptiveFormats.
final Map<String, dynamic> playerFixtureEmpty = <String, dynamic>{};

/// playerFixtureCiphered: semua format audio cipered (signatureCipher, TANPA
/// url) -> streamUrl harus null, audioFormats kosong, tidak throw.
final Map<String, dynamic> playerFixtureCiphered = <String, dynamic>{
  'videoDetails': <String, dynamic>{
    'title': 'Hati-Hati',
    'author': 'Tulus',
    'lengthSeconds': '252',
    'thumbnail': <String, dynamic>{'thumbnails': _thumbnails120},
  },
  'streamingData': <String, dynamic>{
    'adaptiveFormats': <dynamic>[
      <String, dynamic>{
        'itag': 140,
        'mimeType': 'audio/mp4',
        'bitrate': 130000,
        'contentLength': '123456',
        'signatureCipher': 's=ABCDEF%3C49%3E',
      },
    ],
  },
};

/// playerFixtureFormatsOnly: adaptiveFormats kosong, tapi streamingData.formats
/// berisi audio m4a dengan url -> streamUrl diambil dari formats.
final Map<String, dynamic> playerFixtureFormatsOnly = <String, dynamic>{
  'videoDetails': <String, dynamic>{
    'title': 'Hati-Hati',
    'author': 'Tulus',
    'lengthSeconds': '252',
    'thumbnail': <String, dynamic>{'thumbnails': _thumbnails120},
  },
  'streamingData': <String, dynamic>{
    'adaptiveFormats': <dynamic>[],
    'formats': <dynamic>[
      _audioFormat(140, 'audio/mp4', 'mp4a.40.2', 130000,
          'https://example.com/m4a-from-formats'),
    ],
  },
};

/// searchFixtureAltHatiHati: search 'Hati-Hati Tulus' (filter songs) returns
/// shelf "Lagu" dengan alternatif videoId ALT_VIDEO (judul mengandung
/// 'Hati-Hati') — dipakai uji resilience fallback search.
final Map<String, dynamic> searchFixtureAltHatiHati = <String, dynamic>{
  'contents': <String, dynamic>{
    'tabbedSearchResultsRenderer': <String, dynamic>{
      'tabs': <dynamic>[
        <String, dynamic>{
          'tabRenderer': <String, dynamic>{
            'content': <String, dynamic>{
              'sectionListRenderer': <String, dynamic>{
                'contents': <dynamic>[
                  <String, dynamic>{
                    'musicShelfRenderer': <String, dynamic>{
                      'title': <String, dynamic>{'simpleText': 'Lagu'},
                      'contents': <dynamic>[
                        <String, dynamic>{
                          'musicResponsiveListItemRenderer': <String, dynamic>{
                            'flexColumns': <dynamic>[
                              <String, dynamic>{
                                'musicResponsiveListItemFlexColumnRenderer':
                                    <String, dynamic>{
                                  'text': <String, dynamic>{
                                    'runs': <dynamic>[
                                      <String, dynamic>{
                                        'text': 'Hati-Hati (Alternatif)',
                                        'navigationEndpoint': <String, dynamic>{
                                          'watchEndpoint': <String, dynamic>{
                                            'videoId': 'ALT_VIDEO',
                                          },
                                        },
                                      },
                                    ],
                                  },
                                },
                              },
                              <String, dynamic>{
                                'musicResponsiveListItemFlexColumnRenderer':
                                    <String, dynamic>{
                                  'text': <String, dynamic>{
                                    'simpleText': 'Tulus'
                                  },
                                },
                              },
                            ],
                            'thumbnail': <String, dynamic>{
                              'musicThumbnailRenderer': <String, dynamic>{
                                'thumbnail': <String, dynamic>{
                                  'thumbnails': <dynamic>[
                                    <String, dynamic>{
                                      'url':
                                          'https://i.ytimg.com/ALT_VIDEO.jpg',
                                      'width': 48,
                                      'height': 48,
                                    },
                                  ],
                                },
                              },
                            },
                          },
                        },
                      ],
                    },
                  },
                ],
              },
            },
          },
        },
      ],
    },
  },
};

/// lyricsBrowseDescriptionFixture: musicDescriptionShelfRenderer.
final Map<String, dynamic> lyricsBrowseDescriptionFixture = <String, dynamic>{
  'contents': <String, dynamic>{
    'sectionListRenderer': <String, dynamic>{
      'contents': <dynamic>[
        <String, dynamic>{
          'musicDescriptionShelfRenderer': <String, dynamic>{
            'description': <String, dynamic>{'simpleText': 'Lirik desc'},
            'footer': <String, dynamic>{'simpleText': 'Musixmatch'},
          },
        },
      ],
    },
  },
};

/// lyricsBrowseTimedFixture: musicTimedLyricsRenderer 3 baris synced.
final Map<String, dynamic> lyricsBrowseTimedFixture = <String, dynamic>{
  'contents': <String, dynamic>{
    'sectionListRenderer': <String, dynamic>{
      'contents': <dynamic>[
        <String, dynamic>{
          'musicTimedLyricsRenderer': <String, dynamic>{
            'sourceMessage': <String, dynamic>{'simpleText': 'Musixmatch'},
            'timedLyricsData': <dynamic>[
              <String, dynamic>{
                'lyricLine': 'Baris satu',
                'cueRange': <String, dynamic>{
                  'startTimeMilliseconds': '0',
                  'endTimeMilliseconds': '5000',
                },
              },
              <String, dynamic>{
                'lyricLine': 'Baris dua',
                'cueRange': <String, dynamic>{
                  'startTimeMilliseconds': '5000',
                  'endTimeMilliseconds': '10000',
                },
              },
              <String, dynamic>{
                'lyricLine': 'Baris tiga',
                'cueRange': <String, dynamic>{
                  'startTimeMilliseconds': '10000',
                  'endTimeMilliseconds': '15000',
                },
              },
            ],
          },
        },
      ],
    },
  },
};

/// lyricsBrowseEmptyFixture: tanpa section lyrics.
final Map<String, dynamic> lyricsBrowseEmptyFixture = <String, dynamic>{
  'contents': <String, dynamic>{
    'sectionListRenderer': <String, dynamic>{'contents': <dynamic>[]},
  },
};

/// relatedBrowseFixture: 2 carousel shelf, total 5 track.
final Map<String, dynamic> relatedBrowseFixture = <String, dynamic>{
  'contents': <String, dynamic>{
    'sectionListRenderer': <String, dynamic>{
      'contents': <dynamic>[
        _carouselShelf('Lagu Related', <dynamic>[
          _track('R1', 'Related One', 'Artist One'),
          _track('R2', 'Related Two', 'Artist Two'),
          _track('R3', 'Related Three', 'Artist Three'),
        ]),
        _carouselShelf('Video Related', <dynamic>[
          _track('R4', 'Related Four', 'Artist Four'),
          _track('R5', 'Related Five', 'Artist Five'),
        ]),
      ],
    },
  },
};
