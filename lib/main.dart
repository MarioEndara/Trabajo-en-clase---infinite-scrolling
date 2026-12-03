import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';


void main() {
  runApp(const PokemonApp());
}

class PokemonApp extends StatelessWidget {
  const PokemonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pokédex',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const PokemonList(),
    );
  }
}

class PokemonList extends StatefulWidget {
  const PokemonList({super.key});

  @override
  State<PokemonList> createState() => _PokemonListState();
}

class _PokemonListState extends State<PokemonList> {
  static const _pageSize = 20;

  late final PagingController<int, Map<String, dynamic>> _pagingController;

  @override
  void initState() {
    super.initState();
    _pagingController = PagingController<int, Map<String, dynamic>>(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: (pageKey) => _fetchPokemonPage(pageKey),
    );
  }

    Future<List<Map<String, dynamic>>> _fetchPokemonPage(int pageKey) async {
    final offset = (pageKey - 1) * _pageSize;
    final url = Uri.parse(
      'https://pokeapi.co/api/v2/pokemon?limit=$_pageSize&offset=$offset',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode != 200) {
        throw Exception('Error al cargar los Pokémon (${response.statusCode})');
      }

      final data = jsonDecode(response.body);
      final List results = data['results'];

      final details = await Future.wait(
        results.map((p) => http.get(Uri.parse(p['url']))),
      );

      final List<Map<String, dynamic>> page = [];
      for (var i = 0; i < results.length; i++) {
        final pokemon = results[i];
        final detailsResponse = details[i];

        String? image;
        if (detailsResponse.statusCode == 200) {
          final detailsData = jsonDecode(detailsResponse.body);
          // El signo de interrogación (?.) evita que la app se caiga si no hay imagen
          image = detailsData['sprites']?['front_default'];
        }

        page.add({
          'name': pokemon['name'],
          'image': image,
        });
      }

      return page;
    } catch (e) {
      debugPrint('Error de red: $e');
      rethrow; // Esto activa el botón "Reintentar" en la pantalla
    }
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokédex'),
        actions: [
          IconButton(
            onPressed: () => _pagingController.refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: PagingListener(
        controller: _pagingController,
        builder: (context, state, fetchNextPage) {
          return PagedListView<int, Map<String, dynamic>>(
            state: state,
            fetchNextPage: fetchNextPage,
            builderDelegate: PagedChildBuilderDelegate<Map<String, dynamic>>(
              itemBuilder: (context, pokemon, index) {
                return ListTile(
                  leading: pokemon['image'] != null
                      ? Image.network(
                          pokemon['image'],
                          width: 60,
                          height: 60,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.image_not_supported),
                        )
                      : const Icon(Icons.image_not_supported),
                  title: Text(
                    pokemon['name'].toString().toUpperCase(),
                  ),
                );
              },
              firstPageProgressIndicatorBuilder: (_) =>
                  const Center(child: CircularProgressIndicator()),
              newPageProgressIndicatorBuilder: (_) =>
                  const Center(child: CircularProgressIndicator()),
              firstPageErrorIndicatorBuilder: (context, error) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('No se pudieron cargar los Pokémon'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _pagingController.refresh(),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}