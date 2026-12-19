// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'client.dart';
import 'screens/home_screen.dart';
import 'screens/join_screen.dart';
import 'widgets/brand.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const MyApp());
}

final String? _roomFromLink = () {
  final code = Uri.base.queryParameters['room']?.trim();
  return (code != null && RegExp(r'^\d{4}$').hasMatch(code)) ? code : null;
}();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SabhaSetu',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      // A shared link like /?room=1234 opens the join screen with the code.
      home: _roomFromLink == null
          ? const HomeScreen()
          : JoinScreen(code: _roomFromLink),
    );
  }
}
