import 'package:flutter/material.dart';
import '../models/etablissement_response.dart';
import '../models/chambre_response.dart';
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _tabController.addListener(() {
      if (_tabController.index == 1 && chambres.isEmpty) {
        // Charger les chambres quand l'onglet Chambres est sélectionné
        _loadChambres();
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
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        '4.5',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5143D9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.hotel.categorie,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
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
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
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
          _buildHotelInfo(),
          const SizedBox(height: 20),
          _buildHotelDetails(),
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
              flex: 2, // Réduit pour diminuer l'espace de l'image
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
          const Text(
            'Services de l\'hôtel',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Fonctionnalité des services à venir...',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF747579),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 20),
          _buildPlaceholderCard(
            Icons.room_service,
            'Gestion des services',
            'Cette fonctionnalité sera bientôt disponible pour gérer les services de l\'hôtel.',
          ),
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
          const Text(
            'Équipements de l\'hôtel',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Fonctionnalité des équipements à venir...',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF747579),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 20),
          _buildPlaceholderCard(
            Icons.wifi,
            'Gestion des équipements',
            'Cette fonctionnalité sera bientôt disponible pour gérer les équipements de l\'hôtel.',
          ),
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
          const Text(
            'Politiques de l\'hôtel',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Fonctionnalité des politiques à venir...',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF747579),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 20),
          _buildPlaceholderCard(
            Icons.policy,
            'Gestion des politiques',
            'Cette fonctionnalité sera bientôt disponible pour gérer les politiques de l\'hôtel.',
          ),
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

  Widget _buildHotelInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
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
          const SizedBox(height: 16),
          const Text(
            'Informations principales',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Nom', widget.hotel.nom),
          _buildInfoRow('Localisation', widget.hotel.localisation),
          _buildInfoRow('Type', widget.hotel.type),
          _buildInfoRow('Contact', widget.hotel.contact),
          _buildInfoRow('Gérant', '${widget.hotel.prenomGerant} ${widget.hotel.nomGerant}'),
          _buildInfoRow('Catégorie', widget.hotel.categorie),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF0B0A12),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF747579),
              ),
            ),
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

  Widget _buildHotelDetails() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Détails de l\'hôtel',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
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
          _buildDetailCard(
            Icons.phone,
            'Contact',
            widget.hotel.contact,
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
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDFDFE3)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.person,
                      color: Color(0xFF5143D9),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Gérant',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF747579),
                            ),
                          ),
                          Text(
                            '${widget.hotel.prenomGerant} ${widget.hotel.nomGerant}',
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
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.phone,
                      color: Color(0xFF5143D9),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Téléphone',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF747579),
                            ),
                          ),
                          Text(
                            widget.hotel.contact,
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
              ],
            ),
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
