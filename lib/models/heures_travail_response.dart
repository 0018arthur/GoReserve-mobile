class HeuresTravailResponse {
  final String trackingId;
  final String jourSemaine;
  final String? heureOuverture;
  final String? heureFermeture;
  final bool estFerme;
  final String etablissementTrackingId;

  HeuresTravailResponse({
    required this.trackingId,
    required this.jourSemaine,
    this.heureOuverture,
    this.heureFermeture,
    required this.estFerme,
    required this.etablissementTrackingId,
  });

  factory HeuresTravailResponse.fromJson(Map<String, dynamic> json) {
    return HeuresTravailResponse(
      trackingId: json['trackingId']?.toString() ?? '',
      jourSemaine: json['jourSemaine']?.toString() ?? '',
      heureOuverture: json['heureOuverture']?.toString(),
      heureFermeture: json['heureFermeture']?.toString(),
      estFerme: json['estFerme'] ?? false,
      etablissementTrackingId: json['etablissementTrackingId']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trackingId': trackingId,
      'jourSemaine': jourSemaine,
      'heureOuverture': heureOuverture,
      'heureFermeture': heureFermeture,
      'estFerme': estFerme,
      'etablissementTrackingId': etablissementTrackingId,
    };
  }
}

