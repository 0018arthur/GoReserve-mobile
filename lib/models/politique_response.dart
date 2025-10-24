class PolitiqueResponse {
  final String trackingId;
  final String titre;
  final String categorie;
  final String description;
  final String contenu;
  final String priorite;
  final String applicableA;
  final String? dateEffet;
  final String? dateExpiration;
  final String statut;
  final String etablissementTrackingId;
  final String? nomEtablissement;
  final String? localisationEtablissement;

  PolitiqueResponse({
    required this.trackingId,
    required this.titre,
    required this.categorie,
    required this.description,
    required this.contenu,
    required this.priorite,
    required this.applicableA,
    this.dateEffet,
    this.dateExpiration,
    required this.statut,
    required this.etablissementTrackingId,
    this.nomEtablissement,
    this.localisationEtablissement,
  });

  factory PolitiqueResponse.fromJson(Map<String, dynamic> json) {
    return PolitiqueResponse(
      trackingId: json['trackingId'] ?? '',
      titre: json['titre'] ?? '',
      categorie: json['categorie'] ?? '',
      description: json['description'] ?? '',
      contenu: json['contenu'] ?? '',
      priorite: json['priorite'] ?? 'NORMALE',
      applicableA: json['applicableA'] ?? '',
      dateEffet: json['dateEffet'],
      dateExpiration: json['dateExpiration'],
      statut: json['statut'] ?? 'ACTIF',
      etablissementTrackingId: json['etablissementTrackingId'] ?? '',
      nomEtablissement: json['nomEtablissement'],
      localisationEtablissement: json['localisationEtablissement'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trackingId': trackingId,
      'titre': titre,
      'categorie': categorie,
      'description': description,
      'contenu': contenu,
      'priorite': priorite,
      'applicableA': applicableA,
      'dateEffet': dateEffet,
      'dateExpiration': dateExpiration,
      'statut': statut,
      'etablissementTrackingId': etablissementTrackingId,
      'nomEtablissement': nomEtablissement,
      'localisationEtablissement': localisationEtablissement,
    };
  }
}
