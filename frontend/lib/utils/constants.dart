class AppConstants {
  // ── API ────────────────────────────────────────────────────────────────────
  static const String baseUrl       = 'http://10.0.2.2:3000/api';
  static const String authEndpoint       = '$baseUrl/auth';
  static const String resourcesEndpoint  = '$baseUrl/resources';
  static const String lightConesEndpoint = '$baseUrl/light-cones';
  static const String ordersEndpoint     = '$baseUrl/orders';

  // ── Local storage keys ─────────────────────────────────────────────────────
  static const String tokenKey    = 'auth_token';
  static const String userKey     = 'user_data';
  static const String roleKey     = 'user_role';

  // ── Resource categories ────────────────────────────────────────────────────
  static const List<String> resourceCategories = [
    'Oneiric Shard',
    'Pass',
    'Misc',
  ];

  static const Map<String, List<String>> resourceNames = {
    'Oneiric Shard': ['Oneiric Shard'],
    'Pass': ['Star Rail Special Pass', 'Star Rail Pass'],
    'Misc': [
      'Credit',
      'Fuel',
      'Self-Modeling Resin',
      'Variable Dice',
      "Traveler's Guide",
      'Refined Aether',
      'Lost Crystal',
      'Tears of Dreams',
      'Tracks of Destiny',
      'Tears of Souls',
    ],
  };

  // ── Resource asset image paths ─────────────────────────────────────────────
  static const Map<String, String> resourceImages = {
    'Oneiric Shard':         'assets/resources/oneiric_shard.png',
    'Star Rail Special Pass':'assets/resources/star_rail_special_pass.png',
    'Star Rail Pass':        'assets/resources/star_rail_pass.png',
    'Credit':                'assets/resources/credit.png',
    'Fuel':                  'assets/resources/fuel.png',
    'Self-Modeling Resin':   'assets/resources/self_modeling_resin.png',
    'Variable Dice':         'assets/resources/variable_dice.png',
    "Traveler's Guide":      'assets/resources/travelers_guide.png',
    'Refined Aether':        'assets/resources/refined_aether.png',
    'Lost Crystal':          'assets/resources/lost_crystal.png',
    'Tears of Dreams':       'assets/resources/tears_of_dreams.png',
    'Tracks of Destiny':     'assets/resources/tracks_of_destiny.png',
    'Tears of Souls':        'assets/resources/tears_of_souls.png',
  };

  static String getResourceImage(String name) {
    return resourceImages[name] ?? 'assets/resources/placeholder.png';
  }

  // ── Light cone star ratings ────────────────────────────────────────────────
  static const List<int> starRatings = [3, 4, 5];

  // ── Validation ─────────────────────────────────────────────────────────────
  static const int minPasswordLength  = 8;
  static const int minUsernameLength  = 3;
  static const int minDescriptionLength = 10;
  static const double maxImageSizeMB  = 5.0;
}