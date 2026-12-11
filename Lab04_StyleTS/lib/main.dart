import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'database.dart';
import 'models.dart';
import 'theme.dart';
import 'theme_prefs.dart';
import 'camera_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  db = await AppDatabase.open();
  runApp(const StyleTS());
}

class StyleTS extends StatefulWidget {
  const StyleTS({super.key});
  @override
  State<StyleTS> createState() => _StyleTSState();
}

class _StyleTSState extends State<StyleTS> {
  User? user;
  bool light = false;
  bool changingStyle = false;
  @override
  void initState() {
    super.initState();
    ThemePrefs.loadThemeMode().then((v) {
      if (mounted) setState(() => light = v);
    });
  }

  void onLogin(User value) => setState(() {
    user = value;
    changingStyle = false;
  });
  Future<void> onStyle(String id) async {
    await db.setAesthetic(user!.id, id);
    setState(() {
      user = User(user!.id, user!.email, id);
      changingStyle = false;
    });
  }

  void onTheme() {
    setState(() => light = !light);
    ThemePrefs.saveThemeMode(light);
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(aestheticById(user?.aesthetic)?.color ?? 0xFFB8A1E3);
    final screen = user == null
        ? AuthScreen(onLogin: onLogin)
        : user!.aesthetic == null || changingStyle
        ? AestheticScreen(
            user: user!,
            onSave: onStyle,
            onBack: user!.aesthetic == null
                ? null
                : () => setState(() => changingStyle = false),
            onLogout: () => setState(() => user = null),
          )
        : WardrobeScreen(
            user: user!,
            onTheme: onTheme,
            onStyle: () => setState(() => changingStyle = true),
            onLogout: () => setState(() => user = null),
          );
    final mode = light ? Brightness.light : Brightness.dark;
    return MaterialApp(
      title: 'StyleTS',
      debugShowCheckedModeBanner: false,
      theme: appTheme(accent, brightness: mode).copyWith(
        brightness: mode,
        colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: mode),
        scaffoldBackgroundColor: light
            ? const Color(0xFFF6F2FA)
            : const Color(0xFF0B0B0E),
      ),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: screen,
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.onLogin});
  final ValueChanged<User> onLogin;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool signUp = false;
  String? error;
  Future<void> submit() async {
    setState(() => error = null);
    try {
      final u = signUp
          ? await db.register(email.text, password.text)
          : await db.login(email.text, password.text);
      if (mounted) widget.onLogin(u);
    } on AuthException catch (e) {
      setState(() => error = e.message);
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: GlowBackground(
      color: const Color(0xFFB8A1E3),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: GlassPanel(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Eyebrow('Your style, your story'),
                  const SizedBox(height: 12),
                  Text(
                    signUp ? 'Create account' : 'StyleTS',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password (6+ characters)',
                    ),
                  ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        error!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: submit,
                      child: Text(signUp ? 'Sign up' : 'Log in'),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: () => setState(() {
                        signUp = !signUp;
                        error = null;
                      }),
                      child: Text(
                        signUp
                            ? 'I already have an account'
                            : 'Create an account',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class AestheticScreen extends StatefulWidget {
  const AestheticScreen({
    super.key,
    required this.user,
    required this.onSave,
    required this.onLogout,
    this.onBack,
  });
  final User user;
  final ValueChanged<String> onSave;
  final VoidCallback onLogout;
  final VoidCallback? onBack;
  @override
  State<AestheticScreen> createState() => _AestheticScreenState();
}

class _AestheticScreenState extends State<AestheticScreen> {
  String? picked;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: GlowBackground(
      color: Color(aestheticById(picked)?.color ?? 0xFFB8A1E3),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: widget.onBack ?? widget.onLogout,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const Spacer(),
                  Text(widget.user.email),
                  IconButton(
                    onPressed: widget.onLogout,
                    icon: const Icon(Icons.logout),
                  ),
                ],
              ),
            ),
            const Eyebrow('Define your look'),
            Text(
              'Choose your aesthetic',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: aesthetics
                    .map(
                      (a) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () => setState(() => picked = a.id),
                          child: GlassPanel(
                            child: Row(
                              children: [
                                Icon(
                                  aestheticIcon(a.id),
                                  color: Color(a.color),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        a.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        a.vibe,
                                        style: TextStyle(
                                          color: secondaryTextColor(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (picked == a.id)
                                  Icon(
                                    Icons.check_circle,
                                    color: Color(a.color),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: picked == null ? null : () => widget.onSave(picked!),
                child: const Text('Save my aesthetic'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({
    super.key,
    required this.user,
    required this.onTheme,
    required this.onStyle,
    required this.onLogout,
  });
  final User user;
  final VoidCallback onTheme, onStyle, onLogout;
  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  List<Outfit> fits = [];
  bool loading = true;
  Aesthetic get style => aestheticById(widget.user.aesthetic)!;
  Future<void> reload() async {
    final data = await db.outfits(widget.user.id, category: style.id);
    if (mounted) {
      setState(() {
        fits = data;
        loading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> add() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddFitSheet(user: widget.user, category: style.id),
    );
    if (ok == true) reload();
  }

  Future<void> openFit(Outfit fit) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OutfitPage(
          fit: fit,
          onDelete: () async {
            await db.deleteOutfit(widget.user.id, fit.id);
            if (mounted) Navigator.pop(context, true);
          },
        ),
      ),
    );
    reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton.extended(
      onPressed: add,
      icon: const Icon(Icons.add),
      label: const Text('Add fit'),
    ),
    body: GlowBackground(
      color: Color(style.color),
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Eyebrow(widget.user.email),
                          Text(
                            'Your fits',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onTheme,
                      icon: const Icon(Icons.brightness_6),
                    ),
                    IconButton(
                      onPressed: widget.onStyle,
                      icon: const Icon(Icons.palette_outlined),
                    ),
                    IconButton(
                      onPressed: widget.onLogout,
                      icon: const Icon(Icons.logout),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassPanel(
                  child: Row(
                    children: [
                      Icon(aestheticIcon(style.id), color: Color(style.color)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(style.name),
                            Text(
                              style.vibe,
                              style: TextStyle(
                                color: secondaryTextColor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (loading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (fits.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.checkroom,
                        size: 70,
                        color: Color(style.color),
                      ),
                      Text('Your ${style.name} closet is empty'),
                      FilledButton(
                        onPressed: add,
                        child: const Text('Add your first fit'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: .72,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: fits.length,
                  itemBuilder: (context, i) => InkWell(
                    onTap: () => openFit(fits[i]),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.memory(fits[i].image, fit: BoxFit.cover),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              color: Colors.black54,
                              padding: const EdgeInsets.all(10),
                              child: Text(
                                fits[i].title,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class AddFitSheet extends StatefulWidget {
  const AddFitSheet({super.key, required this.user, required this.category});
  final User user;
  final String category;
  @override
  State<AddFitSheet> createState() => _AddFitSheetState();
}

class _AddFitSheetState extends State<AddFitSheet> {
  Uint8List? photo;
  final title = TextEditingController();
  final notes = TextEditingController();
  String? error;
  Future<void> takePhoto() async {
    final bytes = await CameraScreen.takePhoto(context);
    if (bytes != null) {
      setState(() {
        photo = bytes;
      });
    }
  }

  Future<void> save() async {
    if (photo == null) {
      setState(() => error = 'Take a photo of your outfit first.');
      return;
    }
    await db.addOutfit(
      userId: widget.user.id,
      category: widget.category,
      title: title.text,
      notes: notes.text,
      image: photo!,
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      18,
      18,
      18,
      18 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('New wardrobe entry'),
          Text('Add a fit', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 14),
          InkWell(
            onTap: takePhoto,
            child: Container(
              height: 210,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black12
                    : Colors.white10,
                borderRadius: BorderRadius.circular(20),
              ),
              child: photo == null
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt_outlined, size: 42),
                        Text('Tap to take a photo'),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.memory(photo!, fit: BoxFit.cover),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Outfit title'),
          ),
          TextField(
            controller: notes,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),
          if (error != null)
            Text(error!, style: const TextStyle(color: Colors.redAccent)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: save,
              child: const Text('Save outfit'),
            ),
          ),
        ],
      ),
    ),
  );
}

class OutfitPage extends StatelessWidget {
  const OutfitPage({super.key, required this.fit, required this.onDelete});
  final Outfit fit;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        Image.memory(fit.image, fit: BoxFit.cover),
        Align(
          alignment: Alignment.bottomLeft,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            color: Colors.black54,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fit.category.toUpperCase(),
                  style: const TextStyle(color: Colors.white70),
                ),
                Text(
                  fit.title,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: Colors.white),
                ),
                Text(fit.notes, style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ),
        SafeArea(
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
              const Spacer(),
              IconButton(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Delete this fit?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: const Text('Keep it'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (yes == true) onDelete();
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
