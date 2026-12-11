import 'package:material_ui/material_ui.dart';

// Ponto de partida do app. A tela do jogo entra na parte 4.
void main() => runApp(const Lig4App());

class Lig4App extends StatelessWidget {
  const Lig4App({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Lig 4',
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: Text('Lig 4 — em construção'))),
    );
  }
}
