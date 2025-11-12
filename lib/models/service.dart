class Service {
  final int id;
  final String titre;
  final String description;
  final String prix;
  final String devise;

  Service({
    required this.id,
    required this.titre,
    required this.description,
    required this.prix,
    required this.devise,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json["id"],
      titre: json["titre"],
      description: json["description"],
      prix: json["prix"],
      devise: json["devise"],
    );
  }
}
