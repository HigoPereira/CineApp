# 🎬 CineApp

Aplicativo mobile desenvolvido em Flutter que consome a API do TMDB (The Movie Database), permitindo aos usuários explorar filmes populares, visualizar detalhes e salvar favoritos.

---

## 📱 Funcionalidades

- 🔐 Sistema de Login (persistente com SharedPreferences)
- 🎬 Listagem de filmes populares
- 🔍 Busca de filmes por nome
- ❤️ Sistema de favoritos (salvo localmente)
- 📄 Tela de detalhes com:
  - Título
  - Nota
  - Data de lançamento
  - Sinopse
- 🖼️ Exibição de imagens (poster e banner)
- 🎠 Carrossel de destaque na tela inicial
- ℹ️ Tela "Sobre" com informações do app

---

## 🛠️ Tecnologias Utilizadas

- Flutter (Dart)
- API REST (TMDB API)
- SharedPreferences (armazenamento local)
- HTTP (requisições)

---

## 🌐 API Utilizada

- The Movie Database (TMDB)
- Base URL: https://api.themoviedb.org/3
- Endpoints utilizados:
  - `/movie/popular`
  - `/search/movie`
  - `/movie/{id}`

---

## 📂 Estrutura do Projeto
