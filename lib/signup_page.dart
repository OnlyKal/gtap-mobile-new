import 'package:flutter/material.dart';
import 'package:gtaplitv2/func.dart';
import 'package:intl/intl.dart';
import 'api/api_service.dart';
import 'home_page.dart';
import 'models/session.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final nomController = TextEditingController();
  final prenomController = TextEditingController();
  final emailController = TextEditingController();
  final telephoneController = TextEditingController();
  final passwordController = TextEditingController();
  final dateNaissanceController = TextEditingController();
  bool isLoading = false;
  bool isPasswordObscured = true;
  DateTime? selectedDate;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale('fr', 'FR'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.green,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        dateNaissanceController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    // Vérification supplémentaire avant envoi
    if (usernameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        telephoneController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty ||
        dateNaissanceController.text.trim().isEmpty ||
        nomController.text.trim().isEmpty ||
        prenomController.text.trim().isEmpty) {
      messageInfo(context, "Veuillez remplir tous les champs", true);
      return;
    }

    setState(() => isLoading = true);

    final data = await ApiService.signup(
      usernameController.text.trim(),
      emailController.text.trim(),
      telephoneController.text.trim(),
      passwordController.text.trim(),
      dateNaissanceController.text.trim(),
      nomController.text.trim(),
      prenomController.text.trim(),
    );
    setState(() => isLoading = false);

    print("=== RÉPONSE API ===");
    print("Data: $data");
    print("=== FIN RÉPONSE ===");

    if (data != null && data["token"] != null) {
      await UserPreferences.saveUserData(data);
      goTox(context, HomePage());
    } else {
      messageInfo(
        context,
        "Échec d'inscription. Vérifiez les informations saisies.",
        true,
      );
    }
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon, {
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.green.shade600),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.green.shade600, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      labelStyle: TextStyle(color: Colors.grey.shade700),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  String? _validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return "Veuillez entrer un nom d'utilisateur";
    }
    if (value.length < 3) return "Le nom doit contenir au moins 3 caractères";
    return null;
  }

  String? _validateNom(String? value) {
    if (value == null || value.isEmpty) {
      return "Veuillez entrer votre nom";
    }
    if (value.length < 2) return "Le nom doit contenir au moins 2 caractères";
    return null;
  }

  String? _validatePrenom(String? value) {
    if (value == null || value.isEmpty) {
      return "Veuillez entrer votre prénom";
    }
    if (value.length < 2)
      return "Le prénom doit contenir au moins 2 caractères";
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return "Veuillez entrer un email";
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value)) return "Veuillez entrer un email valide";
    return null;
  }

  String? _validateTelephone(String? value) {
    if (value == null || value.isEmpty) {
      return "Veuillez entrer un numéro de téléphone";
    }
    if (value.length < 8) return "Le numéro est trop court";
    return null;
  }

  String? _validateDateNaissance(String? value) {
    if (value == null || value.isEmpty) {
      return "Veuillez sélectionner votre date de naissance";
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty || value.trim().isEmpty) {
      return "Veuillez entrer un mot de passe";
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PopScope(
        canPop: false,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.green.shade50, Colors.white],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
            child: Column(
              children: [
                // Titre
                Text(
                  "Créer un compte",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Rejoignez-nous aujourd'hui",
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 20),

                // Formulaire
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade200,
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Nom d'utilisateur
                          TextFormField(
                            controller: usernameController,
                            decoration: _inputDecoration(
                              "Nom d'utilisateur",
                              Icons.person_outline,
                            ),
                            validator: _validateUsername,
                          ),
                          const SizedBox(height: 20),

                          // Nom et Prénom sur la même ligne
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: nomController,
                                  decoration: _inputDecoration(
                                    "Nom",
                                    Icons.person,
                                  ),
                                  validator: _validateNom,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: TextFormField(
                                  controller: prenomController,
                                  decoration: _inputDecoration(
                                    "Prénom",
                                    Icons.person,
                                  ),
                                  validator: _validatePrenom,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Email
                          TextFormField(
                            controller: emailController,
                            decoration: _inputDecoration(
                              "Adresse email",
                              Icons.email_outlined,
                            ),
                            validator: _validateEmail,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 20),

                          // Téléphone
                          TextFormField(
                            controller: telephoneController,
                            decoration: _inputDecoration(
                              "Numéro de téléphone",
                              Icons.phone_outlined,
                            ),
                            validator: _validateTelephone,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 20),

                          // Date de naissance
                          TextFormField(
                            controller: dateNaissanceController,
                            decoration: _inputDecoration(
                              "Date de naissance",
                              Icons.calendar_today_outlined,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  Icons.date_range,
                                  color: Colors.green.shade600,
                                ),
                                onPressed: () => _selectDate(context),
                              ),
                            ),
                            validator: _validateDateNaissance,
                            readOnly: true,
                            onTap: () => _selectDate(context),
                          ),
                          const SizedBox(height: 20),

                          // Mot de passe
                          TextFormField(
                            controller: passwordController,
                            obscureText: isPasswordObscured,
                            decoration: _inputDecoration(
                              "Mot de passe",
                              Icons.lock_outline,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  isPasswordObscured
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: Colors.grey.shade600,
                                ),
                                onPressed: () {
                                  setState(() {
                                    isPasswordObscured = !isPasswordObscured;
                                  });
                                },
                              ),
                            ),
                            validator: _validatePassword,
                          ),
                          const SizedBox(height: 35),

                          // Bouton de soumission
                          isLoading
                              ? Container(
                                  width: double.infinity,
                                  height: 55,
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.green.shade600,
                                    ),
                                  ),
                                )
                              : Container(
                                  width: double.infinity,
                                  height: 55,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.green.shade600,
                                        Colors.green.shade700,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.green.shade300,
                                        blurRadius: 15,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: ElevatedButton(
                                    onPressed: _signup,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                    child: const Text(
                                      "Créer mon compte",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Lien vers la connexion
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Vous avez déjà un compte ? ",
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                      ),
                    ),
                    TextButton(
                      onPressed: () => back(context),
                      child: Text(
                        "Se connecter",
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
