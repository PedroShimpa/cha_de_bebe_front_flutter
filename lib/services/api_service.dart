import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ApiService {
  static const String baseUrl = "http://192.168.1.67:8080";
  // static const String baseUrl = "http://154.38.182.36:3001";

  Future<String?> register(
      BuildContext context, String nome, String email, String senha) async {
    final response = await http.post(
      Uri.parse("$baseUrl/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "nome_completo": nome,
        "email": email,
        // "whatsapp": whatsapp,
        "senha": senha,
      }),
    );

    if (response.statusCode == 200) {
      return "ok";
    } else if (response.statusCode == 401) {
      _handleUnauthorized(context);
      return null;
    } else {
      throw Exception("Falha no registro: ${response.body}");
    }
  }

  Future<void> login(BuildContext context, String email, String senha) async {
    final response = await http.post(
      Uri.parse("$baseUrl/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "senha": senha}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data["token"];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("token", token);
    } else if (response.statusCode == 401) {
      _handleUnauthorized(context);
    } else {
      throw Exception("Falha no login: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> createEvent(
      BuildContext context, Map<String, dynamic> eventData) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    final response = await http.post(
      Uri.parse("$baseUrl/api/events"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode(eventData),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      _handleUnauthorized(context);
      return {};
    } else {
      throw Exception("Falha ao criar evento: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> getEvents(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    final response = await http.get(
      Uri.parse("$baseUrl/api/events"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      _handleUnauthorized(context);
      return {};
    } else {
      throw Exception("Falha ao buscar eventos: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> getEvent(BuildContext context, int eventId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    final response = await http.get(
      Uri.parse("$baseUrl/api/events/$eventId"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      _handleUnauthorized(context);
      return {};
    } else {
      throw Exception("Falha ao buscar evento: ${response.body}");
    }
  }

  void _handleUnauthorized(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token"); 
    if (context.mounted) {
      GoRouter.of(context).go("/login");
    }
  }
}
