import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class LocationTestPage extends StatefulWidget {
  @override
  _LocationTestPageState createState() => _LocationTestPageState();
}

class _LocationTestPageState extends State<LocationTestPage> {
  String _locationInfo = "Aucune information de localisation";
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _testLocation();
  }

  Future<void> _testLocation() async {
    setState(() {
      _isLoading = true;
      _locationInfo = "Test de géolocalisation en cours...";
    });

    try {
      // Vérifier si les services de localisation sont activés
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      setState(() {
        _locationInfo += "\nServices de localisation activés: $serviceEnabled";
      });

      if (!serviceEnabled) {
        setState(() {
          _locationInfo += "\nErreur: Services de localisation désactivés";
        });
        return;
      }

      // Vérifier les permissions
      LocationPermission permission = await Geolocator.checkPermission();
      setState(() {
        _locationInfo += "\nPermission actuelle: $permission";
      });

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        setState(() {
          _locationInfo += "\nNouvelle permission: $permission";
        });

        if (permission == LocationPermission.denied) {
          setState(() {
            _locationInfo += "\nErreur: Permissions refusées";
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationInfo += "\nErreur: Permissions refusées définitivement";
        });
        return;
      }

      // Obtenir la position actuelle
      setState(() {
        _locationInfo += "\nTentative d'obtention de la position...";
      });

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      );

      setState(() {
        _locationInfo += "\nSUCCÈS!";
        _locationInfo += "\nLatitude: ${position.latitude}";
        _locationInfo += "\nLongitude: ${position.longitude}";
        _locationInfo += "\nPrécision: ${position.accuracy}m";
        _locationInfo += "\nHorodatage: ${position.timestamp}";
      });
    } catch (e) {
      setState(() {
        _locationInfo += "\nErreur: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Test de Géolocalisation"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isLoading) Center(child: CircularProgressIndicator()),
            SizedBox(height: 20),
            Text(
              "Résultats du test:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: SingleChildScrollView(
                  child: Text(_locationInfo, style: TextStyle(fontSize: 14)),
                ),
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _testLocation,
                child: Text("Refaire le test"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
