import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'data/models/post_model.dart';
import 'data/datasources/posts_remote_data_source.dart';
import 'data/datasources/posts_local_data_source.dart';
import 'data/repositories/posts_repository.dart';
import 'core/services/network_service.dart';
import 'logic/post_list/post_list_bloc.dart';
import 'presentation/screens/post_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  Hive.registerAdapter(PostModelAdapter());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Create repository instance
    final repository = PostsRepositoryImpl(
      remoteDataSource: PostsRemoteDataSourceImpl(
        networkService: NetworkService(),
      ),
      localDataSource: PostsLocalDataSourceImpl(),
    );

    return MaterialApp(
      title: 'Knovator Flutter Task',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 2,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: BlocProvider(
        create: (context) => PostListBloc(repository: repository),
        child: const PostListScreen(),
      ),
    );
  }
}
