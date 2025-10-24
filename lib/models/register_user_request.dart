class RegisterUserRequest {
  final String nom;
  final String prenom;
  final String email;
  final String password;
  final String adresse;
  final String telephone;
  final String role;
  final String typeDeDemande;
  final bool soumisFormulaireDemande;

  RegisterUserRequest({
    required this.nom,
    required this.prenom,
    required this.email,
    required this.password,
    required this.adresse,
    required this.telephone,
    required this.role,
    required this.typeDeDemande,
    required this.soumisFormulaireDemande,
  });

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'password': password,
      'adresse': adresse,
      'telephone': telephone,
      'role': role,
      'typeDeDemande': typeDeDemande,
      'soumisFormulaireDemande': soumisFormulaireDemande,
    };
  }

  factory RegisterUserRequest.fromJson(Map<String, dynamic> json) {
    return RegisterUserRequest(
      nom: json['nom'],
      prenom: json['prenom'],
      email: json['email'],
      password: json['password'],
      adresse: json['adresse'],
      telephone: json['telephone'],
      role: json['role'],
      typeDeDemande: json['typeDeDemande'],
      soumisFormulaireDemande: json['soumisFormulaireDemande'],
    );
  }
}
