import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/song.dart';

class SongApi {
  Future<List<Song>> getSongs() async {
    final uri = Uri.parse(
      'https://songapi-fcbahjbha7dabkan.eastus-01.azurewebsites.net/api/songs',
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> decoded = jsonDecode(response.body);
      final List<dynamic> results = decoded['results'] ?? [];
      return results.map((json) => Song.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load songs');
    }
  }
}
