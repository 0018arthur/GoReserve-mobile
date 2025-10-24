class ServiceResponse {
  final int id;
  final String nom;
  final String description;
  final String type;
  final String categorie;
  final String statut;
  final double prix;
  final bool disponible;
  final String? image;
  final int etablissementId;
  final String? trackingId;

  ServiceResponse({
    required this.id,
    required this.nom,
    required this.description,
    required this.type,
    required this.categorie,
    required this.statut,
    required this.prix,
    required this.disponible,
    this.image,
    required this.etablissementId,
    this.trackingId,
  });

  factory ServiceResponse.fromJson(Map<String, dynamic> json) {
    return ServiceResponse(
      id: json['id'] ?? 0,
      nom: json['nom'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? '',
      categorie: json['categorie'] ?? 'autre',
      statut: json['statut'] ?? 'ACTIF',
      prix: (json['prix'] ?? 0.0).toDouble(),
      disponible: json['disponible'] ?? true,
      image: json['image'],
      etablissementId: json['etablissementId'] ?? 0,
      trackingId: json['trackingId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'description': description,
      'type': type,
      'categorie': categorie,
      'statut': statut,
      'prix': prix,
      'disponible': disponible,
      'image': image,
      'etablissementId': etablissementId,
      'trackingId': trackingId,
    };
  }
}
