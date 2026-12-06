import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../home/domain/song.dart';
import '../infrastructure/favorite_dao.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<Song> _favorites = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final data = await FavoriteDao().getFavorites();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('favorites_count', data.length);
    setState(() => _favorites = data);
  }

  void _showEditDialog(Song song) {
    final ctrl = TextEditingController(text: song.artist);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Artist'),
        content: TextField(controller: ctrl),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await FavoriteDao().updateArtist(song.id, ctrl.text);
              if (mounted) Navigator.pop(context);
              _loadFavorites();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Favorites (${_favorites.length})')),
      body: _favorites.isEmpty
          ? const Center(child: Text('No favorites yet'))
          : ListView.builder(
              itemCount: _favorites.length,
              itemBuilder: (context, index) {
                final song = _favorites[index];
                return Dismissible(
                  key: ValueKey(song.id),
                  onDismissed: (_) async {
                    await FavoriteDao().deleteFavorite(song.id);
                    _loadFavorites();
                  },
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: ListTile(
                    leading: song.image.isNotEmpty
                        ? Image.network(song.image, width: 50, height: 50, fit: BoxFit.cover)
                        : const Icon(Icons.music_note),
                    title: Text(song.title),
                    subtitle: Text(song.artist),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _showEditDialog(song),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () async {
                            await FavoriteDao().deleteFavorite(song.id);
                            _loadFavorites();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
