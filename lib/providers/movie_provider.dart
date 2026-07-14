import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class MovieProvider extends ChangeNotifier {
  final String _apiKey = 'TU_API_KEY_AQUÍ';
  final String _baseUrl = 'api.themoviedb.org';

  List<Movie> trendingMovies = [];
  List<Movie> popularMovies = [];
  List<Movie> upcomingMovies = [];
  bool isLoading = true;

  int selectedGenreId = 0;

  final List<Map<String, dynamic>> genres = [
    {'id': 0, 'name': 'Todos'},
    {'id': 28, 'name': 'Acción'},
    {'id': 16, 'name': 'Animación'},
    {'id': 35, 'name': 'Comedia'},
    {'id': 27, 'name': 'Terror'},
    {'id': 878, 'name': 'Ciencia Ficción'},
  ];

  List<Movie> favoriteMovies = [];

  bool isFavorite(Movie movie) {
    return favoriteMovies.any((m) => m.id == movie.id);
  }

  void toggleFavorite(Movie movie) {
    if (isFavorite(movie)) {
      favoriteMovies.removeWhere((m) => m.id == movie.id);
    } else {
      favoriteMovies.add(movie);
    }
    notifyListeners();
  }

  MovieProvider() {
    initNetflixData();
  }

  // Carga todas las categorías al mismo tiempo
  Future<void> initNetflixData() async {
    isLoading = true;
    notifyListeners();

    // Ejecutamos las tres peticiones en paralelo para que sea súper rápido
    await Future.wait([
      _getMovies('3/trending/movie/day', (list) => trendingMovies = list),
      _getMovies('3/movie/popular', (list) => popularMovies = list),
      _getMovies('3/movie/upcoming', (list) => upcomingMovies = list),
    ]);

    isLoading = false;
    notifyListeners();
  }

  Future<void> _getMovies(
    String segment,
    Function(List<Movie>) onSuccess,
  ) async {
    final url = Uri.https(_baseUrl, segment, {
      'api_key': _apiKey,
      'language': 'es-ES',
    });

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedData = json.decode(response.body);
        final List<dynamic> results = decodedData['results'];
        final List<Movie> movies = results
            .map((json) => Movie.fromJson(json))
            .toList();
        onSuccess(movies);
      }
    } catch (error) {
      print('Error cargando $segment: $error');
    }
  }

  // Función para buscar películas en la API por su nombre
  Future<List<Movie>> searchMovies(String query) async {
    if (query.isEmpty) return [];

    final url = Uri.https(_baseUrl, '3/search/movie', {
      'api_key': _apiKey,
      'language': 'es-ES',
      'query': query,
    });

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedData = json.decode(response.body);
        final List<dynamic> results = decodedData['results'];
        return results.map((json) => Movie.fromJson(json)).toList();
      }
    } catch (error) {
      print('Error al buscar películas: $error');
    }
    return [];
  }

  // Busca el video del trailer en YouTube usando el ID de la película
  Future<String?> getMovieTrailer(int movieId) async {
    final url = Uri.https(_baseUrl, '3/movie/$movieId/videos', {
      'api_key': _apiKey,
      'language': 'es-ES', // Intentamos buscarlo en español
    });

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedData = json.decode(response.body);
        final List<dynamic> results = decodedData['results'];

        // Buscamos un video que sea de tipo 'Trailer' y de la plataforma 'YouTube'
        final trailer = results.firstWhere(
          (video) => video['type'] == 'Trailer' && video['site'] == 'YouTube',
          orElse: () => null,
        );

        // Si no encuentra en español, a veces está sin idioma asignado; tomamos el primero disponible
        if (trailer != null) return trailer['key'];
        if (results.isNotEmpty) return results[0]['key'];
      }
    } catch (error) {
      print('Error obteniendo trailer para ID $movieId: $error');
    }
    return null; // Si no hay video, devuelve nulo
  }

  // Cambia el género seleccionado y vuelve a pedir las películas filtradas
  Future<void> changeGenre(int genreId) async {
    selectedGenreId = genreId;
    isLoading = true;
    notifyListeners();

    if (genreId == 0) {
      // Si elige 'Todos', recarga la data inicial normal
      await initNetflixData();
    } else {
      // Si elige un género, filtra los endpoints usando el parámetro 'with_genres'
      await Future.wait([
        _getMoviesFiltered(
          '3/discover/movie',
          genreId,
          (list) => trendingMovies = list,
        ),
        _getMoviesFiltered(
          '3/discover/movie',
          genreId,
          (list) => popularMovies = list,
          sortBy: 'vote_average.desc',
        ),
        _getMoviesFiltered(
          '3/discover/movie',
          genreId,
          (list) => upcomingMovies = list,
          sortBy: 'primary_release_date.desc',
        ),
      ]);
      isLoading = false;
      notifyListeners();
    }
  }

  // Petición interna de ayuda para traer películas filtradas por género
  Future<void> _getMoviesFiltered(
    String segment,
    int genreId,
    Function(List<Movie>) onSuccess, {
    String sortBy = 'popularity.desc',
  }) async {
    final url = Uri.https(_baseUrl, segment, {
      'api_key': _apiKey,
      'language': 'es-ES',
      'with_genres': genreId.toString(),
      'sort_by': sortBy,
    });

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedData = json.decode(response.body);
        final List<dynamic> results = decodedData['results'];
        final List<Movie> movies = results
            .map((json) => Movie.fromJson(json))
            .toList();
        onSuccess(movies);
      }
    } catch (error) {
      print('Error cargando películas filtradas: $error');
    }
  }
}
