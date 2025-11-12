import 'package:flutter/material.dart';
import 'package:gtaplitv2/models/session.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final data = await UserPreferences.getUserData();
    setState(() {
      userData = data?["user"];
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(
          "Profil",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.green,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : userData == null
          ? const Center(child: Text("Aucune donnée utilisateur disponible"))
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.green.shade100,
                        backgroundImage: userData!["avatar"] != null
                            ? NetworkImage(userData!["avatar"])
                            : null,
                        child: userData!["avatar"] == null
                            ? const Icon(
                                Icons.person,
                                size: 50,
                                color: Colors.green,
                              )
                            : null,
                      ),
                      const SizedBox(height: 20),
                      ListTile(
                        leading: const Icon(Icons.person, color: Colors.green),
                        title: Text(
                          userData!["username"] ?? "",
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text("Nom d'utilisateur"),
                      ),
                      ListTile(
                        leading: const Icon(Icons.email, color: Colors.green),
                        title: Text(
                          userData!["email"] ?? "",
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text("Email"),
                      ),
                      ListTile(
                        leading: const Icon(Icons.phone, color: Colors.green),
                        title: Text(
                          userData!["telephone"] ?? "",
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text("Téléphone"),
                      ),
                      ListTile(
                        leading: const Icon(Icons.badge, color: Colors.green),
                        title: Text(
                          userData!["matricule"] ?? "",
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text("Matricule"),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () async {
                          await UserPreferences.clearUserData(context);
                        },
                        icon: const Icon(Icons.logout),
                        label: const Text(
                          "DECONNEXION",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 20,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
