import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'services/api_service.dart';
import 'services/db_service.dart';
import 'viewmodels/movie_viewmodel.dart';
import 'screens/search_screen.dart';
import 'screens/movie_detail_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dbService = DBService();
  final apiService = ApiService();
  runApp(MyApp(apiService: apiService, dbService: dbService));
}

class MyApp extends StatelessWidget {
  final ApiService apiService;
  final DBService dbService;
  const MyApp({required this.apiService, required this.dbService, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MovieViewModel(apiService, dbService)),
        Provider.value(value: apiService),
        Provider.value(value: dbService),
      ],
      child: MaterialApp(
        title: 'Movies DB',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(primarySwatch: Colors.indigo),
        initialRoute: '/',
        onGenerateRoute: (settings) {
          final uri = Uri.parse(settings.name ?? '');
          if (uri.pathSegments.isNotEmpty && uri.pathSegments.first == 'movie') {
            final id = int.tryParse(uri.pathSegments.length > 1 ? uri.pathSegments[1] : '');
            if (id != null) return MaterialPageRoute(builder: (_) => MovieDetailScreen(movieId: id));
          }
          switch (settings.name) {
            case '/search':
              return MaterialPageRoute(builder: (_) => const SearchScreen());
            case '/':
            default:
              return MaterialPageRoute(builder: (_) => const HomeScreen());
          }
        },
      ),
    );
  }
}
