import 'package:flutter/material.dart';
import '../services/tmdb_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TelaFilmes extends StatefulWidget {
  const TelaFilmes({super.key});

  @override
  State<TelaFilmes> createState() => _TelaFilmesState();
}

class _TelaFilmesState extends State<TelaFilmes> {
  final TMDBService service = TMDBService();
  late Future<List<dynamic>> filmes;

  List<int> favoritos = [];

  @override
  void initState() {
    super.initState();
    filmes = service.getFilmesPopulares();
    carregarFavoritos();
  }

  Future<void> carregarFavoritos() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? favString = prefs.getStringList('favoritos');

    if (favString != null) {
      setState(() {
        favoritos = favString.map((e) => int.parse(e)).toList();
      });
    }
  }

  Future<void> salvarFavoritos() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList(
      'favoritos',
      favoritos.map((e) => e.toString()).toList(),
    );
  }

  void buscar(String texto) {
    setState(() {
      if (texto.isEmpty) {
        filmes = service.getFilmesPopulares();
      } else {
        filmes = service.buscarFilmes(texto);
      }
    });
  }

  void toggleFavorito(dynamic filme) {
    int id = filme["id"];

    setState(() {
      if (favoritos.contains(id)) {
        favoritos.remove(id);
      } else {
        favoritos.add(id);
      }
    });

    salvarFavoritos();
  }

  bool isFavorito(dynamic filme) {
    return favoritos.contains(filme["id"]);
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
      appBar: AppBar(
        title: const Text('Filmes 🎬'),
        backgroundColor: Colors.black,
      ),

      body: Column(
        children: [
          // 🔍 BUSCA
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              onChanged: buscar,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar filmes...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),

          // 🎬 LISTA
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: filmes,
              builder: (context, snapshot) {
                // 🔄 LOADING
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Colors.red),
                        SizedBox(height: 10),
                        Text(
                          "Carregando filmes...",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  );
                }

                // ❌ ERRO
                if (snapshot.hasError) {
                  return const Center(
                    child: Text(
                      "Erro ao carregar filmes 😢",
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                final lista = snapshot.data!;

                if (lista.isEmpty) {
                  return const Center(
                    child: Text(
                      "Nenhum filme encontrado",
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: lista.length,
                  itemBuilder: (context, index) {
                    final filme = lista[index];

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
                      trailing: IconButton(
                        icon: Icon(
                          isFavorito(filme)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.red,
                        ),
                        onPressed: () => toggleFavorito(filme),
                      ),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/detalhes',
                          arguments: filme,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
