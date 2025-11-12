import 'package:flutter/material.dart';
import 'package:gtaplitv2/exp.dart';

class Paiement {
  final int id;
  final String utilisateur;
  final String montant;
  final String methode;
  final String transactionId;
  final String statut;
  final String createdAt;
  final Map<String, dynamic> demande;

  Paiement({
    required this.id,
    required this.utilisateur,
    required this.montant,
    required this.methode,
    required this.transactionId,
    required this.statut,
    required this.createdAt,
    required this.demande,
  });

  factory Paiement.fromJson(Map<String, dynamic> json) {
    return Paiement(
      id: json['id'],
      utilisateur: json['utilisateur'],
      montant: (json['montant']),
      methode: json['methode'],
      transactionId: json['transaction_id'],
      statut: json['statut'],
      createdAt: json['created_at'],
      demande: json['demande'],
    );
  }
}

class PaiementListPage extends StatefulWidget {
  const PaiementListPage({super.key});

  @override
  _PaiementListPageState createState() => _PaiementListPageState();
}

class _PaiementListPageState extends State<PaiementListPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(
          "Mes Paiements",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.green,
        elevation: 0,
      ),
      body: FutureBuilder(
        future: ApiService.getPaiements(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Erreur: ${snapshot.error}"));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text("Aucune donnée disponible."));
          }

          List<Paiement> listPaiements = (snapshot.data as List)
              .map((item) => Paiement.fromJson(item))
              .toList();

          if (listPaiements.isEmpty) {
            return const Center(child: Text("Aucun paiement trouvé."));
          }

          return ListView.builder(
            itemCount: listPaiements.length,
            itemBuilder: (context, index) {
              final paiement = listPaiements[index];

              return Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(width: 0.2)),
                ),

                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  title: Text(
                    "Transaction : ${paiement.transactionId}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text("Montant : ${paiement.montant} CDF")],
                  ),
                  trailing: Icon(
                    paiement.statut == "SUCCES"
                        ? Icons.check_circle
                        : Icons.error,
                    color: paiement.statut == "SUCCES"
                        ? Colors.green
                        : Colors.red,
                  ),
                  // 👇 Navigation vers détails
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PaiementDetailPage(paiement: paiement),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class PaiementDetailPage extends StatelessWidget {
  final Paiement paiement;
  const PaiementDetailPage({super.key, required this.paiement});

  @override
  Widget build(BuildContext context) {
    final demande = paiement.demande;

    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(
          "Détails Paiement",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.green,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Utilisateur"),
                      Text(
                        paiement.utilisateur.toString().toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 20, thickness: 1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Montant"),
                      Text(
                        "${paiement.montant} \$",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 20, thickness: 1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Méthode"),
                      Text(
                        paiement.methode.replaceAll("_", " "),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 20, thickness: 1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Statut Paiement"),
                      Text(
                        paiement.statut,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 20, thickness: 1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Date Paiement"),
                      Text(
                        convertDate(paiement.createdAt),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 20, thickness: 1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Statut Demande"),
                      Text(
                        "${demande['statut']}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color:
                              demande['statut'].toString().toUpperCase() ==
                                  "ACCEPTEE"
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
