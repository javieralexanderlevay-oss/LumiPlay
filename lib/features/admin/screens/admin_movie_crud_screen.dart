import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/admin_dashboard_controller.dart';
import '../../../shared/models/movie_model.dart';
import '../../../shared/models/series_model.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AdminMovieCrudScreen extends ConsumerStatefulWidget {
  const AdminMovieCrudScreen({super.key});

  @override
  ConsumerState<AdminMovieCrudScreen> createState() => _AdminMovieCrudScreenState();
}

class _AdminMovieCrudScreenState extends ConsumerState<AdminMovieCrudScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(adminDashboardControllerProvider);

    final filteredMovies = dashboardState.movies.where((m) {
      return m.titulo.toLowerCase().contains(_searchQuery) || m.categoria.toLowerCase().contains(_searchQuery);
    }).toList();

    final filteredSeries = dashboardState.series.where((s) {
      return s.titulo.toLowerCase().contains(_searchQuery) || s.descripcion.toLowerCase().contains(_searchQuery);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.go('/admin/dashboard'),
        ),
        title: const Text('Gestión del Catálogo', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white30,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Películas'),
            Tab(text: 'Series'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Buscador
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar por título o categoría...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear, color: Colors.white54), onPressed: () => _searchController.clear())
                    : null,
                filled: true,
                fillColor: AppColors.secondary.withOpacity(0.5),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),

          // Contenido de Tabs
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMoviesList(filteredMovies),
                _buildSeriesList(filteredSeries),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditBottomSheet(context, null),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildMoviesList(List<Movie> movies) {
    if (movies.isEmpty) {
      return const Center(child: Text('No hay películas en el catálogo', style: TextStyle(color: AppColors.textSecondary)));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return _buildCatalogItemTile(
          title: movie.titulo,
          subtitle: '${movie.categoria} • ${movie.duracion}',
          poster: movie.poster,
          rating: movie.rating,
          onTap: () => _showAddEditBottomSheet(context, movie),
          onDelete: () => _confirmDeleteDialog(context, isMovie: true, id: movie.id, title: movie.titulo),
        );
      },
    );
  }

  Widget _buildSeriesList(List<Series> seriesList) {
    if (seriesList.isEmpty) {
      return const Center(child: Text('No hay series en el catálogo', style: TextStyle(color: AppColors.textSecondary)));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      itemCount: seriesList.length,
      itemBuilder: (context, index) {
        final series = seriesList[index];
        return _buildCatalogItemTile(
          title: series.titulo,
          subtitle: '${series.temporadas} Temporadas',
          poster: series.poster,
          rating: 4.5, // Default rating for series mock
          onTap: () => _showAddEditBottomSheet(context, series),
          onDelete: () => _confirmDeleteDialog(context, isMovie: false, id: series.id, title: series.titulo),
        );
      },
    );
  }

  Widget _buildCatalogItemTile({
    required String title,
    required String subtitle,
    required String poster,
    required double rating,
    required VoidCallback onTap,
    required VoidCallback onDelete,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 50,
            height: 70,
            color: Colors.black26,
            child: CachedNetworkImage(
              imageUrl: poster,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) => const Icon(Icons.movie_outlined, color: Colors.white24),
            ),
          ),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.star, color: AppColors.accent, size: 14),
                const SizedBox(width: 4),
                Text(rating.toString(), style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.white70), onPressed: onTap),
            IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.primary), onPressed: onDelete),
          ],
        ),
      ),
    );
  }

  void _showAddEditBottomSheet(BuildContext context, dynamic item) {
    final isEdit = item != null;
    final isMovie = !isEdit || item is Movie;

    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: isEdit ? item.titulo : '');
    final descController = TextEditingController(text: isEdit ? item.descripcion : '');
    final posterController = TextEditingController(text: isEdit ? item.poster : 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=500');
    final bannerController = TextEditingController(text: isEdit ? item.banner : 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=1200');
    final durationController = TextEditingController(text: isEdit ? (isMovie ? item.duracion : '') : '2h 15m');
    final categoryController = TextEditingController(text: isEdit ? (isMovie ? item.categoria : 'Acción') : 'Acción');
    final ratingController = TextEditingController(text: isEdit ? (isMovie ? item.rating.toString() : '4.5') : '4.5');
    final seasonsController = TextEditingController(text: isEdit ? (!isMovie ? item.temporadas.toString() : '') : '1');

    var formTypeIsMovie = isMovie;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        isEdit ? 'Editar Multimedia' : 'Añadir al Catálogo',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),

                      // Selector de Tipo si es Nuevo
                      if (!isEdit) ...[
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: const Center(child: Text('Película')),
                                selected: formTypeIsMovie,
                                selectedColor: AppColors.primary,
                                backgroundColor: Colors.white.withOpacity(0.05),
                                labelStyle: TextStyle(color: formTypeIsMovie ? Colors.white : Colors.white70, fontWeight: FontWeight.bold),
                                onSelected: (val) => setModalState(() => formTypeIsMovie = true),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ChoiceChip(
                                label: const Center(child: Text('Serie')),
                                selected: !formTypeIsMovie,
                                selectedColor: AppColors.primary,
                                backgroundColor: Colors.white.withOpacity(0.05),
                                labelStyle: TextStyle(color: !formTypeIsMovie ? Colors.white : Colors.white70, fontWeight: FontWeight.bold),
                                onSelected: (val) => setModalState(() => formTypeIsMovie = false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Título
                      TextFormField(
                        controller: titleController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Título', labelStyle: TextStyle(color: Colors.white60)),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese un título' : null,
                      ),
                      const SizedBox(height: 12),

                      // Sinopsis
                      TextFormField(
                        controller: descController,
                        maxLines: 3,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Sinopsis', labelStyle: TextStyle(color: Colors.white60)),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese la descripción' : null,
                      ),
                      const SizedBox(height: 12),

                      // Poster & Banner URLs
                      TextFormField(
                        controller: posterController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'URL Poster (Image Link)', labelStyle: TextStyle(color: Colors.white60)),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese la URL del póster' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: bannerController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'URL Banner (Image Link)', labelStyle: TextStyle(color: Colors.white60)),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese la URL del banner' : null,
                      ),
                      const SizedBox(height: 12),

                      // Categoría y Rating
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: categoryController,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(labelText: 'Categoría', labelStyle: TextStyle(color: Colors.white60)),
                              validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese categoría' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: ratingController,
                              style: const TextStyle(color: Colors.white),
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Rating (0-5)', labelStyle: TextStyle(color: Colors.white60)),
                              validator: (val) {
                                final parsed = double.tryParse(val ?? '');
                                if (parsed == null || parsed < 0 || parsed > 5) return 'Valor de 0 a 5';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Duración (Solo Películas) o Temporadas (Solo Series)
                      if (formTypeIsMovie)
                        TextFormField(
                          controller: durationController,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(labelText: 'Duración (ej: 2h 15m)', labelStyle: TextStyle(color: Colors.white60)),
                          validator: (val) => formTypeIsMovie && (val == null || val.trim().isEmpty) ? 'Ingrese la duración' : null,
                        )
                      else
                        TextFormField(
                          controller: seasonsController,
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Número de Temporadas', labelStyle: TextStyle(color: Colors.white60)),
                          validator: (val) => !formTypeIsMovie && (int.tryParse(val ?? '') == null) ? 'Ingrese temporadas' : null,
                        ),
                      const SizedBox(height: 24),

                      // Botón Guardar
                      ElevatedButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;

                          final adminNotifier = ref.read(adminDashboardControllerProvider.notifier);

                          if (formTypeIsMovie) {
                            final movie = Movie.create(
                              titulo: titleController.text.trim(),
                              descripcion: descController.text.trim(),
                              poster: posterController.text.trim(),
                              banner: bannerController.text.trim(),
                              duracion: durationController.text.trim(),
                              categoria: categoryController.text.trim(),
                              rating: double.parse(ratingController.text),
                              trailer: 'assets/movies/trailers/trailer_1.mp4',
                              videoLocal: 'assets/movies/trailers/trailer_1.mp4',
                              fechaEstreno: isEdit ? (item as Movie).fechaEstreno : DateTime.now(),
                              favorito: isEdit ? (item as Movie).favorito : false,
                            );
                            if (isEdit) movie.id = (item as Movie).id;

                            await adminNotifier.saveMovie(movie);
                          } else {
                            final series = Series.create(
                              titulo: titleController.text.trim(),
                              descripcion: descController.text.trim(),
                              poster: posterController.text.trim(),
                              banner: bannerController.text.trim(),
                              temporadas: int.parse(seasonsController.text),
                            );
                            if (isEdit) series.id = (item as Series).id;

                            await adminNotifier.saveSeries(series);
                          }

                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isEdit ? 'Elemento actualizado con éxito' : 'Añadido al catálogo con éxito'),
                                backgroundColor: Colors.green.shade700,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Guardar Cambios', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteDialog(BuildContext context, {required bool isMovie, required int id, required String title}) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.secondary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Confirmar Eliminación', style: TextStyle(color: Colors.white, fontSize: 18)),
          content: Text(
            '¿Está seguro de que desea eliminar la ${isMovie ? 'película' : 'serie'} "$title" del catálogo de CineVerse? Esta acción no se puede deshacer.',
            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              onPressed: () async {
                final adminNotifier = ref.read(adminDashboardControllerProvider.notifier);
                if (isMovie) {
                  await adminNotifier.deleteMovie(id);
                } else {
                  await adminNotifier.deleteSeries(id);
                }
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Eliminado con éxito'), backgroundColor: AppColors.primary),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
