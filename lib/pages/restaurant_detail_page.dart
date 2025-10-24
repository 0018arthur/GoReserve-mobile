import 'package:flutter/material.dart';
import '../models/etablissement_response.dart';
import '../models/menu_response.dart';
import '../models/service_response.dart';
import '../models/heures_travail_response.dart';
import '../config/api_config.dart';
import '../services/api_service.dart';

class RestaurantDetailPage extends StatefulWidget {
  final EtablissementResponse restaurant;

  const RestaurantDetailPage({
    super.key,
    required this.restaurant,
  });

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> with SingleTickerProviderStateMixin {
  int currentImageIndex = 0;
  final PageController _imageController = PageController();
  late TabController _tabController;
  
  // Variables pour les menus
  List<MenuResponse> menus = [];
  List<MenuResponse> filteredMenus = [];
  bool isLoadingMenus = false;
  String? errorMenus;
  String menuSearchQuery = '';
  String selectedMenuCategory = '';

  // Variables pour les services
  List<ServiceResponse> services = [];
  List<ServiceResponse> filteredServices = [];
  bool isLoadingServices = false;
  String? errorServices;
  String serviceSearchQuery = '';
  String selectedServiceCategory = '';
  
  // Variables pour les heures de travail
  List<HeuresTravailResponse> heuresTravail = [];
  bool isLoadingHours = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (_tabController.index == 1 && menus.isEmpty) {
        _loadMenus();
      }
      if (_tabController.index == 2 && services.isEmpty) {
        _loadServices();
      }
    });
    _loadHeuresTravail();
  }

  @override
  void dispose() {
    _imageController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMenus() async {
    if (isLoadingMenus) return;
    
    setState(() {
      isLoadingMenus = true;
      errorMenus = null;
    });

    try {
      final menusFromApi = await ApiService().getMenus(widget.restaurant.trackingId);
      
      setState(() {
        menus = menusFromApi;
        filteredMenus = menusFromApi;
        isLoadingMenus = false;
      });
    } catch (e) {
      print('❌ Erreur lors du chargement des menus: $e');
      setState(() {
        errorMenus = 'Erreur lors du chargement des menus: $e';
        isLoadingMenus = false;
      });
    }
  }

  Future<void> _loadServices() async {
    if (isLoadingServices) return;
    
    setState(() {
      isLoadingServices = true;
      errorServices = null;
    });

    try {
      final servicesFromApi = await ApiService().getRestaurantServices(widget.restaurant.trackingId);
      
      setState(() {
        services = servicesFromApi;
        filteredServices = servicesFromApi;
        isLoadingServices = false;
      });
      
      // Si aucun service n'est trouvé, utiliser les données de démonstration
      if (services.isEmpty) {
        print('ℹ️ Aucun service trouvé, utilisation des données de démonstration');
        setState(() {
          services = _getDemoServices();
          filteredServices = services;
        });
      }
    } catch (e) {
      print('❌ Erreur lors du chargement des services: $e');
      setState(() {
        errorServices = 'Erreur lors du chargement des services: $e';
        services = _getDemoServices(); // Fallback sur données de démo
        filteredServices = services;
        isLoadingServices = false;
      });
    }
  }

  Future<void> _loadHeuresTravail() async {
    setState(() => isLoadingHours = true);
    
    try {
      final heuresFromApi = await ApiService().getHeuresTravail(widget.restaurant.trackingId);
      
      setState(() {
        heuresTravail = heuresFromApi;
        isLoadingHours = false;
      });
      
      // Si aucune heure n'est trouvée, utiliser les données de démonstration
      if (heuresTravail.isEmpty) {
        print('ℹ️ Aucune heure de travail trouvée, utilisation des données de démonstration');
        setState(() {
          heuresTravail = _getDemoHeuresTravail();
        });
      }
    } catch (e) {
      print('❌ Erreur lors du chargement des heures: $e');
      setState(() {
        heuresTravail = _getDemoHeuresTravail(); // Fallback sur données de démo
        isLoadingHours = false;
      });
    }
  }

  List<HeuresTravailResponse> _getDemoHeuresTravail() {
    return [
      HeuresTravailResponse(
        trackingId: '1',
        jourSemaine: 'lundi',
        heureOuverture: '09:00',
        heureFermeture: '22:00',
        estFerme: false,
        etablissementTrackingId: widget.restaurant.trackingId,
      ),
      HeuresTravailResponse(
        trackingId: '2',
        jourSemaine: 'mardi',
        heureOuverture: '09:00',
        heureFermeture: '22:00',
        estFerme: false,
        etablissementTrackingId: widget.restaurant.trackingId,
      ),
      HeuresTravailResponse(
        trackingId: '3',
        jourSemaine: 'mercredi',
        heureOuverture: '09:00',
        heureFermeture: '22:00',
        estFerme: false,
        etablissementTrackingId: widget.restaurant.trackingId,
      ),
      HeuresTravailResponse(
        trackingId: '4',
        jourSemaine: 'jeudi',
        heureOuverture: '09:00',
        heureFermeture: '22:00',
        estFerme: false,
        etablissementTrackingId: widget.restaurant.trackingId,
      ),
      HeuresTravailResponse(
        trackingId: '5',
        jourSemaine: 'vendredi',
        heureOuverture: '09:00',
        heureFermeture: '22:00',
        estFerme: false,
        etablissementTrackingId: widget.restaurant.trackingId,
      ),
      HeuresTravailResponse(
        trackingId: '6',
        jourSemaine: 'samedi',
        heureOuverture: '10:00',
        heureFermeture: '23:00',
        estFerme: false,
        etablissementTrackingId: widget.restaurant.trackingId,
      ),
      HeuresTravailResponse(
        trackingId: '7',
        jourSemaine: 'dimanche',
        heureOuverture: '10:00',
        heureFermeture: '21:00',
        estFerme: false,
        etablissementTrackingId: widget.restaurant.trackingId,
      ),
    ];
  }

  List<ServiceResponse> _getDemoServices() {
    return [
      ServiceResponse(
        id: 1,
        nom: 'Livraison à domicile',
        description: 'Livraison rapide dans toute la ville',
        type: 'PAYANT',
        categorie: 'Transport',
        statut: 'ACTIF',
        prix: 2000,
        disponible: true,
        etablissementId: 0,
        trackingId: '1',
      ),
      ServiceResponse(
        id: 2,
        nom: 'Traiteur',
        description: 'Service traiteur pour vos événements',
        type: 'PAYANT',
        categorie: 'Événement',
        statut: 'ACTIF',
        prix: 50000,
        disponible: true,
        etablissementId: 0,
        trackingId: '2',
      ),
      ServiceResponse(
        id: 3,
        nom: 'Bar',
        description: 'Large sélection de boissons',
        type: 'GRATUIT',
        categorie: 'Bar',
        statut: 'ACTIF',
        prix: 0,
        disponible: true,
        etablissementId: 0,
        trackingId: '3',
      ),
      ServiceResponse(
        id: 4,
        nom: 'Terrasse',
        description: 'Espace extérieur agréable',
        type: 'GRATUIT',
        categorie: 'Autre',
        statut: 'ACTIF',
        prix: 0,
        disponible: true,
        etablissementId: 0,
        trackingId: '4',
      ),
    ];
  }

  List<MenuResponse> _getDemoMenus() {
    return [
      MenuResponse(
        trackingId: '1',
        nom: 'Poulet Yassa',
        categorie: 'plat_principal',
        description: 'Poulet mariné aux oignons et citron, servi avec du riz blanc',
        prix: 3500,
        tempsPreparation: '25 min',
        etat: 'DISPONIBLE',
        statut: 'ACTIF',
        special: true,
        etablissementTrackingId: widget.restaurant.trackingId,
        images: [],
      ),
      MenuResponse(
        trackingId: '2',
        nom: 'Thiéboudienne',
        categorie: 'plat_principal',
        description: 'Riz au poisson sénégalais avec légumes',
        prix: 4000,
        tempsPreparation: '30 min',
        etat: 'DISPONIBLE',
        statut: 'ACTIF',
        special: false,
        etablissementTrackingId: widget.restaurant.trackingId,
        images: [],
      ),
      MenuResponse(
        trackingId: '3',
        nom: 'Mafé',
        categorie: 'plat_principal',
        description: 'Ragoût de viande à la pâte d\'arachide',
        prix: 3000,
        tempsPreparation: '35 min',
        etat: 'DISPONIBLE',
        statut: 'ACTIF',
        special: false,
        etablissementTrackingId: widget.restaurant.trackingId,
        images: [],
      ),
      MenuResponse(
        trackingId: '4',
        nom: 'Salade César',
        categorie: 'entree',
        description: 'Salade romaine, poulet grillé, parmesan, croûtons',
        prix: 2500,
        tempsPreparation: '15 min',
        etat: 'DISPONIBLE',
        statut: 'ACTIF',
        special: false,
        etablissementTrackingId: widget.restaurant.trackingId,
        images: [],
      ),
      MenuResponse(
        trackingId: '5',
        nom: 'Tiramisu',
        categorie: 'dessert',
        description: 'Dessert italien au café et mascarpone',
        prix: 2000,
        tempsPreparation: '10 min',
        etat: 'DISPONIBLE',
        statut: 'ACTIF',
        special: false,
        etablissementTrackingId: widget.restaurant.trackingId,
        images: [],
      ),
      MenuResponse(
        trackingId: '6',
        nom: 'Jus de Bissap',
        categorie: 'boisson',
        description: 'Jus d\'hibiscus frais',
        prix: 1000,
        tempsPreparation: '5 min',
        etat: 'DISPONIBLE',
        statut: 'ACTIF',
        special: false,
        etablissementTrackingId: widget.restaurant.trackingId,
        images: [],
      ),
    ];
  }

  void _filterMenus() {
    setState(() {
      filteredMenus = menus.where((menu) {
        bool matchesSearch = menuSearchQuery.isEmpty ||
            menu.nom.toLowerCase().contains(menuSearchQuery.toLowerCase()) ||
            menu.description.toLowerCase().contains(menuSearchQuery.toLowerCase());
        
        bool matchesCategory = selectedMenuCategory.isEmpty ||
            selectedMenuCategory == 'Toutes les catégories' ||
            menu.categorie == selectedMenuCategory;
        
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  void _filterServices() {
    setState(() {
      filteredServices = services.where((service) {
        bool matchesSearch = serviceSearchQuery.isEmpty ||
            service.nom.toLowerCase().contains(serviceSearchQuery.toLowerCase()) ||
            service.description.toLowerCase().contains(serviceSearchQuery.toLowerCase());
        
        bool matchesCategory = selectedServiceCategory.isEmpty ||
            selectedServiceCategory == 'Toutes les catégories' ||
            service.categorie == selectedServiceCategory;
        
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            _buildSliverAppBar(),
          ];
        },
        body: Column(
          children: [
            _buildTabBar(),
            Expanded(
              child: _buildTabBarView(),
            ),
          ],
        ),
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
            widget.restaurant.imagesEtablissement.isNotEmpty
                ? Image.network(
                    _buildImageUrl(widget.restaurant.imagesEtablissement.first),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildDefaultImage();
                    },
                  )
                : _buildDefaultImage(),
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
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.restaurant.nom,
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
                          widget.restaurant.localisation,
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
                          widget.restaurant.categorie,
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
            icon: Icon(Icons.restaurant, size: 16),
            text: 'Informations',
          ),
          Tab(
            icon: Icon(Icons.restaurant_menu, size: 16),
            text: 'Menu',
          ),
          Tab(
            icon: Icon(Icons.room_service, size: 16),
            text: 'Services',
          ),
          Tab(
            icon: Icon(Icons.star, size: 16),
            text: 'Avis',
          ),
        ],
      ),
    );
  }

  Widget _buildTabBarView() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildInformationsTab(),
        _buildMenuTab(),
        _buildServicesTab(),
        _buildReviewsTab(),
      ],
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
          _buildRestaurantOverview(),
          const SizedBox(height: 20),
          _buildHeuresTravailSection(),
          const SizedBox(height: 20),
          _buildContactInfo(),
          const SizedBox(height: 20),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildMenuTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Menu du restaurant',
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
                  '${filteredMenus.length} plat(s)',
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
          _buildMenuFilters(),
          const SizedBox(height: 20),
          if (isLoadingMenus)
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
              ),
            )
          else if (errorMenus != null)
            _buildMenusErrorWidget(errorMenus!)
          else if (filteredMenus.isEmpty)
            _buildEmptyMenusWidget()
          else
            _buildMenusGrid(),
        ],
      ),
    );
  }

  Widget _buildMenuFilters() {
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
          TextField(
            onChanged: (value) {
              setState(() {
                menuSearchQuery = value;
              });
              _filterMenus();
            },
            decoration: InputDecoration(
              hintText: 'Rechercher un plat...',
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
          DropdownButtonFormField<String>(
            value: selectedMenuCategory.isEmpty ? 'Toutes les catégories' : selectedMenuCategory,
            decoration: const InputDecoration(
              labelText: 'Catégorie',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              isDense: true,
            ),
            items: [
              'Toutes les catégories',
              'entree',
              'plat_principal',
              'dessert',
              'boisson',
            ].map((cat) => DropdownMenuItem(
              value: cat,
              child: Text(
                _getMenuCategoryName(cat),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            )).toList(),
            onChanged: (value) {
              setState(() {
                selectedMenuCategory = value == 'Toutes les catégories' ? '' : value!;
              });
              _filterMenus();
            },
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  menuSearchQuery = '';
                  selectedMenuCategory = '';
                });
                _filterMenus();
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

  Widget _buildMenusGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75, // Légèrement augmenté pour rendre les cartes moins hautes
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: filteredMenus.length,
      itemBuilder: (context, index) {
        return _buildMenuCard(filteredMenus[index]);
      },
    );
  }

  Widget _buildMenuCard(MenuResponse menu) {
    return GestureDetector(
      onTap: () => _showMenuDetails(menu),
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
              Expanded(
                flex: 2,
                child: Stack(
                  children: [
                    // Image du menu
                    if (menu.images.isNotEmpty)
                      Image.network(
                        _buildImageUrl(menu.images.first),
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildMenuPlaceholder(menu.categorie);
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded / 
                                    loadingProgress.expectedTotalBytes!
                                  : null,
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
                            ),
                          );
                        },
                      )
                    else
                      _buildMenuPlaceholder(menu.categorie),
                    
                    // Badge spécial en haut à droite
                    if (menu.special)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star, color: Colors.white, size: 12),
                              SizedBox(width: 4),
                              Text(
                                'Spécial',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    
                    // Badge disponibilité en haut à gauche
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: menu.etat == 'DISPONIBLE' ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          menu.etat == 'DISPONIBLE' ? 'Disponible' : 'Indisponible',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            menu.nom,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0B0A12),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _getMenuCategoryName(menu.categorie),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF747579),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.access_time, size: 12, color: Color(0xFF747579)),
                              const SizedBox(width: 4),
                              Text(
                                menu.tempsPreparation,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF747579),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${menu.prix.toInt()} FCFA',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF5143D9),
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

  Widget _buildServicesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          _buildServiceFilters(),
          const SizedBox(height: 20),
          if (isLoadingServices)
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
              ),
            )
          else if (filteredServices.isEmpty)
            _buildEmptyServicesWidget()
          else
            _buildServicesList(),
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
        mainAxisSize: MainAxisSize.min,
        children: [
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
          DropdownButtonFormField<String>(
            value: selectedServiceCategory.isEmpty ? 'Toutes les catégories' : selectedServiceCategory,
            decoration: const InputDecoration(
              labelText: 'Catégorie',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              isDense: true,
            ),
            items: [
              'Toutes les catégories',
              'Transport',
              'Événement',
              'Bar',
              'Autre',
            ].map((cat) => DropdownMenuItem(
              value: cat,
              child: Text(
                cat,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            )).toList(),
            onChanged: (value) {
              setState(() {
                selectedServiceCategory = value == 'Toutes les catégories' ? '' : value!;
              });
              _filterServices();
            },
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  serviceSearchQuery = '';
                  selectedServiceCategory = '';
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
                      service.categorie,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF5143D9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: service.disponible ? Colors.green : Colors.red,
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: service.type == 'GRATUIT' ? Colors.green.withOpacity(0.1) : const Color(0xFF5143D9).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  service.type == 'GRATUIT' ? 'GRATUIT' : '${service.prix.toInt()} FCFA',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: service.type == 'GRATUIT' ? Colors.green : const Color(0xFF5143D9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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

  Widget _buildReviewsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Avis clients',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 20),
          _buildReviewItem(
            'Marie Dupont',
            5,
            'Excellent restaurant ! La cuisine est délicieuse et le service impeccable.',
            'Il y a 2 jours',
          ),
          const Divider(height: 24),
          _buildReviewItem(
            'Jean Martin',
            4,
            'Très bonne expérience. Le cadre est agréable et les plats sont savoureux.',
            'Il y a 1 semaine',
          ),
          const Divider(height: 24),
          _buildReviewItem(
            'Sophie Diallo',
            5,
            'Je recommande vivement ! Les prix sont raisonnables et la qualité est au rendez-vous.',
            'Il y a 2 semaines',
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Voir tous les avis - Fonctionnalité à venir'),
                    backgroundColor: Color(0xFF5143D9),
                  ),
                );
              },
              child: const Text(
                'Voir tous les avis',
                style: TextStyle(
                  color: Color(0xFF5143D9),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(String name, int rating, String comment, String date) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B0A12),
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (index) => Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            comment,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF747579),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            date,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF747579),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGallery() {
    if (widget.restaurant.imagesEtablissement.isEmpty) {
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
              itemCount: widget.restaurant.imagesEtablissement.length,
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
                      _buildImageUrl(widget.restaurant.imagesEtablissement[index]),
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
          if (widget.restaurant.imagesEtablissement.length > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.restaurant.imagesEtablissement.length,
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

  Widget _buildRestaurantOverview() {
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
            'À propos de ce restaurant',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 20),
          _buildDetailCard(
            Icons.restaurant,
            'Type d\'établissement',
            widget.restaurant.type,
          ),
          _buildDetailCard(
            Icons.category,
            'Catégorie',
            widget.restaurant.categorie,
          ),
          _buildDetailCard(
            Icons.location_city,
            'Localisation',
            widget.restaurant.localisation,
          ),
        ],
      ),
    );
  }

  Widget _buildHeuresTravailSection() {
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
            'Horaires d\'ouverture',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 20),
          // Afficher toutes les heures d'ouverture avec séparateurs
          ...heuresTravail.asMap().entries.map((entry) {
            int index = entry.key;
            HeuresTravailResponse heure = entry.value;
            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFDFDFE3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: heure.estFerme ? Colors.red : const Color(0xFF5143D9),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _getDayName(heure.jourSemaine),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: heure.estFerme ? const Color(0xFF747579) : const Color(0xFF0B0A12),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: heure.estFerme 
                              ? Colors.red.withOpacity(0.1) 
                              : const Color(0xFF5143D9).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _formatWorkingHours(heure),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: heure.estFerme ? Colors.red : const Color(0xFF5143D9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (index < heuresTravail.length - 1)
                  const SizedBox(height: 8),
              ],
            );
          }),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 20),
                SizedBox(width: 8),
                Text(
                  'Ouvert maintenant',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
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
        color: Colors.white,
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
            '${widget.restaurant.prenomGerant} ${widget.restaurant.nomGerant}',
          ),
          _buildDetailCard(
            Icons.phone,
            'Téléphone',
            widget.restaurant.contact,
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
                  icon: const Icon(Icons.restaurant_menu, size: 20),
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

  Widget _buildMenusErrorWidget(String error) {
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
            onPressed: _loadMenus,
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

  Widget _buildEmptyMenusWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.restaurant_menu,
            size: 64,
            color: Color(0xFF747579),
          ),
          const SizedBox(height: 16),
          Text(
            menuSearchQuery.isNotEmpty || selectedMenuCategory.isNotEmpty
                ? 'Aucun plat trouvé pour votre recherche'
                : 'Aucun plat disponible',
            style: const TextStyle(
              fontSize: 18,
              color: Color(0xFF747579),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          if (menuSearchQuery.isNotEmpty || selectedMenuCategory.isNotEmpty) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                setState(() {
                  menuSearchQuery = '';
                  selectedMenuCategory = '';
                });
                _filterMenus();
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
            'Aucun service disponible',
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

  Widget _buildDefaultImage() {
    return Container(
      color: const Color(0xFFF8F9FA),
      child: const Center(
        child: Icon(
          Icons.restaurant,
          color: Color(0xFF747579),
          size: 64,
        ),
      ),
    );
  }

  String _buildImageUrl(String imagePath) {
    if (imagePath.startsWith('http')) return imagePath;
    return '${ApiConfig.baseUrl}$imagePath';
  }

  Widget _buildMenuPlaceholder(String categorie) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF8F9FA),
            const Color(0xFFE9ECEF),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          _getMenuIcon(categorie),
          size: 48,
          color: const Color(0xFF5143D9).withOpacity(0.5),
        ),
      ),
    );
  }

  String _getDayName(String jourSemaine) {
    const days = {
      'lundi': 'Lundi',
      'mardi': 'Mardi',
      'mercredi': 'Mercredi',
      'jeudi': 'Jeudi',
      'vendredi': 'Vendredi',
      'samedi': 'Samedi',
      'dimanche': 'Dimanche',
    };
    return days[jourSemaine.toLowerCase()] ?? jourSemaine;
  }

  String _formatWorkingHours(HeuresTravailResponse heure) {
    if (heure.estFerme) return 'Fermé';
    if (heure.heureOuverture == null || heure.heureFermeture == null) {
      return 'Ouvert toute la journée';
    }
    return '${heure.heureOuverture} - ${heure.heureFermeture}';
  }

  IconData _getMenuIcon(String category) {
    const icons = {
      'entree': Icons.soup_kitchen,
      'plat_principal': Icons.restaurant,
      'dessert': Icons.cake,
      'boisson': Icons.local_bar,
      'autre': Icons.fastfood,
    };
    return icons[category] ?? Icons.restaurant;
  }

  String _getMenuCategoryName(String category) {
    const categories = {
      'Toutes les catégories': 'Toutes les catégories',
      'entree': 'Entrée',
      'plat_principal': 'Plat principal',
      'dessert': 'Dessert',
      'boisson': 'Boisson',
      'autre': 'Autre',
    };
    return categories[category] ?? category;
  }

  IconData _getServiceIcon(String category) {
    const icons = {
      'Transport': Icons.delivery_dining,
      'Événement': Icons.event,
      'Bar': Icons.local_bar,
      'Autre': Icons.room_service,
    };
    return icons[category] ?? Icons.room_service;
  }

  void _showContactDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Contacter ${widget.restaurant.nom}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Téléphone: ${widget.restaurant.contact}'),
            const SizedBox(height: 8),
            Text('Localisation: ${widget.restaurant.localisation}'),
            const SizedBox(height: 8),
            Text('Gérant: ${widget.restaurant.prenomGerant} ${widget.restaurant.nomGerant}'),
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
                  content: Text('Appel vers ${widget.restaurant.contact}'),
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
        title: Text('Réserver ${widget.restaurant.nom}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Restaurant: ${widget.restaurant.nom}'),
            const SizedBox(height: 8),
            Text('Catégorie: ${widget.restaurant.categorie}'),
            const SizedBox(height: 8),
            Text('Localisation: ${widget.restaurant.localisation}'),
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
                  content: Text('Réservation pour ${widget.restaurant.nom} - Fonctionnalité à venir'),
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

  void _showMenuDetails(MenuResponse menu) {
    int currentImageIndex = 0;
    final PageController imageController = PageController();
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Dialog(
          child: Container(
            constraints: BoxConstraints(
              maxWidth: 600,
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFF5143D9),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          menu.nom,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          imageController.dispose();
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
                // Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Carousel d'images du menu
                        if (menu.images.isNotEmpty)
                          Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  height: 250,
                                  child: Stack(
                                    children: [
                                      PageView.builder(
                                        controller: imageController,
                                        onPageChanged: (index) {
                                          setState(() {
                                            currentImageIndex = index;
                                          });
                                        },
                                        itemCount: menu.images.length,
                                        itemBuilder: (context, index) {
                                          return Image.network(
                                            _buildImageUrl(menu.images[index]),
                                            width: double.infinity,
                                            height: 250,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return _buildMenuPlaceholder(menu.categorie);
                                            },
                                            loadingBuilder: (context, child, loadingProgress) {
                                              if (loadingProgress == null) return child;
                                              return Container(
                                                height: 250,
                                                child: Center(
                                                  child: CircularProgressIndicator(
                                                    value: loadingProgress.expectedTotalBytes != null
                                                        ? loadingProgress.cumulativeBytesLoaded / 
                                                          loadingProgress.expectedTotalBytes!
                                                        : null,
                                                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
                                                  ),
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                      // Compteur d'images
                                      if (menu.images.length > 1)
                                        Positioned(
                                          bottom: 12,
                                          right: 12,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(0.7),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              '${currentImageIndex + 1}/${menu.images.length}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              // Indicateurs de page
                              if (menu.images.length > 1) ...[
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    menu.images.length,
                                    (index) => Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      width: currentImageIndex == index ? 24 : 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: currentImageIndex == index
                                            ? const Color(0xFF5143D9)
                                            : Colors.grey.withOpacity(0.3),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          )
                        else
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox(
                              height: 250,
                              child: _buildMenuPlaceholder(menu.categorie),
                            ),
                          ),
                        const SizedBox(height: 20),
                      
                      // Catégorie
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5143D9).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _getMenuCategoryName(menu.categorie),
                          style: const TextStyle(
                            color: Color(0xFF5143D9),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Description
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0B0A12),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        menu.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF747579),
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // Informations en grille
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoBox(
                              Icons.attach_money,
                              'Prix',
                              '${menu.prix.toInt()} FCFA',
                              Colors.green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInfoBox(
                              Icons.access_time,
                              'Temps',
                              menu.tempsPreparation,
                              Colors.orange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoBox(
                              Icons.check_circle,
                              'État',
                              menu.etat == 'DISPONIBLE' ? 'Disponible' : 'Indisponible',
                              menu.etat == 'DISPONIBLE' ? Colors.green : Colors.red,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInfoBox(
                              Icons.star,
                              'Spécial',
                              menu.special ? 'Oui' : 'Non',
                              menu.special ? Colors.amber : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Actions
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Fermer'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildInfoBox(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
            textAlign: TextAlign.center,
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
                'Catégorie: ${service.categorie}',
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
}
