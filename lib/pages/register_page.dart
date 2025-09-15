import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/api_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final nomeCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  // final whatsappCtrl = TextEditingController();
  final senhaCtrl = TextEditingController();
  bool loading = false;

  void register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      await ApiService().register(
        context,
        nomeCtrl.text,
        emailCtrl.text,
        // whatsappCtrl.text,
        senhaCtrl.text,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Registro feito com sucesso!")),
        );
        context.go("/login");
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registrar")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nomeCtrl,
                decoration: const InputDecoration(labelText: "Nome completo"),
                validator: (v) => v!.isEmpty ? "Digite seu nome" : null,
              ),
              TextFormField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: "Email"),
                validator: (v) => v!.contains("@") ? null : "Email inválido",
              ),
              // TextFormField(
              //   controller: whatsappCtrl,
              //   decoration: const InputDecoration(labelText: "Whatsapp"),
              //   validator: (v) => v!.isEmpty ? "Digite seu whatsapp" : null,
              // ),
              TextFormField(
                controller: senhaCtrl,
                decoration: const InputDecoration(labelText: "Senha"),
                obscureText: true,
                validator: (v) => v!.length < 6 ? "Mínimo 6 caracteres" : null,
              ),
              const SizedBox(height: 20),
              loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: register,
                      child: const Text("Registrar"),
                    ),
              TextButton(
                onPressed: () => context.go("/login"),
                child: const Text("Já tem conta? Fazer login"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
