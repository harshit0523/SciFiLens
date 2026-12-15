// Profile screen: manages account actions, preferences, saved items, and quiz history.
import 'dart:async'; // Dart asynchronous tools such as Future, Timer, and unawaited work.
import 'dart:convert'; // JSON and text encoding/decoding for saved data and API messages.

import '../../core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.
import 'package:image_picker/image_picker.dart'; // Opens the phone image picker for a profile photo.
import 'package:shared_preferences/shared_preferences.dart'; // Small local settings and cached values stored on the device.

import '../../core/theme/app_theme.dart'; // Shared colors and styles so screens match the app theme.
import '../../services/app_services.dart'; // Shared app services such as account, content, and preferences.
import '../../services/content_repository.dart'; // Loads live and cached content and converts it to app models.
import '../../widgets/empty_state.dart'; // Reusable widget for clear no-results and no-saved-items messages.

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({required this.catalog, super.key});

  final SciFiCatalog catalog;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _photoPathKey = 'scifilens.profile_photo_path';
  late Future<_ProfileData> _profileFuture;
  bool _busy = false;
  String? _photoData;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
    unawaited(_refreshAccountConfiguration());
    unawaited(_loadProfilePhoto());
  }

  Future<void> _loadProfilePhoto() async {
    final preferences = await SharedPreferences.getInstance();
    final photo = preferences.getString(_photoPathKey);
    if (photo != null && mounted) {
      setState(() => _photoData = photo);
    }
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 640,
        maxHeight: 640,
        imageQuality: 86,
      );
      if (picked == null) return;
      final photoData = base64Encode(await picked.readAsBytes());
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_photoPathKey, photoData);
      if (mounted) setState(() => _photoData = photoData);
    } catch (error) {
      if (mounted) _showMessage('Could not add profile photo: $error');
    }
  }

  Future<void> _refreshAccountConfiguration() async {
    try {
      await AppServices.auth.loadSavedConfiguration();
      if (mounted) setState(() {});
    } on Exception {
      // Keep guest browsing available if local settings cannot be read.
    }
  }

  Future<_ProfileData> _loadProfile() async {
    final values = await Future.wait<Object>([
      AppServices.progress.savedMovies(),
      AppServices.progress.likedConcepts(),
      AppServices.progress.quizHistory(),
    ]);
    return _ProfileData(
      savedMovieIds: values[0] as Set<String>,
      likedConceptIds: values[1] as Set<String>,
      quizHistory: values[2] as List<Map<String, dynamic>>,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your profile')),
    body: FutureBuilder<_ProfileData>(
      future: _profileFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Could not load your local profile: ${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _profileFuture = _loadProfile()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final profile = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
          children: [
            _accountCard(),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'SAVED FILMS',
                    value: '${profile.savedMovieIds.length}',
                    icon: Icons.bookmark_border,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'LIKED IDEAS',
                    value: '${profile.likedConceptIds.length}',
                    icon: Icons.favorite_border,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'QUIZZES',
                    value: '${profile.quizHistory.length}',
                    icon: Icons.quiz_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const _QuizPreferenceCard(),
            const SizedBox(height: 12),
            const _AppearanceCard(),
            const SizedBox(height: 20),
            Text('Saved movies', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            if (profile.savedMovieIds.isEmpty)
              const _InlineEmpty(
                message:
                    'Save a movie from the Movies library to find it here.',
              )
            else
              for (final movie in widget.catalog.movies.where(
                (item) => item.isSaved(profile.savedMovieIds),
              ))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.local_movies_outlined,
                    color: AppTheme.cyan,
                  ),
                  title: Text(movie.title),
                  subtitle: Text('${movie.year} · ${movie.genre}'),
                ),
            const SizedBox(height: 16),
            Text(
              'Liked science concepts',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (profile.likedConceptIds.isEmpty)
              const _InlineEmpty(
                message: 'Like a science concept to save it to your profile.',
              )
            else
              for (final concept in widget.catalog.concepts.where(
                (item) => item.isLiked(profile.likedConceptIds),
              ))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.favorite, color: Colors.pinkAccent),
                  title: Text(concept.title),
                  subtitle: Text(concept.category),
                ),
            const SizedBox(height: 16),
            Text('Quiz history', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            if (profile.quizHistory.isEmpty)
              const _InlineEmpty(
                message: 'Complete a quiz to build your learning history.',
              )
            else
              for (final result in profile.quizHistory.take(10))
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.auto_awesome,
                      color: AppTheme.purple,
                    ),
                    title: Text(result['category'] as String? ?? 'Quiz'),
                    subtitle: Text(
                      _formatDate(result['completedAt'] as String?),
                    ),
                    trailing: Text(
                      '${result['score']}/${result['total']}',
                      style: const TextStyle(
                        color: AppTheme.cyan,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.info_outline_rounded,
                  color: AppTheme.cyan,
                ),
                title: const Text('About SciFiLens'),
                subtitle: const Text(
                  'Our mission, scientific approach, and learning features',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _showAbout,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Offline data stays on this device. A signed-in session uses your separately configured SciFiLens backend.',
              style: TextStyle(
                color: AppTheme.mutedText(context),
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget _accountCard() {
    final user = AppServices.auth.currentUser;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          children: [
            InkWell(
              customBorder: const CircleBorder(),
              onTap: _pickProfilePhoto,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 27,
                    foregroundImage: _photoData == null
                        ? null
                        : MemoryImage(base64Decode(_photoData!)),
                    backgroundColor: AppTheme.cyan.withValues(alpha: 0.16),
                    child: Icon(
                      user == null ? Icons.person_outline : Icons.person,
                      color: AppTheme.cyan,
                    ),
                  ),
                  const Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 10,
                      backgroundColor: AppTheme.cyan,
                      child: Icon(Icons.edit, size: 11, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.displayName ?? 'Guest explorer',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    user?.email ??
                        (AppServices.auth.isConfigured
                            ? 'Sign in to sync your account'
                            : 'Guest mode · sign in is available when accounts are connected'),
                    style: TextStyle(
                      color: AppTheme.mutedText(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (user == null)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: _busy ? null : _showAuthDialog,
                    child: Text(_busy ? 'Please wait' : 'Sign in'),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => _showAuthDialog(register: true),
                    child: const Text('Create account'),
                  ),
                  if (!AppServices.auth.isConfigured)
                    IconButton(
                      tooltip: 'Connect account service',
                      onPressed: _busy ? null : _configureAccountServer,
                      icon: const Icon(Icons.settings_outlined),
                    ),
                ],
              )
            else ...[
              IconButton(
                tooltip: 'Edit display name',
                onPressed: _busy ? null : _editDisplayName,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Sign out',
                onPressed: () async {
                  await AppServices.auth.logout();
                  if (mounted) setState(() {});
                },
                icon: const Icon(Icons.logout),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showAbout() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('About SciFiLens'),
      content: const SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Bridging the gap between cinema, theoretical physics, and scientific curiosity.',
            ),
            SizedBox(height: 14),
            Text(
              'SciFiLens explores the science behind science-fiction movies, hypothetical scenarios, and core scientific ideas.',
            ),
            SizedBox(height: 10),
            Text(
              'Explore multi-depth explanations, movie claim-versus-reality analysis, interactive learning models, and science accuracy classifications. We celebrate imagination while distinguishing established science from theory and speculation.',
            ),
            SizedBox(height: 10),
            Text(
              'Website catalog content is loaded from the public SciFiLens content files and cached on this device. Account data remains on the app’s separately configured service.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );

  Future<void> _showAuthDialog({bool register = false}) async {
    await AppServices.auth.loadSavedConfiguration();
    if (!mounted) return;
    final result = await showDialog<_AuthFormResult>(
      context: context,
      builder: (context) => _AuthDialog(
        initialRegister: register,
        accountServiceConfigured: AppServices.auth.isConfigured,
        googleClientConfigured: AppServices.auth.isGoogleConfigured,
      ),
    );
    if (result == null) return;

    setState(() => _busy = true);
    try {
      if (result.isGoogle) {
        await AppServices.auth.loginWithGoogle();
      } else if (result.isRegister) {
        await AppServices.auth.register(
          name: result.name,
          email: result.email,
          password: result.password,
        );
      } else {
        await AppServices.auth.login(
          email: result.email,
          password: result.password,
        );
      }
      if (mounted) {
        setState(() {
          _profileFuture = _loadProfile();
        });
      }
      try {
        await AppServices.cloud.syncProgress(AppServices.progress);
        if (mounted) {
          setState(() => _profileFuture = _loadProfile());
          _showMessage('Signed in and synced your learning progress.');
        }
      } catch (error) {
        if (mounted) {
          setState(() => _profileFuture = _loadProfile());
          _showMessage('Signed in, but progress sync failed: $error');
        }
      }
    } catch (error) {
      if (mounted) {
        setState(() => _profileFuture = _loadProfile());
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Could not sign in'),
            content: Text(error.toString()),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _configureAccountServer() async {
    final controller = TextEditingController(
      text: AppServices.auth.isConfigured
          ? AppServices.auth.configuredBaseUrl
          : '',
    );
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Connect your account service'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sign-in needs the URL of your deployed SciFiLens account API. This is separate from the SciFiLens website.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: TextInputType.url,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: 'Account API URL',
                  hintText: 'https://your-api.example',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Connect'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.isEmpty) return false;
    try {
      await AppServices.auth.configureBaseUrl(value);
      if (mounted) {
        setState(() {});
        _showMessage('Account server saved. You can sign in now.');
      }
      return true;
    } catch (error) {
      if (mounted) _showMessage('Could not save account server: $error');
      return false;
    }
  }

  Future<void> _editDisplayName() async {
    final current = AppServices.auth.currentUser;
    if (current == null) return;
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            _EditDisplayNameScreen(initialName: current.displayName),
      ),
    );
    if (updated == true && mounted) {
      setState(() {});
      _showMessage('Display name updated.');
    }
  }

  void _showMessage(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  static String _formatDate(String? value) {
    if (value == null) return 'Saved on this device';
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return 'Saved on this device';
    final date = parsed.toLocal();
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _EditDisplayNameScreen extends StatefulWidget {
  const _EditDisplayNameScreen({required this.initialName});

  final String initialName;

  @override
  State<_EditDisplayNameScreen> createState() => _EditDisplayNameScreenState();
}

class _EditDisplayNameScreenState extends State<_EditDisplayNameScreen> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter a name before saving.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await AppServices.auth.updateDisplayName(name);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not update your name. $error';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit display name')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Choose the name shown on your SciFiLens profile.'),
        const SizedBox(height: 18),
        TextField(
          controller: _controller,
          autofocus: true,
          maxLength: 60,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _saving ? null : _save(),
          decoration: InputDecoration(
            labelText: 'Display name',
            errorText: _error,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check_rounded),
          label: Text(_saving ? 'Saving…' : 'Save name'),
        ),
      ],
    ),
  );
}

class _ProfileData {
  const _ProfileData({
    required this.savedMovieIds,
    required this.likedConceptIds,
    required this.quizHistory,
  });

  final Set<String> savedMovieIds;
  final Set<String> likedConceptIds;
  final List<Map<String, dynamic>> quizHistory;
}

class _QuizPreferenceCard extends StatelessWidget {
  const _QuizPreferenceCard();

  static const _options = ['All levels', 'Easy', 'Medium', 'Hard'];

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your preferences',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          AnimatedBuilder(
            animation: AppServices.preferences,
            builder: (context, _) => DropdownButtonFormField<String>(
              initialValue:
                  _options.contains(AppServices.preferences.quizDifficulty)
                  ? AppServices.preferences.quizDifficulty
                  : 'All levels',
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Default quiz difficulty',
              ),
              items: _options
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: (value) async {
                if (value == null) return;
                try {
                  await AppServices.preferences.setQuizDifficulty(value);
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Could not save preference: $error'),
                      ),
                    );
                  }
                }
              },
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'This setting is stored locally and preselected in quizzes.',
            style: TextStyle(color: AppTheme.mutedText(context), fontSize: 11),
          ),
        ],
      ),
    ),
  );
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard();

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppServices.theme,
    builder: (context, _) => Card(
      child: SwitchListTile.adaptive(
        secondary: Icon(
          AppServices.theme.isDark
              ? Icons.dark_mode_outlined
              : Icons.light_mode_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: const Text('Dark mode'),
        subtitle: Text(AppServices.theme.isDark ? 'On' : 'Off · light theme'),
        value: AppServices.theme.isDark,
        onChanged: (value) async {
          try {
            await AppServices.theme.setDark(value);
          } catch (error) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Could not save appearance: $error')),
              );
            }
          }
        },
      ),
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.cyan),
          const SizedBox(height: 9),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.mutedText(context),
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    ),
  );
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => EmptyState(
    title: 'Nothing here yet',
    message: message,
    icon: Icons.inbox_outlined,
  );
}

class _AuthFormResult {
  const _AuthFormResult({
    this.isGoogle = false,
    required this.isRegister,
    required this.email,
    required this.password,
    this.name = '',
  });

  final bool isRegister;
  final bool isGoogle;
  final String email;
  final String password;
  final String name;
}

class _AuthDialog extends StatefulWidget {
  const _AuthDialog({
    required this.initialRegister,
    required this.accountServiceConfigured,
    required this.googleClientConfigured,
  });

  final bool initialRegister;
  final bool accountServiceConfigured;
  final bool googleClientConfigured;

  @override
  State<_AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<_AuthDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late bool _register = widget.initialRegister;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(_register ? 'Create your account' : 'Welcome back'),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!widget.accountServiceConfigured) ...[
              const Text(
                'Your account server is not connected yet. Add its URL using the settings button on your profile before signing in.',
                style: TextStyle(color: Colors.orangeAccent, fontSize: 12),
              ),
              const SizedBox(height: 12),
            ],
            if (_register) ...[
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Username / display name',
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a display name'
                    : null,
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null ||
                    !RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(value.trim())) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Password',
                helperText: _register ? 'Use at least 8 characters.' : null,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                ),
              ),
              validator: (value) {
                final minimum = _register ? 8 : 1;
                if (value == null || value.length < minimum) {
                  return _register
                      ? 'Use at least 8 characters'
                      : 'Enter your password';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => setState(() => _register = !_register),
              child: Text(
                _register
                    ? 'Already have an account? Sign in'
                    : 'New here? Create an account',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'OR',
                    style: TextStyle(color: AppTheme.mutedText(context)),
                  ),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                if (!widget.accountServiceConfigured ||
                    !widget.googleClientConfigured) {
                  showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Google sign-in needs setup'),
                      content: Text(
                        !widget.accountServiceConfigured
                            ? 'Connect the SciFiLens account API in Profile settings first.'
                            : 'This app build is missing the Google Web OAuth client ID. Add GOOGLE_SERVER_CLIENT_ID to the Flutter build command, then rebuild and install the APK.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                  return;
                }
                Navigator.pop(
                  context,
                  const _AuthFormResult(
                    isGoogle: true,
                    isRegister: false,
                    email: '',
                    password: '',
                  ),
                );
              },
              icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
              label: const Text('Continue with Google'),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(
            context,
            _AuthFormResult(
              isGoogle: false,
              isRegister: _register,
              name: _name.text.trim(),
              email: _email.text.trim(),
              password: _password.text,
            ),
          );
        },
        child: Text(_register ? 'Register' : 'Sign in'),
      ),
    ],
  );
}
