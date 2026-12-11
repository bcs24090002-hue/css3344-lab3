import 'dart:typed_data';

class Aesthetic {
  const Aesthetic(this.id, this.name, this.vibe, this.color);
  final String id, name, vibe;
  final int color;
}

const aesthetics = <Aesthetic>[
  Aesthetic(
    'grunge',
    'Grunge',
    'Flannel, ripped denim, combat boots',
    0xFF8D7B5A,
  ),
  Aesthetic(
    'indie',
    'Indie',
    'Thrifted layers, cardigans, tote bags',
    0xFFD9A441,
  ),
  Aesthetic(
    'rock_punk',
    'Rock Punk',
    'Leather, studs, band tees, chains',
    0xFFE0383E,
  ),
  Aesthetic(
    'soft_boy',
    'Soft Boy',
    'Pastels, knitwear, pearls, loose fits',
    0xFFB8A1E3,
  ),
  Aesthetic(
    'y2k',
    'Y2K',
    'Baggy jeans, tiny tops, shiny accessories',
    0xFF4FC3F7,
  ),
  Aesthetic(
    'dark_academia',
    'Dark Academia',
    'Tweed, turtlenecks, loafers',
    0xFF7B5E3B,
  ),
  Aesthetic(
    'streetwear',
    'Streetwear',
    'Hoodies, sneakers, cargo pants',
    0xFF66BB6A,
  ),
];

Aesthetic? aestheticById(String? id) {
  for (final a in aesthetics) {
    if (a.id == id) return a;
  }
  return null;
}

class User {
  User(this.id, this.email, this.aesthetic);
  final int id;
  final String email;
  final String? aesthetic;
}

class Outfit {
  Outfit({
    required this.id,
    required this.userId,
    required this.category,
    required this.title,
    required this.notes,
    required this.image,
    required this.createdAt,
  });
  final int id, userId;
  final String category, title, notes, createdAt;
  final Uint8List image;
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}
