/// Fixture offline untuk parser YTMusic.
///
/// Struktur key sengaja disamakan dengan respons YouTube Music.
/// Tidak ada network; semua data statis.

/// 1. musicResponsiveListItemRenderer — lagu dengan videoId, 2 artist, 1 album.
final Map<String, dynamic> fixtureResponsiveSong = <String, dynamic>{
  'musicResponsiveListItemRenderer': <String, dynamic>{
    'flexColumns': <dynamic>[
      <String, dynamic>{
        'musicResponsiveListItemFlexColumnRenderer': <String, dynamic>{
          'text': <String, dynamic>{
            'runs': <dynamic>[
              <String, dynamic>{
                'text': 'Song Title',
                'navigationEndpoint': <String, dynamic>{
                  'watchEndpoint': <String, dynamic>{'videoId': 'VIDEO123'},
                },
              },
            ],
          },
        },
      },
      <String, dynamic>{
        'musicResponsiveListItemFlexColumnRenderer': <String, dynamic>{
          'text': <String, dynamic>{
            'runs': <dynamic>[
              <String, dynamic>{
                'text': 'Artist One',
                'navigationEndpoint': <String, dynamic>{
                  'browseEndpoint': <String, dynamic>{
                    'browseId': 'UCARTIST1',
                    'browseEndpointContextSupportedConfigs': <String, dynamic>{
                      'browseEndpointContextMusicConfig': <String, dynamic>{
                        'pageType': 'MUSIC_PAGE_TYPE_ARTIST',
                      },
                    },
                  },
                },
              },
              <String, dynamic>{
                'text': 'Artist Two',
                'navigationEndpoint': <String, dynamic>{
                  'browseEndpoint': <String, dynamic>{
                    'browseId': 'UCARTIST2',
                    'browseEndpointContextSupportedConfigs': <String, dynamic>{
                      'browseEndpointContextMusicConfig': <String, dynamic>{
                        'pageType': 'MUSIC_PAGE_TYPE_ARTIST',
                      },
                    },
                  },
                },
              },
              <String, dynamic>{
                'text': 'Album Name',
                'navigationEndpoint': <String, dynamic>{
                  'browseEndpoint': <String, dynamic>{
                    'browseId': 'MPREB_ALBUM1',
                    'browseEndpointContextSupportedConfigs': <String, dynamic>{
                      'browseEndpointContextMusicConfig': <String, dynamic>{
                        'pageType': 'MUSIC_PAGE_TYPE_ALBUM',
                      },
                    },
                  },
                },
              },
            ],
          },
        },
      },
      <String, dynamic>{
        'musicResponsiveListItemFlexColumnRenderer': <String, dynamic>{
          'text': <String, dynamic>{'simpleText': '3:45'},
        },
      },
    ],
    'thumbnail': <String, dynamic>{
      'musicThumbnailRenderer': <String, dynamic>{
        'thumbnail': <String, dynamic>{
          'thumbnails': <dynamic>[
            <String, dynamic>{
              'url': 'https://i.ytimg.com/1.jpg',
              'width': 48,
              'height': 48,
            },
            <String, dynamic>{
              'url': 'https://i.ytimg.com/2.jpg',
              'width': 168,
              'height': 168,
            },
          ],
        },
      },
    },
    'navigationEndpoint': <String, dynamic>{
      'watchEndpoint': <String, dynamic>{'videoId': 'VIDEO123'},
    },
  },
};

/// 2. musicTwoRowItemRenderer — album/playlist dengan browseId/playlistId.
final Map<String, dynamic> fixtureTwoRowAlbum = <String, dynamic>{
  'musicTwoRowItemRenderer': <String, dynamic>{
    'navigationEndpoint': <String, dynamic>{
      'browseEndpoint': <String, dynamic>{'browseId': 'MPREB_PLAYLIST1'},
    },
    'thumbnailRenderer': <String, dynamic>{
      'musicThumbnailRenderer': <String, dynamic>{
        'thumbnail': <String, dynamic>{
          'thumbnails': <dynamic>[
            <String, dynamic>{
              'url': 'https://i.ytimg.com/two.jpg',
              'width': 168,
              'height': 168,
            },
          ],
        },
      },
    },
    'title': <String, dynamic>{'simpleText': 'Playlist Title'},
    'subtitle': <String, dynamic>{'simpleText': 'Artist • 10 songs'},
  },
};

/// 3. musicNavigationButtonRenderer — mood/genre button.
final Map<String, dynamic> fixtureNavigationButton = <String, dynamic>{
  'musicNavigationButtonRenderer': <String, dynamic>{
    'buttonText': <String, dynamic>{'simpleText': 'Chill'},
    'clickCommand': <String, dynamic>{
      'browseEndpoint': <String, dynamic>{
        'browseId': 'MUSICPAGE_CHILL',
        'params': 'PARAMS123',
      },
    },
    'solid': <String, dynamic>{'leftStripeColor': '#7C3AED'},
  },
};

/// 4. musicCarouselShelfRenderer — header + moreContentButton + 3 item.
final Map<String, dynamic> fixtureCarouselShelf = <String, dynamic>{
  'musicCarouselShelfRenderer': <String, dynamic>{
    'header': <String, dynamic>{
      'musicCarouselShelfBasicHeaderRenderer': <String, dynamic>{
        'title': <String, dynamic>{'simpleText': 'Recommended'},
        'moreContentButton': <String, dynamic>{
          'buttonRenderer': <String, dynamic>{
            'navigationEndpoint': <String, dynamic>{
              'browseEndpoint': <String, dynamic>{'browseId': 'FEED1'},
            },
          },
        },
      },
    },
    'contents': <dynamic>[
      fixtureResponsiveSong,
      fixtureTwoRowAlbum,
      fixtureResponsiveSong,
    ],
    'backgroundImage': <String, dynamic>{
      'thumbnails': <dynamic>[
        <String, dynamic>{
          'url': 'https://i.ytimg.com/banner.jpg',
          'width': 168,
          'height': 96,
        },
      ],
    },
  },
};

/// 5. gridRenderer — header + items.
final Map<String, dynamic> fixtureGridShelf = <String, dynamic>{
  'gridRenderer': <String, dynamic>{
    'header': <String, dynamic>{
      'gridHeaderRenderer': <String, dynamic>{
        'title': <String, dynamic>{'simpleText': 'Grid Title'},
      },
    },
    'items': <dynamic>[fixtureResponsiveSong],
  },
};

/// 6. musicShelfRenderer tanpa items (untuk test skip).
final Map<String, dynamic> fixtureEmptyShelf = <String, dynamic>{
  'musicShelfRenderer': <String, dynamic>{
    'title': <String, dynamic>{'simpleText': 'Empty'},
  },
};
