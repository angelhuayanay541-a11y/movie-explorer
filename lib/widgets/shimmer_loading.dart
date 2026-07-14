import 'package:flutter/material.dart';

class ShimmerLoading extends StatefulWidget {
  const ShimmerLoading({super.key});

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    // Controlador de la animación de parpadeo infinito
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: -2.0, end: 2.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Esqueleto del Banner Principal Gigante
              _buildShimmerBox(
                height: 500,
                width: double.infinity,
                borderRadius: 0,
              ),
              const SizedBox(height: 25),

              // Generamos 2 filas falsas de carruseles de películas
              _buildShimmerRow(),
              const SizedBox(height: 10),
              _buildShimmerRow(),
            ],
          ),
        );
      },
    );
  }

  // Genera una fila de carrusel con un título fantasma y portadas vacías
  Widget _buildShimmerRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Título de categoría falso
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: _buildShimmerBox(height: 20, width: 180, borderRadius: 4),
        ),
        // Fila de tarjetas grises parpadeantes
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: _buildShimmerBox(
                  height: 180,
                  width: 130,
                  borderRadius: 8,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Caja base gris con el efecto de degradado que se mueve continuamente
  Widget _buildShimmerBox({
    required double height,
    required double width,
    required double borderRadius,
  }) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          colors: const [
            Color(0xFF222222),
            Color(0xFF333333),
            Color(0xFF222222),
          ],
          begin: Alignment(_animation.value - 1, -0.3),
          end: Alignment(_animation.value + 1, 0.3),
        ),
      ),
    );
  }
}
