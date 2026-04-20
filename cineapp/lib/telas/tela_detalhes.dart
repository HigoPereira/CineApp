import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TelaDetalhes extends StatefulWidget {
  const TelaDetalhes({super.key});

  @override
  State<TelaDetalhes> createState() => _TelaDetalhesState();
}

class _TelaDetalhesState extends State<TelaDetalhes> {
  List<int> favoritos = [];

  @override
  void initState() {
    super.initState();
    carregarFavoritos();
  }

  Future<void> carregarFavoritos() async {
    final prefs = await SharedPreferences.getInstance();
    final favString = prefs.getStringList('favoritos');

    if (favString != null) {
      setState(() {
        favoritos = favString.map((e) => int.parse(e)).toList();
      });
    }
  }

  Future<void> toggleFavorito(int id) async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      if (favoritos.contains(id)) {
        favoritos.remove(id);
      } else {
        favoritos.add(id);
      }
    });

    prefs.setStringList(
      'favoritos',
      favoritos.map((e) => e.toString()).toList(),
    );
  }

  bool isFavorito(int id) => favoritos.contains(id);

  String formatarData(String? data) {
    if (data == null || data.isEmpty) return "Data não disponível";
    final partes = data.split("-");
    return "${partes[2]}/${partes[1]}/${partes[0]}";
  }

  String getImagem(String? path) {
    if (path == null) {
      return 'https://via.placeholder.com/500x750?text=Sem+Imagem';
    }
    return 'https://image.tmdb.org/t/p/w500$path';
  }

  @override
  Widget build(BuildContext context) {
    final filme = ModalRoute.of(context)!.settings.arguments as Map;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(filme["title"] ?? ""),
        actions: [
          IconButton(
            icon: Icon(
              isFavorito(filme["id"]) ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: () => toggleFavorito(filme["id"]),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.network(
              getImagem(filme["poster_path"]),
              height: 350,
              fit: BoxFit.cover,
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filme["title"],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "⭐ ${filme["vote_average"]}",
                    style: const TextStyle(color: Colors.white),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "📅 ${formatarData(filme["release_date"])}",
                    style: const TextStyle(color: Colors.white70),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Sinopse",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    filme["overview"] ?? "",
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
