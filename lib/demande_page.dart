import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../api/api_service.dart';
import '../models/service.dart';
import 'paiement_page.dart';

class DemandePage extends StatefulWidget {
  final Service service;
  const DemandePage({super.key, required this.service});

  @override
  State<DemandePage> createState() => _DemandePageState();
}

class _DemandePageState extends State<DemandePage> {
  bool isLoading = false;
  Position? currentPosition;
  bool isLocationLoading = false;
  String? fullAddress;

  @override
  void initState() {
    super.initState();
    // Lancer la géolocalisation en arrière-plan
    _getCurrentLocationInBackground();
  }

  // Méthode pour récupérer la position en arrière-plan sans affecter l'UI
  Future<void> _getCurrentLocationInBackground() async {
    setState(() {
      isLocationLoading = true;
    });

    try {
      // Vérifications et récupération en arrière-plan
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('Services de localisation désactivés');
        setState(() {
          isLocationLoading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('Permission de localisation refusée');
          setState(() {
            isLocationLoading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('Permission de localisation refusée définitivement');
        setState(() {
          isLocationLoading = false;
        });
        return;
      }

      print('Récupération de la position en arrière-plan...');

      // Récupération avec timeout plus long pour éviter les erreurs
      Position position =
          await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy
                .medium, // Précision moyenne pour plus de rapidité
            timeLimit: Duration(seconds: 15),
          ).timeout(
            Duration(seconds: 20),
            onTimeout: () => throw Exception(
              'Timeout lors de la récupération de la position',
            ),
          );

      setState(() {
        currentPosition = position;
        isLocationLoading = false;
      });

      print(
        'Position obtenue en arrière-plan: ${position.latitude}, ${position.longitude}',
      );

      // Obtenir l'adresse à partir des coordonnées
      await _getAddressFromCoordinates(position.latitude, position.longitude);
    } catch (e) {
      print(
        'Erreur lors de la récupération de la position en arrière-plan: $e',
      );
      setState(() {
        isLocationLoading = false;
      });
      // Ne pas afficher de dialog en arrière-plan, juste logger l'erreur
    }
  }

  // Méthode pour obtenir l'adresse à partir des coordonnées
  Future<void> _getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          fullAddress =
              "${place.street ?? ''}, ${place.locality ?? ''}, ${place.administrativeArea ?? ''}, ${place.country ?? ''}"
                  .replaceAll(', ,', ',')
                  .replaceAll(',,', ',');
        });
        print('Adresse obtenue: $fullAddress');
      }
    } catch (e) {
      print('Erreur lors de la récupération de l\'adresse: $e');
      setState(() {
        fullAddress = "Adresse non disponible";
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      // Vérifier si le service de localisation est activé
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('Services de localisation désactivés');
        _showLocationDialog(
          'Services de localisation désactivés',
          'Veuillez activer les services de localisation dans les paramètres.',
        );
        return;
      }

      // Vérifier les permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('Permission de localisation refusée');
          _showLocationDialog(
            'Permission refusée',
            'L\'application a besoin d\'accéder à votre localisation pour créer la demande.',
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('Permission de localisation refusée définitivement');
        _showLocationDialog(
          'Permission refusée définitivement',
          'Veuillez autoriser la géolocalisation dans les paramètres de l\'application.',
        );
        return;
      }

      print('Tentative de récupération de la position...');

      // Obtenir la position actuelle avec timeout
      currentPosition =
          await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 10),
          ).timeout(
            Duration(seconds: 15),
            onTimeout: () => throw Exception(
              'Timeout lors de la récupération de la position',
            ),
          );

      if (currentPosition != null) {
        print(
          'Position obtenue avec succès: ${currentPosition?.latitude}, ${currentPosition?.longitude}',
        );
        setState(() {}); // Mettre à jour l'UI

        // Obtenir l'adresse à partir des coordonnées
        await _getAddressFromCoordinates(
          currentPosition!.latitude,
          currentPosition!.longitude,
        );
      } else {
        print('Position nulle obtenue');
      }
    } catch (e) {
      print('Erreur lors de la récupération de la position: $e');
      _showLocationDialog(
        'Erreur de géolocalisation',
        'Impossible d\'obtenir votre position. Vous pouvez continuer sans localisation.',
      );
    }
  }

  void _showLocationDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('OK'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _getCurrentLocation(); // Réessayer
              },
              child: Text('Réessayer'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _createDemande() async {
    setState(() => isLoading = true);

    // Si la géolocalisation est en cours, attendre un peu
    if (isLocationLoading) {
      print('Géolocalisation en cours, attente...');
      await Future.delayed(Duration(seconds: 2));
    }

    // Ne pas réessayer si la géolocalisation est déjà en cours
    if (currentPosition == null && !isLocationLoading) {
      print('Position non disponible, tentative rapide de récupération...');
      try {
        // Tentative rapide avec timeout court
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 3),
        ).timeout(Duration(seconds: 5));
        setState(() {
          currentPosition = position;
        });
        // Obtenir l'adresse pour cette position
        await _getAddressFromCoordinates(position.latitude, position.longitude);
      } catch (e) {
        print('Impossible de récupérer rapidement la position: $e');
      }
    }

    // Log pour debug
    if (currentPosition != null) {
      print(
        'Envoi de la demande avec position: lat=${currentPosition!.latitude}, lng=${currentPosition!.longitude}',
      );
      if (fullAddress != null) {
        print('Adresse: $fullAddress');
      }
    } else {
      print('Envoi de la demande sans position (localisation non disponible)');
    }

    final data = await ApiService.createDemande(
      widget.service.id,
      currentPosition?.latitude,
      currentPosition?.longitude,
      fullAddress,
    );
    setState(() => isLoading = false);

    if (data != null) {
      int demandeId = data["id"];
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaiementPage(
            demandeId: demandeId,
            montant: widget.service.prix,
            devise: widget.service.devise,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Erreur création demande"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(
          "Détails du Service",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green.shade600,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.shade50, Colors.white],
          ),
        ),
        child: isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Colors.green.shade600,
                      strokeWidth: 3,
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Création de votre demande...",
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Carte principale du service
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.shade200,
                            blurRadius: 15,
                            offset: Offset(0, 5),
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // En-tête avec gradient
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.green.shade400,
                                  Colors.green.shade600,
                                ],
                              ),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(20),
                                topRight: Radius.circular(20),
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.settings_applications,
                                  size: 50,
                                  color: Colors.white,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  widget.service.titre,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    "${widget.service.prix} ${widget.service.devise}",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Contenu de la description
                          Padding(
                            padding: EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Description du service",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                                SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Text(
                                    widget.service.description,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey.shade700,
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Informations supplémentaires
                    Column(
                      children: [
                        if (currentPosition == null && !isLocationLoading) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                setState(() {
                                  isLocationLoading = true;
                                });
                                await _getCurrentLocation();
                                setState(() {
                                  isLocationLoading = false;
                                });
                              },
                              icon: Icon(Icons.my_location, size: 18),
                              label: Text("Activer la géolocalisation"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade600,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    SizedBox(height: 16),

                    // Informations de redirection
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.blue.shade100),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.blue.shade600,
                            size: 24,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Information importante",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue.shade800,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "En confirmant, vous serez redirigé vers la page de paiement.",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 32),

                    // Bouton de confirmation amélioré
                    Container(
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.green.shade600,
                            Colors.green.shade700,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.shade300,
                            blurRadius: 15,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _createDemande,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              color: Colors.white,
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Text(
                              "Confirmer la Demande",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 16),
                  ],
                ),
              ),
      ),
    );
  }
}
