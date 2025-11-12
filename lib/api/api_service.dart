import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String tokenApi =
      "Bearer eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJcL2xvZ2luIiwicm9sZXMiOlsiTUVSQ0hBTlQiXSwiZXhwIjoxODE4MjM4NzIwLCJzdWIiOiIyNTc2ZDk4MjE5YWJhNjY0NTU4NTJiMDUwYWZlZGE1YiJ9.fyglZAYgUCeP2Cg5ZeFS7C3QcJmETNZhh_0fgeKwaVY";

  static const String baseUrl = "https://gtaplit.motosekur.online/api/lit";
  // static const String baseUrl = "http://localhost:8000/api/lit";

  // Récupérer le token sauvegardé
  static Future<String?> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  // LOGIN
  static Future<Map<String, dynamic>?> login(
    String username,
    String password,
  ) async {
    final url = Uri.parse("$baseUrl/login/");
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    return null;
  }

  // SIGNUP
  static Future<Map<String, dynamic>?> signup(
    String username,
    String email,
    String telephone,
    String password,
    String dateNaissance,
    String nom,
    String prenom,
  ) async {
    final url = Uri.parse("$baseUrl/signup/");

    final requestBody = {
      "username": username,
      "email": email,
      "telephone": telephone,
      "password": password,
      "date_naissance": dateNaissance,
      "nom": nom,
      "prenom": prenom,
    };

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    return null;
  }

  // GET SERVICES
  static Future<List<dynamic>?> getServices() async {
    String? token = await _getToken();
    final url = Uri.parse("$baseUrl/services/");
    final response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": token ?? "",
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    return null;
  }

  // POST DEMANDE
  static Future<Map<String, dynamic>?> createDemande(
    int serviceId,
    double? latitude,
    double? longitude,
    String? fullAddress,
  ) async {
    String? token = await _getToken();
    final url = Uri.parse("$baseUrl/demandes/");

    final requestBody = {
      "service": serviceId,
      if (latitude != null) "latitude": latitude,
      if (longitude != null) "longitude": longitude,
      if (fullAddress != null) "full_address": fullAddress,
    };

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": token ?? "",
      },
      body: jsonEncode(requestBody),
    );
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    return null;
  }

  // POST PAIEMENT
  static Future<Map<String, dynamic>?> createPaiement(
    int demandeId,
    String montant,
    String methode,
    String transactionId,
  ) async {
    String? token = await _getToken();
    final url = Uri.parse("$baseUrl/paiements/creer/");
    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": token ?? "",
      },
      body: jsonEncode({
        "demande_id": demandeId,
        "montant": montant,
        "methode": methode,
        "transaction_id": transactionId,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    return null;
  }

  // POST DEMANDE
  static Future getPaiements() async {
    String? token = await _getToken();
    final url = Uri.parse("$baseUrl/paiements/get/");
    final response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": token ?? "",
      },
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    return null;
  }
}
