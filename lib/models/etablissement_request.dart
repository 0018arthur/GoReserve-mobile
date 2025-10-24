class EtablissementRequest {
  final String nom;
  final String type;
  final String categorie;
  final String localisation;
  final String contact;
  final String gerantTrackingId;
  final bool reservationTable;

  EtablissementRequest({
    required this.nom,
    required this.type,
    required this.categorie,
    required this.localisation,
    required this.contact,
    required this.gerantTrackingId,
    required this.reservationTable,
  });

  factory EtablissementRequest.fromJson(Map<String, dynamic> json) {
    return EtablissementRequest(
      nom: json['nom'] ?? '',
      type: json['type'] ?? '',
      categorie: json['categorie'] ?? '',
      localisation: json['localisation'] ?? '',
      contact: json['contact'] ?? '',
      gerantTrackingId: json['gerantTrackingId'] ?? '',
      reservationTable: json['reservationTable'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'type': type,
      'categorie': categorie,
      'localisation': localisation,
      'contact': contact,
      'gerantTrackingId': gerantTrackingId,
      'reservationTable': reservationTable,
    };
  }
}

