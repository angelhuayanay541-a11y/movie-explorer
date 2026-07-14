import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../widgets/movie_slider.dart';
import '../widgets/movie_search_delegate.dart';
import '../widgets/shimmer_loading.dart';
import 'detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<MovieProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF141414), // Negro clásico de Netflix

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        child: const Icon(Icons.search, size: 28),
        onPressed: () {
          showSearch(context: context, delegate: MovieSearchDelegate());
        },
      ),

      body: movieProvider.isLoading
          ? ShimmerLoading()
          : SingleChildScrollView(
              child: Column(
                children: [
                  // 1. BANNER PRINCIPAL (Película Destacada)
                  if (movieProvider.trendingMovies.isNotEmpty)
                    _buildMainBanner(context, movieProvider.trendingMovies[0]),

                  const SizedBox(height: 15),

                  // 2. BARRA DE FILTRO POR GÉNEROS
                  _buildGenreFilterBar(movieProvider),

                  const SizedBox(height: 15),

                  // 3. CARRUSEL DE MI LISTA (Solo si hay guardadas)
                  if (movieProvider.favoriteMovies.isNotEmpty)
                    MovieSlider(
                      movies: movieProvider.favoriteMovies,
                      title: 'Mi Lista ❤️',
                    ),

                  // 4. CARRUSELES HORIZONTALES DINÁMICOS
                  MovieSlider(
                    movies: movieProvider.trendingMovies,
                    title: movieProvider.selectedGenreId == 0
                        ? 'Tendencias Ahora'
                        : 'Destacadas del Género',
                  ),
                  MovieSlider(
                    movies: movieProvider.popularMovies,
                    title: 'Aclamadas por la Crítica',
                  ),
                  MovieSlider(
                    movies: movieProvider.upcomingMovies,
                    title: 'Novedades de la Categoría',
                  ),
                ],
              ),
            ),
    );
  }

  // Widget de la barra horizontal para seleccionar los géneros
  Widget _buildGenreFilterBar(MovieProvider provider) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: provider.genres.length,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemBuilder: (context, index) {
          final genre = provider.genres[index];
          final isSelected = provider.selectedGenreId == genre['id'];

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: ChoiceChip(
              label: Text(
                genre['name'],
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              selected: isSelected,
              selectedColor: Colors.white,
              backgroundColor: Colors.grey[900],
              checkmarkColor: Colors.black,
              onSelected: (bool selected) {
                if (selected) {
                  provider.changeGenre(genre['id']);
                }
              },
            ),
          );
        },
      ),
    );
  }

  // Widget para construir el póster gigante de arriba
  Widget _buildMainBanner(BuildContext context, dynamic movie) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => DetailScreen(movie: movie)),
      ),
      child: Stack(
        children: [
          Container(
            height: 500,
            width: double.infinity,
            foregroundDecoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, Color(0xFF141414)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Image.network(movie.fullPosterUrl, fit: BoxFit.cover),
          ),
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Center(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailScreen(movie: movie),
                  ),
                ),
                icon: const Icon(Icons.play_arrow, size: 28),
                label: const Text(
                  'Reproducir',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
