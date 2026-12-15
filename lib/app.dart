// Main navigation shell: connects the five tabs and shares loaded content with them.
import 'dart:async'; // Dart asynchronous tools such as Future, Timer, and unawaited work.

import 'core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.

import 'core/theme/app_theme.dart'; // Shared colors and styles so screens match the app theme.
import 'features/discover/discover_screen.dart'; // Discovery, WHAT IF, activity, and simulator screen widgets.
import 'features/home/home_screen.dart'; // Home tab screen widget.
import 'features/movies/movies_screen.dart'; // Movie library screen widget.
import 'features/profile/profile_screen.dart'; // Profile, preferences, and account screen widget.
import 'features/quiz/quiz_screen.dart'; // Quiz and Scientist Match screen widget.
import 'features/science/science_screen.dart'; // Science concepts screen widget.
import 'models/learning_content.dart'; // Typed classes describing movies, concepts, and quiz content.
import 'services/app_services.dart'; // Shared app services such as account, content, and preferences.
import 'services/content_repository.dart'; // Loads live and cached content and converts it to app models.
import 'widgets/app_brand.dart'; // SciFiLens brand widget.
import 'widgets/cached_poster.dart'; // Shared cached movie-poster display.
import 'widgets/detail_sheet.dart'; // Reusable detail panel for explaining selected content.
import 'widgets/related_movies_section.dart'; // Reusable list of films related to the selected science topic.

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  SciFiCatalog _catalog = SciFiCatalog.offline();
  bool _catalogLoading = true;
  bool _catalogRefreshing = false;

  static const _destinations = [
    _Destination('Home', Icons.home_rounded),
    _Destination('Movies', Icons.local_movies_rounded),
    _Destination('Science', Icons.science_rounded),
    _Destination('Discover', Icons.explore_rounded),
    _Destination('Quiz', Icons.quiz_rounded),
  ];

  @override
  void initState() {
    super.initState();
    unawaited(_loadCatalog());
  }

  Future<void> _loadCatalog() async {
    var refreshStarted = false;
    var refreshFinished = false;
    SciFiCatalog? refreshedCatalog;
    try {
      final catalog = await AppServices.content.load(
        onBackgroundRefreshStarted: () {
          refreshStarted = true;
          if (mounted) setState(() => _catalogRefreshing = true);
        },
        onRefreshed: (freshCatalog) {
          refreshFinished = true;
          refreshedCatalog = freshCatalog;
          if (mounted) {
            setState(() {
              _catalog = freshCatalog;
              _catalogRefreshing = false;
            });
          }
        },
      );
      if (mounted) {
        setState(() {
          // A refresh can finish very quickly; prefer it over the older cached value.
          _catalog = refreshedCatalog ?? catalog;
          _catalogLoading = false;
          _catalogRefreshing = refreshStarted && !refreshFinished;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _catalogLoading = false;
          _catalogRefreshing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load SciFiLens catalog: $error')),
        );
      }
    }
  }

  void _select(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onNavigate: _select, catalog: _catalog),
      MoviesScreen(catalog: _catalog),
      ScienceScreen(catalog: _catalog),
      DiscoverScreen(catalog: _catalog),
      QuizScreen(catalog: _catalog),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const AppBrand(),
        actions: [
          IconButton(
            tooltip: 'Profile and settings',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProfileScreen(catalog: _catalog),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Search SciFiLens',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => _CatalogSearchScreen(catalog: _catalog),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          if (!_catalogLoading &&
              (!_catalog.hasFullCatalog || _catalogRefreshing))
            MaterialBanner(
              leading: _catalogRefreshing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.offline_pin_outlined),
              content: Text(
                _catalogRefreshing
                    ? 'Updating your saved catalog in the background…'
                    : 'Offline catalog · connect to load all content.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                TextButton(
                  onPressed: _catalogLoading || _catalogRefreshing
                      ? null
                      : _loadCatalog,
                  child: Text(_catalogRefreshing ? 'Updating…' : 'Retry'),
                ),
              ],
            ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                for (var index = 0; index < pages.length; index++)
                  TickerMode(
                    enabled: index == _selectedIndex,
                    child: pages[index],
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _select,
        destinations: _destinations
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                label: item.label,
              ),
            )
            .toList(),
      ),
      backgroundColor: AppTheme.background,
    );
  }
}

class _CatalogSearchScreen extends StatefulWidget {
  const _CatalogSearchScreen({required this.catalog});

  final SciFiCatalog catalog;

  @override
  State<_CatalogSearchScreen> createState() => _CatalogSearchScreenState();
}

class _CatalogSearchScreenState extends State<_CatalogSearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.toLowerCase();
    final movies = query.isEmpty
        ? const <Movie>[]
        : widget.catalog.movies
              .where(
                (movie) =>
                    '${movie.title} ${movie.genre} ${movie.description} ${movie.science} ${movie.concepts.join(' ')}'
                        .toLowerCase()
                        .contains(query),
              )
              .toList();
    final concepts = query.isEmpty
        ? const <ScienceConcept>[]
        : widget.catalog.concepts
              .where(
                (concept) =>
                    '${concept.title} ${concept.category} ${concept.summary} ${concept.movie}'
                        .toLowerCase()
                        .contains(query),
              )
              .toList();
    final scenarios = query.isEmpty
        ? const <WhatIfScenario>[]
        : widget.catalog.scenarios
              .where(
                (scenario) =>
                    '${scenario.question} ${scenario.category} ${scenario.hook} ${scenario.intro}'
                        .toLowerCase()
                        .contains(query),
              )
              .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Search SciFiLens')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: InputDecoration(
              hintText: 'Movies, concepts, WHAT IF…',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          if (_query.isEmpty)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Text(
                'Search all movies, science concepts, and theoretical scenarios.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60),
              ),
            )
          else if (movies.isEmpty && concepts.isEmpty && scenarios.isEmpty)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Text(
                'No results found. Try another search.',
                textAlign: TextAlign.center,
              ),
            ),
          if (movies.isNotEmpty)
            _SearchSection(
              title: 'Movies',
              children: [
                for (final movie in movies)
                  ListTile(
                    leading: _PosterThumbnail(movie: movie),
                    title: Text(movie.title),
                    subtitle: Text('${movie.year} · ${movie.genre}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showMovie(context, movie),
                  ),
              ],
            ),
          if (concepts.isNotEmpty)
            _SearchSection(
              title: 'Science concepts',
              children: [
                for (final concept in concepts)
                  ListTile(
                    leading: Text(
                      concept.icon,
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: Text(concept.title),
                    subtitle: Text(concept.category),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showConcept(context, concept),
                  ),
              ],
            ),
          if (scenarios.isNotEmpty)
            _SearchSection(
              title: 'WHAT IF?',
              children: [
                for (final scenario in scenarios)
                  ListTile(
                    leading: Text(
                      scenario.icon,
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: Text(scenario.question),
                    subtitle: Text(scenario.category),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showScenario(context, scenario),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  void _showMovie(BuildContext context, Movie movie) => DetailSheet.show(
    context,
    title: movie.title,
    eyebrow: '${movie.year} · ${movie.genre} · SCIENCE NOTES',
    sections: [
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
      onMovieTap: (related) {
        Navigator.of(context).pop();
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _showMovie(context, related),
        );
      },
    ),
  );

  void _showConcept(BuildContext context, ScienceConcept concept) =>
      DetailSheet.show(
        context,
        title: concept.title,
        eyebrow: concept.category,
        sections: [
          ('In a nutshell', concept.beginner ?? concept.summary),
          ('Explore further', concept.explorer ?? concept.detail),
          ('Deep science', concept.deepScience ?? concept.detail),
          ('Real-world applications', concept.applications.join(' · ')),
        ],
      );

  void _showScenario(BuildContext context, WhatIfScenario scenario) =>
      DetailSheet.show(
        context,
        title: scenario.question,
        eyebrow: 'WHAT IF? · ${scenario.classification}',
        sections: [
          (
            'The premise',
            scenario.hook.isEmpty ? scenario.intro : scenario.hook,
          ),
          ('Immediate effect', scenario.immediateEffect),
          ('First few hours', scenario.firstFewHours),
          ('Days and weeks later', scenario.daysAndWeeksLater),
          ('Long-term consequences', scenario.longTermConsequences),
          ('Science behind it', scenario.scienceBehindIt),
          ('Could this happen?', scenario.couldItHappen),
        ],
      );
}

class _SearchSection extends StatelessWidget {
  const _SearchSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      ...children,
    ],
  );
}

// Small poster widget used in global search results; it falls back to the movie emoji offline.
class _PosterThumbnail extends StatelessWidget {
  const _PosterThumbnail({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(7),
    child: SizedBox(
      width: 42,
      height: 58,
      // Network posters may fail offline, so the thumbnail has a local emoji fallback.
      child: movie.posterUrl == null
          ? _fallback()
          : CachedPoster(
              imageUrl: movie.posterUrl!,
              logicalWidth: 42,
              fallback: _fallback(),
            ),
    ),
  );

  Widget _fallback() => ColoredBox(
    color: Color(movie.color),
    child: Center(
      child: Text(movie.poster, style: const TextStyle(fontSize: 19)),
    ),
  );
}

class _Destination {
  const _Destination(this.label, this.icon);

  final String label;
  final IconData icon;
}
