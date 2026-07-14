import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart'; // Importamos el reproductor
import '../models/movie.dart';
import '../providers/movie_provider.dart';

class DetailScreen extends StatefulWidget {
  final Movie movie;

  const DetailScreen({super.key, required this.movie});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  YoutubePlayerController? _controller;
  bool _loadingTrailer = true;

  @override
  void initState() {
    super.initState();
    _loadTrailerVideo();
  }

  // Carga el código de YouTube al entrar a la pantalla
  Future<void> _loadTrailerVideo() async {
    final movieProvider = Provider.of<MovieProvider>(context, listen: false);
    final String? videoKey = await movieProvider.getMovieTrailer(
      widget.movie.id,
    );

    if (videoKey != null && mounted) {
      _controller = YoutubePlayerController.fromVideoId(
        videoId: videoKey,
        autoPlay: false,
        params: const YoutubePlayerParams(
          showControls: true,
          showFullscreenButton: true,
        ),
      );
    }
    setState(() {
      _loadingTrailer = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<MovieProvider>(context);
    final isFav = movieProvider.isFavorite(widget.movie);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.movie.title),
        actions: [
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.red : Colors.white,
              size: 28,
            ),
            onPressed: () => movieProvider.toggleFavorite(widget.movie),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // CONTENEDOR MULTIMEDIA: Muestra el vídeo o el póster estático alternativo
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: _loadingTrailer
                    ? const SizedBox(
                        height: 250,
                        child: Center(
                          child: CircularProgressIndicator(color: Colors.red),
                        ),
                      )
                    : _controller != null
                    ? Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: YoutubePlayer(controller: _controller!),
                      )
                    : Image.network(
                        widget.movie.fullPosterUrl,
                        height: 350,
                        fit: BoxFit.cover,
                      ),
              ),
            ),

            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 28),
                const SizedBox(width: 5),
                Text(
                  widget.movie.voteAverage.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  '/10',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sinopsis',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.movie.overview.isEmpty
                        ? 'No hay sinopsis disponible.'
                        : widget.movie.overview,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                    textAlign: TextAlign.justify,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
