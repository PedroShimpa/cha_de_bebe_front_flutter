import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import 'package:url_launcher/url_launcher.dart';

class EventDetailPage extends StatefulWidget {
  final int eventId;
  const EventDetailPage({super.key, required this.eventId});

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  Map<String, dynamic>? event;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchEvent();
  }

  Future<void> fetchEvent() async {
    final data = await ApiService().getEvent(context, widget.eventId);
    setState(() {
      event = data['event'];
      loading = false;
    });
  }

  String formatDate(String date) {
    final dt = DateTime.parse(date);
    return DateFormat('dd/MM/yyyy').format(dt);
  }

  String formatTime(String date) {
    final dt = DateTime.parse(date);
    return DateFormat('HH:mm').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink[50],
      appBar: AppBar(
        title: const Text("Chá de Bebê", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.pinkAccent,
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.pinkAccent, Colors.pink[200]!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(32),
                            bottomRight: Radius.circular(32),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        child: Text(
                          "🎉 ${event!["title"]}",
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        right: 16,
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white,
                          child: Text(
                            event!["title"][0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.pinkAccent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (event!["description"] != null &&
                            event!["description"].isNotEmpty)
                          Text(
                            event!["description"],
                            style: const TextStyle(fontSize: 16, height: 1.5),
                          ),
                        const SizedBox(height: 20),
                        Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 4,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.event,
                                      color: Colors.pinkAccent,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      "${formatDate(event!["event_date"])} • ${formatTime(event!["hour_start"])} - ${formatTime(event!["hour_end"])}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.payment,
                                      color: Colors.pinkAccent,
                                    ),
                                    const SizedBox(width: 10),
                                    Text("Pix: ${event!["pix_key"] ?? "-"}"),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      color: Colors.pinkAccent,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        "Endereço: ${event!["address"]}",
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          "Convidados",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.pink[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...List.generate(event!["Invited"].length, (i) {
                          final convidado = event!["Invited"][i];
                          final mensagem = Uri.encodeComponent(
                            "Estou te convidando para o ${event!["title"]}, por favor, aceite meu convite nesse link:\n\n"
                            "https://chadebebe.com.br/convite/${convidado!["uuid"]}",
                          );

                          return ListTile(
                            leading: const Icon(
                              Icons.person,
                              color: Colors.pinkAccent,
                            ),
                            title: Text(convidado["name"]),
                            tileColor: Colors.pink[50],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: Colors.pinkAccent),
                            ),
                            trailing: PopupMenuButton<String>(
                              icon: const Icon(
                                Icons.send,
                                color: Colors.pinkAccent,
                              ),
                              onSelected: (value) async {
                                if (value == "whatsapp") {
                                  final url = Uri.parse(
                                    "https://wa.me/?text=$mensagem",
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(
                                      url,
                                      mode: LaunchMode.externalApplication,
                                    );
                                  }
                                } else if (value == "instagram") {
                                  final url = Uri.parse(
                                    "https://www.instagram.com/direct/t/$mensagem",
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(
                                      url,
                                      mode: LaunchMode.externalApplication,
                                    );
                                  }
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: "whatsapp",
                                  child: Row(
                                    children: const [
                                      FaIcon(
                                        FontAwesomeIcons.whatsapp,
                                        color: Colors.green,
                                      ),
                                      SizedBox(width: 8),
                                      Text("WhatsApp"),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: "instagram",
                                  child: Row(
                                    children: const [
                                      FaIcon(
                                        FontAwesomeIcons.instagram,
                                        color: Colors.purple,
                                      ),
                                      SizedBox(width: 8),
                                      Text("Instagram"),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 24),
                        Text(
                          "Presentes Disponíveis",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.pink[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...List.generate(event!["Gifts"].length, (i) {
                          final gift = event!["Gifts"][i];
                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 3,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: const Icon(
                                Icons.card_giftcard,
                                color: Colors.pinkAccent,
                              ),
                              title: Text(
                                gift["name"],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle:
                                  gift["link"] != null &&
                                      gift["link"].isNotEmpty
                                  ? Text(
                                      gift["link"],
                                      style: const TextStyle(
                                        color: Colors.blue,
                                      ),
                                    )
                                  : null,
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.pink[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text("Máx: ${gift["max_reservations"]}"),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 30),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
