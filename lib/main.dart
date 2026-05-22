import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/app_state.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appState = AppState();
  // On attend l'init AVANT de lancer l'app.
  // Sur Web, avec kIsWeb, ce sera quasi instantané.
  await appState.init();

  runApp(
    ChangeNotifierProvider.value( // .value car l'objet est déjà créé et initialisé
      value: appState,
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: state.isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: HomePage(), // Plus besoin de condition ici, l'init est fait au-dessus
    );
  }
}