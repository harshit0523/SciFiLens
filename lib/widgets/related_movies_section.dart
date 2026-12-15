import '../core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.
import '../core/theme/app_theme.dart'; // Shared colors and styles so screens match the app theme.
import '../models/learning_content.dart'; // Movie and science-content models.
import 'cached_poster.dart'; // Cached, memory-sized remote poster widget. // Typed classes describing movies, concepts, and quiz content.

List<Movie> resolveRelatedMovies(Movie movie, List<Movie> catalog) {
  String key(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');

  final relatedKeys = movie.relatedMovieIds.map(key).where((v) => v.isNotEmpty);
  final matches = <String>{};
  for (final relatedKey in relatedKeys) {
    for (final candidate in catalog) {
      if (candidate.id == movie.id) continue;
      final candidateKeys = {
        key(candidate.id),
        key(candidate.title),
        if (candidate.legacyId != null) key(candidate.legacyId!),
      };
      if (candidateKeys.contains(relatedKey)) matches.add(candidate.id);
    }
  }
  return catalog.where((candidate) => matches.contains(candidate.id)).toList();
}

class RelatedMoviesSection extends StatelessWidget {
  const RelatedMoviesSection({
    required this.movie,
    required this.catalog,
    required this.onMovieTap,
    super.key,
  });

  final Movie movie;
  final List<Movie> catalog;
  final ValueChanged<Movie> onMovieTap;

  @override
  Widget build(BuildContext context) {
    if (movie.relatedMovieIds.isEmpty) return const SizedBox.shrink();
    final related = resolveRelatedMovies(movie, catalog);
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RELATED MOVIES${related.isEmpty ? '' : ' · ${related.length}'}',
            style: const TextStyle(
              color: AppTheme.cyan,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          if (related.isEmpty)
            const Text(
              'Related titles are not in the movies loaded on this device yet.',
              style: TextStyle(color: Colors.white60, height: 1.4),
            )
          else
            SizedBox(
              height: 210,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: related.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final relatedMovie = related[index];
                  return SizedBox(
                    width: 118,
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      margin: EdgeInsets.zero,
                      child: InkWell(
                        onTap: () => onMovieTap(relatedMovie),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: SizedBox(
                                width: double.infinity,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(relatedMovie.color),
                                        AppTheme.raisedSurface,
                                      ],
                                    ),
                                  ),
                                  child: relatedMovie.posterUrl == null
                                      ? Center(
                                          child: Text(
                                            relatedMovie.poster,
                                            style: const TextStyle(
                                              fontSize: 32,
                                            ),
                                          ),
                                        )
                                      : CachedPoster(
                                          imageUrl: relatedMovie.posterUrl!,
                                          logicalWidth: 170,
                                          fallback: Center(
                                            child: Text(
                                              relatedMovie.poster,
                                              style: const TextStyle(
                                                fontSize: 32,
                                              ),
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(9),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    relatedMovie.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (relatedMovie.year > 0) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      '${relatedMovie.year}',
                                      style: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
