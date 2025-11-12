import 'dart:convert';
import 'package:gtaplitv2/exp.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  // Sauvegarder toutes les données utilisateur
  static Future<void> saveUserData(Map<String, dynamic> data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Stocke le token
    await prefs.setString("token", data["token"]);

    // Convertir l'objet user en JSON pour le stocker comme String
    String userJson = jsonEncode(data["user"]);
    await prefs.setString("user", userJson);
  }

  // Récupérer toutes les données utilisateur
  static Future<Map<String, dynamic>?> getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? token = prefs.getString("token");
    String? userJson = prefs.getString("user");

    if (token == null || userJson == null) return null;

    Map<String, dynamic> userMap = jsonDecode(userJson);

    return {"token": token, "user": userMap};
  }

  // Récupérer seulement le token
  static Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  // Récupérer seulement l'utilisateur
  static Future<Map<String, dynamic>?> getUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userJson = prefs.getString("user");
    if (userJson == null) return null;
    return jsonDecode(userJson);
  }

  // Supprimer les données (déconnexion)
  static Future<void> clearUserData(context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
    await prefs.remove("user");
    goTox(context, LoginPage());
  }
}
