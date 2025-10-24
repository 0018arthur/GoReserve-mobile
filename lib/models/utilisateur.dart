class Utilisateur {
  final String? trackingId;
  final String nom;
  final String prenom;
  final String email;
  final String? adresse;
  final String telephone;
  final String role;
  final String? typeDeDemande;
  final bool? soumisFormulaireDemande;
  final DateTime? dateCreation;
  final DateTime? dateModification;

  Utilisateur({
    this.trackingId,
    required this.nom,
    required this.prenom,
    required this.email,
    this.adresse,
    required this.telephone,
    required this.role,
    this.typeDeDemande,
    this.soumisFormulaireDemande,
    this.dateCreation,
    this.dateModification,
  });

  Map<String, dynamic> toJson() {
    return {
      'trackingId': trackingId,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'adresse': adresse,
      'telephone': telephone,
      'role': role,
      'typeDeDemande': typeDeDemande,
      'soumisFormulaireDemande': soumisFormulaireDemande,
      'dateCreation': dateCreation?.toIso8601String(),
      'dateModification': dateModification?.toIso8601String(),
    };
  }

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      trackingId: json['trackingId'],
      nom: json['nom'],
      prenom: json['prenom'],
      email: json['email'],
      adresse: json['adresse'],
      telephone: json['telephone'],
      role: json['role'],
      typeDeDemande: json['typeDeDemande'],
      soumisFormulaireDemande: json['soumisFormulaireDemande'],
      dateCreation: json['dateCreation'] != null 
          ? DateTime.parse(json['dateCreation']) 
          : null,
      dateModification: json['dateModification'] != null 
          ? DateTime.parse(json['dateModification']) 
          : null,
    );
  }
}
