import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'views/tela_home.dart';
import 'views/tela_filmes.dart';
import 'views/tela_detalhes.dart';
import 'views/tela_sobre.dart';
import 'views/tela_favoritos.dart';
import 'views/tela_login.dart';

void main() {
  runApp(const CineApp());
}

class CineApp extends StatelessWidget {
  const CineApp({super.key});

  Future<bool> verificarLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('logado') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CineApp',

      theme: ThemeData(
        primaryColor: Colors.red,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),

      routes: {
        '/login': (context) => const TelaLogin(),
        '/filmes': (context) => const TelaFilmes(),
        '/home': (context) => const TelaHome(),
        '/sobre': (context) => const TelaSobre(),
        '/favoritos': (context) => const TelaFavoritos(),
      },

      onGenerateRoute: (settings) {
        if (settings.name == '/detalhes') {
          final filme = settings.arguments as Map;

          return MaterialPageRoute(
            builder: (context) => const TelaDetalhes(),
            settings: RouteSettings(arguments: filme),
          );
        }
        return null;
      },

      home: FutureBuilder(
        future: verificarLogin(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          bool logado = snapshot.data as bool;

          return logado ? const TelaHome() : const TelaLogin();
        },
      ),
    );
  }
}
