import 'package:flutter_test/flutter_test.dart';
import 'package:pokemonapi/main.dart';

void main() {
  testWidgets('La app muestra el AppBar de Pokémon', (WidgetTester tester) async {
    await tester.pumpWidget(const PokemonApp());

    expect(find.text('Lista de Pokémon'), findsOneWidget);
  });
}