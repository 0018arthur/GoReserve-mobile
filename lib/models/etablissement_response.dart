class EtablissementResponse {
  final String trackingId;
  final String nom;
  final String type;
  final String categorie;
  final String localisation;
  final String contact;
  final String nomGerant;
  final String prenomGerant;
  final String gerantTrackingId;
  final List<String> imagesEtablissement;
  final List<String> imagesLicenceExploitation;
  final bool reservationTable;

  EtablissementResponse({
    required this.trackingId,
    required this.nom,
    required this.type,
    required this.categorie,
    required this.localisation,
    required this.contact,
    required this.nomGerant,
    required this.prenomGerant,
    required this.gerantTrackingId,
    required this.imagesEtablissement,
    required this.imagesLicenceExploitation,
    required this.reservationTable,
  });

  factory EtablissementResponse.fromJson(Map<String, dynamic> json) {
    return EtablissementResponse(
      trackingId: json['trackingId'] ?? '',
      nom: json['nom'] ?? '',
      type: json['type'] ?? '',
      categorie: json['categorie'] ?? '',
      localisation: json['localisation'] ?? '',
      contact: json['contact'] ?? '',
      nomGerant: json['nomGerant'] ?? '',
      prenomGerant: json['prenomGerant'] ?? '',
      gerantTrackingId: json['gerantTrackingId'] ?? '',
      imagesEtablissement: List<String>.from(json['imagesEtablissement'] ?? []),
      imagesLicenceExploitation: List<String>.from(json['imagesLicenceExploitation'] ?? []),
      reservationTable: json['reservationTable'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trackingId': trackingId,
      'nom': nom,
      'type': type,
      'categorie': categorie,
      'localisation': localisation,
      'contact': contact,
      'nomGerant': nomGerant,
      'prenomGerant': prenomGerant,
      'gerantTrackingId': gerantTrackingId,
      'imagesEtablissement': imagesEtablissement,
      'imagesLicenceExploitation': imagesLicenceExploitation,
      'reservationTable': reservationTable,
    };
  }
}
