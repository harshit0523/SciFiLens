// Home screen: welcomes users and links to featured app sections.
import 'dart:math' as math; // Math functions used for randomized visuals, quiz choices, or simulations.

import '../../core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.

import '../../core/theme/app_theme.dart'; // Shared colors and styles so screens match the app theme.
import '../../data/catalog.dart'; // Bundled fallback content for movies, science, and experiments.
import '../../models/learning_content.dart'; // Typed classes describing movies, concepts, and quiz content.
import '../../services/content_repository.dart'; // Loads live and cached content and converts it to app models.
import '../../widgets/detail_sheet.dart'; // Reusable bottom sheet that shows a selected item in detail.
import '../../widgets/feature_card.dart'; // Reusable feature-navigation card used on the Home screen.
import '../../widgets/section_heading.dart'; // Reusable title and subtitle for a content section.
import '../../widgets/related_movies_section.dart'; // Reusable UI for films connected to a selected science concept.

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.onNavigate,
    required this.catalog,
    super.key,
  });

  final ValueChanged<int> onNavigate;
  final SciFiCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final featuredMovie = catalog.movies.first;
    final recentMovies = catalog.movies.toList()
      ..sort((a, b) => b.year.compareTo(a.year));
    final scenario = catalog.scenarios[1];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        _HeroPanel(onExplore: () => onNavigate(3)),
        const SizedBox(height: 16),
        SectionHeading(
          title: 'Recent science-fiction films',
          subtitle: 'Newer stories, with the science behind them.',
          actionLabel: 'All movies',
          onAction: () => onNavigate(1),
        ),
        SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: math.min(recentMovies.length, 10),
            separatorBuilder: (_, _) => const SizedBox(width: 11),
            itemBuilder: (context, index) {
              final movie = recentMovies[index];
              return _RecentMovieCard(
                movie: movie,
                onTap: () => _showMovie(context, movie, catalog.movies),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeading(
          title: 'Choose your next discovery',
          subtitle: 'A universe of stories, grounded in science.',
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth < 270
                ? constraints.maxWidth * 0.82
                : 220.0;
            return SingleChildScrollView(
              key: const Key('home-discovery-carousel'),
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: FeatureCard(
                      title: 'Movie science',
                      description:
                          'Separate cinematic imagination from the science.',
                      icon: Icons.local_movies_rounded,
                      color: AppTheme.blue,
                      onTap: () => onNavigate(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: cardWidth,
                    child: FeatureCard(
                      title: 'Real science',
                      description:
                          'Explore concepts in clear, layered explanations.',
                      icon: Icons.science_rounded,
                      color: AppTheme.cyan,
                      onTap: () => onNavigate(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: cardWidth,
                    child: FeatureCard(
                      title: 'Hands-on lab',
                      description:
                          'Try a safe experiment or interactive simulator.',
                      icon: Icons.tune_rounded,
                      color: AppTheme.purple,
                      onTap: () => onNavigate(3),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        SectionHeading(
          title: 'Featured film',
          actionLabel: 'All movies',
          onAction: () => onNavigate(1),
        ),
        _MovieHighlight(
          movie: featuredMovie,
          onTap: () => _showMovie(context, featuredMovie, catalog.movies),
        ),
        const SizedBox(height: 16),
        const SizedBox(height: 8),
        SectionHeading(
          title: 'Science worth knowing',
          actionLabel: 'Real science',
          onAction: () => onNavigate(2),
        ),
        _HomeContentCard(
          icon: Icons.public,
          accent: AppTheme.cyan,
          eyebrow: catalog.concepts.first.category,
          title: catalog.concepts.first.title,
          description: catalog.concepts.first.summary,
          onTap: () => DetailSheet.show(
            context,
            title: catalog.concepts.first.title,
            eyebrow: catalog.concepts.first.category,
            sections: [
              (
                'In a nutshell',
                catalog.concepts.first.beginner ??
                    catalog.concepts.first.summary,
              ),
              (
                'Go deeper',
                catalog.concepts.first.deepScience ??
                    catalog.concepts.first.detail,
              ),
              (
                'Where it matters',
                catalog.concepts.first.applications.isEmpty
                    ? catalog.concepts.first.application
                    : catalog.concepts.first.applications.join(' · '),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionHeading(
          title: 'Try a hands-on experiment',
          actionLabel: 'Open the lab',
          onAction: () => onNavigate(3),
        ),
        _HomeContentCard(
          icon: Icons.science_rounded,
          accent: AppTheme.purple,
          eyebrow: 'SAFE AT-HOME ACTIVITY',
          title: experiments.first.title,
          description: experiments.first.objective,
          onTap: () => DetailSheet.show(
            context,
            title: experiments.first.title,
            eyebrow: 'HANDS-ON EXPERIMENT',
            accent: AppTheme.purple,
            sections: [
              ('Objective', experiments.first.objective),
              ('Materials', experiments.first.materials.join(' · ')),
              (
                'Procedure',
                experiments.first.procedure
                    .asMap()
                    .entries
                    .map((e) => '${e.key + 1}. ${e.value}')
                    .join('\n\n'),
              ),
              ('Scientific explanation', experiments.first.explanation),
              ('Safety', experiments.first.safety),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionHeading(
          title: 'A question for the cosmos',
          actionLabel: 'Explore all',
          onAction: () => onNavigate(3),
        ),
        _ScenarioHighlight(
          scenario: scenario,
          onTap: () => _showScenario(context, scenario),
        ),
        const SizedBox(height: 20),
        Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onNavigate(4),
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(Icons.bolt_rounded, color: AppTheme.purple, size: 28),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ready for a quick challenge?'),
                        SizedBox(height: 4),
                        Text(
                          'Take a science quiz and track your progress.',
                          style: TextStyle(
                            color: AppTheme.mutedText(context),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static void _showMovie(
    BuildContext context,
    Movie movie,
    List<Movie> catalog,
  ) => DetailSheet.show(
    context,
    title: movie.title,
    eyebrow: '${movie.year} · ${movie.genre} · SCIENCE NOTES',
    sections: [
      (
        'The story',
        movie.description.isEmpty ? movie.tagline : movie.description,
      ),
      ('Science featured', movie.science),
      for (final note in movie.scientificConcepts)
        (note.name, note.explanation),
      if (movie.accuracyMovie.isNotEmpty)
        ('What the film claims', movie.accuracyMovie)
      else
        ('What it gets right', movie.getsRight),
      if (movie.accuracyReality.isNotEmpty)
        ('What science tells us', movie.accuracyReality)
      else
        ('Where it takes liberties', movie.getsWrong),
      if (movie.concepts.isNotEmpty)
        ('Science tags', movie.concepts.join(' · ')),
    ],
    afterSections: RelatedMoviesSection(
      movie: movie,
      catalog: catalog,
      onMovieTap: (related) {
        Navigator.of(context).pop();
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _showMovie(context, related, catalog),
        );
      },
    ),
  );

  static void _showScenario(BuildContext context, WhatIfScenario item) =>
      DetailSheet.show(
        context,
        title: item.question,
        eyebrow: 'WHAT IF?',
        accent: AppTheme.purple,
        sections: [
          ('Introduction', item.intro),
          ('Starting assumption', item.assumption),
          (
            'What happens',
            item.steps
                .asMap()
                .entries
                .map((e) => '${e.key + 1}. ${e.value}')
                .join('\n\n'),
          ),
          ('The takeaway', item.conclusion),
        ],
      );
}

class _HeroPanel extends StatefulWidget {
  const _HeroPanel({required this.onExplore});

  final VoidCallback onExplore;

  @override
  State<_HeroPanel> createState() => _HeroPanelState();
}

class _HeroPanelState extends State<_HeroPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _twinkle;

  @override
  void initState() {
    super.initState();
    _twinkle = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _twinkle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = isDark ? Colors.white : const Color(0xFF162235);
    final accent = isDark ? AppTheme.cyan : const Color(0xFF087D91);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF142D49), Color(0xFF111827), Color(0xFF171432)]
              : const [Color(0xFFE6F7FB), Color(0xFFF5F3FF), Color(0xFFFFFFFF)],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _twinkle,
                builder: (context, _) => CustomPaint(
                  painter: _StarfieldPainter(progress: _twinkle.value),
                ),
              ),
            ),
            Positioned(
              right: -25,
              top: 0,
              child: Icon(
                Icons.blur_on_rounded,
                size: 150,
                color: accent.withValues(alpha: isDark ? 0.08 : 0.07),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    '✦  CINEMA MEETS SCIENCE',
                    style: TextStyle(
                      color: accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                Text(
                  'Wonder what’s really possible?',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: foreground,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Explore the real science behind stories beyond the stars.',
                  style: TextStyle(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.82)
                        : const Color(0xFF43536A),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: widget.onExplore,
                  icon: const Icon(Icons.explore_rounded, size: 18),
                  label: const Text('Explore WHAT IF?'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentMovieCard extends StatelessWidget {
  const _RecentMovieCard({required this.movie, required this.onTap});

  final Movie movie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 132,
    child: Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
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
                        Color(movie.color),
                        Theme.of(context).colorScheme.surface,
                      ],
                    ),
                  ),
                  child: movie.posterUrl == null
                      ? Center(
                          child: Text(
                            movie.poster,
                            style: const TextStyle(fontSize: 42),
                          ),
                        )
                      : Image.network(
                          movie.posterUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Center(
                            child: Text(
                              movie.poster,
                              style: const TextStyle(fontSize: 42),
                            ),
                          ),
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${movie.year} · SCIENCE NOTES',
                    style: const TextStyle(
                      color: AppTheme.cyan,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _StarfieldPainter extends CustomPainter {
  const _StarfieldPainter({required this.progress});

  final double progress;

  static final _stars = List<_Star>.generate(75, (index) {
    final random = math.Random(2026 + index * 17);
    return _Star(
      x: random.nextDouble(),
      y: random.nextDouble(),
      radius: 0.5 + random.nextDouble() * 1.2,
      phase: random.nextDouble() * math.pi * 2,
      drift: 0.015 + random.nextDouble() * 0.04,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in _stars) {
      final y = (star.y + progress * star.drift) % 1;
      final glow =
          0.22 +
          0.55 * (0.5 + 0.5 * math.sin(progress * math.pi * 2 + star.phase));
      canvas.drawCircle(
        Offset(star.x * size.width, y * size.height),
        star.radius,
        Paint()
          ..color = Colors.white.withValues(alpha: glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.3),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _Star {
  const _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.drift,
  });

  final double x;
  final double y;
  final double radius;
  final double phase;
  final double drift;
}

class _MovieHighlight extends StatelessWidget {
  const _MovieHighlight({required this.movie, required this.onTap});

  final Movie movie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Row(
        children: [
          Container(
            width: 96,
            height: 128,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(20),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(movie.color),
                  Theme.of(context).colorScheme.surface,
                ],
              ),
            ),
            child: movie.posterUrl == null
                ? Center(
                    child: Text(
                      movie.poster,
                      style: const TextStyle(fontSize: 36),
                    ),
                  )
                : ClipRRect(
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(20),
                    ),
                    child: Image.network(
                      movie.posterUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Center(
                        child: Text(
                          movie.poster,
                          style: const TextStyle(fontSize: 36),
                        ),
                      ),
                    ),
                  ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${movie.year}  ·  ${movie.genre}',
                    style: TextStyle(
                      color: AppTheme.mutedText(context),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    movie.science,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTheme.mutedText(context),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: AppTheme.cyan, size: 14),
                      SizedBox(width: 5),
                      Text(
                        'REAL SCIENCE, NO SCORECARD',
                        style: TextStyle(
                          color: AppTheme.cyan,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.mutedText(context),
            ),
          ),
        ],
      ),
    ),
  );
}

class _HomeContentCard extends StatelessWidget {
  const _HomeContentCard({
    required this.icon,
    required this.accent,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String eyebrow;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: accent),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eyebrow.toUpperCase(),
                    style: TextStyle(
                      color: accent,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTheme.mutedText(context),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppTheme.mutedText(context)),
          ],
        ),
      ),
    ),
  );
}

class _ScenarioHighlight extends StatelessWidget {
  const _ScenarioHighlight({required this.scenario, required this.onTap});

  final WhatIfScenario scenario;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppTheme.purple.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.help_outline_rounded,
                color: AppTheme.purple,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    scenario.question,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    scenario.intro,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTheme.mutedText(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
