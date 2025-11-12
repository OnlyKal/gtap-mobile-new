class Demande {
  final int id;
  final int service;

  Demande({required this.id, required this.service});

  factory Demande.fromJson(Map<String, dynamic> json) {
    return Demande(
      id: json["id"],
      service: json["service"],
    );
  }
}
