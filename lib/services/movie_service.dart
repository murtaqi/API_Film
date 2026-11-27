import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/explore_models.dart';
import '../models/movie.dart';

class MovieApiException implements Exception {
  const MovieApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class MovieService {
  MovieService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static final endpoint = Uri.https('ghibliapi.vercel.app', '/films');
  static final peopleEndpoint = Uri.https('ghibliapi.vercel.app', '/people');
  static final locationsEndpoint = Uri.https(
    'ghibliapi.vercel.app',
    '/locations',
  );

  Future<List<Movie>> fetchMovies() =>
      _fetchList(endpoint, 'film', Movie.fromJson);

  Future<List<GhibliCharacter>> fetchCharacters() =>
      _fetchList(peopleEndpoint, 'karakter', GhibliCharacter.fromJson);

  Future<List<GhibliLocation>> fetchLocations() =>
      _fetchList(locationsEndpoint, 'lokasi', GhibliLocation.fromJson);

  Future<List<T>> _fetchList<T>(
    Uri uri,
    String entityLabel,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw MovieApiException(
          'Server mengembalikan status ${response.statusCode}. Coba lagi nanti.',
        );
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! List) {
        throw FormatException('Respons bukan daftar $entityLabel.');
      }
      return data.map((item) {
        if (item is! Map<String, dynamic>) {
          throw FormatException('Data $entityLabel tidak valid.');
        }
        return fromJson(item);
      }).toList();
    } on TimeoutException {
      throw const MovieApiException(
        'Waktu tunggu habis. Periksa koneksi internet Anda.',
      );
    } on FormatException {
      throw MovieApiException(
        'Data $entityLabel tidak dapat diproses. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const MovieApiException(
        'Tidak dapat terhubung. Periksa koneksi internet Anda.',
      );
    }
  }

  void close() => _client.close();
}
