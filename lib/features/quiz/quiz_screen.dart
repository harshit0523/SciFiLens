// Quiz screen: selects questions, checks answers, shows explanations, and records scores.
import 'dart:async'; // Dart asynchronous tools such as Future, Timer, and unawaited work.
import 'dart:math' as math; // Math functions used for randomized visuals, quiz choices, or simulations.

import '../../core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.

import '../../core/theme/app_theme.dart'; // Shared colors and styles so screens match the app theme.
import '../../data/quiz_bank.dart'; // Bundled fallback questions and categories for quizzes.
import '../../models/learning_content.dart'; // Typed classes describing movies, concepts, and quiz content.
import '../../services/app_services.dart'; // Shared app services such as account, content, and preferences.
import '../../services/content_repository.dart'; // Loads live and cached content and converts it to app models.
import '../../widgets/detail_sheet.dart'; // Reusable bottom sheet that shows a selected item in detail.
import '../../widgets/empty_state.dart'; // Reusable widget for clear no-results and no-saved-items messages.
import '../../widgets/related_movies_section.dart'; // Reusable UI for films connected to a selected science concept.

class QuizScreen extends StatefulWidget {
  const QuizScreen({required this.catalog, super.key});

  final SciFiCatalog catalog;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _difficulties = ['All levels', 'Easy', 'Medium', 'Hard'];
  static const _modes = ['Scientist Match', 'Movie Trivia', 'Science Quiz'];
  static const _traits = [
    'Analytical',
    'Creative',
    'Practical',
    'Collaborative',
    'Risk',
  ];
  String _mode = 'Scientist Match';
  String _category = 'Quick Mix';
  String _difficulty = 'All levels';
  List<QuizQuestion> _questions = const [];
  int _questionIndex = 0;
  int _score = 0;
  int? _selectedAnswer;
  int _secondsRemaining = 20;
  bool _isRunning = false;
  bool _isComplete = false;
  bool _isSaving = false;
  bool _timedOut = false;
  List<int?> _scientistAnswers = const [];
  int _scientistIndex = 0;
  _ScientistMatch? _scientistMatch;
  Timer? _timer;

  List<String> get _allCategories => [
    'Quick Mix',
    ...{
      ...quizCategories,
      ...widget.catalog.triviaQuestions.map((question) => question.category),
    },
  ];

  List<QuizQuestion> get _matchingQuestions => widget.catalog.triviaQuestions
      .where((question) {
        final categoryMatches =
            _category == 'Quick Mix' ||
            question.category.trim().toLowerCase() ==
                _category.trim().toLowerCase();
        final difficultyMatches =
            _difficulty == 'All levels' ||
            question.difficulty.trim().toLowerCase() ==
                _difficulty.toLowerCase();
        return categoryMatches && difficultyMatches;
      })
      .toList(growable: false);

  @override
  void initState() {
    super.initState();
    AppServices.preferences.addListener(_onPreferenceChanged);
    _loadPreferredDifficulty();
  }

  @override
  void dispose() {
    _timer?.cancel();
    AppServices.preferences.removeListener(_onPreferenceChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
    children: [
      Text(
        'Quiz your curiosity.',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 5),
      const Text(
        'Discover your scientific thinking style or test your movie-science knowledge.',
        style: TextStyle(color: Colors.white60),
      ),
      const SizedBox(height: 18),
      _modeSelector(),
      const SizedBox(height: 14),
      if (_isComplete)
        _mode == 'Scientist Match' ? _scientistResultCard() : _resultCard()
      else if (!_isRunning)
        _mode == 'Scientist Match' ? _scientistSetupCard() : _setupCard()
      else if (_mode == 'Scientist Match')
        _scientistQuestionCard()
      else
        _questionCard(),
      const SizedBox(height: 16),
      _quizInfoCard(),
    ],
  );

  Widget _modeSelector() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: _modes
        .map(
          (mode) => ChoiceChip(
            label: Text(mode),
            selected: _mode == mode,
            onSelected: (_) {
              _timer?.cancel();
              setState(() {
                _mode = mode;
                _isRunning = false;
                _isComplete = false;
                _selectedAnswer = null;
                _scientistMatch = null;
                _category =
                    mode == 'Movie Trivia' &&
                        _allCategories.contains('Movie Science')
                    ? 'Movie Science'
                    : 'Quick Mix';
              });
            },
          ),
        )
        .toList(),
  );

  Widget _scientistSetupCard() => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.psychology_alt_rounded,
            color: AppTheme.purple,
            size: 34,
          ),
          const SizedBox(height: 10),
          Text(
            'Which Scientist Are You?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            widget.catalog.scientistQuestions.isEmpty
                ? 'Connect to the SciFiLens content service or open the quiz after the catalog has loaded to take the 8-dilemma archetype quiz.'
                : '${widget.catalog.scientistQuestions.length} research dilemmas · 5 scientific traits · a cinematic movie twin.',
            style: const TextStyle(color: Colors.white60, height: 1.45),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: widget.catalog.scientistQuestions.isEmpty
                  ? null
                  : _startScientistQuiz,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start scientist quiz'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _scientistQuestionCard() {
    final question = widget.catalog.scientistQuestions[_scientistIndex];
    final selected = _scientistAnswers[_scientistIndex];
    final progress =
        (_scientistIndex + 1) / widget.catalog.scientistQuestions.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${question.category} · Dilemma ${_scientistIndex + 1} of ${widget.catalog.scientistQuestions.length}',
              style: const TextStyle(
                color: AppTheme.cyan,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(value: progress, minHeight: 5),
            const SizedBox(height: 16),
            Text(question.text, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 14),
            for (var index = 0; index < question.options.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.all(13),
                      side: BorderSide(
                        color: selected == index
                            ? AppTheme.cyan
                            : Colors.white12,
                      ),
                      backgroundColor: selected == index
                          ? AppTheme.cyan.withValues(alpha: 0.1)
                          : Colors.transparent,
                    ),
                    onPressed: () => setState(
                      () => _scientistAnswers[_scientistIndex] = index,
                    ),
                    child: Text(question.options[index].text),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (_scientistIndex > 0)
                  TextButton(
                    onPressed: () => setState(() => _scientistIndex--),
                    child: const Text('Previous'),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: selected == null
                      ? null
                      : _scientistIndex ==
                            widget.catalog.scientistQuestions.length - 1
                      ? _finishScientistQuiz
                      : () => setState(() => _scientistIndex++),
                  child: Text(
                    _scientistIndex ==
                            widget.catalog.scientistQuestions.length - 1
                        ? 'Analyze my match'
                        : 'Next dilemma',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _scientistResultCard() {
    final match = _scientistMatch;
    if (match == null) {
      return const EmptyState(
        title: 'Result unavailable',
        message: 'Retake the scientist quiz to calculate your match.',
      );
    }
    final scientist = match.primary;
    final recommendationIds = scientist.recommendedMovieIds.toSet();
    final recommendedMovies = widget.catalog.movies
        .where((movie) => recommendationIds.contains(movie.id))
        .toList();
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(scientist.icon, style: const TextStyle(fontSize: 44)),
                const SizedBox(height: 8),
                Text(
                  '${match.primaryScore}% SCIENTIFIC ARCHETYPE MATCH',
                  style: const TextStyle(
                    color: AppTheme.cyan,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  scientist.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                Text(
                  scientist.title,
                  style: const TextStyle(color: AppTheme.purple),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(scientist.bio, textAlign: TextAlign.center),
                if (scientist.quote.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    '“${scientist.quote}”',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your cognitive trait fingerprint',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                for (final trait in _traits) ...[
                  Row(
                    children: [
                      Expanded(child: Text(trait)),
                      Text('${match.traitPercentages[trait] ?? 0}%'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(
                    value: (match.traitPercentages[trait] ?? 0) / 100,
                    minHeight: 5,
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.movie_filter_rounded,
              color: AppTheme.purple,
            ),
            title: Text(scientist.cinematicCharacter),
            subtitle: Text(
              '${scientist.cinematicMovie}\n${scientist.cinematicDescription}',
            ),
            isThreeLine: true,
          ),
        ),
        if (match.secondary != null)
          Card(
            child: ListTile(
              leading: Text(
                match.secondary!.icon,
                style: const TextStyle(fontSize: 24),
              ),
              title: Text('Secondary affinity: ${match.secondary!.name}'),
              subtitle: Text(
                '${match.secondaryScore}% · ${match.secondary!.title}',
              ),
            ),
          ),
        if (recommendedMovies.isNotEmpty) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Curated for your scientific mind',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final movie in recommendedMovies)
            ListTile(
              leading: Text(movie.poster, style: const TextStyle(fontSize: 24)),
              title: Text(movie.title),
              subtitle: Text('${movie.year} · ${movie.genre}'),
              onTap: () => _showMovieDetails(context, movie),
            ),
        ],
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _startScientistQuiz,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Retake discovery quiz'),
          ),
        ),
      ],
    );
  }

  void _showMovieDetails(BuildContext context, Movie movie) {
    DetailSheet.show(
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
            (_) => _showMovieDetails(context, related),
          );
        },
      ),
    );
  }

  Widget _setupCard() => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.bolt_rounded, color: AppTheme.purple, size: 32),
          const SizedBox(height: 8),
          Text(
            'Build a quick round',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 5),
          Text(
            _mode == 'Movie Trivia'
                ? 'Test your movie-science knowledge. Each question has a 20-second timer and an explanation.'
                : 'Build a quick science round with a 20-second timer and clear explanations.',
            style: const TextStyle(color: Colors.white60, height: 1.4),
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<String>(
            initialValue: _category,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Quiz topic'),
            items: _allCategories
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (value) =>
                setState(() => _category = value ?? 'Quick Mix'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _difficulty,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Difficulty'),
            items: _difficulties
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (value) {
              final difficulty = value ?? 'All levels';
              AppServices.preferences.setQuizDifficulty(difficulty).catchError((
                error,
              ) {
                if (mounted) {
                  setState(
                    () => _difficulty = AppServices.preferences.quizDifficulty,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Could not save quiz preference: $error'),
                    ),
                  );
                }
              });
              if (mounted) setState(() => _difficulty = difficulty);
            },
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.raisedSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _matchingQuestions.isEmpty
                  ? 'No questions for this topic and difficulty yet.'
                  : '${_matchingQuestions.length} questions match · this round uses up to 5.',
              style: TextStyle(
                color: _matchingQuestions.isEmpty
                    ? Colors.orangeAccent
                    : Colors.white70,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _matchingQuestions.isEmpty ? null : _startQuiz,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start quiz'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _questionCard() {
    final question = _questions[_questionIndex];
    final progress = (_questionIndex + 1) / _questions.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_category == 'Quick Mix' ? question.category : _category} · ${question.difficulty}',
                    style: const TextStyle(
                      color: AppTheme.cyan,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _secondsRemaining <= 5
                        ? Colors.red.withValues(alpha: 0.18)
                        : AppTheme.raisedSurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$_secondsRemaining s',
                    style: TextStyle(
                      color: _secondsRemaining <= 5
                          ? Colors.redAccent
                          : Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: progress, minHeight: 5),
            ),
            const SizedBox(height: 9),
            Text(
              'Question ${_questionIndex + 1} of ${_questions.length}',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 17),
            Text(
              question.prompt,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(height: 1.3),
            ),
            const SizedBox(height: 15),
            for (var index = 0; index < question.options.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _AnswerButton(
                  label: question.options[index],
                  selected: _selectedAnswer == index,
                  correct: question.answerIndex == index,
                  reveal: _selectedAnswer != null || _timedOut,
                  enabled: _selectedAnswer == null && !_timedOut,
                  onPressed: () => _answer(index),
                ),
              ),
            if (_selectedAnswer != null || _timedOut) ...[
              const SizedBox(height: 7),
              Text(
                _timedOut
                    ? 'Time is up.'
                    : _selectedAnswer == question.answerIndex
                    ? 'That’s right!'
                    : 'Not quite.',
                style: TextStyle(
                  color: !_timedOut && _selectedAnswer == question.answerIndex
                      ? AppTheme.cyan
                      : Colors.orangeAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                question.explanation,
                style: const TextStyle(color: Colors.white70, height: 1.45),
              ),
              if (question.movieConnection.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Movie connection: ${question.movieConnection}',
                  style: const TextStyle(
                    color: AppTheme.cyan,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _nextQuestion,
                  child: Text(
                    _questionIndex == _questions.length - 1
                        ? 'See results'
                        : 'Next question',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _resultCard() => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Icon(
            _score >= (_questions.length / 2)
                ? Icons.emoji_events_rounded
                : Icons.auto_awesome,
            color: AppTheme.cyan,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            'Round complete',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            '$_score / ${_questions.length}',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: AppTheme.cyan),
          ),
          const SizedBox(height: 4),
          Text(
            '${(_score * 100 / _questions.length).round()}% correct · ${_category == 'Quick Mix' ? 'Quick Mix' : _category}',
            style: const TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isSaving ? null : _startQuiz,
              icon: const Icon(Icons.replay_rounded),
              label: Text(_isSaving ? 'Saving result…' : 'Play another round'),
            ),
          ),
          TextButton(
            onPressed: () => setState(() {
              _isComplete = false;
              _isRunning = false;
            }),
            child: const Text('Change quiz settings'),
          ),
        ],
      ),
    ),
  );

  Widget _quizInfoCard() => const Card(
    child: Padding(
      padding: EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.offline_pin_outlined, color: AppTheme.cyan, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Website questions are cached on this device after loading. Scores stay local and may sync through your separately configured account service.',
              style: TextStyle(
                color: Colors.white60,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _startQuiz() {
    final questions = _matchingQuestions.toList()..shuffle();

    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No ${_difficulty == 'All levels' ? '' : '$_difficulty '}${_category == 'Quick Mix' ? '' : '$_category '}questions are available yet.',
          ),
        ),
      );
      return;
    }

    _timer?.cancel();
    setState(() {
      _questions = questions.take(5).toList();
      _questionIndex = 0;
      _score = 0;
      _selectedAnswer = null;
      _isComplete = false;
      _isRunning = true;
      _secondsRemaining = 20;
      _timedOut = false;
    });
    _startTimer();
  }

  void _startScientistQuiz() {
    if (widget.catalog.scientistQuestions.isEmpty ||
        widget.catalog.scientistArchetypes.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Scientist quiz data is unavailable. Try again when online.',
          ),
        ),
      );
      return;
    }
    _timer?.cancel();
    setState(() {
      _scientistAnswers = List<int?>.filled(
        widget.catalog.scientistQuestions.length,
        null,
      );
      _scientistIndex = 0;
      _scientistMatch = null;
      _isRunning = true;
      _isComplete = false;
    });
  }

  Future<void> _finishScientistQuiz() async {
    final rawTraits = {for (final trait in _traits) trait: 0.0};
    final maxTraits = {for (final trait in _traits) trait: 0.0};
    for (
      var questionIndex = 0;
      questionIndex < widget.catalog.scientistQuestions.length;
      questionIndex++
    ) {
      final question = widget.catalog.scientistQuestions[questionIndex];
      final answerIndex = _scientistAnswers[questionIndex];
      for (final trait in _traits) {
        final maxWeight = question.options
            .map((option) => option.weights[trait] ?? 0)
            .fold<double>(0, (a, b) => a > b ? a : b);
        maxTraits[trait] = maxTraits[trait]! + maxWeight;
      }
      if (answerIndex != null && answerIndex < question.options.length) {
        final weights = question.options[answerIndex].weights;
        for (final trait in _traits) {
          rawTraits[trait] = rawTraits[trait]! + (weights[trait] ?? 0);
        }
      }
    }

    final vector = <String, double>{};
    final percentages = <String, int>{};
    for (final trait in _traits) {
      final max = maxTraits[trait]!;
      final ratio = rawTraits[trait]! / (max == 0 ? 1 : max);
      vector[trait] = ratio.clamp(0.1, 1.0);
      percentages[trait] = (ratio * 100).round().clamp(15, 98);
    }

    final ranked = widget.catalog.scientistArchetypes.map((scientist) {
      var dot = 0.0;
      var userNorm = 0.0;
      var scientistNorm = 0.0;
      var distanceSquared = 0.0;
      for (final trait in _traits) {
        final userValue = vector[trait]!;
        final scientistValue = scientist.vector[trait] ?? 0.5;
        dot += userValue * scientistValue;
        userNorm += userValue * userValue;
        scientistNorm += scientistValue * scientistValue;
        final delta = userValue - scientistValue;
        distanceSquared += delta * delta;
      }
      final cosine = dot / (math.sqrt(userNorm) * math.sqrt(scientistNorm));
      final proximity =
          1 - math.sqrt(distanceSquared) / math.sqrt(_traits.length);
      final score = (75 + ((cosine * 0.65 + proximity * 0.35) * 23))
          .round()
          .clamp(76, 98);
      return (scientist: scientist, score: score);
    }).toList()..sort((a, b) => b.score.compareTo(a.score));

    final result = _ScientistMatch(
      primary: ranked.first.scientist,
      primaryScore: ranked.first.score,
      secondary: ranked[1].scientist,
      secondaryScore: ranked[1].score,
      traitPercentages: percentages,
    );
    setState(() {
      _scientistMatch = result;
      _isRunning = false;
      _isComplete = true;
      _isSaving = true;
    });
    try {
      final localId = await AppServices.progress.saveQuizScore(
        category: 'Scientist Match',
        score: result.primaryScore,
        total: 100,
      );
      if (AppServices.auth.currentUser != null) {
        final cloudId = await AppServices.cloud.saveQuizAttempt(
          category: 'Scientist Match',
          score: result.primaryScore,
          total: 100,
        );
        await AppServices.progress.markQuizScoreSynced(localId, cloudId);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save scientist quiz result: $error'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _loadPreferredDifficulty() async {
    try {
      await AppServices.preferences.load();
      final difficulty = AppServices.preferences.quizDifficulty;
      if (mounted && _difficulties.contains(difficulty)) {
        setState(() => _difficulty = difficulty);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load quiz preference: $error')),
        );
      }
    }
  }

  void _onPreferenceChanged() {
    final difficulty = AppServices.preferences.quizDifficulty;
    if (mounted &&
        _difficulties.contains(difficulty) &&
        _difficulty != difficulty) {
      setState(() => _difficulty = difficulty);
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _selectedAnswer != null || _timedOut) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() {
          _secondsRemaining = 0;
          _timedOut = true;
        });
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _answer(int index) {
    if (_selectedAnswer != null || _timedOut) return;
    _timer?.cancel();
    setState(() {
      _selectedAnswer = index;
      if (index == _questions[_questionIndex].answerIndex) _score++;
    });
  }

  Future<void> _nextQuestion() async {
    if (_questionIndex + 1 >= _questions.length) {
      _timer?.cancel();
      setState(() {
        _isRunning = false;
        _isComplete = true;
        _isSaving = true;
      });
      try {
        final localId = await AppServices.progress.saveQuizScore(
          category: _category,
          score: _score,
          total: _questions.length,
        );
        if (AppServices.auth.currentUser != null) {
          final cloudId = await AppServices.cloud.saveQuizAttempt(
            category: _category,
            score: _score,
            total: _questions.length,
          );
          await AppServices.progress.markQuizScoreSynced(localId, cloudId);
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save quiz result: $error')),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
      return;
    }

    setState(() {
      _questionIndex++;
      _selectedAnswer = null;
      _secondsRemaining = 20;
      _timedOut = false;
    });
    _startTimer();
  }
}

class _ScientistMatch {
  const _ScientistMatch({
    required this.primary,
    required this.primaryScore,
    required this.secondary,
    required this.secondaryScore,
    required this.traitPercentages,
  });

  final ScientistArchetype primary;
  final int primaryScore;
  final ScientistArchetype? secondary;
  final int secondaryScore;
  final Map<String, int> traitPercentages;
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.label,
    required this.selected,
    required this.correct,
    required this.reveal,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final bool correct;
  final bool reveal;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isCorrect = reveal && correct;
    final isWrong = reveal && selected && !correct;
    final color = isCorrect
        ? AppTheme.cyan
        : isWrong
        ? Colors.redAccent
        : Colors.white12;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          side: BorderSide(color: color),
          backgroundColor: (isCorrect || isWrong)
              ? color.withValues(alpha: 0.1)
              : Colors.transparent,
          foregroundColor: Colors.white,
        ),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            if (isCorrect)
              const Icon(Icons.check_circle, color: AppTheme.cyan, size: 18),
            if (isWrong)
              const Icon(Icons.cancel, color: Colors.redAccent, size: 18),
          ],
        ),
      ),
    );
  }
}
