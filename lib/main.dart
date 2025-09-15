import 'package:cha_de_bebe/pages/my_events_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pages/register_page.dart';
import 'pages/login_page.dart';
import 'pages/create_event_page.dart';
import 'pages/event_detail_page.dart';

void main() {
  runApp(const BabyShowerApp());
}

class BabyShowerApp extends StatefulWidget {
  const BabyShowerApp({super.key});

  @override
  State<BabyShowerApp> createState() => _BabyShowerAppState();
}

class _BabyShowerAppState extends State<BabyShowerApp> {
  late final GoRouter _router;
  String? _token;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkToken();
  }

  Future<void> _checkToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    setState(() {
      _token = token;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final router = GoRouter(
      initialLocation: _token != null ? "/my-events" : "/login",
      routes: [
        GoRoute(path: "/register", builder: (c, s) => const RegisterPage()),
        GoRoute(path: "/login", builder: (c, s) => const LoginPage()),
        GoRoute(path: "/my-events", builder: (c, s) => const MyEventsPage()),
        GoRoute(path: "/create-event", builder: (c, s) => const CreateEventPage()),
        GoRoute(
          path: "/event-detail",
          builder: (c, s) {
            final event = s.extra as Map<String, dynamic>;
            return EventDetailPage(eventId: event['ID']);
          },
        ),
      ],
    );

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Chá de Bebê',
      color: Colors.white,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.pinkAccent,
        fontFamily: 'Roboto',
      ),
      routerConfig: router,
    );
  }
}
