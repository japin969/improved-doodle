// Fixture offline untuk YtMusicApi (Fase 2).
//
// Struktur key sengaja disamakan dengan respons YouTube Music.
// Tidak ada network; semua data statis.

Map<String, dynamic> _responsiveTrack(String videoId, String title) =>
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
              'text': <String, dynamic>{'simpleText': 'Artist'},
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
        'navigationEndpoint': <String, dynamic>{
          'watchEndpoint': <String, dynamic>{'videoId': videoId},
        },
      },
    };

Map<String, dynamic> _carouselShelf(
  String title,
  String seeAllId,
  List<dynamic> items,
) =>
    <String, dynamic>{
      'musicCarouselShelfRenderer': <String, dynamic>{
        'header': <String, dynamic>{
          'musicCarouselShelfBasicHeaderRenderer': <String, dynamic>{
            'title': <String, dynamic>{'simpleText': title},
            'moreContentButton': <String, dynamic>{
              'buttonRenderer': <String, dynamic>{
                'navigationEndpoint': <String, dynamic>{
                  'browseEndpoint': <String, dynamic>{'browseId': seeAllId},
                },
              },
            },
          },
        },
        'contents': items,
      },
    };

/// homePage1: dua carousel shelf + continuation CONT_TOKEN_1 + background banner.
final Map<String, dynamic> homePage1 = <String, dynamic>{
  'contents': <String, dynamic>{
    'singleColumnBrowseResultsRenderer': <String, dynamic>{
      'tabs': <dynamic>[
        <String, dynamic>{
          'tabRenderer': <String, dynamic>{
            'content': <String, dynamic>{
              'sectionListRenderer': <String, dynamic>{
                'contents': <dynamic>[
                  _carouselShelf('Recommended', 'FEED1', <dynamic>[
                    _responsiveTrack('V1', 'Song One'),
                    _responsiveTrack('V2', 'Song Two'),
                  ]),
                  _carouselShelf('Popular', 'FEED2', <dynamic>[
                    _responsiveTrack('V3', 'Song Three'),
                  ]),
                ],
                'continuations': <dynamic>[
                  <String, dynamic>{
                    'nextContinuationData': <String, dynamic>{
                      'continuation': 'CONT_TOKEN_1',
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
  'background': <String, dynamic>{
    'thumbnails': <dynamic>[
      <String, dynamic>{
        'url': 'https://i.ytimg.com/home-bg.jpg',
        'width': 168,
        'height': 96,
      },
    ],
  },
};

/// homePage2: continuation page dengan satu shelf + continuation CONT_TOKEN_2.
final Map<String, dynamic> homePage2 = <String, dynamic>{
  'continuationContents': <String, dynamic>{
    'sectionListContinuation': <String, dynamic>{
      'contents': <dynamic>[
        _carouselShelf('Continued', 'FEED3', <dynamic>[
          _responsiveTrack('V4', 'Song Four'),
        ]),
      ],
      'continuations': <dynamic>[
        <String, dynamic>{
          'nextContinuationData': <String, dynamic>{
            'continuation': 'CONT_TOKEN_2',
          },
        },
      ],
    },
  },
};

/// emptyBrowse: respons tanpa sectionList dan tanpa continuationContents.
final Map<String, dynamic> emptyBrowse = <String, dynamic>{
  'contents': <String, dynamic>{},
};

/// noContinuation: halaman pertama tanpa field continuations.
final Map<String, dynamic> noContinuation = <String, dynamic>{
  'contents': <String, dynamic>{
    'singleColumnBrowseResultsRenderer': <String, dynamic>{
      'tabs': <dynamic>[
        <String, dynamic>{
          'tabRenderer': <String, dynamic>{
            'content': <String, dynamic>{
              'sectionListRenderer': <String, dynamic>{
                'contents': <dynamic>[
                  _carouselShelf('No More', 'FEED4', <dynamic>[
                    _responsiveTrack('V5', 'Song Five'),
                  ]),
                ],
              },
            },
          },
        },
      ],
    },
  },
};
