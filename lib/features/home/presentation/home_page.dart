import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/song.dart';
import '../infrastructure/song_api.dart';
import '../../favorites/infrastructure/favorite_dao.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Song>> _songsFuture;
  int _savedCount = 0;

  @override
  void initState() {
    super.initState();
    _songsFuture = SongApi().getSongs();
    _loadCount();
  }

  Future<void> _loadCount() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _savedCount = prefs.getInt('favorites_count') ?? 0);
  }

  Future<void> _saveFavorite(Song song) async {
    await FavoriteDao().insertFavorite(song);
    final favs = await FavoriteDao().getFavorites();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('favorites_count', favs.length);
    setState(() => _savedCount = favs.length);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${song.title} saved to favorites')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Explore (Favorites: $_savedCount)')),
      body: FutureBuilder<List<Song>>(
        future: _songsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final songs = snapshot.data ?? [];
          return ListView.builder(
            itemCount: songs.length,
            itemBuilder: (context, index) {
              final song = songs[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: song.image.isNotEmpty
                      ? Image.network(song.image, width: 50, height: 50, fit: BoxFit.cover)
                      : const Icon(Icons.music_note),
                  title: Text(song.title),
                  subtitle: Text(song.artist),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DetailPage(song: song)),
                    );
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite_border),
                    onPressed: () => _saveFavorite(song),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
