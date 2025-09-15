import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class CreateEventPage extends StatefulWidget {
  const CreateEventPage({super.key});

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final pixCtrl = TextEditingController();
  final addressCtrl = TextEditingController();

  DateTime? eventDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  List<Map<String, String>> invited = [];
  List<Map<String, String>> gifts = [];
  File? selectedImage;

  bool loading = false;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => selectedImage = File(picked.path));
    }
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => eventDate = picked);
  }

  Future<void> pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          startTime = picked;
        } else {
          endTime = picked;
        }
      });
    }
  }

  void addInvited() {
    showDialog(
      context: context,
      builder: (ctx) {
        final nameCtrl = TextEditingController();
        return AlertDialog(
          title: const Text("Adicionar Convidado"),
          content: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nome")),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.isNotEmpty) {
                  setState(() => invited.add({"name": nameCtrl.text}));
                }
                Navigator.pop(ctx);
              },
              child: const Text("Adicionar"),
            )
          ],
        );
      },
    );
  }

  void addGift() {
    showDialog(
      context: context,
      builder: (ctx) {
        final nameCtrl = TextEditingController();
        final linkCtrl = TextEditingController();
        final maxCtrl = TextEditingController();
        return AlertDialog(
          title: const Text("Adicionar Presente"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nome do presente")),
              TextField(controller: linkCtrl, decoration: const InputDecoration(labelText: "Link (opcional)")),
              TextField(controller: maxCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Máx. reservas")),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.isNotEmpty) {
                  setState(() => gifts.add({
                        "name": nameCtrl.text,
                        "link": linkCtrl.text,
                        "max_reservations": maxCtrl.text
                      }));
                }
                Navigator.pop(ctx);
              },
              child: const Text("Adicionar"),
            )
          ],
        );
      },
    );
  }

  void submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (eventDate == null || startTime == null || endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Preencha data e horários")));
      return;
    }

    setState(() => loading = true);

    final start = DateTime(eventDate!.year, eventDate!.month, eventDate!.day, startTime!.hour, startTime!.minute);
    final end = DateTime(eventDate!.year, eventDate!.month, eventDate!.day, endTime!.hour, endTime!.minute);

    final eventData = {
      "type": "boy",
      "title": titleCtrl.text,
      "description": descCtrl.text,
      "pix_key": pixCtrl.text.isEmpty ? null : pixCtrl.text,
      "event_date": eventDate!.toIso8601String(),
      "hour_start": start.toIso8601String(),
      "hour_end": end.toIso8601String(),
      "address": addressCtrl.text,
      "invited": invited,
      "gifts": gifts,
      "image": selectedImage?.path,
    };

    try {
      final event = await ApiService().createEvent(context, eventData);
      if (context.mounted) {
        context.push("/event-detail", extra: event['event']);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Novo Chá de Bebê", style: TextStyle(color: Colors.white),)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      TextFormField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Título"), validator: (v) => v!.isEmpty ? "Informe o título" : null),
                      TextFormField(controller: descCtrl, decoration: const InputDecoration(labelText: "Descrição")),
                      TextFormField(controller: addressCtrl, decoration: const InputDecoration(labelText: "Endereço")),
                      TextFormField(controller: pixCtrl, decoration: const InputDecoration(labelText: "Pix (opcional)")),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: ElevatedButton.icon(onPressed: pickDate, icon: const Icon(Icons.calendar_today), label: Text(eventDate == null ? "Escolher Data" : "${eventDate!.day}/${eventDate!.month}/${eventDate!.year}"))),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(child: ElevatedButton.icon(onPressed: () => pickTime(true), icon: const Icon(Icons.access_time), label: Text(startTime == null ? "Hora Início" : startTime!.format(context)))),
                          const SizedBox(width: 8),
                          Expanded(child: ElevatedButton.icon(onPressed: () => pickTime(false), icon: const Icon(Icons.access_time), label: Text(endTime == null ? "Hora Fim" : endTime!.format(context)))),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: pickImage,
                        icon: const Icon(Icons.image),
                        label: const Text("Selecionar Imagem"),
                      ),
                      if (selectedImage != null) Padding(padding: const EdgeInsets.all(8), child: Image.file(selectedImage!, height: 120)),
                    ],
                  ),
                ),
              ),
              ExpansionTile(
                title: const Text("Convidados"),
                children: [
                  for (var i = 0; i < invited.length; i++)
                    ListTile(
                      title: Text(invited[i]["name"]!),
                      trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => setState(() => invited.removeAt(i))),
                    ),
                  TextButton.icon(onPressed: addInvited, icon: const Icon(Icons.add), label: const Text("Adicionar Convidado")),
                ],
              ),
              ExpansionTile(
                title: const Text("Presentes"),
                children: [
                  for (var i = 0; i < gifts.length; i++)
                    ListTile(
                      title: Text(gifts[i]["name"]!),
                      subtitle: Text("Máx: ${gifts[i]["max_reservations"] ?? 1}"),
                      trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => setState(() => gifts.removeAt(i))),
                    ),
                  TextButton.icon(onPressed: addGift, icon: const Icon(Icons.add), label: const Text("Adicionar Presente")),
                ],
              ),
              const SizedBox(height: 20),
              loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                      onPressed: submit,
                      icon: const Icon(Icons.check),
                      
                      label: const Text("Novo Chá", style: TextStyle(color: Colors.white),),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
