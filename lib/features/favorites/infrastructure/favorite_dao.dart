import 'package:sqflite/sqflite.dart';
import '../../../core/app_database.dart';
import '../../home/domain/song.dart';

class FavoriteDao {
  final AppDatabase _db = AppDatabase();

  Future<void> insertFavorite(Song song) async {
    final db = await _db.database;
    await db.insert(
      'favorites',
      {
        'id': song.id,
        'title': song.title,
        'artist': song.artist,
        'image': song.image,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Song>> getFavorites() async {
    final db = await _db.database;
    final maps = await db.query('favorites');
    return maps
        .map(
          (m) => Song(
            id: m['id'] as int,
            title: m['title'] as String,
            artist: m['artist'] as String,
            image: m['image'] as String,
          ),
        )
        .toList();
  }

  Future<void> updateArtist(int id, String newArtist) async {
    final db = await _db.database;
    await db.update(
      'favorites',
      {'artist': newArtist},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteFavorite(int id) async {
    final db = await _db.database;
    await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }
}
