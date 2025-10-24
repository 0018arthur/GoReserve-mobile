import 'package:flutter/material.dart';
import '../models/etablissement_response.dart';
import '../models/chambre_response.dart';
import '../models/equipement_response.dart';
import '../models/politique_response.dart';
import '../models/service_response.dart';
import '../services/api_service.dart';
import '../config/api_config.dart';
import 'chambre_detail_page.dart';

class HotelDetailPage extends StatefulWidget {
  final EtablissementResponse hotel;

  const HotelDetailPage({
    super.key,
    required this.hotel,
  });

  @override
  State<HotelDetailPage> createState() => _HotelDetailPageState();
}

class _HotelDetailPageState extends State<HotelDetailPage> with SingleTickerProviderStateMixin {
  int currentImageIndex = 0;
  final PageController _imageController = PageController();
  late TabController _tabController;
  
  // Variables pour les chambres
  List<ChambreResponse> chambres = [];
  List<ChambreResponse> filteredChambres = [];
  bool isLoadingChambres = false;
  String? errorChambres;
  String searchQuery = '';
  String selectedType = 'Tous les types';
  String selectedEtat = 'Tous les états';
  String selectedVue = 'Toutes les vues';

  // Variables pour les services
  List<ServiceResponse> services = [];
  List<ServiceResponse> filteredServices = [];
  bool isLoadingServices = false;
  String? errorServices;
  
  // Filtres pour les services
  String selectedCategory = '';
  String selectedStatus = '';
  String serviceSearchQuery = '';

  // Variables pour les équipements
  List<EquipementResponse> equipements = [];
  List<EquipementResponse> filteredEquipements = [];
  bool isLoadingEquipements = false;
  String? errorEquipements;
  
  // Filtres pour les équipements
  String equipementSearchQuery = '';
  String selectedEquipementCategory = '';

  // Variables pour les politiques
  List<PolitiqueResponse> politiques = [];
  List<PolitiqueResponse> filteredPolitiques = [];
  bool isLoadingPolitiques = false;
  String? errorPolitiques;
  
  // Filtres pour les politiques
  String politiqueSearchQuery = '';
  String selectedPolitiqueCategory = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _tabController.addListener(() {
      if (_tabController.index == 1 && chambres.isEmpty) {
        // Charger les chambres quand l'onglet Chambres est sélectionné
        _loadChambres();
      }
      if (_tabController.index == 2 && services.isEmpty) {
        // Charger les services quand l'onglet Services est sélectionné
        _loadServices();
      }
      if (_tabController.index == 3 && equipements.isEmpty) {
        // Charger les équipements quand l'onglet Équipements est sélectionné
        _loadEquipements();
      }
      if (_tabController.index == 5 && politiques.isEmpty) {
        // Charger les politiques quand l'onglet Politiques est sélectionné
        _loadPolitiques();
      }
    });
  }

  @override
  void dispose() {
    _imageController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // AppBar avec image de fond
          _buildSliverAppBar(),
          
          // Tabs
          SliverToBoxAdapter(
            child: _buildTabBar(),
          ),
          
          // Contenu des tabs
          SliverToBoxAdapter(
            child: _buildTabContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Image de fond
            widget.hotel.imagesEtablissement.isNotEmpty
                ? Image.network(
                    _buildImageUrl(widget.hotel.imagesEtablissement.first),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildDefaultImage();
                    },
                  )
                : _buildDefaultImage(),
            // Overlay sombre
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),
            // Contenu de l'AppBar
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.hotel.nom,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.hotel.localisation,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5143D9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.hotel.categorie,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.share, color: Colors.white),
          onPressed: () {
            // TODO: Implémenter le partage
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Fonctionnalité de partage à venir'),
                backgroundColor: Color(0xFF5143D9),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(left: 0),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: const Color(0xFF5143D9),
        labelColor: const Color(0xFF5143D9),
        unselectedLabelColor: const Color(0xFF747579),
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        labelPadding: const EdgeInsets.only(left: 23, right: 16),
        tabs: const [
          Tab(
            icon: Icon(Icons.hotel, size: 16),
            text: 'Informations',
          ),
          Tab(
            icon: Icon(Icons.bed, size: 16),
            text: 'Chambres',
          ),
          Tab(
            icon: Icon(Icons.room_service, size: 16),
            text: 'Services',
          ),
          Tab(
            icon: Icon(Icons.wifi, size: 16),
            text: 'Équipements',
          ),
          Tab(
            icon: Icon(Icons.calendar_today, size: 16),
            text: 'Réservations',
          ),
          Tab(
            icon: Icon(Icons.policy, size: 16),
            text: 'Politiques',
          ),
        ],
        onTap: (index) {
          // Gestion du changement d'onglet si nécessaire
        },
      ),
    );
  }

  Widget _buildTabContent() {
    return SizedBox(
      height: MediaQuery.of(context).size.height - 200, // Hauteur dynamique basée sur l'écran
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildInformationsTab(),
          _buildChambresTab(),
          _buildServicesTab(),
          _buildEquipementsTab(),
          _buildReservationsTab(),
          _buildPolitiquesTab(),
        ],
      ),
    );
  }

  Widget _buildInformationsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageGallery(),
          const SizedBox(height: 20),
          _buildHotelOverview(),
          const SizedBox(height: 20),
          _buildContactInfo(),
          const SizedBox(height: 20),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Future<void> _loadChambres() async {
    if (isLoadingChambres) return;
    
    setState(() {
      isLoadingChambres = true;
      errorChambres = null;
    });

    try {
      final allChambres = await ApiService().getChambres();
      // Filtrer les chambres pour cet hôtel spécifique
      final hotelChambres = allChambres.where((chambre) => 
        chambre.etablissementTrackingId == widget.hotel.trackingId
      ).toList();
      
      setState(() {
        chambres = hotelChambres;
        filteredChambres = hotelChambres;
        isLoadingChambres = false;
      });
    } catch (e) {
      setState(() {
        errorChambres = 'Erreur lors du chargement des chambres: $e';
        isLoadingChambres = false;
      });
    }
  }

  Future<void> _loadServices() async {
    if (isLoadingServices) return;
    
    // Vérifier d'abord si l'utilisateur est connecté
    final isLoggedIn = await ApiService().isLoggedIn();
    if (!isLoggedIn) {
      setState(() {
        errorServices = 'Vous devez être connecté pour voir les services';
        isLoadingServices = false;
      });
      return;
    }
    
    setState(() {
      isLoadingServices = true;
      errorServices = null;
    });

    try {
      final hotelServices = await ApiService().getServices(widget.hotel.trackingId);
      
      setState(() {
        services = hotelServices;
        filteredServices = hotelServices;
        isLoadingServices = false;
      });
    } catch (e) {
      setState(() {
        errorServices = 'Erreur lors du chargement des services: $e';
        isLoadingServices = false;
      });
    }
  }

  void _filterChambres() {
    setState(() {
      filteredChambres = chambres.where((chambre) {
        // Filtrage par recherche
        bool matchesSearch = searchQuery.isEmpty ||
            chambre.numero.toString().contains(searchQuery) ||
            chambre.type.toLowerCase().contains(searchQuery.toLowerCase()) ||
            chambre.description.toLowerCase().contains(searchQuery.toLowerCase());
        
        // Filtrage par type
        bool matchesType = selectedType == 'Tous les types' ||
            chambre.type == selectedType;
        
        // Filtrage par état
        bool matchesEtat = selectedEtat == 'Tous les états' ||
            chambre.etat == selectedEtat;
        
        // Filtrage par vue
        bool matchesVue = selectedVue == 'Toutes les vues' ||
            chambre.vue == selectedVue;
        
        return matchesSearch && matchesType && matchesEtat && matchesVue;
      }).toList();
    });
  }

  Widget _buildChambresTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec nombre de chambres
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Chambres de l\'hôtel',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B0A12),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF5143D9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${chambres.length} chambre(s)',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Filtres
          _buildChambreFilters(),
          const SizedBox(height: 20),
          
          // Contenu des chambres
          if (isLoadingChambres)
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
              ),
            )
          else if (errorChambres != null)
            _buildErrorWidget(errorChambres!)
          else if (filteredChambres.isEmpty)
            _buildEmptyChambresWidget()
          else
            _buildChambresGrid(),
        ],
      ),
    );
  }

  Widget _buildChambreFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Ajout pour éviter l'expansion
        children: [
          // Barre de recherche
          TextField(
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
              _filterChambres();
            },
            decoration: InputDecoration(
              hintText: 'Rechercher une chambre...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF747579)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFDFDFE3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFDFDFE3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF5143D9)),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),
          // Filtres - Disposition en deux rangées pour éviter le débordement horizontal
          Column(
            children: [
              // Première rangée : Type et État
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Type de chambre',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        isDense: true,
                      ),
                      items: [
                        'Tous les types',
                        'Standard',
                        'Deluxe',
                        'Suite',
                        'Présidentielle',
                        'Familiale',
                        'Double',
                        'Simple',
                        'Twin',
                        'Executive',
                        'Junior Suite',
                      ].map((type) => DropdownMenuItem(
                        value: type,
                        child: Text(
                          type,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      )).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedType = value!;
                        });
                        _filterChambres();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedEtat,
                      decoration: const InputDecoration(
                        labelText: 'État',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        isDense: true,
                      ),
                      items: [
                        'Tous les états',
                        'Disponible',
                        'Occupée',
                        'En maintenance',
                        'En nettoyage',
                        'Hors service',
                        'Réservée',
                      ].map((etat) => DropdownMenuItem(
                        value: etat,
                        child: Text(
                          etat,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      )).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedEtat = value!;
                        });
                        _filterChambres();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Deuxième rangée : Vue et Reset
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedVue,
                      decoration: const InputDecoration(
                        labelText: 'Vue',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        isDense: true,
                      ),
                      items: [
                        'Toutes les vues',
                        'Mer',
                        'Montagne',
                        'Ville',
                        'Jardin',
                        'Piscine',
                        'Cour',
                      ].map((vue) => DropdownMenuItem(
                        value: vue,
                        child: Text(
                          vue,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      )).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedVue = value!;
                        });
                        _filterChambres();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Bouton de réinitialisation
                  SizedBox(
                    width: 100,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          searchQuery = '';
                          selectedType = 'Tous les types';
                          selectedEtat = 'Tous les états';
                          selectedVue = 'Toutes les vues';
                        });
                        _filterChambres();
                      },
                      icon: const Icon(Icons.refresh, size: 14),
                      label: const Text('Reset', style: TextStyle(fontSize: 10)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF5143D9),
                        side: const BorderSide(color: Color(0xFF5143D9)),
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Color(0xFF747579),
          ),
          const SizedBox(height: 16),
          Text(
            error,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF747579),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadChambres,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5143D9),
              foregroundColor: Colors.white,
            ),
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesErrorWidget(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Color(0xFF747579),
          ),
          const SizedBox(height: 16),
          Text(
            error,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF747579),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _loadServices,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5143D9),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Réessayer'),
              ),
              if (error.contains('connecté'))
                const SizedBox(width: 16),
              if (error.contains('connecté'))
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/login');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Se connecter'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyChambresWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.bed,
            size: 64,
            color: Color(0xFF747579),
          ),
          const SizedBox(height: 16),
          Text(
            searchQuery.isNotEmpty || selectedType != 'Tous les types' || 
            selectedEtat != 'Tous les états' || selectedVue != 'Toutes les vues'
                ? 'Aucune chambre trouvée pour votre recherche'
                : 'Aucune chambre disponible pour cet hôtel',
            style: const TextStyle(
              fontSize: 18,
              color: Color(0xFF747579),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          if (searchQuery.isNotEmpty || selectedType != 'Tous les types' || 
              selectedEtat != 'Tous les états' || selectedVue != 'Toutes les vues') ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                setState(() {
                  searchQuery = '';
                  selectedType = 'Tous les types';
                  selectedEtat = 'Tous les états';
                  selectedVue = 'Toutes les vues';
                });
                _filterChambres();
              },
              child: const Text('Réinitialiser les filtres'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyServicesWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.room_service,
            size: 64,
            color: Color(0xFF747579),
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucun service disponible pour cet hôtel',
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFF747579),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildServiceFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Ajout pour éviter l'expansion
        children: [
          // Barre de recherche
          TextField(
            onChanged: (value) {
              setState(() {
                serviceSearchQuery = value;
              });
              _filterServices();
            },
            decoration: InputDecoration(
              hintText: 'Rechercher un service...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF747579)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFDFDFE3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFDFDFE3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF5143D9)),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),
          // Filtres - Disposition verticale pour éviter le débordement horizontal
          Column(
            children: [
              // Filtre Catégorie
              DropdownButtonFormField<String>(
                      value: selectedCategory.isEmpty ? 'Toutes les catégories' : selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Catégorie',
                        border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        isDense: true,
                      ),
                      items: [
                        'Toutes les catégories',
                        'Bien-être & Spa',
                        'Restaurant & Bar',
                        'Transport',
                        'Services d\'affaires',
                        'Loisirs & Divertissement',
                        'Conciergerie',
                        'Autre',
                      ].map((categorie) => DropdownMenuItem(
                        value: categorie,
                        child: Text(
                          categorie,
                          overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                        ),
                      )).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategory = value == 'Toutes les catégories' ? '' : value!.toLowerCase().replaceAll(' ', '-').replaceAll('&', 'et').replaceAll('\'', '');
                        });
                        _filterServices();
                      },
              ),
              const SizedBox(height: 8),
                  // Bouton de réinitialisation
                  SizedBox(
                width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          serviceSearchQuery = '';
                          selectedCategory = '';
                        });
                        _filterServices();
                      },
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Réinitialiser les filtres'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF5143D9),
                        side: const BorderSide(color: Color(0xFF5143D9)),
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      ),
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServicesList() {
    return Column(
      children: filteredServices.map((service) => _buildServiceCard(service)).toList(),
    );
  }

  Widget _buildServiceCard(ServiceResponse service) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Icône du service
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: service.statut == 'ACTIF' 
                      ? const Color(0xFF5143D9).withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getServiceIcon(service.categorie),
                  color: service.statut == 'ACTIF' 
                      ? const Color(0xFF5143D9)
                      : Colors.grey,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              // Informations du service
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.nom,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B0A12),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getCategoryName(service.categorie),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF5143D9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Badge de statut
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: service.statut == 'ACTIF' ? Colors.green : Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  service.statut,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Description
          Text(
            service.description,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF747579),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          // Prix et disponibilité
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF5143D9).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  service.prix > 0 ? '${service.prix.toInt()} FCFA' : 'GRATUIT',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5143D9),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: service.disponible ? Colors.green : Colors.grey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  service.disponible ? 'Disponible' : 'Indisponible',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Bouton pour voir le contenu complet
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showServiceDetails(service),
              icon: const Icon(Icons.visibility, size: 16),
              label: const Text('Voir le contenu complet'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF5143D9),
                side: const BorderSide(color: Color(0xFF5143D9)),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getServiceIcon(String categorie) {
    switch (categorie.toLowerCase()) {
      case 'bien-etre-spa':
        return Icons.spa;
      case 'restaurant-bar':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_car;
      case 'services-affaires':
        return Icons.business;
      case 'loisirs-divertissement':
        return Icons.sports_esports;
      case 'conciergerie':
        return Icons.support_agent;
      case 'autre':
      default:
        return Icons.room_service;
    }
  }

  String _getCategoryName(String categorie) {
    switch (categorie.toLowerCase()) {
      case 'bien-etre-spa':
        return 'Bien-être & Spa';
      case 'restaurant-bar':
        return 'Restaurant & Bar';
      case 'transport':
        return 'Transport';
      case 'services-affaires':
        return 'Services d\'affaires';
      case 'loisirs-divertissement':
        return 'Loisirs & Divertissement';
      case 'conciergerie':
        return 'Conciergerie';
      case 'autre':
      default:
        return 'Autre';
    }
  }

  void _filterServices() {
    setState(() {
      filteredServices = services.where((service) {
        // Filtre par catégorie
        if (selectedCategory.isNotEmpty && service.categorie != selectedCategory) {
          return false;
        }
        
        // Filtre par recherche
        if (serviceSearchQuery.isNotEmpty) {
          final query = serviceSearchQuery.toLowerCase();
          return service.nom.toLowerCase().contains(query) ||
                 service.description.toLowerCase().contains(query);
        }
        
        return true;
      }).toList();
    });
  }

  Future<void> _loadEquipements() async {
    if (isLoadingEquipements) return;
    
    // Vérifier d'abord si l'utilisateur est connecté
    final isLoggedIn = await ApiService().isLoggedIn();
    if (!isLoggedIn) {
      setState(() {
        errorEquipements = 'Vous devez être connecté pour voir les équipements';
        isLoadingEquipements = false;
      });
      return;
    }
    
    setState(() {
      isLoadingEquipements = true;
      errorEquipements = null;
    });

    try {
      final hotelEquipements = await ApiService().getEquipements(widget.hotel.trackingId);
      
      setState(() {
        equipements = hotelEquipements;
        filteredEquipements = hotelEquipements;
        isLoadingEquipements = false;
      });
    } catch (e) {
      setState(() {
        errorEquipements = 'Erreur lors du chargement des équipements: $e';
        isLoadingEquipements = false;
      });
    }
  }

  void _filterEquipements() {
    setState(() {
      filteredEquipements = equipements.where((equipement) {
        // Filtre par catégorie
        if (selectedEquipementCategory.isNotEmpty && equipement.categorie != selectedEquipementCategory) {
          return false;
        }
        
        // Filtre par recherche
        if (equipementSearchQuery.isNotEmpty) {
          final query = equipementSearchQuery.toLowerCase();
          return equipement.nom.toLowerCase().contains(query) ||
                 (equipement.description?.toLowerCase().contains(query) ?? false);
        }
        
        return true;
      }).toList();
    });
  }

  Future<void> _loadPolitiques() async {
    if (isLoadingPolitiques) return;
    
    // Vérifier d'abord si l'utilisateur est connecté
    final isLoggedIn = await ApiService().isLoggedIn();
    if (!isLoggedIn) {
      setState(() {
        errorPolitiques = 'Vous devez être connecté pour voir les politiques';
        isLoadingPolitiques = false;
      });
      return;
    }
    
    setState(() {
      isLoadingPolitiques = true;
      errorPolitiques = null;
    });

    try {
      final hotelPolitiques = await ApiService().getPolitiques(widget.hotel.trackingId);
      
      setState(() {
        politiques = hotelPolitiques;
        filteredPolitiques = hotelPolitiques;
        isLoadingPolitiques = false;
      });
    } catch (e) {
      setState(() {
        errorPolitiques = 'Erreur lors du chargement des politiques: $e';
        isLoadingPolitiques = false;
      });
    }
  }

  void _filterPolitiques() {
    setState(() {
      filteredPolitiques = politiques.where((politique) {
        // Filtre par catégorie
        if (selectedPolitiqueCategory.isNotEmpty && politique.categorie != selectedPolitiqueCategory) {
          return false;
        }
        
        // Filtre par recherche
        if (politiqueSearchQuery.isNotEmpty) {
          final query = politiqueSearchQuery.toLowerCase();
          return politique.titre.toLowerCase().contains(query) ||
                 politique.description.toLowerCase().contains(query) ||
                 politique.contenu.toLowerCase().contains(query);
        }
        
        return true;
      }).toList();
    });
  }

  Widget _buildChambresGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75, // Significativement augmenté pour donner beaucoup plus d'espace et éviter le débordement de 7.6 pixels
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: filteredChambres.length,
      itemBuilder: (context, index) {
        return _buildChambreCard(filteredChambres[index]);
      },
    );
  }

  Widget _buildChambreCard(ChambreResponse chambre) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChambreDetailPage(chambre: chambre),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Image de la chambre
            Expanded(
              flex: 3, // Réduit pour diminuer l'espace de l'image
              child: Container(
                width: double.infinity,
                color: const Color(0xFFF8F9FA),
                child: chambre.images.isNotEmpty
                    ? Image.network(
                        _buildImageUrl(chambre.images.first),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildDefaultChambreImage();
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
                            ),
                          );
                        },
                      )
                    : _buildDefaultChambreImage(),
              ),
            ),
            // Informations de la chambre
            Expanded(
              flex: 3, // Augmenté pour donner plus d'espace aux informations
              child: Container(
                padding: const EdgeInsets.all(6), // Augmenté pour une meilleure lisibilité
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end, // Pousse le contenu vers le bas
                  children: [
                    Text(
                      'Chambre ${chambre.numero}',
                      style: const TextStyle(
                        fontSize: 14, // Légèrement augmenté pour une meilleure lisibilité
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B0A12),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      chambre.type,
                      style: const TextStyle(
                        fontSize: 12, // Légèrement augmenté pour une meilleure lisibilité
                        color: Color(0xFF747579),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.people,
                                size: 12, // Légèrement augmenté pour une meilleure visibilité
                                color: Color(0xFF747579),
                              ),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(
                                  '${chambre.capacite} pers.',
                                  style: const TextStyle(
                                    fontSize: 10, // Légèrement augmenté pour une meilleure lisibilité
                                    color: Color(0xFF747579),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.square_foot,
                                size: 12, // Légèrement augmenté pour une meilleure visibilité
                                color: Color(0xFF747579),
                              ),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(
                                  '${chambre.surface.toInt()} m²',
                                  style: const TextStyle(
                                    fontSize: 10, // Légèrement augmenté pour une meilleure lisibilité
                                    color: Color(0xFF747579),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8), // Augmenté pour mieux séparer les sections
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '${chambre.prixParNuit.toInt()} FCFA',
                            style: const TextStyle(
                              fontSize: 12, // Légèrement augmenté pour une meilleure lisibilité
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF5143D9),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2), // Légèrement augmenté
                          decoration: BoxDecoration(
                            color: _getEtatColor(chambre.etat),
                            borderRadius: BorderRadius.circular(8), // Légèrement augmenté
                          ),
                          child: Text(
                            chambre.etat,
                            style: const TextStyle(
                              fontSize: 9, // Légèrement augmenté pour une meilleure lisibilité
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildDefaultChambreImage() {
    return Container(
      color: const Color(0xFFF8F9FA),
      child: const Center(
        child: Icon(
          Icons.bed,
          color: Color(0xFF747579),
          size: 48,
        ),
      ),
    );
  }

  Color _getEtatColor(String etat) {
    switch (etat.toLowerCase()) {
      case 'disponible':
        return Colors.green;
      case 'occupée':
        return Colors.red;
      case 'en maintenance':
        return Colors.orange;
      case 'en nettoyage':
        return Colors.blue;
      case 'hors service':
        return Colors.grey;
      case 'réservée':
        return Colors.purple;
      default:
        return const Color(0xFF747579);
    }
  }

  Widget _buildServicesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec nombre de services
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Services disponibles',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B0A12),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF5143D9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${filteredServices.length} service(s)',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Filtres
          _buildServiceFilters(),
          const SizedBox(height: 20),
          
          // Contenu des services
          if (isLoadingServices)
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
              ),
            )
          else if (errorServices != null)
            _buildServicesErrorWidget(errorServices!)
          else if (filteredServices.isEmpty)
            _buildEmptyServicesWidget()
          else
            _buildServicesList(),
        ],
      ),
    );
  }

  Widget _buildEquipementsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec nombre d'équipements
          Row(
            children: [
              Expanded(
                child: const Text(
            'Équipements de l\'hôtel',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF5143D9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${equipements.length} équipement(s)',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Filtres
          _buildEquipementFilters(),
          const SizedBox(height: 20),
          
          // Contenu des équipements
          if (isLoadingEquipements)
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
              ),
            )
          else if (errorEquipements != null)
            _buildEquipementsErrorWidget(errorEquipements!)
          else if (filteredEquipements.isEmpty)
            _buildEmptyEquipementsWidget()
          else
            _buildEquipementsList(),
        ],
      ),
    );
  }

  Widget _buildEquipementFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Barre de recherche
          TextField(
            onChanged: (value) {
              setState(() {
                equipementSearchQuery = value;
              });
              _filterEquipements();
            },
            decoration: InputDecoration(
              hintText: 'Rechercher un équipement...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF747579)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFDFDFE3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFDFDFE3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF5143D9)),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),
          // Filtre par catégorie
          DropdownButtonFormField<String>(
            value: selectedEquipementCategory.isEmpty ? 'Toutes les catégories' : selectedEquipementCategory,
            decoration: const InputDecoration(
              labelText: 'Catégorie',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              isDense: true,
            ),
            items: [
              'Toutes les catégories',
              'Électronique',
              'Mobilier',
              'Cuisine',
              'Nettoyage',
              'Sécurité',
              'Divertissement',
              'Sport & Fitness',
              'Autre',
            ].map((categorie) => DropdownMenuItem(
              value: categorie,
              child: Text(
                categorie,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            )).toList(),
            onChanged: (value) {
              setState(() {
                selectedEquipementCategory = value == 'Toutes les catégories' ? '' : value!;
              });
              _filterEquipements();
            },
          ),
          const SizedBox(height: 8),
          // Bouton de réinitialisation
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  equipementSearchQuery = '';
                  selectedEquipementCategory = '';
                });
                _filterEquipements();
              },
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Réinitialiser les filtres'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF5143D9),
                side: const BorderSide(color: Color(0xFF5143D9)),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquipementsList() {
    return Column(
      children: filteredEquipements.map((equipement) => _buildEquipementCard(equipement)).toList(),
    );
  }

  Widget _buildEquipementCard(EquipementResponse equipement) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Icône de l'équipement
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: equipement.statut == 'ACTIF' 
                      ? const Color(0xFF5143D9).withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getEquipementIcon(equipement.categorie),
                  color: equipement.statut == 'ACTIF' 
                      ? const Color(0xFF5143D9)
                      : Colors.grey,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              // Informations de l'équipement
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      equipement.nom,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B0A12),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      equipement.categorie,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF5143D9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Badge de statut
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: equipement.statut == 'ACTIF' ? Colors.green : Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  equipement.statut,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Description
          if (equipement.description != null && equipement.description!.isNotEmpty)
            Text(
              equipement.description!,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF747579),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 12),
          // Informations supplémentaires
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF5143D9).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Quantité: ${equipement.quantite}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5143D9),
                  ),
                ),
              ),
              const Spacer(),
              if (equipement.localisation != null && equipement.localisation!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on, size: 14, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text(
                        equipement.localisation!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Bouton pour voir le contenu complet
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showEquipementDetails(equipement),
              icon: const Icon(Icons.visibility, size: 16),
              label: const Text('Voir le contenu complet'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF5143D9),
                side: const BorderSide(color: Color(0xFF5143D9)),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getEquipementIcon(String categorie) {
    switch (categorie.toLowerCase()) {
      case 'électronique':
        return Icons.devices;
      case 'mobilier':
        return Icons.chair;
      case 'cuisine':
        return Icons.kitchen;
      case 'nettoyage':
        return Icons.cleaning_services;
      case 'sécurité':
        return Icons.security;
      case 'divertissement':
        return Icons.sports_esports;
      case 'sport & fitness':
        return Icons.fitness_center;
      case 'autre':
      default:
        return Icons.inventory;
    }
  }

  Widget _buildEquipementsErrorWidget(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Color(0xFF747579),
          ),
          const SizedBox(height: 16),
          Text(
            error,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF747579),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _loadEquipements,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5143D9),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Réessayer'),
              ),
              if (error.contains('connecté'))
                const SizedBox(width: 16),
              if (error.contains('connecté'))
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/login');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Se connecter'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyEquipementsWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.inventory,
            size: 64,
            color: Color(0xFF747579),
          ),
          const SizedBox(height: 16),
          Text(
            equipementSearchQuery.isNotEmpty || selectedEquipementCategory.isNotEmpty
                ? 'Aucun équipement trouvé pour votre recherche'
                : 'Aucun équipement disponible pour cet hôtel',
            style: const TextStyle(
              fontSize: 18,
              color: Color(0xFF747579),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          if (equipementSearchQuery.isNotEmpty || selectedEquipementCategory.isNotEmpty) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                setState(() {
                  equipementSearchQuery = '';
                  selectedEquipementCategory = '';
                });
                _filterEquipements();
              },
              child: const Text('Réinitialiser les filtres'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReservationsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Réservations',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Fonctionnalité des réservations à venir...',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF747579),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 20),
          _buildPlaceholderCard(
            Icons.calendar_today,
            'Gestion des réservations',
            'Cette fonctionnalité sera bientôt disponible pour gérer les réservations de l\'hôtel.',
          ),
        ],
      ),
    );
  }

  Widget _buildPolitiquesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec nombre de politiques
          Row(
            children: [
              Expanded(
                child: const Text(
            'Politiques de l\'hôtel',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF5143D9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${politiques.length} politique(s)',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Filtres
          _buildPolitiqueFilters(),
          const SizedBox(height: 20),
          
          // Contenu des politiques
          if (isLoadingPolitiques)
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
              ),
            )
          else if (errorPolitiques != null)
            _buildPolitiquesErrorWidget(errorPolitiques!)
          else if (filteredPolitiques.isEmpty)
            _buildEmptyPolitiquesWidget()
          else
            _buildPolitiquesList(),
        ],
      ),
    );
  }

  Widget _buildPolitiqueFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Barre de recherche
          TextField(
            onChanged: (value) {
              setState(() {
                politiqueSearchQuery = value;
              });
              _filterPolitiques();
            },
            decoration: InputDecoration(
              hintText: 'Rechercher une politique...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF747579)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFDFDFE3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFDFDFE3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF5143D9)),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),
          // Filtre par catégorie
          DropdownButtonFormField<String>(
            value: selectedPolitiqueCategory.isEmpty ? 'Toutes les catégories' : selectedPolitiqueCategory,
            decoration: const InputDecoration(
              labelText: 'Catégorie',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              isDense: true,
            ),
            items: [
              'Toutes les catégories',
              'Annulation',
              'Réservation',
              'Paiement',
              'Animaux',
              'Fumeurs',
              'Enfants',
              'Check-in/Check-out',
              'Sécurité',
              'Autre',
            ].map((categorie) => DropdownMenuItem(
              value: categorie,
              child: Text(
                categorie,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            )).toList(),
            onChanged: (value) {
              setState(() {
                selectedPolitiqueCategory = value == 'Toutes les catégories' ? '' : value!;
              });
              _filterPolitiques();
            },
          ),
          const SizedBox(height: 8),
          // Bouton de réinitialisation
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  politiqueSearchQuery = '';
                  selectedPolitiqueCategory = '';
                });
                _filterPolitiques();
              },
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Réinitialiser les filtres'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF5143D9),
                side: const BorderSide(color: Color(0xFF5143D9)),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPolitiquesList() {
    return Column(
      children: filteredPolitiques.map((politique) => _buildPolitiqueCard(politique)).toList(),
    );
  }

  Widget _buildPolitiqueCard(PolitiqueResponse politique) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Icône de la politique
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: politique.statut == 'ACTIF' 
                      ? const Color(0xFF5143D9).withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getPolitiqueIcon(politique.categorie),
                  color: politique.statut == 'ACTIF' 
                      ? const Color(0xFF5143D9)
                      : Colors.grey,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              // Informations de la politique
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      politique.titre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B0A12),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      politique.categorie,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF5143D9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Badge de statut
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: politique.statut == 'ACTIF' ? Colors.green : Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  politique.statut,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Description
          Text(
            politique.description,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF747579),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          // Informations supplémentaires
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getPrioriteColor(politique.priorite).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Priorité: ${politique.priorite}',
            style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getPrioriteColor(politique.priorite),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Applicable à: ${politique.applicableA}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Bouton pour voir le contenu complet
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showPolitiqueDetails(politique),
              icon: const Icon(Icons.visibility, size: 16),
              label: const Text('Voir le contenu complet'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF5143D9),
                side: const BorderSide(color: Color(0xFF5143D9)),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getPolitiqueIcon(String categorie) {
    switch (categorie.toLowerCase()) {
      case 'annulation':
        return Icons.cancel;
      case 'réservation':
        return Icons.book_online;
      case 'paiement':
        return Icons.payment;
      case 'animaux':
        return Icons.pets;
      case 'fumeurs':
        return Icons.smoking_rooms;
      case 'enfants':
        return Icons.child_care;
      case 'check-in/check-out':
        return Icons.login;
      case 'sécurité':
        return Icons.security;
      case 'autre':
      default:
        return Icons.policy;
    }
  }

  Color _getPrioriteColor(String priorite) {
    switch (priorite.toLowerCase()) {
      case 'haute':
        return Colors.red;
      case 'moyenne':
        return Colors.orange;
      case 'normale':
      case 'basse':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  void _showPolitiqueDetails(PolitiqueResponse politique) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(politique.titre),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Catégorie: ${politique.categorie}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Description:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(politique.description),
              const SizedBox(height: 12),
              Text(
                'Contenu:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(politique.contenu),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('Priorité: ${politique.priorite}'),
                  const SizedBox(width: 16),
                  Text('Statut: ${politique.statut}'),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showServiceDetails(ServiceResponse service) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(service.nom),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Catégorie: ${_getCategoryName(service.categorie)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Description:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(service.description),
              const SizedBox(height: 12),
              Text(
                'Type: ${service.type}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('Prix: ${service.prix > 0 ? '${service.prix.toInt()} FCFA' : 'GRATUIT'}'),
                  const SizedBox(width: 16),
                  Text('Statut: ${service.statut}'),
                ],
              ),
              const SizedBox(height: 8),
              Text('Disponible: ${service.disponible ? 'Oui' : 'Non'}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showEquipementDetails(EquipementResponse equipement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(equipement.nom),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Catégorie: ${equipement.categorie}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (equipement.description != null && equipement.description!.isNotEmpty) ...[
                Text(
                  'Description:',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(equipement.description!),
                const SizedBox(height: 12),
              ],
              Text(
                'Quantité: ${equipement.quantite}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('Statut: ${equipement.statut}'),
              if (equipement.localisation != null && equipement.localisation!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text('Localisation: ${equipement.localisation}'),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildPolitiquesErrorWidget(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Color(0xFF747579),
          ),
          const SizedBox(height: 16),
          Text(
            error,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF747579),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _loadPolitiques,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5143D9),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Réessayer'),
              ),
              if (error.contains('connecté'))
                const SizedBox(width: 16),
              if (error.contains('connecté'))
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/login');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Se connecter'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPolitiquesWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.policy,
            size: 64,
            color: Color(0xFF747579),
          ),
          const SizedBox(height: 16),
          Text(
            politiqueSearchQuery.isNotEmpty || selectedPolitiqueCategory.isNotEmpty
                ? 'Aucune politique trouvée pour votre recherche'
                : 'Aucune politique disponible pour cet hôtel',
            style: const TextStyle(
              fontSize: 18,
              color: Color(0xFF747579),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          if (politiqueSearchQuery.isNotEmpty || selectedPolitiqueCategory.isNotEmpty) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                setState(() {
                  politiqueSearchQuery = '';
                  selectedPolitiqueCategory = '';
                });
                _filterPolitiques();
              },
              child: const Text('Réinitialiser les filtres'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlaceholderCard(IconData icon, String title, String description) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 48,
            color: const Color(0xFF5143D9),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF747579),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHotelOverview() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'À propos de cet hôtel',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 20),
          // Informations principales
          _buildDetailCard(
            Icons.hotel,
            'Type d\'établissement',
            widget.hotel.type,
          ),
          _buildDetailCard(
            Icons.category,
            'Catégorie',
            widget.hotel.categorie,
          ),
          _buildDetailCard(
            Icons.location_city,
            'Localisation',
            widget.hotel.localisation,
          ),
        ],
      ),
    );
  }


  Widget _buildImageGallery() {
    if (widget.hotel.imagesEtablissement.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Galerie d\'images',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PageView.builder(
              controller: _imageController,
              onPageChanged: (index) {
                setState(() {
                  currentImageIndex = index;
                });
              },
              itemCount: widget.hotel.imagesEtablissement.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _buildImageUrl(widget.hotel.imagesEtablissement[index]),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildDefaultImage();
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Indicateurs de page
          if (widget.hotel.imagesEtablissement.length > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.hotel.imagesEtablissement.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: currentImageIndex == index
                        ? const Color(0xFF5143D9)
                        : Colors.grey.withOpacity(0.3),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }


  Widget _buildDetailCard(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF5143D9).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF5143D9),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF747579),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF0B0A12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informations de contact',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 20),
          _buildDetailCard(
            Icons.person,
            'Gérant',
            '${widget.hotel.prenomGerant} ${widget.hotel.nomGerant}',
          ),
          _buildDetailCard(
            Icons.phone,
            'Téléphone',
            widget.hotel.contact,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _showContactDialog();
                  },
                  icon: const Icon(Icons.phone, size: 20),
                  label: const Text('Appeler'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF5143D9),
                    side: const BorderSide(color: Color(0xFF5143D9)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showReservationDialog();
                  },
                  icon: const Icon(Icons.book_online, size: 20),
                  label: const Text('Réserver'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5143D9),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultImage() {
    return Container(
      color: const Color(0xFFF8F9FA),
      child: const Center(
        child: Icon(
          Icons.hotel,
          color: Color(0xFF747579),
          size: 64,
        ),
      ),
    );
  }

  String _buildImageUrl(String imagePath) {
    if (imagePath.startsWith('http')) {
      return imagePath;
    }
    
    final baseUrl = ApiConfig.baseUrl;
    final fullUrl = '$baseUrl$imagePath';
    return fullUrl;
  }

  void _showContactDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Contacter ${widget.hotel.nom}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Téléphone: ${widget.hotel.contact}'),
            const SizedBox(height: 8),
            Text('Localisation: ${widget.hotel.localisation}'),
            const SizedBox(height: 8),
            Text('Gérant: ${widget.hotel.prenomGerant} ${widget.hotel.nomGerant}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Appel vers ${widget.hotel.contact}'),
                  backgroundColor: const Color(0xFF5143D9),
                ),
              );
            },
            child: const Text('Appeler'),
          ),
        ],
      ),
    );
  }

  void _showReservationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Réserver ${widget.hotel.nom}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hôtel: ${widget.hotel.nom}'),
            const SizedBox(height: 8),
            Text('Catégorie: ${widget.hotel.categorie}'),
            const SizedBox(height: 8),
            Text('Localisation: ${widget.hotel.localisation}'),
            const SizedBox(height: 16),
            const Text(
              'Fonctionnalité de réservation à venir...',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                color: Color(0xFF747579),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Réservation pour ${widget.hotel.nom} - Fonctionnalité à venir'),
                  backgroundColor: const Color(0xFF5143D9),
                ),
              );
            },
            child: const Text('Réserver'),
          ),
        ],
      ),
    );
  }
}
