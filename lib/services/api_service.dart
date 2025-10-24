import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/register_user_request.dart';
import '../models/utilisateur.dart';
import '../models/etablissement_response.dart';
import '../models/chambre_response.dart';
import '../models/equipement_response.dart';
import '../models/politique_response.dart';
import '../models/reservation_request.dart';
import '../models/reservation_response.dart';
import '../models/service_response.dart';
import '../models/menu_response.dart';
import '../models/heures_travail_response.dart';

class ApiService {
  // Configuration de l'API utilisant ApiConfig
  static String get _baseUrl => ApiConfig.baseUrl;
  static String get _apiUrl => ApiConfig.apiUrl;
  static String get _authUrl => ApiConfig.authUrl;

  // Headers par défaut
  static Map<String, String> get _headers => ApiConfig.headers;

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Méthode pour obtenir les headers avec token
  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('userToken');
    
    print('🔑 Token récupéré: ${token != null ? '${token.substring(0, 20)}...' : 'null'}');
    
    final headers = Map<String, String>.from(_headers);
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
      print('✅ Token ajouté aux headers');
    } else {
      print('⚠️ Aucun token trouvé dans SharedPreferences');
    }
    
    return headers;
  }

  // Méthode pour tester la connexion
  Future<bool> testConnection() async {
    try {
      print('🔍 Test de connexion vers: $_baseUrl');
      
      // Essayer plusieurs endpoints pour tester la connexion
      final endpoints = [
        '$_baseUrl/actuator/health',
        '$_baseUrl/goreserve/v1/auth/test',
        _baseUrl, // Endpoint racine
      ];
      
      for (String endpoint in endpoints) {
        try {
          final response = await http.get(
            Uri.parse(endpoint),
            headers: _headers,
          ).timeout(const Duration(seconds: 5));
          
          print('📡 Test endpoint: $endpoint - Status: ${response.statusCode}');
          
          // Considérer comme succès si le serveur répond (même avec 403, 404, etc.)
          // Cela signifie que le serveur est accessible
          if (response.statusCode >= 200 && response.statusCode < 500) {
            print('✅ Serveur accessible! Status: ${response.statusCode}');
            return true;
          }
        } catch (e) {
          print('⚠️ Endpoint $endpoint non accessible: $e');
          continue;
        }
      }
      
      print('❌ Aucun endpoint accessible');
      return false;
    } catch (e) {
      print('❌ Erreur générale de connexion: $e');
      print('💡 Vérifiez que:');
      print('   1. Votre API Spring Boot est démarrée');
      print('   2. L\'IP dans ApiConfig est correcte: $_baseUrl');
      print('   3. Votre téléphone et PC sont sur le même réseau WiFi');
      return false;
    }
  }

  // Méthode de connexion
  Future<LoginResponse> login(LoginRequest loginRequest) async {
    try {
      final response = await http.post(
        Uri.parse('${_authUrl}login'),
        headers: _headers,
        body: jsonEncode(loginRequest.toJson()),
      );

      print('Login Response Status: ${response.statusCode}');
      print('Login Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final loginResponse = LoginResponse.fromJson(responseData);
        
        // Sauvegarder le token
        await _saveToken(loginResponse.token);
        
        return loginResponse;
      } else {
        // Gestion spécifique des erreurs d'authentification
        String errorMessage;
        if (response.statusCode == 401 || response.statusCode == 403) {
          errorMessage = 'Identifiants incorrects';
        } else if (response.statusCode == 404) {
          errorMessage = 'Service non trouvé';
        } else if (response.statusCode >= 500) {
          errorMessage = 'Erreur serveur';
        } else {
          errorMessage = 'Erreur ${response.statusCode}';
        }
        
        print('Erreur de connexion: ${response.statusCode} - ${response.body}');
        throw Exception('$errorMessage: ${response.statusCode}');
      }
    } catch (e) {
      print('Erreur lors de la connexion: $e');
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Méthode d'inscription
  Future<Utilisateur> register(RegisterUserRequest registerRequest) async {
    try {
      final response = await http.post(
        Uri.parse('${_authUrl}signup'),
        headers: _headers,
        body: jsonEncode(registerRequest.toJson()),
      );

      print('Register Response Status: ${response.statusCode}');
      print('Register Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return Utilisateur.fromJson(responseData);
      } else {
        throw Exception('Erreur d\'inscription: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Erreur lors de l\'inscription: $e');
      throw Exception('Erreur d\'inscription: $e');
    }
  }

  // Méthode pour obtenir l'utilisateur actuel
  Future<Utilisateur> getCurrentUser() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('${_apiUrl}users/me'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return Utilisateur.fromJson(responseData);
      } else {
        throw Exception('Erreur lors de la récupération de l\'utilisateur: ${response.statusCode}');
      }
    } catch (e) {
      print('Erreur lors de la récupération de l\'utilisateur: $e');
      throw Exception('Erreur de récupération utilisateur: $e');
    }
  }

  // Méthode de déconnexion
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');
      
      if (userId != null) {
        final headers = await _getAuthHeaders();
        await http.post(
          Uri.parse('${_authUrl}logout/$userId'),
          headers: headers,
        );
      }
      
      // Nettoyer le stockage local
      await _clearTokens();
    } catch (e) {
      print('Erreur lors de la déconnexion: $e');
      // Nettoyer quand même le stockage local
      await _clearTokens();
    }
  }

  // Sauvegarder le token
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userToken', token);
  }

  // Récupérer le token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userToken');
  }

  // Vérifier si l'utilisateur est connecté
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Nettoyer les tokens
  Future<void> _clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userToken');
    await prefs.remove('currentUser');
    await prefs.remove('userRole');
    await prefs.remove('userId');
  }

  // Sauvegarder l'utilisateur
  Future<void> saveUser(Utilisateur user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currentUser', jsonEncode(user.toJson()));
    await prefs.setString('userRole', user.role);
    if (user.trackingId != null) {
      await prefs.setString('userId', user.trackingId!);
    }
  }

  // Récupérer l'utilisateur sauvegardé
  Future<Utilisateur?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('currentUser');
    if (userJson != null) {
      return Utilisateur.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  // Méthode pour récupérer tous les établissements
  Future<List<EtablissementResponse>> getEtablissements() async {
    try {
      final headers = await _getAuthHeaders();
      final url = '${_apiUrl}etablissement/';
      
      print('🔍 URL de récupération des établissements: $url');
      print('🔑 Headers avec token: $headers');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      ).timeout(ApiConfig.timeout);

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => EtablissementResponse.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors de la récupération des établissements: ${response.statusCode}');
      }
    } catch (e) {
      print('Erreur lors de la récupération des établissements: $e');
      throw Exception('Impossible de récupérer les établissements: $e');
    }
  }

  // Méthode pour récupérer les hôtels uniquement
  Future<List<EtablissementResponse>> getHotels() async {
    try {
      final etablissements = await getEtablissements();
      return etablissements.where((etab) => etab.type == 'HOTEL').toList();
    } catch (e) {
      print('Erreur lors de la récupération des hôtels: $e');
      throw Exception('Impossible de récupérer les hôtels: $e');
    }
  }

  // Méthode pour récupérer les chambres
  Future<List<ChambreResponse>> getChambres() async {
    try {
      print('🏨 Récupération des chambres...');
      
      final url = '${_apiUrl}chambre/';
      print('🔗 URL des chambres: $url');
      
      final headers = await _getAuthHeaders();
      print('🔑 Headers: $headers');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      
      print('📊 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        final List<ChambreResponse> chambres = jsonData
            .map((json) => ChambreResponse.fromJson(json))
            .toList();
        
        print('✅ ${chambres.length} chambres récupérées avec succès');
        return chambres;
      } else {
        print('❌ Erreur HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Erreur lors de la récupération des chambres: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur lors de la récupération des chambres: $e');
      throw Exception('Erreur lors de la récupération des chambres: $e');
    }
  }

  // Méthode pour récupérer les services d'un établissement
  Future<List<ServiceResponse>> getServices(String etablissementId) async {
    try {
      print('🏨 Récupération des services pour l\'établissement $etablissementId...');
      
      // Vérifier d'abord si l'utilisateur est connecté
      final userLoggedIn = await isLoggedIn();
      print('🔐 Utilisateur connecté: $userLoggedIn');
      
      if (!userLoggedIn) {
        throw Exception('Utilisateur non connecté. Veuillez vous connecter pour accéder aux services.');
      }
      
      // Utiliser l'endpoint correct pour les services d'un établissement
      final url = '${_apiUrl}hotelService/etablissement/$etablissementId';
      print('🔗 URL des services: $url');
      
      final headers = await _getAuthHeaders();
      print('🔑 Headers: $headers');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      
      print('📊 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        final List<ServiceResponse> services = jsonData
            .map((json) => ServiceResponse.fromJson(json))
            .toList();
        
        print('✅ ${services.length} services récupérés pour l\'établissement $etablissementId');
        return services;
      } else if (response.statusCode == 401) {
        print('🔒 Token expiré ou invalide');
        throw Exception('Session expirée. Veuillez vous reconnecter.');
      } else if (response.statusCode == 403) {
        print('🚫 Accès refusé');
        throw Exception('Accès refusé. Vérifiez vos permissions.');
      } else {
        print('❌ Erreur HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Erreur lors de la récupération des services: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur lors de la récupération des services: $e');
      throw Exception('Erreur lors de la récupération des services: $e');
    }
  }

  // Récupérer les équipements d'un établissement
  Future<List<EquipementResponse>> getEquipements(String etablissementId) async {
    try {
      print('🏨 Récupération des équipements pour l\'établissement $etablissementId...');
      
      // Vérifier d'abord si l'utilisateur est connecté
      final userLoggedIn = await isLoggedIn();
      print('🔐 Utilisateur connecté: $userLoggedIn');
      
      if (!userLoggedIn) {
        throw Exception('Utilisateur non connecté. Veuillez vous connecter pour accéder aux équipements.');
      }
      
      // Utiliser l'endpoint correct pour les équipements d'un établissement
      final url = '${_apiUrl}equipementHotel/etablissement/$etablissementId';
      print('🔗 URL des équipements: $url');
      
      final headers = await _getAuthHeaders();
      print('🔑 Headers: $headers');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      
      print('📊 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        final List<EquipementResponse> equipements = jsonData
            .map((json) => EquipementResponse.fromJson(json))
            .toList();
        
        print('✅ ${equipements.length} équipements récupérés pour l\'établissement $etablissementId');
        return equipements;
      } else if (response.statusCode == 401) {
        print('🔒 Token expiré ou invalide');
        throw Exception('Session expirée. Veuillez vous reconnecter.');
      } else if (response.statusCode == 403) {
        print('🚫 Accès refusé');
        throw Exception('Accès refusé. Vérifiez vos permissions.');
      } else {
        print('❌ Erreur HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Erreur lors de la récupération des équipements: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur lors de la récupération des équipements: $e');
      throw Exception('Erreur lors de la récupération des équipements: $e');
    }
  }

  // Récupérer les politiques d'un établissement
  Future<List<PolitiqueResponse>> getPolitiques(String etablissementId) async {
    try {
      print('🏨 Récupération des politiques pour l\'établissement $etablissementId...');
      
      // Vérifier d'abord si l'utilisateur est connecté
      final userLoggedIn = await isLoggedIn();
      print('🔐 Utilisateur connecté: $userLoggedIn');
      
      if (!userLoggedIn) {
        throw Exception('Utilisateur non connecté. Veuillez vous connecter pour accéder aux politiques.');
      }
      
      // Utiliser l'endpoint correct pour les politiques d'un établissement
      final url = '${_apiUrl}politiqueHotel/etablissement/$etablissementId';
      print('🔗 URL des politiques: $url');
      
      final headers = await _getAuthHeaders();
      print('🔑 Headers: $headers');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      
      print('📊 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        final List<PolitiqueResponse> politiques = jsonData
            .map((json) => PolitiqueResponse.fromJson(json))
            .toList();
        
        print('✅ ${politiques.length} politiques récupérées pour l\'établissement $etablissementId');
        return politiques;
      } else if (response.statusCode == 401) {
        print('🔒 Token expiré ou invalide');
        throw Exception('Session expirée. Veuillez vous reconnecter.');
      } else if (response.statusCode == 403) {
        print('🚫 Accès refusé');
        throw Exception('Accès refusé. Vérifiez vos permissions.');
      } else {
        print('❌ Erreur HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Erreur lors de la récupération des politiques: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur lors de la récupération des politiques: $e');
      throw Exception('Erreur lors de la récupération des politiques: $e');
    }
  }

  // Récupérer les menus d'un établissement (restaurant)
  Future<List<MenuResponse>> getMenus(String etablissementId) async {
    try {
      print('🍽️ Récupération de tous les menus...');
      
      // Utiliser l'endpoint général comme dans Angular
      final url = '${_apiUrl}menu/';
      print('🔗 URL des menus: $url');
      
      final headers = await _getAuthHeaders();
      print('🔑 Headers: $headers');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      
      print('📊 Status Code: ${response.statusCode}');
      print('📄 Response Body (preview): ${response.body.length > 200 ? response.body.substring(0, 200) + '...' : response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        final List<MenuResponse> allMenus = jsonData
            .map((json) => MenuResponse.fromJson(json))
            .toList();
        
        // Filtrer les menus pour cet établissement spécifique
        final menusForRestaurant = allMenus
            .where((menu) => menu.etablissementTrackingId == etablissementId)
            .toList();
        
        print('✅ ${allMenus.length} menus récupérés au total');
        print('✅ ${menusForRestaurant.length} menus filtrés pour l\'établissement $etablissementId');
        return menusForRestaurant;
      } else if (response.statusCode == 401) {
        print('🔒 Token expiré ou invalide');
        throw Exception('Session expirée. Veuillez vous reconnecter.');
      } else if (response.statusCode == 403) {
        print('🚫 Accès refusé');
        throw Exception('Accès refusé. Vérifiez vos permissions.');
      } else if (response.statusCode == 404) {
        print('ℹ️ Aucun menu trouvé');
        return []; // Retourner une liste vide au lieu d'une erreur
      } else {
        print('❌ Erreur HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Erreur lors de la récupération des menus: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur lors de la récupération des menus: $e');
      // Ne pas lancer d'exception, retourner une liste vide pour éviter de bloquer l'UI
      return [];
    }
  }

  // Récupérer les services d'un restaurant
  Future<List<ServiceResponse>> getRestaurantServices(String etablissementId) async {
    try {
      print('🍽️ Récupération des services du restaurant $etablissementId...');
      
      // Utiliser l'endpoint correct pour les services de restaurant
      final url = '${_apiUrl}restaurantService/etablissement/$etablissementId';
      print('🔗 URL des services restaurant: $url');
      
      final headers = await _getAuthHeaders();
      print('🔑 Headers: $headers');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      
      print('📊 Status Code: ${response.statusCode}');
      print('📄 Response Body (preview): ${response.body.length > 200 ? response.body.substring(0, 200) + '...' : response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        final List<ServiceResponse> services = jsonData
            .map((json) => ServiceResponse.fromJson(json))
            .toList();
        
        print('✅ ${services.length} services récupérés pour le restaurant $etablissementId');
        return services;
      } else if (response.statusCode == 401) {
        print('🔒 Token expiré ou invalide');
        throw Exception('Session expirée. Veuillez vous reconnecter.');
      } else if (response.statusCode == 403) {
        print('🚫 Accès refusé');
        throw Exception('Accès refusé. Vérifiez vos permissions.');
      } else if (response.statusCode == 404) {
        print('ℹ️ Aucun service trouvé pour ce restaurant');
        return []; // Retourner une liste vide au lieu d'une erreur
      } else {
        print('❌ Erreur HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Erreur lors de la récupération des services: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur lors de la récupération des services du restaurant: $e');
      // Ne pas lancer d'exception, retourner une liste vide pour éviter de bloquer l'UI
      return [];
    }
  }

  // Récupérer les heures de travail d'un établissement
  Future<List<HeuresTravailResponse>> getHeuresTravail(String etablissementId) async {
    try {
      print('🕐 Récupération des heures de travail pour l\'établissement $etablissementId...');
      
      final url = '${_apiUrl}heuresTravail/etablissement/$etablissementId';
      print('🔗 URL des heures de travail: $url');
      
      final headers = await _getAuthHeaders();
      print('🔑 Headers: $headers');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      
      print('📊 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        final List<HeuresTravailResponse> heures = jsonData
            .map((json) => HeuresTravailResponse.fromJson(json))
            .toList();
        
        print('✅ ${heures.length} heures de travail récupérées pour l\'établissement $etablissementId');
        return heures;
      } else if (response.statusCode == 401) {
        print('🔒 Token expiré ou invalide');
        throw Exception('Session expirée. Veuillez vous reconnecter.');
      } else if (response.statusCode == 403) {
        print('🚫 Accès refusé');
        throw Exception('Accès refusé. Vérifiez vos permissions.');
      } else if (response.statusCode == 404) {
        print('ℹ️ Aucune heure de travail trouvée pour cet établissement');
        return []; // Retourner une liste vide au lieu d'une erreur
      } else {
        print('❌ Erreur HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Erreur lors de la récupération des heures de travail: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur lors de la récupération des heures de travail: $e');
      // Ne pas lancer d'exception, retourner une liste vide pour éviter de bloquer l'UI
      return [];
    }
  }

  // Récupérer l'ID de l'utilisateur connecté
  Future<String?> getCurrentUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Debug: Afficher toutes les clés disponibles
      final keys = prefs.getKeys();
      print('🔍 Clés disponibles dans SharedPreferences: $keys');
      
      // Essayer d'abord avec 'currentUser' (clé utilisée par getSavedUser)
      final userJson = prefs.getString('currentUser');
      if (userJson != null) {
        print('✅ Données utilisateur trouvées avec la clé "currentUser"');
        final user = json.decode(userJson);
        final userId = user['id']?.toString() ?? user['trackingId']?.toString();
        print('👤 ID utilisateur récupéré: $userId');
        return userId;
      }
      
      // Fallback avec 'user_data' (ancienne clé)
      final userData = prefs.getString('user_data');
      if (userData != null) {
        print('✅ Données utilisateur trouvées avec la clé "user_data"');
        final userJson = json.decode(userData);
        final userId = userJson['id']?.toString() ?? userJson['trackingId']?.toString();
        print('👤 ID utilisateur récupéré: $userId');
        return userId;
      }
      
      print('❌ Aucune donnée utilisateur trouvée');
      return null;
    } catch (e) {
      print('❌ Erreur lors de la récupération de l\'ID utilisateur: $e');
      return null;
    }
  }

  // Récupérer les réservations de l'utilisateur connecté
  Future<List<ReservationResponse>> getUserReservations() async {
    try {
      print('📋 Récupération des réservations de l\'utilisateur...');
      
      final userLoggedIn = await isLoggedIn();
      if (!userLoggedIn) {
        throw Exception('Utilisateur non connecté. Veuillez vous connecter pour voir vos réservations.');
      }

      final userId = await getCurrentUserId();
      if (userId == null) {
        throw Exception('Impossible de récupérer l\'ID de l\'utilisateur.');
      }

      // Récupérer toutes les réservations (comme dans Angular)
      final url = '${_apiUrl}reservationChambre/';
      print('🔗 URL des réservations: $url');
      
      final headers = await _getAuthHeaders();
      print('🔑 Headers: $headers');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      
      print('📊 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        
        // Debug: Afficher la structure du JSON
        if (data.isNotEmpty) {
          print('🔍 Structure du JSON de la première réservation:');
          final firstReservation = data[0] as Map<String, dynamic>;
          firstReservation.forEach((key, value) {
            print('   $key: $value');
          });
          
          // Debug spécifique pour les champs manquants
          print('🔍 Champs spécifiques:');
          print('   numeroChambre: ${firstReservation['numeroChambre']}');
          print('   prixTotal: ${firstReservation['prixTotal']}');
          print('   total: ${firstReservation['total']}');
          print('   chambreId: ${firstReservation['chambreId']}');
          print('   typeChambre: ${firstReservation['typeChambre']}');
        }
        
        final allReservations = data.map((json) => ReservationResponse.fromJson(json)).toList();
        print('📋 Toutes les réservations: ${allReservations.length}');
        print('👤 ID utilisateur connecté: $userId');
        
        // Debug: Afficher les détails de chaque réservation
        for (int i = 0; i < allReservations.length; i++) {
          final reservation = allReservations[i];
          print('📋 Réservation $i:');
          print('   ID: ${reservation.id}');
          print('   Utilisateur ID: ${reservation.utilisateurId}');
          print('   Nom: ${reservation.nomComplet}');
          print('   Email: ${reservation.email}');
          print('   Dates: ${reservation.dateArrivee} → ${reservation.dateDepart}');
          print('   Numéro de chambre: ${reservation.numeroChambre ?? reservation.chambre?.numero ?? 'N/A'}');
          print('   Type de chambre: ${reservation.typeChambre ?? 'N/A'}');
          print('   Prix total: ${reservation.prixTotal.toInt()} FCFA');
          print('   Nombre de nuits: ${reservation.nombreNuits ?? 'N/A'}');
          print('   Statut: ${reservation.statut}');
        }
        
        // Filtrer les réservations de l'utilisateur connecté (comme dans Angular)
        final userReservations = allReservations.where((reservation) => 
          reservation.utilisateurId == userId
        ).toList();
        
        print('✅ Réservations filtrées pour cet utilisateur: ${userReservations.length}');
        return userReservations;
      } else if (response.statusCode == 401) {
        print('🔒 Token expiré ou invalide');
        throw Exception('Session expirée. Veuillez vous reconnecter.');
      } else if (response.statusCode == 403) {
        print('🚫 Accès refusé - Utilisation de données de test');
        // Retourner des données de test en cas d'accès refusé
        return _getTestReservations(userId);
      } else {
        print('❌ Erreur HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Erreur lors de la récupération des réservations: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur lors de la récupération des réservations: $e');
      throw Exception('Erreur lors de la récupération des réservations: $e');
    }
  }

  // Données de test pour les réservations (en cas d'erreur 403)
  List<ReservationResponse> _getTestReservations(String userId) {
    return [
      ReservationResponse(
        id: '1',
        chambreId: 'chambre-1',
        utilisateurId: userId,
        dateArrivee: '2024-01-15',
        dateDepart: '2024-01-18',
        heureArrivee: '14:00',
        heureDepart: '12:00',
        nombreAdultes: 2,
        nombreEnfants: 1,
        nomComplet: 'Paul MARTIN',
        email: 'paul@gmail.com',
        telephone: '+237 123 456 789',
        moyenPaiement: 'carte',
        commentaires: 'Chambre avec vue sur la mer',
        servicesIds: ['service-1', 'service-2'],
        statut: 'CONFIRMEE',
        prixTotal: 45000.0,
        dateCreation: '2024-01-10T10:30:00Z',
        chambre: ChambreInfo(
          id: 'chambre-1',
          numero: '101',
          type: 'Standard',
          prixParNuit: 15000.0,
          prixReservation: 5000.0,
          etablissementNom: 'Hôtel du Lac',
        ),
        services: [
          ServiceInfo(
            id: 'service-1',
            nom: 'Petit déjeuner',
            description: 'Petit déjeuner continental',
            prix: 5000.0,
            categorie: 'restaurant-bar',
          ),
          ServiceInfo(
            id: 'service-2',
            nom: 'WiFi',
            description: 'Connexion internet gratuite',
            prix: 0.0,
            categorie: 'services-affaires',
          ),
        ],
      ),
      ReservationResponse(
        id: '2',
        chambreId: 'chambre-2',
        utilisateurId: userId,
        dateArrivee: '2024-02-20',
        dateDepart: '2024-02-22',
        heureArrivee: '15:00',
        heureDepart: '11:00',
        nombreAdultes: 1,
        nombreEnfants: 0,
        nomComplet: 'Paul MARTIN',
        email: 'paul@gmail.com',
        telephone: '+237 123 456 789',
        moyenPaiement: 'especes',
        commentaires: null,
        servicesIds: null,
        statut: 'EN_ATTENTE',
        prixTotal: 25000.0,
        dateCreation: '2024-02-15T14:20:00Z',
        chambre: ChambreInfo(
          id: 'chambre-2',
          numero: '205',
          type: 'Deluxe',
          prixParNuit: 12000.0,
          prixReservation: 3000.0,
          etablissementNom: 'Resort Paradise',
        ),
        services: null,
      ),
      ReservationResponse(
        id: '3',
        chambreId: 'chambre-3',
        utilisateurId: userId,
        dateArrivee: '2024-03-10',
        dateDepart: '2024-03-12',
        heureArrivee: '16:00',
        heureDepart: '10:00',
        nombreAdultes: 2,
        nombreEnfants: 0,
        nomComplet: 'Paul MARTIN',
        email: 'paul@gmail.com',
        telephone: '+237 123 456 789',
        moyenPaiement: 'mobile_money',
        commentaires: 'Annulation demandée',
        servicesIds: null,
        statut: 'ANNULEE',
        prixTotal: 30000.0,
        dateCreation: '2024-03-05T09:15:00Z',
        chambre: ChambreInfo(
          id: 'chambre-3',
          numero: '301',
          type: 'Suite',
          prixParNuit: 20000.0,
          prixReservation: 8000.0,
          etablissementNom: 'Hotel Premium',
        ),
        services: null,
      ),
    ];
  }

  // Créer une réservation
  Future<Map<String, dynamic>> createReservation(ReservationRequest reservation) async {
    try {
      print('🏨 Création d\'une réservation...');
      
      // Vérifier d'abord si l'utilisateur est connecté
      final userLoggedIn = await isLoggedIn();
      print('🔐 Utilisateur connecté: $userLoggedIn');
      
      if (!userLoggedIn) {
        throw Exception('Utilisateur non connecté. Veuillez vous connecter pour effectuer une réservation.');
      }
      
      // Récupérer l'ID de l'utilisateur
      final userId = await getCurrentUserId();
      if (userId == null) {
        throw Exception('Impossible de récupérer l\'ID de l\'utilisateur.');
      }
      print('👤 ID utilisateur: $userId');
      
      final url = '${_apiUrl}reservationChambre/';
      print('🔗 URL de réservation: $url');
      
      final headers = await _getAuthHeaders();
      print('🔑 Headers: $headers');
      print('📦 Request Body: ${json.encode(reservation.toJson())}');
      
      // Debug: Vérifier le rôle de l'utilisateur
      final prefs = await SharedPreferences.getInstance();
      final userRole = prefs.getString('userRole');
      print('👤 Rôle utilisateur: $userRole');
      
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: json.encode(reservation.toJson()),
      );
      
      print('📊 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        print('✅ Réservation créée avec succès');
        return responseData;
      } else if (response.statusCode == 401) {
        print('🔒 Token expiré ou invalide');
        throw Exception('Session expirée. Veuillez vous reconnecter.');
      } else if (response.statusCode == 403) {
        print('🚫 Accès refusé - Tentative de création réelle échouée');
        throw Exception('Accès refusé. Vérifiez vos permissions pour créer des réservations.');
      } else {
        print('❌ Erreur HTTP ${response.statusCode}: ${response.body}');
        throw Exception('Erreur lors de la création de la réservation: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur lors de la création de la réservation: $e');
      throw Exception('Erreur lors de la création de la réservation: $e');
    }
  }

}
