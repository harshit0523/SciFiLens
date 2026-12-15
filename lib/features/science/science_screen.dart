// Science screen: browses concepts and explains the science in accessible language.
import '../../core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.

import '../../core/theme/app_theme.dart';
import '../../models/learning_content.dart';
import '../../services/app_services.dart';
import '../../services/content_repository.dart';
import '../../widgets/detail_sheet.dart';
import '../../widgets/empty_state.dart';
import 'concept_video_screen.dart';
import '../../core/theme/app_theme.dart'; // Shared colors and styles so screens match the app theme.
import '../../models/learning_content.dart'; // Typed classes describing movies, concepts, and quiz content.
import '../../services/app_services.dart'; // Shared app services such as account, content, and preferences.
import '../../services/content_repository.dart'; // Loads live and cached content and converts it to app models.
import '../../widgets/detail_sheet.dart'; // Reusable bottom sheet that shows a selected item in detail.
import '../../widgets/empty_state.dart'; // Reusable widget for clear no-results and no-saved-items messages.

class ScienceScreen extends StatefulWidget {
  const ScienceScreen({required this.catalog, super.key});

  final SciFiCatalog catalog;

  @override
  State<ScienceScreen> createState() => _ScienceScreenState();
}

class _ScienceScreenState extends State<ScienceScreen> {
  final _searchController = TextEditingController();
  String _category = 'All';
  String _query = '';
  bool _likedOnly = false;
  late Future<Set<String>> _likesFuture;

  List<String> get _categories => [
    'All',
    ...widget.catalog.concepts.map((concept) => concept.category).toSet(),
  ];

  @override
  void initState() {
    super.initState();
    _likesFuture = AppServices.progress.likedConcepts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
    children: [
      Text(
        'Real science, made clear.',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 5),
      const Text(
        'Start with a simple explanation. Go deeper whenever you’re curious.',
        style: TextStyle(color: Colors.white60),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _searchController,
        onChanged: (value) =>
            setState(() => _query = value.trim().toLowerCase()),
        decoration: InputDecoration(
          hintText: 'Search concepts',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: IconButton(
            tooltip: _likedOnly ? 'Show all concepts' : 'Show liked concepts',
            onPressed: () => setState(() => _likedOnly = !_likedOnly),
            icon: Icon(
              _likedOnly ? Icons.favorite : Icons.favorite_border,
              color: _likedOnly ? Colors.pinkAccent : null,
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 40,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: _categories
              .map(
                (category) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
                ),
              )
              .toList(),
        ),
      ),
      const SizedBox(height: 14),
      FutureBuilder<Set<String>>(
        future: _likesFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _errorMessage('Could not load likes: ${snapshot.error}');
          }
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.all(35),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final likedIds = snapshot.data!;
          final filtered = widget.catalog.concepts.where((concept) {
            final categoryMatches =
                _category == 'All' || concept.category == _category;
            final textMatches =
                _query.isEmpty ||
                '${concept.title} ${concept.category} ${concept.summary} ${concept.movie}'
                    .toLowerCase()
                    .contains(_query);
            return categoryMatches &&
                textMatches &&
                (!_likedOnly || concept.isLiked(likedIds));
          }).toList();
          if (filtered.isEmpty) {
            return SizedBox(
              height: 280,
              child: EmptyState(
                icon: _likedOnly
                    ? Icons.favorite_border
                    : Icons.science_outlined,
                title: _likedOnly
                    ? 'No liked concepts yet'
                    : 'No concepts found',
                message: _likedOnly
                    ? 'Tap the heart on a concept to add it here.'
                    : 'Try a different search or category.',
              ),
            );
          }
          return Column(
            children: filtered
                .map(
                  (concept) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ConceptCard(
                      concept: concept,
                      liked: concept.isLiked(likedIds),
                      onLike: () => _toggleLike(concept),
                      onTap: () =>
                          _showConcept(concept, concept.isLiked(likedIds)),
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    ],
  );

  Widget _errorMessage(String message) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(
            onPressed: () => setState(
              () => _likesFuture = AppServices.progress.likedConcepts(),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    ),
  );

  Future<bool?> _toggleLike(ScienceConcept concept) async {
    try {
      final likedIds = await AppServices.progress.likedConcepts();
      final conceptIds = <String>{
        concept.id,
        if (concept.legacyId != null) concept.legacyId!,
      };
      final existingIds = conceptIds.intersection(likedIds);
      final targetIds = existingIds.isEmpty ? {concept.id} : existingIds;
      final liked = existingIds.isEmpty;
      for (final id in targetIds) {
        await AppServices.progress.toggleConceptLike(id);
      }
      if (mounted) {
        setState(() => _likesFuture = AppServices.progress.likedConcepts());
      }
      if (AppServices.auth.currentUser != null) {
        for (final id in targetIds) {
          await AppServices.cloud.setConceptLiked(id, liked);
        }
      }
      return liked;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update liked concept: $error')),
        );
      }
      return null;
    }
  }

  Future<void> _showConcept(ScienceConcept item, bool liked) =>
      DetailSheet.show(
        context,
        title: item.title,
        eyebrow: item.category,
        accent: AppTheme.cyan,
        sections: [
          ('In a nutshell', item.summary),
          if (item.beginner != null) ('Beginner', item.beginner!),
          if (item.explorer != null) ('Explorer', item.explorer!),
          ('Deep science', item.deepScience ?? item.detail),
          if (item.formula != null) ('Key formula', item.formula!),
          (
            'Where it matters',
            item.applications.isEmpty
                ? item.application
                : item.applications.join(' · '),
          ),
          if (item.relatedMovieTitles.isNotEmpty)
            ('Featured in movies', item.relatedMovieTitles.join(' · '))
          else
            ('On screen', 'Explore this idea in ${item.movie}.'),
        ],
        afterSections: item.videos.isEmpty
            ? null
            : _ConceptVideos(videos: item.videos),
        trailing: StatefulBuilder(
          builder: (context, setSheetState) => OutlinedButton.icon(
            onPressed: () async {
              final isLiked = await _toggleLike(item);
              if (context.mounted && isLiked != null) {
                setSheetState(() => liked = isLiked);
              }
            },
            icon: Icon(liked ? Icons.favorite : Icons.favorite_border),
            label: Text(liked ? 'Liked' : 'Like this concept'),
          ),
        ),
      );
}

class _ConceptVideos extends StatelessWidget {
  const _ConceptVideos({required this.videos});

  final List<ConceptVideo> videos;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Watch a scene', style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      for (final video in videos)
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ConceptVideoScreen(video: video),
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 128,
                    height: 78,
                    child: Stack(
                      fit: StackFit.expand,
                      alignment: Alignment.center,
                      children: [
                        if (video.youtubeId case final id?)
                          Image.network(
                            'https://img.youtube.com/vi/$id/hqdefault.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _videoPlaceholder(),
                          )
                        else
                          _videoPlaceholder(),
                        const Center(
                          child: Icon(
                            Icons.play_circle_fill_rounded,
                            size: 38,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            video.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (video.source.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              video.source,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(10),
                    child: Icon(Icons.chevron_right, color: Colors.white54),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );

  Widget _videoPlaceholder() => Container(
    color: AppTheme.cyan.withValues(alpha: 0.16),
    alignment: Alignment.center,
    child: const Icon(Icons.movie_outlined, color: AppTheme.cyan, size: 30),
  );
}

class _ConceptCard extends StatelessWidget {
  const _ConceptCard({
    required this.concept,
    required this.liked,
    required this.onLike,
    required this.onTap,
  });

  final ScienceConcept concept;
  final bool liked;
  final VoidCallback onLike;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: AppTheme.cyan.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(concept.icon, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    concept.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    concept.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    concept.category.toUpperCase(),
                    style: const TextStyle(
                      color: AppTheme.cyan,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: liked ? 'Unlike concept' : 'Like concept',
              onPressed: onLike,
              icon: Icon(
                liked ? Icons.favorite : Icons.favorite_border,
                color: liked ? Colors.pinkAccent : Colors.white54,
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white38),
          ],
        ),
      ),
    ),
  );
}
