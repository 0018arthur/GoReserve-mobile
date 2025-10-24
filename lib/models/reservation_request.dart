class ReservationRequest {
  final String chambreId;
  final String utilisateurTrackingId; // Changé de utilisateurId
  final String dateArrivee;
  final String dateDepart;
  final String heureArrivee;
  final String heureDepart;
  final int nombreAdultes;
  final int nombreEnfants;
  final String nomComplet;
  final String email;
  final String telephone;
  final String moyenPaiement;
  final String? commentaires;
  final List<Map<String, dynamic>>? services;
  final double total;
  final int nombreNuits;
  final String statut;
  final double? montantPayeEnLigne;
  final double? montantAPayerALArrivee;

  ReservationRequest({
    required this.chambreId,
    required this.utilisateurTrackingId,
    required this.dateArrivee,
    required this.dateDepart,
    required this.heureArrivee,
    required this.heureDepart,
    required this.nombreAdultes,
    required this.nombreEnfants,
    required this.nomComplet,
    required this.email,
    required this.telephone,
    required this.moyenPaiement,
    this.commentaires,
    this.services,
    required this.total,
    required this.nombreNuits,
    required this.statut,
    this.montantPayeEnLigne,
    this.montantAPayerALArrivee,
  });

  Map<String, dynamic> toJson() {
    return {
      'chambreId': chambreId,
      'utilisateurTrackingId': utilisateurTrackingId, // Changé de utilisateurId
      'dateArrivee': dateArrivee,
      'dateDepart': dateDepart,
      'heureArrivee': heureArrivee,
      'heureDepart': heureDepart,
      'nombreAdultes': nombreAdultes,
      'nombreEnfants': nombreEnfants,
      'nomComplet': nomComplet,
      'email': email,
      'telephone': telephone,
      'moyenPaiement': moyenPaiement,
      'commentaires': commentaires,
      'services': services,
      'total': total,
      'nombreNuits': nombreNuits,
      'statut': statut,
      'montantPayeEnLigne': montantPayeEnLigne,
      'montantAPayerALArrivee': montantAPayerALArrivee,
    };
  }
}
