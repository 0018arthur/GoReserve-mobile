class ChambreResponse {
  final String trackingId;
  final int numero;
  final String type;
  final double prixParNuit;
  final double prixReservation;
  final int capacite;
  final String description;
  final double surface;
  final int etage;
  final String vue;
  final String etat;
  final bool wifi;
  final String? statut;
  final String etablissementTrackingId;
  final String nomEtablissement;
  final String localisationEtablissement;
  final List<String> images;

  ChambreResponse({
    required this.trackingId,
    required this.numero,
    required this.type,
    required this.prixParNuit,
    required this.prixReservation,
    required this.capacite,
    required this.description,
    required this.surface,
    required this.etage,
    required this.vue,
    required this.etat,
    required this.wifi,
    this.statut,
    required this.etablissementTrackingId,
    required this.nomEtablissement,
    required this.localisationEtablissement,
    required this.images,
  });

  factory ChambreResponse.fromJson(Map<String, dynamic> json) {
    return ChambreResponse(
      trackingId: json['trackingId'] ?? '',
      numero: json['numero'] ?? 0,
      type: json['type'] ?? '',
      prixParNuit: (json['prixParNuit'] ?? 0).toDouble(),
      prixReservation: (json['prixReservation'] ?? 0).toDouble(),
      capacite: json['capacite'] ?? 0,
      description: json['description'] ?? '',
      surface: (json['surface'] ?? 0).toDouble(),
      etage: json['etage'] ?? 0,
      vue: json['vue'] ?? '',
      etat: json['etat'] ?? '',
      wifi: json['wifi'] ?? false,
      statut: json['statut'],
      etablissementTrackingId: json['etablissementTrackingId'] ?? '',
      nomEtablissement: json['nomEtablissement'] ?? '',
      localisationEtablissement: json['localisationEtablissement'] ?? '',
      images: List<String>.from(json['images'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trackingId': trackingId,
      'numero': numero,
      'type': type,
      'prixParNuit': prixParNuit,
      'prixReservation': prixReservation,
      'capacite': capacite,
      'description': description,
      'surface': surface,
      'etage': etage,
      'vue': vue,
      'etat': etat,
      'wifi': wifi,
      'statut': statut,
      'etablissementTrackingId': etablissementTrackingId,
      'nomEtablissement': nomEtablissement,
      'localisationEtablissement': localisationEtablissement,
      'images': images,
    };
  }
}
