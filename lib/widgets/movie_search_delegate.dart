import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../models/movie.dart';
import '../screens/detail_screen.dart';

class MovieSearchDelegate extends SearchDelegate {
  @override
  String get searchFieldLabel => 'Buscar película...';

  // Botón para limpiar el texto (la "X")
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
    ];
  }

  // Botón para regresar atrás (Flecha izquierda)
  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  // Lo que pasa cuando el usuario presiona "Enter" en el teclado
  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  // Lo que se muestra mientras el usuario va escribiendo letra por letra
  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults(context);
  }

  // Widget reutilizable para mostrar los resultados en una lista estilo Netflix
  Widget _buildSearchResults(BuildContext context) {
    if (query.isEmpty) {
      return const Center(
        child: Icon(
          Icons.movie_creation_outlined,
          size: 100,
          color: Colors.grey,
        ),
      );
    }

    final movieProvider = Provider.of<MovieProvider>(context, listen: false);

    return FutureBuilder(
      future: movieProvider.searchMovies(query),
      builder: (context, AsyncSnapshot<List<Movie>> snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.red),
          );
        }

        final movies = snapshot.data!;

        if (movies.isEmpty) {
          return const Center(
            child: Text(
              'No se encontraron resultados.',
              style: TextStyle(fontSize: 16),
            ),
          );
        }

        return ListView.builder(
          itemCount: movies.length,
          itemBuilder: (context, index) {
            final movie = movies[index];
            return ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.network(
                  movie.fullPosterUrl,
                  width: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.movie),
                ),
              ),
              title: Text(movie.title),
              subtitle: Text('⭐ ${movie.voteAverage.toStringAsFixed(1)}'),
              onTap: () {
                // Al hacer clic en un resultado, vamos directo a su pantalla de detalle
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailScreen(movie: movie),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
