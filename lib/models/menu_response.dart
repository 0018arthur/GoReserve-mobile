class MenuResponse {
  final String trackingId;
  final String nom;
  final String categorie;
  final String description;
  final double prix;
  final String tempsPreparation;
  final String etat;
  final String statut;
  final bool special;
  final String etablissementTrackingId;
  final List<String> images;

  MenuResponse({
    required this.trackingId,
    required this.nom,
    required this.categorie,
    required this.description,
    required this.prix,
    required this.tempsPreparation,
    required this.etat,
    required this.statut,
    required this.special,
    required this.etablissementTrackingId,
    required this.images,
  });

  factory MenuResponse.fromJson(Map<String, dynamic> json) {
    return MenuResponse(
      trackingId: json['trackingId']?.toString() ?? '',
      nom: json['nom']?.toString() ?? '',
      categorie: json['categorie']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      prix: (json['prix'] as num?)?.toDouble() ?? 0.0,
      tempsPreparation: json['tempsPreparation']?.toString() ?? '',
      etat: json['etat']?.toString() ?? 'DISPONIBLE',
      statut: json['statut']?.toString() ?? 'ACTIF',
      special: json['special'] ?? false,
      etablissementTrackingId: json['etablissementTrackingId']?.toString() ?? '',
      images: json['images'] != null 
          ? List<String>.from(json['images']) 
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trackingId': trackingId,
      'nom': nom,
      'categorie': categorie,
      'description': description,
      'prix': prix,
      'tempsPreparation': tempsPreparation,
      'etat': etat,
      'statut': statut,
      'special': special,
      'etablissementTrackingId': etablissementTrackingId,
      'images': images,
    };
  }
}

