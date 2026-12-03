import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PokemonApp());
}

class PokemonApp extends StatelessWidget {
  const PokemonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pokémon API',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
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
  List<Map<String, dynamic>> _pokemonList = [];

  bool _isLoading = false;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    fetchPokemon();
  }

  Future<void> fetchPokemon() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final url = Uri.parse(
      'https://pokeapi.co/api/v2/pokemon?limit=50',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Error al cargar los Pokémon.');
      }

      final data = jsonDecode(response.body);
      final List results = data['results'];

      List<Map<String, dynamic>> pokemonWithImages = [];

      for (var pokemon in results) {
        final detailsResponse = await http.get(
          Uri.parse(pokemon['url']),
        );

        if (detailsResponse.statusCode == 200) {
          final detailsData = jsonDecode(
            detailsResponse.body,
          );

          pokemonWithImages.add({
            'name': pokemon['name'],
            'image': detailsData['sprites']['front_default'],
          });
        }
      }

      if (!mounted) return;

      setState(() {
        _pokemonList = pokemonWithImages;
      });

    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Error al cargar los Pokémon: $e';
      });

      debugPrint('Error: $e');

    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Pokémon'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : fetchPokemon,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchPokemon,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _pokemonList.length,
      itemBuilder: (context, index) {
        final pokemon = _pokemonList[index];

        return ListTile(
          leading: pokemon['image'] != null
              ? Image.network(
                  pokemon['image'],
                  width: 60,
                  height: 60,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.image_not_supported,
                    );
                  },
                )
              : const Icon(Icons.image_not_supported),
          title: Text(
            pokemon['name'].toString().toUpperCase(),
          ),
          subtitle: Text('Pokémon #${index + 1}'),
        );
      },
    );
  }
}