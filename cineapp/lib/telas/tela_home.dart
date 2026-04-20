import 'dart:async';
import 'package:flutter/material.dart';
import '../services/tmdb_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TelaHome extends StatefulWidget {
  const TelaHome({super.key});

  @override
  State<TelaHome> createState() => _TelaHomeState();
}

class _TelaHomeState extends State<TelaHome> {
  final TMDBService service = TMDBService();
  late Future<List<dynamic>> filmes;
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int paginaAtual = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    filmes = service.getFilmesPopulares();
    _iniciarAutoPlay();
  }

  void _iniciarAutoPlay() {
    timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_pageController.hasClients) {
        paginaAtual++;
        _pageController.animateToPage(
          paginaAtual,
          duration: const Duration(milliseconds: 800),
          curve: Curves.fastOutSlowIn,
        );
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  // Helpers para imagens
  String getPoster(String? path) => path != null
      ? 'https://image.tmdb.org/t/p/w500$path'
      : 'https://via.placeholder.com/500x750?text=No+Image';

  String getBanner(String? path) => path != null
      ? 'https://image.tmdb.org/t/p/original$path'
      : 'https://via.placeholder.com/1280x720?text=No+Image';

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('logado', false);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'CineApp',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 24,
            letterSpacing: -1,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border_rounded),
            onPressed: () => Navigator.pushNamed(context, '/favoritos'),
          ),
          IconButton(icon: const Icon(Icons.logout_rounded), onPressed: logout),
          const SizedBox(width: 8),
        ],
      ),

      // 🔥 CORREÇÃO DA NAVEGAÇÃO AQUI
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF0F0F0F),
        selectedItemColor: Colors.redAccent,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Busca'),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline),
            label: 'Sobre',
          ),
        ],
        onTap: (index) {
          if (index == 1) {
            // Vai para a tela de lista/busca de filmes
            Navigator.pushNamed(context, '/filmes');
          } else if (index == 2) {
            // Vai para a tela Sobre
            Navigator.pushNamed(context, '/sobre');
          }
        },
      ),

      body: FutureBuilder<List<dynamic>>(
        future: filmes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.redAccent),
            );
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                "Erro ao carregar filmes 😢",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final lista = snapshot.data!;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 100),

                // --- DESTAQUES ---
                SizedBox(
                  height: 220,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: lista.length,
                    onPageChanged: (index) =>
                        setState(() => paginaAtual = index),
                    itemBuilder: (context, index) {
                      final filme = lista[index % lista.length];
                      return _buildFeaturedCard(filme);
                    },
                  ),
                ),

                const SizedBox(height: 15),

                // Indicador
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      5,
                      (index) => _buildIndicator(index),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // --- SEÇÃO POPULARES ---
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Populares agora',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(left: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: lista.length,
                    itemBuilder: (context, index) {
                      return _buildMoviePoster(lista[index]);
                    },
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedCard(dynamic filme) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/detalhes', arguments: filme),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                getBanner(filme["backdrop_path"]),
                fit: BoxFit.cover,
              ),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
              ),
              Positioned(
                bottom: 15,
                left: 15,
                right: 15,
                child: Text(
                  filme["title"] ?? "",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoviePoster(dynamic filme) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/detalhes', arguments: filme),
      child: Container(
        width: 130,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          image: DecorationImage(
            image: NetworkImage(getPoster(filme["poster_path"])),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildIndicator(int index) {
    bool isSelected = (paginaAtual % 5) == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: isSelected ? 20 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: isSelected ? Colors.redAccent : Colors.white24,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
