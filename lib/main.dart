import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/movie_detail_page.dart';
import 'presentation/pages/search_page.dart';
import 'presentation/pages/saved_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const ProviderScope(child: MyApp()));
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movies',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      onGenerateRoute: (settings) {
        final name = settings.name ?? '';
        Uri? uri;
        try {
          uri = Uri.parse(name);
        } catch (_) {
          uri = null;
        }

        if (uri != null && uri.scheme == 'myapp' && uri.pathSegments.isNotEmpty && uri.pathSegments[0] == 'movie') {
          final id = int.tryParse(uri.pathSegments[1]);
          if (id != null) return MaterialPageRoute(builder: (_) => MovieDetailPage(id: id));
        }

        if (name.startsWith('/movie/')) {
          final id = int.tryParse(name.replaceFirst('/movie/', ''));
          if (id != null) return MaterialPageRoute(builder: (_) => MovieDetailPage(id: id));
        }

        switch (name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const HomePage());
          case '/search':
            return MaterialPageRoute(builder: (_) => const SearchPage());
          case '/saved':
            return MaterialPageRoute(builder: (_) => const SavedPage());
          default:
            return MaterialPageRoute(builder: (_) => const HomePage());
        }
      },
      initialRoute: '/',
    );
  }
}
