class ReservationResponse {
  final String id;
  final String chambreId;
  final String utilisateurId;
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
  final List<String>? servicesIds;
  final String statut;
  final double prixTotal;
  final String dateCreation;
  final String? dateModification;
  final ChambreInfo? chambre;
  final List<ServiceInfo>? services;
  
  // Champs supplémentaires du modèle Angular
  final String? typeChambre;
  final String? numeroChambre;
  final String? etablissementTrackingId;
  final String? etablissementNom;
  final List<String>? imagesChambre;
  final int? nombreNuits;
  final double? montantPayeEnLigne;
  final double? montantAPayerALArrivee;
  final String? qrCode;

  ReservationResponse({
    required this.id,
    required this.chambreId,
    required this.utilisateurId,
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
    this.servicesIds,
    required this.statut,
    required this.prixTotal,
    required this.dateCreation,
    this.dateModification,
    this.chambre,
    this.services,
    this.typeChambre,
    this.numeroChambre,
    this.etablissementTrackingId,
    this.etablissementNom,
    this.imagesChambre,
    this.nombreNuits,
    this.montantPayeEnLigne,
    this.montantAPayerALArrivee,
    this.qrCode,
  });

  factory ReservationResponse.fromJson(Map<String, dynamic> json) {
    return ReservationResponse(
      id: json['trackingId']?.toString() ?? json['id']?.toString() ?? '',
      chambreId: json['chambreId']?.toString() ?? '',
      utilisateurId: json['utilisateurTrackingId']?.toString() ?? json['utilisateurId']?.toString() ?? '',
      dateArrivee: json['dateArrivee']?.toString() ?? '',
      dateDepart: json['dateDepart']?.toString() ?? '',
      heureArrivee: json['heureArrivee']?.toString() ?? '',
      heureDepart: json['heureDepart']?.toString() ?? '',
      nombreAdultes: json['nombreAdultes']?.toInt() ?? 0,
      nombreEnfants: json['nombreEnfants']?.toInt() ?? 0,
      nomComplet: json['nomComplet']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      telephone: json['telephone']?.toString() ?? '',
      moyenPaiement: json['moyenPaiement']?.toString() ?? '',
      commentaires: json['commentaires']?.toString(),
      servicesIds: json['servicesIds'] != null 
          ? List<String>.from(json['servicesIds']) 
          : null,
      statut: json['statut']?.toString() ?? 'EN_ATTENTE',
      prixTotal: (json['total'] as num?)?.toDouble() ?? (json['prixTotal'] as num?)?.toDouble() ?? 0.0,
      dateCreation: json['dateCreation']?.toString() ?? '',
      dateModification: json['dateModification']?.toString(),
      chambre: json['chambre'] != null 
          ? ChambreInfo.fromJson(json['chambre']) 
          : ChambreInfo(
              id: json['chambreId']?.toString() ?? '',
              numero: json['numeroChambre']?.toString() ?? '',
              type: json['typeChambre']?.toString() ?? '',
              prixParNuit: (json['prixParNuit'] as num?)?.toDouble() ?? 0.0,
              prixReservation: (json['prixReservation'] as num?)?.toDouble() ?? 0.0,
              etablissementNom: json['etablissementNom']?.toString() ?? '',
            ),
      services: json['services'] != null 
          ? (json['services'] as List).map((s) => ServiceInfo.fromJson(s)).toList()
          : null,
      typeChambre: json['typeChambre']?.toString(),
      numeroChambre: json['numeroChambre']?.toString(),
      etablissementTrackingId: json['etablissementTrackingId']?.toString(),
      etablissementNom: json['etablissementNom']?.toString(),
      imagesChambre: json['imagesChambre'] != null 
          ? List<String>.from(json['imagesChambre']) 
          : null,
      nombreNuits: json['nombreNuits']?.toInt(),
      montantPayeEnLigne: (json['montantPayeEnLigne'] as num?)?.toDouble(),
      montantAPayerALArrivee: (json['montantAPayerALArrivee'] as num?)?.toDouble(),
      qrCode: json['qrCode']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chambreId': chambreId,
      'utilisateurId': utilisateurId,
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
      'servicesIds': servicesIds,
      'statut': statut,
      'prixTotal': prixTotal,
      'dateCreation': dateCreation,
      'dateModification': dateModification,
      'chambre': chambre?.toJson(),
      'services': services?.map((s) => s.toJson()).toList(),
      'typeChambre': typeChambre,
      'numeroChambre': numeroChambre,
      'etablissementTrackingId': etablissementTrackingId,
      'etablissementNom': etablissementNom,
      'imagesChambre': imagesChambre,
      'nombreNuits': nombreNuits,
      'montantPayeEnLigne': montantPayeEnLigne,
      'montantAPayerALArrivee': montantAPayerALArrivee,
      'qrCode': qrCode,
    };
  }
}

class ChambreInfo {
  final String id;
  final String numero;
  final String type;
  final double prixParNuit;
  final double prixReservation;
  final String etablissementNom;

  ChambreInfo({
    required this.id,
    required this.numero,
    required this.type,
    required this.prixParNuit,
    required this.prixReservation,
    required this.etablissementNom,
  });

  factory ChambreInfo.fromJson(Map<String, dynamic> json) {
    return ChambreInfo(
      id: json['id']?.toString() ?? '',
      numero: json['numero']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      prixParNuit: (json['prixParNuit'] ?? 0).toDouble(),
      prixReservation: (json['prixReservation'] ?? 0).toDouble(),
      etablissementNom: json['etablissementNom']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'numero': numero,
      'type': type,
      'prixParNuit': prixParNuit,
      'prixReservation': prixReservation,
      'etablissementNom': etablissementNom,
    };
  }
}

class ServiceInfo {
  final String id;
  final String nom;
  final String description;
  final double prix;
  final String categorie;

  ServiceInfo({
    required this.id,
    required this.nom,
    required this.description,
    required this.prix,
    required this.categorie,
  });

  factory ServiceInfo.fromJson(Map<String, dynamic> json) {
    return ServiceInfo(
      id: json['id']?.toString() ?? '',
      nom: json['nom']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      prix: (json['prix'] ?? 0).toDouble(),
      categorie: json['categorie']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'description': description,
      'prix': prix,
      'categorie': categorie,
    };
  }
}
