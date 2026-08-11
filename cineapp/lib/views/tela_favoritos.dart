import 'package:flutter/material.dart';
import '../services/tmdb_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TelaFavoritos extends StatefulWidget {
  const TelaFavoritos({super.key});

  @override
  State<TelaFavoritos> createState() => _TelaFavoritosState();
}

class _TelaFavoritosState extends State<TelaFavoritos> {
  final TMDBService service = TMDBService();

  List<int> favoritos = [];
  List<dynamic> filmesFavoritos = [];

  bool carregando = true; // 🔥 CONTROLE DE LOADING

  @override
  void initState() {
    super.initState();
    carregarFavoritos();
  }

  Future<void> carregarFavoritos() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? favString = prefs.getStringList('favoritos');

    if (favString != null) {
      favoritos = favString.map((e) => int.parse(e)).toList();
      await buscarFilmesFavoritos();
    }

    setState(() {
      carregando = false; // 🔥 FINALIZA LOADING
    });
  }

  Future<void> buscarFilmesFavoritos() async {
    List<dynamic> lista = [];

    for (int id in favoritos) {
      final filme = await service.getDetalhesFilme(id);
      lista.add(filme);
    }

    filmesFavoritos = lista;
  }

  String getImagem(String? path) {
    if (path == null) {
      return 'https://via.placeholder.com/200x300?text=Sem+Imagem';
    }
    return 'https://image.tmdb.org/t/p/w200$path';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Meus Favoritos')),

      body: carregando
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.red),
                  SizedBox(height: 10),
                  Text(
                    "Carregando favoritos...",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            )
          : filmesFavoritos.isEmpty
          ? const Center(
              child: Text(
                'Nenhum filme favoritado ainda 😢',
                style: TextStyle(color: Colors.white),
              ),
            )
          : ListView.builder(
              itemCount: filmesFavoritos.length,
              itemBuilder: (context, index) {
                final filme = filmesFavoritos[index];

                return ListTile(
                  leading: Image.network(
                    getImagem(filme["poster_path"]),
                    width: 50,
                    fit: BoxFit.cover,
                  ),
                  title: Text(
                    filme["title"] ?? '',
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    "⭐ ${filme["vote_average"] ?? 'N/A'}",
                    style: const TextStyle(color: Colors.white70),
                  ),
                  onTap: () {
                    Navigator.pushNamed(context, '/detalhes', arguments: filme);
                  },
                );
              },
            ),
    );
  }
}
