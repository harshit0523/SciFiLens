// Movies screen: searches and filters films and opens their science details.
import '../../core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.
import '../../core/theme/app_theme.dart'; // Shared colors and styles so screens match the app theme.
import '../../models/learning_content.dart'; // Typed classes describing movies, concepts, and quiz content.
import '../../services/app_services.dart'; // Shared app services such as account, content, and preferences.
import '../../services/content_repository.dart'; // Loads live and cached content and converts it to app models.
import '../../widgets/cached_poster.dart'; // Disk-cached poster with a low-memory decode size.
import '../../widgets/detail_sheet.dart'; // Reusable bottom sheet that shows a selected item in detail.
import '../../widgets/empty_state.dart'; // Reusable widget for clear no-results and no-saved-items messages.
import '../../widgets/related_movies_section.dart'; // Reusable UI for films connected to a selected science concept.

class MoviesScreen extends StatefulWidget {
  const MoviesScreen({required this.catalog, super.key});

  final SciFiCatalog catalog;

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _genre = 'All genres';
  String _year = 'All years';
  String _concept = 'All science topics';
  String _accuracy = 'Any accuracy';
  String _sort = 'Popularity';
  late Future<Set<String>> _savedFuture;

  static const _accuracyOptions = [
    'Any accuracy',
    '2.0+',
    '3.0+',
    '4.0+',
    '5.0',
  ];
  static const _sortOptions = [
    'Popularity',
    'Scientific accuracy',
    'Release year',
    'Title (A-Z)',
  ];

  @override
  void initState() {
    super.initState();
    _savedFuture = AppServices.progress.savedMovies();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _genres => [
    'All genres',
    ...widget.catalog.movies
        .expand((movie) => movie.genre.split(','))
        .map((genre) => genre.trim())
        .where((genre) => genre.isNotEmpty)
        .toSet()
        .toList()
      ..sort(),
  ];

  List<String> get _years => [
    'All years',
    ...widget.catalog.movies
        .map((movie) => movie.year.toString())
        .toSet()
        .toList()
      ..sort((a, b) => int.parse(b).compareTo(int.parse(a))),
  ];

  List<String> get _concepts => [
    'All science topics',
    ...widget.catalog.movies
        .expand((movie) => movie.concepts)
        .where((concept) => concept.isNotEmpty)
        .toSet()
        .toList()
      ..sort(),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredMovies();
    return FutureBuilder<Set<String>>(
      future: _savedFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Could not load your saved movies: ${snapshot.error}'),
                  TextButton(
                    onPressed: () => setState(
                      () => _savedFuture = AppServices.progress.savedMovies(),
                    ),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final saved = snapshot.data!;
        return CustomScrollView(
          key: const PageStorageKey<String>('movie-library-scroll'),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
              sliver: SliverList.list(
                children: [
                  Text(
                    'Stories, decoded.',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${widget.catalog.movies.length} films · Discover the science beneath the story.',
                    style: const TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    decoration: InputDecoration(
                      hintText: 'Search movies, science, or description',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _genres
                          .map(
                            (genre) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(genre),
                                selected: _genre == genre,
                                onSelected: (_) =>
                                    setState(() => _genre = genre),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = (constraints.maxWidth - 10) / 2;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          _filterDropdown(
                            width: width,
                            value: _year,
                            values: _years,
                            label: 'Year',
                            onChanged: (value) => setState(() => _year = value),
                          ),
                          _filterDropdown(
                            width: width,
                            value: _concept,
                            values: _concepts,
                            label: 'Science topic',
                            onChanged: (value) =>
                                setState(() => _concept = value),
                          ),
                          _filterDropdown(
                            width: width,
                            value: _accuracy,
                            values: _accuracyOptions,
                            label: 'Accuracy',
                            onChanged: (value) =>
                                setState(() => _accuracy = value),
                          ),
                          _filterDropdown(
                            width: width,
                            value: _sort,
                            values: _sortOptions,
                            label: 'Sort by',
                            onChanged: (value) => setState(() => _sort = value),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${filtered.length} of ${widget.catalog.movies.length} movies',
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  title: 'No films found',
                  message: 'Try a shorter search or clear your filters.',
                  actionLabel: 'Clear search and filters',
                  onAction: _clearFilters,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                sliver: SliverList.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final movie = filtered[index];
                    final isSaved = movie.isSaved(saved);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _MovieCard(
                        movie: movie,
                        isSaved: isSaved,
                        onTap: () => _showMovie(movie, isSaved),
                        onSave: () => _toggleSaved(movie),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _filterDropdown({
    required double width,
    required String value,
    required List<String> values,
    required String label,
    required ValueChanged<String> onChanged,
  }) => SizedBox(
    width: width,
    child: DropdownButtonFormField<String>(
      initialValue: values.contains(value) ? value : values.first,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: values
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(item, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (item) {
        if (item != null) onChanged(item);
      },
    ),
  );

  List<Movie> _filteredMovies() {
    final query = _query.toLowerCase();
    final minAccuracy = switch (_accuracy) {
      '2.0+' => 2.0,
      '3.0+' => 3.0,
      '4.0+' => 4.0,
      '5.0' => 5.0,
      _ => null,
    };
    final results = widget.catalog.movies.where((movie) {
      final matchesGenre =
          _genre == 'All genres' ||
          movie.genre.split(',').map((item) => item.trim()).contains(_genre);
      final matchesYear =
          _year == 'All years' || movie.year.toString() == _year;
      final matchesConcept =
          _concept == 'All science topics' || movie.concepts.contains(_concept);
      final matchesAccuracy =
          minAccuracy == null ||
          (movie.rating != null && movie.rating! >= minAccuracy);
      final matchesQuery =
          query.isEmpty ||
          '${movie.title} ${movie.genre} ${movie.description} ${movie.science} ${movie.concepts.join(' ')}'
              .toLowerCase()
              .contains(query);
      return matchesGenre &&
          matchesYear &&
          matchesConcept &&
          matchesAccuracy &&
          matchesQuery;
    }).toList();

    switch (_sort) {
      case 'Release year':
        results.sort((a, b) => b.year.compareTo(a.year));
      case 'Title (A-Z)':
        results.sort((a, b) => a.title.compareTo(b.title));
      case 'Scientific accuracy':
      case 'Popularity':
        results.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    }
    return results;
  }

  // Restore the default search and filter values so users can find films again.
  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _genre = 'All genres';
      _year = 'All years';
      _concept = 'All science topics';
      _accuracy = 'Any accuracy';
      _sort = 'Popularity';
    });
  }

  Future<void> _toggleSaved(Movie movie) async {
    try {
      final savedIds = await AppServices.progress.savedMovies();
      final movieIds = <String>{
        movie.id,
        if (movie.legacyId != null) movie.legacyId!,
      };
      final existingIds = movieIds.intersection(savedIds);
      final targetIds = existingIds.isEmpty ? {movie.id} : existingIds;
      final saved = existingIds.isEmpty;
      for (final id in targetIds) {
        await AppServices.progress.toggleSavedMovie(id);
      }
      if (mounted) {
        setState(() => _savedFuture = AppServices.progress.savedMovies());
      }
      if (AppServices.auth.currentUser != null) {
        for (final id in targetIds) {
          await AppServices.cloud.setMovieSaved(id, saved);
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update saved movie: $error')),
        );
      }
    }
  }

  Future<void> _showMovie(Movie movie, bool wasSaved) => DetailSheet.show(
    context,
    title: movie.title,
    eyebrow: [
      if (movie.year > 0) '${movie.year}',
      if (movie.genre.isNotEmpty) movie.genre,
      if (movie.rating != null)
        'SCIENCE ACCURACY ${movie.rating!.toStringAsFixed(1)}/5',
    ].join(' · '),
    sections: [
      if (movie.director.isNotEmpty) ('Director', movie.director),
      (
        'The story',
        movie.description.isEmpty ? movie.tagline : movie.description,
      ),
      ('Scientific concepts', movie.science),
      for (final note in movie.scientificConcepts)
        (note.name, note.explanation),
      if (movie.accuracyMovie.isNotEmpty)
        ('What the film claims', movie.accuracyMovie),
      if (movie.accuracyReality.isNotEmpty)
        ('What science tells us', movie.accuracyReality),
      if (movie.concepts.isNotEmpty)
        ('Science tags', movie.concepts.join(' · ')),
    ],
    afterSections: RelatedMoviesSection(
      movie: movie,
      catalog: widget.catalog.movies,
      onMovieTap: _openRelatedMovie,
    ),
    trailing: OutlinedButton.icon(
      onPressed: () {
        Navigator.of(context).pop();
        _toggleSaved(movie);
      },
      icon: Icon(wasSaved ? Icons.favorite : Icons.favorite_border),
      label: Text(wasSaved ? 'Liked' : 'Like this movie'),
    ),
  );

  void _openRelatedMovie(Movie movie) {
    Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final saved = await AppServices.progress.savedMovies();
      if (!mounted) return;
      await _showMovie(movie, movie.isSaved(saved));
    });
  }
}

class _MovieCard extends StatelessWidget {
  const _MovieCard({
    required this.movie,
    required this.isSaved,
    required this.onTap,
    required this.onSave,
  });

  final Movie movie;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final posterWidth = (constraints.maxWidth * 0.43).clamp(
                112.0,
                160.0,
              );
              final posterHeight = posterWidth * 1.48;
              return Container(
                height: posterHeight + 20,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(movie.color), const Color(0xFF101827)],
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: posterWidth,
                      height: posterHeight,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        // Prefer the real poster; show the movie emoji if it is unavailable.
                        child: movie.posterUrl == null
                            ? _posterFallback()
                            : CachedPoster(
                                imageUrl: movie.posterUrl!,
                                logicalWidth: posterWidth,
                                fallback: _posterFallback(),
                              ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton.filledTonal(
                        tooltip: isSaved ? 'Unlike movie' : 'Like movie',
                        onPressed: onSave,
                        icon: Icon(
                          isSaved ? Icons.favorite : Icons.favorite_border,
                          color: isSaved ? Colors.pinkAccent : null,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (movie.year > 0) _MetaLabel('${movie.year}'),
                    if (movie.genre.isNotEmpty)
                      _MetaLabel(movie.genre.split(',').first.trim()),
                    if (movie.director.isNotEmpty) _MetaLabel(movie.director),
                  ],
                ),
                if (movie.rating != null) ...[
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppTheme.cyan,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        movie.rating!.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (movie.rating! / 5).clamp(0, 1),
                            minHeight: 5,
                            backgroundColor: Colors.white12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      const Text(
                        'SCIENCE ACCURACY',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
                if (movie.concepts.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: movie.concepts
                        .take(3)
                        .map((concept) => Chip(label: Text(concept)))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: AppTheme.cyan, size: 15),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Explore the science',
                        style: TextStyle(
                          color: AppTheme.cyan,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(Icons.arrow_forward, size: 15, color: Colors.white60),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  // Displays a loading indicator or the emoji icon when a poster cannot be shown.
  Widget _posterFallback({bool loading = false}) => Container(
    color: Color(movie.color).withValues(alpha: 0.75),
    alignment: Alignment.center,
    child: loading
        ? const CircularProgressIndicator(strokeWidth: 2)
        : Text(movie.poster, style: const TextStyle(fontSize: 48)),
  );
}

class _MetaLabel extends StatelessWidget {
  const _MetaLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(color: Colors.white60, fontSize: 12),
  );
}
