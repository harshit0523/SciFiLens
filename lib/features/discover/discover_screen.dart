// Discover screen: presents WHAT IF scenarios, scientist matching, and activities.
import 'dart:math' as math; // Math functions used for randomized visuals, quiz choices, or simulations.

import '../../core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.

import '../../core/theme/app_theme.dart';
import '../../data/catalog.dart';
import '../../models/learning_content.dart';
import '../../services/content_repository.dart';
import '../../widgets/detail_sheet.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/formula_text.dart';
import 'movie_simulations_screen.dart';
import '../../core/theme/app_theme.dart'; // Shared colors and styles so screens match the app theme.
import '../../data/catalog.dart'; // Bundled fallback content for movies, science, and experiments.
import '../../models/learning_content.dart'; // Typed classes describing movies, concepts, and quiz content.
import '../../services/content_repository.dart'; // Loads live and cached content and converts it to app models.
import '../../widgets/detail_sheet.dart'; // Reusable bottom sheet that shows a selected item in detail.
import '../../widgets/empty_state.dart'; // Reusable widget for clear no-results and no-saved-items messages.
import '../../widgets/formula_text.dart'; // Renders scientific equations as formatted math.

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({required this.catalog, super.key});

  final SciFiCatalog catalog;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Explore the unknown',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 5),
            Text(
              'Imagine, interact, and experiment.',
              style: TextStyle(color: AppTheme.mutedText(context)),
            ),
            const SizedBox(height: 14),
            TabBar(
              controller: _tabs,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: const [
                Tab(text: 'WHAT IF?'),
                Tab(text: 'Simulators'),
                Tab(text: 'Experiments'),
              ],
            ),
          ],
        ),
      ),
      Expanded(
        child: TabBarView(
          controller: _tabs,
          children: [
            _WhatIfTab(catalog: widget.catalog),
            const _SimulatorTab(),
            _ExperimentsTab(catalog: widget.catalog),
          ],
        ),
      ),
    ],
  );
}

class _WhatIfTab extends StatefulWidget {
  const _WhatIfTab({required this.catalog});

  final SciFiCatalog catalog;

  @override
  State<_WhatIfTab> createState() => _WhatIfTabState();
}

class _WhatIfTabState extends State<_WhatIfTab> {
  String _query = '';
  String _category = 'All scenarios';
  String _plausibility = 'All classifications';

  @override
  Widget build(BuildContext context) {
    final categories = [
      'All scenarios',
      ...widget.catalog.scenarios.map((scenario) => scenario.category).toSet(),
    ];
    final query = _query.toLowerCase();
    final scenarios = widget.catalog.scenarios.where((scenario) {
      final categoryMatches =
          _category == 'All scenarios' || scenario.category == _category;
      final plausibilityMatches =
          _plausibility == 'All classifications' ||
          scenario.classificationLevel == _plausibility;
      final queryMatches =
          query.isEmpty ||
          '${scenario.question} ${scenario.hook} ${scenario.category} ${scenario.keyConcepts.join(' ')}'
              .toLowerCase()
              .contains(query);
      return categoryMatches && plausibilityMatches && queryMatches;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 5, 18, 22),
      children: [
        TextField(
          onChanged: (value) => setState(() => _query = value.trim()),
          decoration: const InputDecoration(
            hintText: 'Search scenarios, concepts, or fields',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: categories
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
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _plausibility,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Scientific plausibility',
          ),
          items:
              const [
                    'All classifications',
                    'plausible',
                    'theoretical',
                    'unlikely',
                    'impossible',
                  ]
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text(
                        value == 'All classifications'
                            ? value
                            : _classificationLabel(value),
                      ),
                    ),
                  )
                  .toList(),
          onChanged: (value) {
            if (value != null) setState(() => _plausibility = value);
          },
        ),
        const SizedBox(height: 10),
        Text(
          'Showing ${scenarios.length} of ${widget.catalog.scenarios.length} theoretical scenarios',
          style: TextStyle(color: AppTheme.mutedText(context), fontSize: 12),
        ),
        const SizedBox(height: 10),
        if (scenarios.isEmpty)
          const EmptyState(
            title: 'No scenarios found',
            message: 'Try adjusting your search or filters.',
          )
        else
          for (final scenario in scenarios)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ScenarioCard(scenario: scenario),
            ),
      ],
    );
  }

  static String _classificationLabel(String value) => switch (value) {
    'plausible' => 'Scientifically Plausible',
    'theoretical' => 'Theoretically Possible',
    'unlikely' => 'Extremely Unlikely',
    'impossible' => 'Violates Known Physics',
    _ => value,
  };
}

class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({required this.scenario});

  final WhatIfScenario scenario;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => DetailSheet.show(
        context,
        title: scenario.question,
        eyebrow: 'WHAT IF? · ${scenario.classification}',
        accent: AppTheme.purple,
        sections: [
          ('Category', scenario.category),
          (
            'Introduction',
            scenario.hook.isEmpty ? scenario.intro : scenario.hook,
          ),
          if (scenario.beginner != null) ('Beginner', scenario.beginner!),
          if (scenario.explorer != null) ('Explorer', scenario.explorer!),
          if (scenario.deepScience != null)
            ('Deep science', scenario.deepScience!),
          if (scenario.immediateEffect.isNotEmpty)
            ('The immediate effect', scenario.immediateEffect),
          if (scenario.firstFewHours.isNotEmpty)
            ('The first few hours', scenario.firstFewHours),
          if (scenario.daysAndWeeksLater.isNotEmpty)
            ('Days and weeks later', scenario.daysAndWeeksLater),
          if (scenario.longTermConsequences.isNotEmpty)
            ('Long-term consequences', scenario.longTermConsequences),
          if (scenario.scienceBehindIt.isNotEmpty)
            ('Science behind it', scenario.scienceBehindIt),
          if (scenario.formula != null) ('Key formula', scenario.formula!),
          if (scenario.couldItHappen.isNotEmpty)
            ('Could this happen?', scenario.couldItHappen)
          else if (scenario.conclusion.isNotEmpty)
            ('Conclusion', scenario.conclusion),
          if (scenario.keyConcepts.isNotEmpty)
            ('Key concepts', scenario.keyConcepts.join(' · ')),
          if (scenario.relatedMovieTitles.isNotEmpty)
            ('Related movies', scenario.relatedMovieTitles.join(' · ')),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: AppTheme.purple.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(scenario.icon, style: const TextStyle(fontSize: 23)),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    scenario.question,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${scenario.category} · ${scenario.classification}',
                    style: TextStyle(
                      color: AppTheme.purple,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    scenario.intro,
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

class _ExperimentsTab extends StatefulWidget {
  const _ExperimentsTab({required this.catalog});

  final SciFiCatalog catalog;

  @override
  State<_ExperimentsTab> createState() => _ExperimentsTabState();
}

class _ExperimentsTabState extends State<_ExperimentsTab> {
  String _query = '';
  String _category = 'All fields';
  String _difficulty = 'All levels';

  @override
  Widget build(BuildContext context) {
    final categories = [
      'All fields',
      ...widget.catalog.labActivities
          .map((activity) => activity.category)
          .toSet()
          .toList()
        ..sort(),
    ];
    const difficulties = ['All levels', 'Beginner', 'Intermediate', 'Advanced'];
    final query = _query.toLowerCase();
    final activities = widget.catalog.labActivities.where((activity) {
      final categoryMatches =
          _category == 'All fields' || activity.category == _category;
      final difficultyMatches =
          _difficulty == 'All levels' ||
          activity.difficulty.toLowerCase() == _difficulty.toLowerCase();
      final queryMatches =
          query.isEmpty ||
          '${activity.title} ${activity.description} ${activity.category} ${activity.sceneFilm ?? ''} ${activity.relatedMovies.join(' ')}'
              .toLowerCase()
              .contains(query);
      return categoryMatches && difficultyMatches && queryMatches;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 5, 18, 22),
      children: [
        TextField(
          onChanged: (value) => setState(() => _query = value.trim()),
          decoration: const InputDecoration(
            hintText: 'Search simulators and experiments',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _category,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Scientific field'),
          items: categories
              .map(
                (value) => DropdownMenuItem(value: value, child: Text(value)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) setState(() => _category = value);
          },
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: difficulties
                .map(
                  (difficulty) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(difficulty),
                      selected: _difficulty == difficulty,
                      onSelected: (_) =>
                          setState(() => _difficulty = difficulty),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'Showing ${activities.length} of ${widget.catalog.labActivities.length} website simulators',
          style: TextStyle(color: AppTheme.mutedText(context), fontSize: 12),
        ),
        const SizedBox(height: 9),
        if (activities.isEmpty && experiments.isEmpty)
          const EmptyState(
            title: 'No experiments found',
            message: 'Try adjusting your search or filters.',
            icon: Icons.science_outlined,
          ),
        for (final activity in activities)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _showLabActivity(context, activity),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        height: 48,
                        width: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppTheme.cyan.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          activity.icon,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activity.title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              activity.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppTheme.mutedText(context),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${activity.category} · ${activity.difficulty}',
                              style: const TextStyle(
                                color: AppTheme.cyan,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: AppTheme.mutedText(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (experiments.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            'Hands-on experiments',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          for (final experiment in experiments)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _showExperiment(context, experiment),
                  child: Padding(
                    padding: const EdgeInsets.all(17),
                    child: Row(
                      children: [
                        const Icon(Icons.science_rounded, color: AppTheme.cyan),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                experiment.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                experiment.objective,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppTheme.mutedText(context),
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${experiment.materials.length} materials · ${experiment.safety}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.cyan,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: AppTheme.mutedText(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  static void _showExperiment(BuildContext context, Experiment experiment) =>
      DetailSheet.show(
        context,
        title: experiment.title,
        eyebrow: 'HANDS-ON EXPERIMENT',
        sections: [
          ('Objective', experiment.objective),
          (
            'Materials',
            experiment.materials.map((item) => '• $item').join('\n'),
          ),
          (
            'Procedure',
            experiment.procedure
                .asMap()
                .entries
                .map((entry) => '${entry.key + 1}. ${entry.value}')
                .join('\n\n'),
          ),
          ('What is happening?', experiment.explanation),
          ('What to observe', experiment.observation),
          ('Safety', experiment.safety),
        ],
      );

  static void _showLabActivity(
    BuildContext context,
    LabActivity activity,
  ) => DetailSheet.show(
    context,
    title: activity.title,
    eyebrow: '${activity.category} · ${activity.difficulty}',
    accent: AppTheme.cyan,
    sections: [
      ('About this model', activity.description),
      ('Scientific explanation', activity.explanation),
      if (activity.formula.isNotEmpty) ('Model formula', activity.formula),
      if (activity.controls.isNotEmpty)
        (
          'Available parameters',
          activity.controls
              .map((control) {
                final label =
                    control['label'] ?? control['name'] ?? 'Parameter';
                final unit = control['unit'] == null
                    ? ''
                    : ' ${control['unit']}';
                return '$label$unit';
              })
              .join('\n'),
        ),
      if (activity.presets.isNotEmpty)
        (
          'Presets',
          activity.presets
              .map((preset) => preset['name']?.toString() ?? '')
              .where((name) => name.isNotEmpty)
              .join('\n'),
        ),
      if (activity.results.isNotEmpty)
        (
          'Calculated outputs',
          activity.results
              .map(
                (result) =>
                    '${result['label'] ?? 'Result'}: ${result['formula'] ?? ''}',
              )
              .join('\n'),
        ),
      if (activity.sceneFilm != null) ('Film connection', activity.sceneFilm!),
      if (activity.relatedMovies.isNotEmpty)
        ('Related movies', activity.relatedMovies.join(' · ')),
    ],
  );
}

class _SimulatorTab extends StatefulWidget {
  const _SimulatorTab();

  @override
  State<_SimulatorTab> createState() => _SimulatorTabState();
}

class _SimulatorTabState extends State<_SimulatorTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;
  static const _modes = [
    'Gravity',
    'Orbit',
    'Waves',
    'Circuits',
    'Motion',
    'Time Dilation',
    'Projectile',
    'Doppler',
    'Escape Velocity',
    'Black Hole',
  ];
  int _selected = 0;
  double _mass = 60;
  double _radius = 400;
  double _frequency = 2;
  double _speed = 4;
  double _velocity = 0.9;
  double _properTime = 1;
  bool _circuitOn = true;
  String _body = 'Earth';
  double _launchSpeed = 30;
  double _launchAngle = 45;
  double _sourceSpeed = 0.4;
  double _sourceFrequency = 440;
  bool _approaching = true;
  double _planetMass = 1;
  double _planetRadius = 1;
  double _blackHoleMass = 10;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  double get _gravity => switch (_body) {
    'Moon' => 1.622,
    'Mars' => 3.721,
    'Jupiter (Cloud Tops)' => 24.79,
    'Europa' => 1.315,
    'Titan' => 1.352,
    'Neutron Star Surface' => 1.0e12,
    _ => 9.81,
  };

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 5, 18, 24),
    children: [
      Text(
        'Change a variable and see how the model responds. These are simplified learning models, not precision engineering tools.',
        style: TextStyle(color: AppTheme.mutedText(context), height: 1.45),
      ),
      const SizedBox(height: 14),
      Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const MovieSimulationsScreen(),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: AppTheme.cyan.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.movie_filter_rounded,
                    color: AppTheme.cyan,
                  ),
                ),
                const SizedBox(width: 13),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Physics at the Movies',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Explore 15 interactive film physics simulations',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      _modeSelector(),
      const SizedBox(height: 14),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.tune, color: AppTheme.cyan),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      '${_modes[_selected]} lab',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Reset this simulator',
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt_rounded),
                  ),
                  if (_selected == 1)
                    IconButton(
                      tooltip: _orbitController.isAnimating
                          ? 'Pause orbit'
                          : 'Resume orbit',
                      onPressed: () => setState(() {
                        if (_orbitController.isAnimating) {
                          _orbitController.stop();
                        } else {
                          _orbitController.repeat();
                        }
                      }),
                      icon: Icon(
                        _orbitController.isAnimating
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 15),
              _visualization(),
              const SizedBox(height: 12),
              _liveEquation(),
              const SizedBox(height: 14),
              ..._controls(),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: AppTheme.cyan, size: 19),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Simulations simplify real systems to make one relationship easier to explore. They are educational demonstrations, not predictions for real-world engineering.',
                  style: TextStyle(
                    color: AppTheme.mutedText(context),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  void _reset() {
    setState(() {
      _mass = 60;
      _radius = 400;
      _frequency = 2;
      _speed = 4;
      _velocity = 0.9;
      _properTime = 1;
      _circuitOn = true;
      _body = 'Earth';
      _launchSpeed = 30;
      _launchAngle = 45;
      _sourceSpeed = 0.4;
      _sourceFrequency = 440;
      _approaching = true;
      _planetMass = 1;
      _planetRadius = 1;
      _blackHoleMass = 10;
    });
  }

  String get _equation => switch (_selected) {
    0 =>
      r'W = m g = ' +
          _mass.toStringAsFixed(0) +
          r' \times ' +
          _gravity.toStringAsFixed(2) +
          r' = ' +
          (_mass * _gravity).toStringAsFixed(1) +
          r'\,\mathrm{N}',
    1 => r'T = 2\pi\sqrt{\frac{r^3}{\mu}}',
    2 =>
      r'y = A\sin(2\pi f t),\quad f = ' +
          _frequency.toStringAsFixed(1) +
          r'\,\mathrm{Hz}',
    3 =>
      r'I = \frac{V}{R} = \frac{9\,\mathrm{V}}{30\,\Omega} = ' +
          (_circuitOn ? (9 / 30).toStringAsFixed(2) : '0.00') +
          r'\,\mathrm{A}',
    4 =>
      r'd = v t = ' +
          _speed.toStringAsFixed(1) +
          r'\times 4 = ' +
          (_speed * 4).toStringAsFixed(1) +
          r'\,\mathrm{m}',
    5 =>
      r'\Delta t = \gamma\Delta\tau,\quad \gamma = \frac{1}{\sqrt{1-v^2/c^2}} = ' +
          (1 / math.sqrt(1 - _velocity * _velocity)).toStringAsFixed(3),
    6 =>
      r'R = \frac{v^2\sin(2\theta)}{g} = ' +
          (_launchSpeed *
                  _launchSpeed *
                  math.sin(2 * _launchAngle * math.pi / 180) /
                  9.81)
              .toStringAsFixed(1) +
          r'\,\mathrm{m}',
    7 =>
      r'f_{obs}=f_0\sqrt{\frac{1+\beta}{1-\beta}} = ' +
          (_sourceFrequency *
                  math.sqrt(
                    (1 + (_approaching ? _sourceSpeed : -_sourceSpeed)) /
                        (1 - (_approaching ? _sourceSpeed : -_sourceSpeed)),
                  ))
              .toStringAsFixed(1) +
          r'\,\mathrm{Hz}',
    8 =>
      r'v_{esc}=\sqrt{\frac{2GM}{R}} = ' +
          (11.186 * math.sqrt(_planetMass / _planetRadius)).toStringAsFixed(2) +
          r'\,\mathrm{km/s}',
    _ =>
      r'r_s=\frac{2GM}{c^2} = ' +
          (2.953 * _blackHoleMass).toStringAsFixed(1) +
          r'\,\mathrm{km}',
  };

  Widget _modeSelector() => SizedBox(
    height: 42,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: _modes.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) => ChoiceChip(
        avatar: Icon(_modeIcon(index), size: 17),
        label: Text(_modes[index]),
        selected: _selected == index,
        onSelected: (_) {
          setState(() => _selected = index);
          if (index == 1) {
            _orbitController.repeat();
          } else {
            _orbitController.stop();
          }
        },
      ),
    ),
  );

  IconData _modeIcon(int index) => switch (index) {
    0 => Icons.south_rounded,
    1 => Icons.public_rounded,
    2 => Icons.waves_rounded,
    3 => Icons.electric_bolt_rounded,
    4 => Icons.speed_rounded,
    5 => Icons.hourglass_bottom_rounded,
    6 => Icons.sports_baseball_rounded,
    7 => Icons.graphic_eq_rounded,
    8 => Icons.rocket_launch_rounded,
    _ => Icons.blur_circular_rounded,
  };

  Widget _liveEquation() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppTheme.cyan : const Color(0xFF087D91);
    final foreground = isDark ? Colors.white : const Color(0xFF162235);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: accent.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LIVE EQUATION',
            style: TextStyle(
              color: accent,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          FormulaText(
            text: _equation,
            isFormula: true,
            color: foreground,
            fontSize: 16,
          ),
          const SizedBox(height: 7),
          Text(
            'Change the controls below and watch the measured result update.',
            style: TextStyle(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.72)
                  : const Color(0xFF52627A),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _visualization() {
    switch (_selected) {
      case 0:
        final weight = _mass * _gravity;
        final feltMass = weight / 9.80665;
        final jumpHeight = _gravity > 1000 ? 0.0 : 0.5 * (9.80665 / _gravity);
        return _resultPanel(
          icon: Icons.south_rounded,
          label: 'Weight on $_body',
          value: '${weight.toStringAsFixed(1)} N',
          detail:
              'Felt mass: ${feltMass.toStringAsFixed(1)} kg · model jump height: ${jumpHeight.toStringAsFixed(2)} m',
          visual: Icon(
            Icons.south_rounded,
            color: AppTheme.cyan,
            size: (36 + _gravity * 2).clamp(36.0, 72.0).toDouble(),
          ),
        );
      case 1:
        final orbitalRadiusKm = 6371 + _radius;
        final durationMinutes =
            2 * math.pi * math.sqrt(math.pow(orbitalRadiusKm, 3) / 398600) / 60;
        return _resultPanel(
          icon: Icons.public,
          label: 'Orbital period (Earth model)',
          value: '${durationMinutes.toStringAsFixed(1)} min',
          detail:
              'For a circular orbit around Earth at ${_radius.round()} km altitude.',
          visual: AnimatedBuilder(
            animation: _orbitController,
            child: SizedBox(
              width: 100,
              height: 100,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.cyan.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                  const Icon(Icons.public, color: AppTheme.blue, size: 34),
                  const Positioned(
                    top: 4,
                    right: 4,
                    child: Icon(Icons.circle, color: AppTheme.cyan, size: 12),
                  ),
                ],
              ),
            ),
            builder: (context, child) => Transform.rotate(
              angle: _orbitController.value * 2 * math.pi * _speed,
              child: child,
            ),
          ),
        );
      case 2:
        return _resultPanel(
          icon: Icons.waves,
          label: 'Wave frequency',
          value: '${_frequency.toStringAsFixed(1)} Hz',
          detail: 'More frequency means more cycles each second.',
          visual: SizedBox(
            width: 130,
            height: 76,
            child: CustomPaint(
              painter: _WavePainter(frequency: _frequency),
              child: const SizedBox.expand(),
            ),
          ),
        );
      case 3:
        final current = _circuitOn ? 9 / 30 : 0.0;
        return _resultPanel(
          icon: Icons.electric_bolt,
          label: 'Circuit current',
          value: '${current.toStringAsFixed(2)} A',
          detail: 'Ohm’s law: current = voltage ÷ resistance (9 V, 30 Ω).',
          visual: Icon(
            Icons.lightbulb_rounded,
            color: _circuitOn ? const Color(0xFFFFD166) : Colors.white24,
            size: 58,
          ),
        );
      case 4:
        final distance = _speed * 4;
        return _resultPanel(
          icon: Icons.speed,
          label: 'Distance after 4 seconds',
          value: '${distance.toStringAsFixed(1)} m',
          detail: 'Constant speed model: distance = speed × time.',
          visual: Transform.translate(
            offset: Offset(math.min(_speed * 7, 55), 0),
            child: const Icon(
              Icons.directions_car,
              color: AppTheme.cyan,
              size: 44,
            ),
          ),
        );
      case 5:
        final velocity = _velocity.clamp(0.0, 0.9999);
        final gamma = 1 / math.sqrt(1 - velocity * velocity);
        final earthTime = gamma * _properTime;
        final speed = velocity * 299792.458 * 3600;
        return _resultPanel(
          icon: Icons.hourglass_bottom_rounded,
          label: 'Elapsed time on Earth',
          value: '${earthTime.toStringAsFixed(2)} years',
          detail:
              'Traveler time: ${_properTime.toStringAsFixed(1)} years · γ = ${gamma.toStringAsFixed(3)} · speed ${speed.round()} km/h',
          visual: const Icon(
            Icons.hourglass_bottom_rounded,
            color: AppTheme.purple,
            size: 48,
          ),
        );
      case 6:
        final radians = _launchAngle * math.pi / 180;
        final range =
            _launchSpeed * _launchSpeed * math.sin(2 * radians) / 9.81;
        final height =
            math.pow(_launchSpeed * math.sin(radians), 2) / (2 * 9.81);
        return _resultPanel(
          icon: Icons.sports_baseball_rounded,
          label: 'Projectile range · max height',
          value: '${range.toStringAsFixed(1)} m',
          detail:
              'Peak height ${height.toStringAsFixed(1)} m · no air resistance.',
          visual: SizedBox(
            width: 94,
            height: 76,
            child: CustomPaint(
              painter: _ProjectilePainter(
                angle: _launchAngle,
                speed: _launchSpeed,
              ),
            ),
          ),
        );
      case 7:
        final beta = _approaching ? _sourceSpeed : -_sourceSpeed;
        final observed = _sourceFrequency * math.sqrt((1 + beta) / (1 - beta));
        return _resultPanel(
          icon: Icons.graphic_eq_rounded,
          label: _approaching
              ? 'Higher pitch as it approaches'
              : 'Lower pitch as it recedes',
          value: '${observed.toStringAsFixed(1)} Hz',
          detail:
              'Relativistic Doppler shift · source sound: ${_sourceFrequency.round()} Hz.',
          visual: SizedBox(
            width: 90,
            height: 76,
            child: CustomPaint(
              painter: _DopplerPainter(
                speed: _sourceSpeed,
                approaching: _approaching,
              ),
            ),
          ),
        );
      case 8:
        final escape = 11.186 * math.sqrt(_planetMass / _planetRadius);
        return _resultPanel(
          icon: Icons.rocket_launch_rounded,
          label: 'Escape speed',
          value: '${escape.toStringAsFixed(2)} km/s',
          detail: 'Surface escape speed · Earth = 11.19 km/s.',
          visual: const Icon(
            Icons.rocket_launch_rounded,
            color: AppTheme.cyan,
            size: 48,
          ),
        );
      default:
        final radius = 2.953 * _blackHoleMass;
        return _resultPanel(
          icon: Icons.blur_circular_rounded,
          label: 'Schwarzschild radius',
          value: '${radius.toStringAsFixed(1)} km',
          detail: 'Event horizon size for a non-rotating black hole.',
          visual: SizedBox(
            width: 86,
            height: 86,
            child: CustomPaint(painter: _BlackHolePainter()),
          ),
        );
    }
  }

  List<Widget> _controls() {
    switch (_selected) {
      case 0:
        return [
          DropdownButtonFormField<String>(
            initialValue: _body,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Celestial body'),
            items:
                const [
                      'Earth',
                      'Moon',
                      'Mars',
                      'Jupiter (Cloud Tops)',
                      'Europa',
                      'Titan',
                      'Neutron Star Surface',
                    ]
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    )
                    .toList(),
            onChanged: (value) => setState(() => _body = value ?? 'Earth'),
          ),
          _slider(
            'Mass',
            _mass,
            1,
            150,
            (value) => setState(() => _mass = value),
            '${_mass.round()} kg',
          ),
        ];
      case 1:
        return [
          _slider(
            'Altitude above Earth',
            _radius,
            200,
            20000,
            (value) => setState(() => _radius = value),
            '${_radius.round()} km',
          ),
          _slider(
            'Animation speed',
            _speed,
            1,
            10,
            (value) => setState(() => _speed = value),
            '${_speed.toStringAsFixed(1)}×',
          ),
        ];
      case 2:
        return [
          _slider(
            'Frequency',
            _frequency,
            0.5,
            8,
            (value) => setState(() => _frequency = value),
            '${_frequency.toStringAsFixed(1)} Hz',
          ),
        ];
      case 3:
        return [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Close circuit switch'),
            subtitle: const Text('Turn the modeled circuit on or off.'),
            value: _circuitOn,
            activeThumbColor: AppTheme.cyan,
            onChanged: (value) => setState(() => _circuitOn = value),
          ),
        ];
      case 4:
        return [
          _slider(
            'Constant speed',
            _speed,
            0,
            30,
            (value) => setState(() => _speed = value),
            '${_speed.toStringAsFixed(1)} m/s',
          ),
        ];
      case 5:
        return [
          _slider(
            'Travel speed (fraction of light speed)',
            _velocity,
            0,
            0.9999,
            (value) => setState(() => _velocity = value),
            '${(_velocity * 100).toStringAsFixed(2)}% of c',
          ),
          _slider(
            'Traveler journey time',
            _properTime,
            0.1,
            20,
            (value) => setState(() => _properTime = value),
            '${_properTime.toStringAsFixed(1)} years',
          ),
        ];
      case 6:
        return [
          _slider(
            'Launch speed',
            _launchSpeed,
            5,
            100,
            (v) => setState(() => _launchSpeed = v),
            '${_launchSpeed.round()} m/s',
          ),
          _slider(
            'Launch angle',
            _launchAngle,
            5,
            85,
            (v) => setState(() => _launchAngle = v),
            '${_launchAngle.round()}°',
          ),
        ];
      case 7:
        return [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                label: Text('Approaching'),
                icon: Icon(Icons.south_west),
              ),
              ButtonSegment(
                value: false,
                label: Text('Receding'),
                icon: Icon(Icons.north_east),
              ),
            ],
            selected: {_approaching},
            onSelectionChanged: (s) => setState(() => _approaching = s.first),
          ),
          _slider(
            'Source speed',
            _sourceSpeed,
            0,
            0.9,
            (v) => setState(() => _sourceSpeed = v),
            '${(_sourceSpeed * 100).round()}% of c',
          ),
          _slider(
            'Source frequency',
            _sourceFrequency,
            100,
            1000,
            (v) => setState(() => _sourceFrequency = v),
            '${_sourceFrequency.round()} Hz',
          ),
        ];
      case 8:
        return [
          _slider(
            'Planet mass',
            _planetMass,
            0.1,
            10,
            (v) => setState(() => _planetMass = v),
            '${_planetMass.toStringAsFixed(1)} Earth masses',
          ),
          _slider(
            'Planet radius',
            _planetRadius,
            0.4,
            4,
            (v) => setState(() => _planetRadius = v),
            '${_planetRadius.toStringAsFixed(1)} Earth radii',
          ),
        ];
      default:
        return [
          _slider(
            'Black hole mass',
            _blackHoleMass,
            1,
            100,
            (v) => setState(() => _blackHoleMass = v),
            '${_blackHoleMass.round()} solar masses',
          ),
        ];
    }
  }

  Widget _slider(
    String title,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
    String valueLabel,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text(title)),
          Text(valueLabel, style: const TextStyle(color: AppTheme.cyan)),
        ],
      ),
      Slider(value: value, min: min, max: max, onChanged: onChanged),
    ],
  );

  Widget _resultPanel({
    required IconData icon,
    required String label,
    required String value,
    required String detail,
    required Widget visual,
  }) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(17),
      color: Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.surfaceContainerHighest
          : const Color(0xFFEAF0F7),
    ),
    child: Row(
      children: [
        SizedBox(width: 86, height: 86, child: Center(child: visual)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    size: 15,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppTheme.cyan
                        : const Color(0xFF087D91),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: AppTheme.mutedText(context),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppTheme.cyan
                      : const Color(0xFF087D91),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                detail,
                style: TextStyle(
                  color: AppTheme.mutedText(context),
                  fontSize: 10,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _WavePainter extends CustomPainter {
  const _WavePainter({required this.frequency});

  final double frequency;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (var x = 0.0; x <= size.width; x += 1) {
      final y =
          size.height / 2 +
          math.sin(x / size.width * math.pi * 2 * frequency / 2) *
              size.height *
              0.36;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.cyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.frequency != frequency;
}

class _ProjectilePainter extends CustomPainter {
  const _ProjectilePainter({required this.angle, required this.speed});
  final double angle;
  final double speed;

  @override
  void paint(Canvas canvas, Size size) {
    final radians = angle * math.pi / 180;
    final path = Path();
    final range = speed * speed * math.sin(2 * radians) / 9.81;
    final height = math.pow(speed * math.sin(radians), 2) / (2 * 9.81);
    for (var i = 0; i <= 40; i++) {
      final t = i / 40;
      final x = t * (size.width - 8) + 4;
      final yMeters = 4 * height * t * (1 - t);
      final y =
          size.height - 6 - yMeters / math.max(height, 1) * (size.height - 18);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawLine(
      Offset(4, size.height - 5),
      Offset(size.width - 4, size.height - 5),
      Paint()
        ..color = Colors.white24
        ..strokeWidth = 1,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.cyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(size.width - 5, size.height - 5),
      3,
      Paint()..color = AppTheme.purple,
    );
    if (range < 0) return;
  }

  @override
  bool shouldRepaint(covariant _ProjectilePainter old) =>
      old.angle != angle || old.speed != speed;
}

class _DopplerPainter extends CustomPainter {
  const _DopplerPainter({required this.speed, required this.approaching});
  final double speed;
  final bool approaching;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (var i = 1; i <= 4; i++) {
      paint.color = AppTheme.cyan.withValues(alpha: 0.22 + i * 0.12);
      final radius = i * (approaching ? 8.0 + speed * 3 : 8.0);
      canvas.drawCircle(center, radius, paint);
    }
    canvas.drawCircle(center, 6, Paint()..color = AppTheme.purple);
    final direction = approaching ? 1.0 : -1.0;
    canvas.drawLine(
      center,
      Offset(center.dx + direction * 29, center.dy),
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _DopplerPainter old) =>
      old.speed != speed || old.approaching != approaching;
}

class _BlackHolePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = const Color(0xFF9B7BFF).withValues(alpha: 0.38);
    canvas.drawCircle(c, 27, glow);
    canvas.drawCircle(
      c,
      22,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFFFFB86B),
    );
    canvas.drawCircle(c, 14, Paint()..color = const Color(0xFF080A16));
    canvas.drawCircle(
      c,
      14,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(covariant _BlackHolePainter oldDelegate) => false;
}
