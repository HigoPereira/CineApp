import 'dart:convert';
import 'package:http/http.dart' as http;

class TMDBService {
  final String apiKey = '7f25fff892623688778c6f73b4ede584';
  final String baseUrl = 'https://api.themoviedb.org/3';

  Future<List<dynamic>> getFilmesPopulares() async {
    final response = await http.get(
      Uri.parse('$baseUrl/movie/popular?api_key=$apiKey&language=pt-BR'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['results'];
    } else {
      throw Exception('Erro ao carregar filmes');
    }
  }

  Future<List<dynamic>> buscarFilmes(String query) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/search/movie?api_key=$apiKey&query=$query&language=pt-BR',
      ),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['results'];
    } else {
      throw Exception('Erro na busca');
    }
  }

  Future<dynamic> getDetalhesFilme(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/movie/$id?api_key=$apiKey&language=pt-BR'),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Erro ao carregar detalhes');
    }
  }
}
