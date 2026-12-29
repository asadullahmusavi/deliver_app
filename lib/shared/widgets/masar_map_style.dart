/// Shared by the Maps SDK for Android and the web JavaScript renderer.
final masarMapStyle = [
  {
    'featureType': 'all',
    'elementType': 'geometry',
    'stylers': [
      {'color': '#eceff6'},
    ],
  },
  {
    'featureType': 'water',
    'elementType': 'geometry',
    'stylers': [
      {'color': '#dae6fc'},
    ],
  },
  {
    'featureType': 'road',
    'elementType': 'geometry',
    'stylers': [
      {'color': '#ffffff'},
    ],
  },
  {
    'featureType': 'road.local',
    'elementType': 'geometry',
    'stylers': [
      {'visibility': 'simplified'},
    ],
  },
  {
    'elementType': 'labels.text.fill',
    'stylers': [
      {'color': '#475069'},
    ],
  },
  for (final feature in [
    'poi',
    'transit',
    'road.local',
    'administrative.land_parcel',
  ])
    {
      'featureType': feature,
      'elementType': 'labels',
      'stylers': [
        {'visibility': 'off'},
      ],
    },
];
