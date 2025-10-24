class EquipementResponse {
  final String trackingId;
  final String nom;
  final String categorie;
  final String? description;
  final int quantite;
  final String statut;
  final String? localisation;
  final String etablissementTrackingId;
  final String? nomEtablissement;
  final String? localisationEtablissement;

  EquipementResponse({
    required this.trackingId,
    required this.nom,
    required this.categorie,
    this.description,
    required this.quantite,
    required this.statut,
    this.localisation,
    required this.etablissementTrackingId,
    this.nomEtablissement,
    this.localisationEtablissement,
  });

  factory EquipementResponse.fromJson(Map<String, dynamic> json) {
    return EquipementResponse(
      trackingId: json['trackingId'] ?? '',
      nom: json['nom'] ?? '',
      categorie: json['categorie'] ?? '',
      description: json['description'],
      quantite: json['quantite'] ?? 0,
      statut: json['statut'] ?? 'ACTIF',
      localisation: json['localisation'],
      etablissementTrackingId: json['etablissementTrackingId'] ?? '',
      nomEtablissement: json['nomEtablissement'],
      localisationEtablissement: json['localisationEtablissement'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trackingId': trackingId,
      'nom': nom,
      'categorie': categorie,
      'description': description,
      'quantite': quantite,
      'statut': statut,
      'localisation': localisation,
      'etablissementTrackingId': etablissementTrackingId,
      'nomEtablissement': nomEtablissement,
      'localisationEtablissement': localisationEtablissement,
    };
  }
}
