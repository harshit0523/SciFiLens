import '../../core/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/catalog.dart';
import '../../models/learning_content.dart';
import '../../services/content_repository.dart';
import '../../widgets/detail_sheet.dart';
import '../../widgets/feature_card.dart';
import '../../widgets/section_heading.dart';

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
    final scenario = catalog.scenarios[1];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        _HeroPanel(onExplore: () => onNavigate(3)),
        const SizedBox(height: 24),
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
          onTap: () => _showMovie(context, featuredMovie),
        ),
        const SizedBox(height: 16),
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
            child: const Padding(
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
                          style: TextStyle(color: Colors.white60, fontSize: 12),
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

  static void _showMovie(BuildContext context, Movie movie) => DetailSheet.show(
    context,
    title: movie.title,
    eyebrow: '${movie.year} · ${movie.genre} · SCIENCE NOTES',
    sections: [
      (
        'The story',
        movie.description.isEmpty ? movie.tagline : movie.description,
      ),
      ('Science featured', movie.science),
      if (movie.accuracyMovie.isNotEmpty)
        ('What the film claims', movie.accuracyMovie)
      else
        ('What it gets right', movie.getsRight),
      if (movie.accuracyReality.isNotEmpty)
        ('What science tells us', movie.accuracyReality)
      else
        ('Where it takes liberties', movie.getsWrong),
    ],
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

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(26),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF142D49), Color(0xFF111827), Color(0xFF171432)],
      ),
      border: Border.all(color: AppTheme.cyan.withValues(alpha: 0.18)),
    ),
    child: Stack(
      children: [
        Positioned(
          right: -25,
          top: 0,
          child: Icon(
            Icons.blur_on_rounded,
            size: 150,
            color: AppTheme.cyan.withValues(alpha: 0.08),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.cyan.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text(
                '✦  CINEMA MEETS SCIENCE',
                style: TextStyle(
                  color: AppTheme.cyan,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(height: 19),
            Text(
              'Wonder what’s\nreally possible?',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(height: 1.1),
            ),
            const SizedBox(height: 10),
            const Text(
              'Explore the real science behind the stories that take us beyond the stars.',
              style: TextStyle(color: Colors.white70, height: 1.45),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onExplore,
              icon: const Icon(Icons.explore_rounded, size: 18),
              label: const Text('Explore WHAT IF?'),
            ),
          ],
        ),
      ],
    ),
  );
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
                colors: [Color(movie.color), AppTheme.surface],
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
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    movie.science,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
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
          const Padding(
            padding: EdgeInsets.only(right: 14),
            child: Icon(Icons.chevron_right_rounded, color: Colors.white54),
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
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white54),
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
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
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
