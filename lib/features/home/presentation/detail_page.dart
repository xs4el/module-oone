import 'package:flutter/material.dart';
import '../domain/song.dart';

class DetailPage extends StatelessWidget {
  final Song song;

  const DetailPage({super.key, required this.song});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(song.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: song.image.isNotEmpty
                    ? Image.network(song.image, height: 220, fit: BoxFit.cover)
                    : const Icon(Icons.music_note, size: 120),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              song.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Artist: ${song.artist}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
