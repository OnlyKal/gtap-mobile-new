class Paiement {
  final int demandeId;
  final String montant;
  final String methode;
  final String transactionId;

  Paiement({
    required this.demandeId,
    required this.montant,
    required this.methode,
    required this.transactionId,
  });

  Map<String, dynamic> toJson() {
    return {
      "demande_id": demandeId,
      "montant": montant,
      "methode": methode,
      "transaction_id": transactionId,
    };
  }
}
