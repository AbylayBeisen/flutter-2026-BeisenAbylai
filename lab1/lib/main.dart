import 'package:flutter/material.dart';
import 'models/event.dart';
import 'models/profile.dart';
import 'route.dart';
import 'tabs/list_tab.dart';
import 'tabs/favourites_tab.dart';
import 'tabs/profile_tab.dart';
import 'screens/detail_screen.dart';
import 'screens/form_screen.dart';

void main() => runApp(const CampusApp());

class CampusApp extends StatefulWidget {
  const CampusApp({super.key});

  @override
  State<CampusApp> createState() => _CampusAppState();
}

class _CampusAppState extends State<CampusApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _changeTheme(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Events',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal), useMaterial3: true),
      darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark), useMaterial3: true),
      themeMode: _themeMode,
      initialRoute: Routes.shell,
      routes: {
        Routes.shell: (_) => ShellScreen(
          themeMode: _themeMode,
          onThemeModeChanged: _changeTheme,
        ),
      },
      onGenerateRoute: (settings) {
        if (settings.name == Routes.detail) {
          final args = settings.arguments as DetailArgs;
          return MaterialPageRoute(builder: (_) => DetailScreen(args: args));
        }
        if (settings.name == Routes.form) {
          final args = settings.arguments as FormArgs?;
          return MaterialPageRoute(builder: (_) => FormScreen(event: args?.event));
        }
        return null;
      },
      onUnknownRoute: (_) => MaterialPageRoute(
        builder: (_) => const Scaffold(body: Center(child: Text('Not found'))),
      ),
    );
  }
}

class ShellScreen extends StatefulWidget {
  const ShellScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _currentIndex = 0;
  Profile _profile = const Profile(name: 'Aida Akhmetova', group: 'IT-2302');
  final List<Event> _events = List.from(seedEvents);

  void _openDetail(Event event) {
    Navigator.of(context).pushNamed(
      Routes.detail,
      arguments: DetailArgs(
        event: event,
        userName: _profile.name,
        onEdit: () async {
          Navigator.of(context).pop();
          final updated = await Navigator.of(context).pushNamed<Event>(
            Routes.form,
            arguments: FormArgs(event: event),
          );
          if (updated != null && mounted) {
            setState(() {
              final index = _events.indexOf(event);
              if (index != -1) _events[index] = updated;
            });
          }
        },
        onDelete: () {
          Navigator.of(context).pop();
          setState(() => _events.remove(event));
        },
        onToggleJoin: () {
          setState(() {
            final index = _events.indexOf(event);
            if (index != -1) {
              final attendees = List<String>.from(event.attendees);
              if (attendees.contains(_profile.name)) {
                attendees.remove(_profile.name);
              } else {
                attendees.add(_profile.name);
              }
              _events[index] = event.copyWith(attendees: attendees);
            }
          });
        },
        onSwitchToProfile: () {
          Navigator.of(context).pop();
          setState(() => _currentIndex = 2);
        },
      ),
    );
  }

  Future<void> _openForm() async {
    final newEvent = await Navigator.of(context).pushNamed<Event>(
      Routes.form,
      arguments: const FormArgs(),
    );
    if (newEvent != null && mounted) {
      setState(() => _events.insert(0, newEvent));
    }
  }

  void _toggleFavourite(Event event) {
    setState(() {
      final index = _events.indexOf(event);
      if (index != -1) {
        _events[index] = event.copyWith(favourite: !event.favourite);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      ListTab(
        events: _events,
        onEventTap: _openDetail,
        onFavouriteToggle: _toggleFavourite,
        onAddPressed: _openForm,
      ),
      FavouritesTab(
        events: _events,
        onEventTap: _openDetail,
        onFavouriteToggle: _toggleFavourite,
      ),
      ProfileTab(
        profile: _profile,
        events: _events,
        onProfileChanged: (p) => setState(() => _profile = p),
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Campus Events')),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.teal),
              child: Text('Campus App', style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('About'),
              onTap: () {
                Navigator.of(context).pop();
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('About Campus App'),
                    content: const Text('Lab 1 Mobile Development Practice app.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
                    ],
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Reset Data'),
              onTap: () async {
                Navigator.of(context).pop();
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Reset all data?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Reset')),
                    ],
                  ),
                );
                if (confirm == true && mounted) {
                  setState(() {
                    _events.clear();
                    _events.addAll(seedEvents);
                    _profile = const Profile.empty();
                  });
                }
              },
            ),
          ],
        ),
      ),
      body: tabs[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.event), label: 'Events'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'Favourites'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}