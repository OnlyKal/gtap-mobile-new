import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'exp.dart';

Widget btn(BuildContext context, VoidCallback onPressed, String text) {
  return ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    child: Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  );
}

void navigatePage(BuildContext context, Widget page) {
  Navigator.push(context, MaterialPageRoute(builder: (context) => page));
}

void messageInfo(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Colors.red, // rouge pour erreur, vert pour succès
      duration: const Duration(seconds: 3),
    ),
  );
}

void showSuccessPayment(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Text("Succès", style: TextStyle(color: Colors.green))],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 60),
            SizedBox(height: 15),
            Text(
              "Votre paiement de la formation a été effectué avec succès!",
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          btn(context, () {
            navigatePage(context, HomePage());
          }, "RETOUR"),
        ],
      );
    },
  );
}

/// Génère un identifiant unique (référence de transaction)
/// - [isRandom] : si false, retourne une chaîne vide
/// - Sinon, retourne une chaîne aléatoire de 6 caractères (A-Z, 0-9)
String generateID(bool isRandom) {
  if (!isRandom) return "";
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final rand = Random();
  return List.generate(6, (index) => chars[rand.nextInt(chars.length)]).join();
}

class FlexPaie {
  final BuildContext context;
  final Function(bool) setLoading;
  Timer? paymentTimer;

  FlexPaie({required this.context, required this.setLoading});

  /// Lance le processus de paiement
  Future<void> processPayment({
    required dynamic price,
    required String phone,
    required bool isUsd,
    required Future<void> Function() savePayment,
  }) async {
    final currency = isUsd ? "USD" : "CDF";
    final reference = generateID(
      true,
    ); // ✅ correction : supprimé accolade en trop

    const urlPaiement = "https://backend.flexpay.cd/api/rest/v1/paymentService";
    setLoading(true);

    try {
      /// Envoi de la requête d'initiation de paiement
      final response = await http.post(
        Uri.parse(urlPaiement),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': ApiService
              .tokenApi, // ⚠️ Assure-toi que cette valeur est bien définie
        },
        body: jsonEncode({
          "merchant": "GTAP_SARL",
          "type": "1", // type 1 = mobile money
          "phone": phone,
          "reference": reference,
          "amount": price,
          "currency": currency,
          "callbackUrl": "https://abcd.efgh.cd", // URL de callback pour backend
        }),
      );

      final data = json.decode(response.body);

      /// Vérification du statut de la requête initiale
      if (data['code'] != "0") {
        setLoading(false);
        messageInfo(context, "Erreur lors de l'initiation du paiement.");
        return;
      }

      final String orderNumber = data['orderNumber'];
      int attemptCount = 0;
      const int maxAttempts = 10;

      /// Vérification périodique de la transaction
      paymentTimer = Timer.periodic(const Duration(seconds: 4), (timer) async {
        attemptCount++;

        try {
          final res = await http.get(
            Uri.parse(
              "https://backend.flexpay.cd/api/rest/v1/check/$orderNumber",
            ),
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Authorization': ApiService.tokenApi,
            },
          );

          final checkData = json.decode(res.body);

          /// Vérifie si la requête est bien reçue
          if (checkData['code'] == "0") {
            final status = checkData['transaction']['status'];

            if (status == "0") {
              /// ✅ Paiement validé
              timer.cancel();
              await savePayment();
              messageInfo(context, "Paiement confirmé !");
              setLoading(false);
              showSuccessPayment(context);
            } else if (status == "1") {
              timer.cancel();
              setLoading(false);
              messageInfo(context, "La transaction a échoué.");
            }
          }
        } catch (e) {
          debugPrint("Erreur check paiement: $e");
        }

        /// Arrêt des tentatives après un nombre défini
        if (attemptCount >= maxAttempts) {
          timer.cancel();
          setLoading(false);
          messageInfo(
            context,
            "Paiement non confirmé après plusieurs tentatives.",
          );
        }
      });
    } catch (e) {
      setLoading(false);
      debugPrint("Erreur processPayment: $e");
      messageInfo(context, "Une erreur est survenue lors du paiement.");
    }
  }
}
