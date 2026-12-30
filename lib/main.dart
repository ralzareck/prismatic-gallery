import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/local/app_database.dart';
import 'data/local/catalog_seeder.dart';
import 'ui/catalog/catalog_screen.dart';
import 'ui/catalog/catalog_viewmodel.dart';
import 'ui/paint/paints_screen.dart';
import 'ui/paint/paints_viewmodel.dart';
import 'ui/theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await AppDatabase.instance.database;
  try {
    await CatalogSeeder(db).syncIfNeeded();
  } catch (error) {
    debugPrint('Catalog sync failed: $error');
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CatalogViewModel(db)),
        ChangeNotifierProvider(create: (_) => PaintsViewModel(db)),
      ],
      child: const PrismaticGalleryApp(),
    ),
  );
}

class PrismaticGalleryApp extends StatelessWidget {
  const PrismaticGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Prismatic Gallery',
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const MainScaffold(),
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _index = 0;

  void _onDestinationSelected(int index) {
    setState(() => _index = index);
    if (index == 0) {
      context.read<CatalogViewModel>().loadItems();
    } else {
      context.read<PaintsViewModel>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [CatalogScreen(), PaintsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _onDestinationSelected,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.list), label: 'Catalog'),
          NavigationDestination(icon: Icon(Icons.palette), label: 'My Paints'),
        ],
      ),
    );
  }
}
