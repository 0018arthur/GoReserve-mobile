import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/etablissement_response.dart';
import '../models/utilisateur.dart';
import '../config/api_config.dart';
import 'hotel_detail_page.dart';
import 'restaurant_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Utilisateur? currentUser;
  bool isLoading = true;
  final PageController _offersController = PageController();
  final PageController _testimonialsController = PageController();
  List<EtablissementResponse> hotels = [];
  bool isLoadingHotels = true;
  List<EtablissementResponse> restaurants = [];
  bool isLoadingRestaurants = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Recharger les hôtels et restaurants quand la page devient visible (après connexion)
    if (currentUser != null && hotels.isEmpty && !isLoadingHotels) {
      _loadHotels();
    }
    if (currentUser != null && restaurants.isEmpty && !isLoadingRestaurants) {
      _loadRestaurants();
    }
  }

  @override
  void dispose() {
    _offersController.dispose();
    _testimonialsController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      final user = await ApiService().getSavedUser();
      setState(() {
        currentUser = user;
        isLoading = false;
      });
      
      // Charger les hôtels et restaurants seulement si l'utilisateur est connecté
      if (user != null) {
        _loadHotels();
        _loadRestaurants();
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _loadHotels() async {
    try {
      final hotelsList = await ApiService().getHotels();
      setState(() {
        hotels = hotelsList;
        isLoadingHotels = false;
      });
    } catch (e) {
      print('Erreur lors du chargement des hôtels: $e');
      setState(() {
        isLoadingHotels = false;
      });
    }
  }

  Future<void> _loadRestaurants() async {
    try {
      final etablissements = await ApiService().getEtablissements();
      final restaurantsList = etablissements.where((etab) => etab.type == 'RESTAURANT').toList();
      setState(() {
        restaurants = restaurantsList;
        isLoadingRestaurants = false;
      });
    } catch (e) {
      print('Erreur lors du chargement des restaurants: $e');
      setState(() {
        isLoadingRestaurants = false;
      });
    }
  }

  void _logout() async {
    await ApiService().logout();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // Header avec AppBar
          _buildSliverAppBar(),
          
          // Contenu principal
          SliverList(
            delegate: SliverChildListDelegate([
              _buildMainBanner(),
              _buildSearchSection(),
              _buildBestDealsSection(),
              _buildAboutSection(),
              _buildFeaturedHotels(),
              _buildFeaturedRestaurants(),
              _buildTestimonialsSection(),
              _buildClientsSection(),
            ]),
          ),
        ],
      ),
    );
  }

  // Header avec navigation
  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF0B0A12),
      elevation: 1,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Logo
          Image.asset(
            'assets/images/logo-ico.png',
            height: 28,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 4),
          const Text(
            'GoReserve',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF5143D9),
            ),
          ),
        ],
      ),
      actions: [
        // Mes réservations
        IconButton(
          icon: const Icon(Icons.book_online),
          tooltip: 'Mes réservations',
          onPressed: () {
            Navigator.pushNamed(context, '/reservations');
          },
        ),
        // Notifications
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {
            // TODO: Implémenter les notifications
          },
        ),
        
        // Profile menu
        PopupMenuButton<String>(
          icon: CircleAvatar(
            backgroundColor: const Color(0xFF5143D9).withOpacity(0.1),
            child: Text(
              currentUser != null 
                ? '${currentUser!.nom[0]}${currentUser!.prenom[0]}'.toUpperCase()
                : 'U',
              style: const TextStyle(
                color: Color(0xFF5143D9),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          onSelected: (value) {
            switch (value) {
              case 'profile':
                Navigator.pushNamed(context, '/profile');
                break;
              case 'reservations':
                Navigator.pushNamed(context, '/reservations');
                break;
              case 'logout':
                _logout();
                break;
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currentUser != null 
                      ? '${currentUser!.prenom} ${currentUser!.nom}'
                      : 'Utilisateur',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    currentUser?.email ?? '',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const Divider(),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'profile',
              child: Row(
                children: [
                  Icon(Icons.person_outline),
                  SizedBox(width: 8),
                  Text('Mon Profil'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'reservations',
              child: Row(
                children: [
                  Icon(Icons.bookmark_outline),
                  SizedBox(width: 8),
                  Text('Mes Réservations'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Se Déconnecter', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Bannière principale
  Widget _buildMainBanner() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0B0A12),
                height: 1.2,
              ),
              children: [
                TextSpan(text: 'Trouvez les meilleurs\n'),
                TextSpan(
                  text: 'hôtels à proximité.',
                  style: TextStyle(color: Color(0xFF5143D9)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Découvrez des hébergements exceptionnels et des expériences culinaires uniques.',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF747579),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, '/hotels');
                  },
                  icon: const Icon(Icons.hotel),
                  label: const Text('Voir les Hôtels'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5143D9),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, '/restaurants');
                  },
                  icon: const Icon(Icons.restaurant),
                  label: const Text('Restaurants'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF5143D9),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    side: const BorderSide(color: Color(0xFF5143D9)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Section de recherche
  Widget _buildSearchSection() {
    return Container(
      margin: const EdgeInsets.all(24.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rechercher un hébergement',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          
          // Localisation
          _buildSearchField(
            icon: Icons.location_on_outlined,
            label: 'Localisation',
            hint: 'Où souhaitez-vous aller ?',
          ),
          const SizedBox(height: 12),
          
          // Dates
          Row(
            children: [
              Expanded(
                child: _buildSearchField(
                  icon: Icons.calendar_today_outlined,
                  label: 'Arrivée',
                  hint: 'Date d\'arrivée',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSearchField(
                  icon: Icons.calendar_today_outlined,
                  label: 'Départ',
                  hint: 'Date de départ',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Voyageurs
          _buildSearchField(
            icon: Icons.people_outline,
            label: 'Voyageurs',
            hint: '2 voyageurs, 1 chambre',
          ),
          const SizedBox(height: 20),
          
          // Bouton de recherche
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                // TODO: Implémenter la recherche
              },
              icon: const Icon(Icons.search),
              label: const Text('Rechercher'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5143D9),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField({
    required IconData icon,
    required String label,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF747579),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFDFDFE3)),
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFF747579), size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  hint,
                  style: const TextStyle(
                    color: Color(0xFFC5C5C7),
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Section des meilleures offres
  Widget _buildBestDealsSection() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Meilleures Offres',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PageView(
              controller: _offersController,
              children: [
                _buildOfferCard(
                  Icons.card_giftcard,
                  Colors.purple,
                  'Chaque jour, 50 gagnants obtiennent un séjour gratuit',
                  'Valable jusqu\'au : 15 nov',
                ),
                _buildOfferCard(
                  Icons.local_offer,
                  Colors.orange,
                  'Jusqu\'à -60%',
                  'Sur les réservations d\'hôtel en ligne',
                ),
                _buildOfferCard(
                  Icons.weekend,
                  Colors.blue,
                  'Offre spéciale week-end',
                  'Réservez maintenant et économisez',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard(IconData icon, Color color, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withOpacity(0.8),
                      color,
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B0A12),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF747579),
                      ),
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

  // Section À propos
  Widget _buildAboutSection() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pourquoi choisir GoReserve ?',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B0A12),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Nous vous offrons la meilleure expérience de réservation avec des prix compétitifs, un service client exceptionnel et une large sélection d\'hébergements de qualité.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF747579),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                _buildFeatureItem(Icons.verified, 'Réservations sécurisées'),
                _buildFeatureItem(Icons.support_agent, 'Support 24/7'),
                _buildFeatureItem(Icons.local_offer, 'Meilleurs prix garantis'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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
          Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Color(0xFF0B0A12),
            ),
          ),
        ],
      ),
    );
  }

  // Section hôtels en vedette
  Widget _buildFeaturedHotels() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hôtels en Vedette',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          if (isLoadingHotels)
            const Center(
              child: CircularProgressIndicator(),
            )
          else if (hotels.isEmpty)
            const Center(
              child: Text(
                'Aucun hôtel disponible',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            )
          else
            SizedBox(
              height: 253, // Ajusté pour correspondre à la hauteur des cartes
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: hotels.length,
                itemBuilder: (context, index) {
                  return _buildHotelCard(hotels[index]);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHotelCard(EtablissementResponse hotel) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HotelDetailPage(hotel: hotel),
          ),
        );
      },
      child: Container(
        width: 200,
        height: 253, // Augmenté de 250 à 253 pour éviter le débordement
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Image de l'hôtel - hauteur fixe
            Container(
              height: 150, // Hauteur fixe pour l'image
              width: double.infinity,
              child: hotel.imagesEtablissement.isNotEmpty
                  ? Image.network(
                      _buildImageUrl(hotel.imagesEtablissement.first),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        print('❌ Erreur de chargement d\'image: $error');
                        print('🔍 URL tentée: ${_buildImageUrl(hotel.imagesEtablissement.first)}');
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
                    )
                  : _buildDefaultImage(),
            ),
            // Informations de l'hôtel - hauteur fixe
            Container(
              height: 103, // Augmenté de 100 à 103 pour éviter le débordement
              padding: const EdgeInsets.all(12),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hotel.nom,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0B0A12),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Color(0xFF747579),
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              hotel.localisation,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF747579),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '4.5',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF747579),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    hotel.categorie,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF5143D9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  // Section restaurants en vedette
  Widget _buildFeaturedRestaurants() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Restaurants en Vedette',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          if (isLoadingRestaurants)
            const Center(
              child: CircularProgressIndicator(),
            )
          else if (restaurants.isEmpty)
            const Center(
              child: Text(
                'Aucun restaurant disponible',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            )
          else
            SizedBox(
              height: 253,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: restaurants.length,
                itemBuilder: (context, index) {
                  return _buildRestaurantCard(restaurants[index]);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRestaurantCard(EtablissementResponse restaurant) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RestaurantDetailPage(restaurant: restaurant),
          ),
        );
      },
      child: Container(
        width: 200,
        height: 253,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Image du restaurant - hauteur fixe
            Container(
              height: 150,
              width: double.infinity,
              child: restaurant.imagesEtablissement.isNotEmpty
                  ? Image.network(
                      _buildImageUrl(restaurant.imagesEtablissement.first),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildDefaultRestaurantImage();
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
                  : _buildDefaultRestaurantImage(),
            ),
            // Informations du restaurant - hauteur fixe
            Container(
              height: 103,
              padding: const EdgeInsets.all(12),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.nom,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0B0A12),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Color(0xFF747579),
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              restaurant.localisation,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF747579),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '4.5',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF747579),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    restaurant.categorie,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF5143D9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildDefaultRestaurantImage() {
    return Container(
      color: const Color(0xFFF8F9FA),
      child: const Center(
        child: Icon(
          Icons.restaurant,
          color: Color(0xFF747579),
          size: 40,
        ),
      ),
    );
  }

  // Section témoignages
  Widget _buildTestimonialsSection() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Text(
            'Ce que disent nos clients',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250, // Augmenté de 200 à 250
            child: PageView(
              controller: _testimonialsController,
              children: [
                _buildTestimonialCard(
                  'Excellent service et hôtels de qualité. Je recommande vivement GoReserve pour vos prochaines vacances !',
                  'Marie Dubois',
                  'Cliente satisfaite',
                ),
                _buildTestimonialCard(
                  'Interface intuitive et réservations rapides. Parfait pour organiser mes voyages d\'affaires.',
                  'Pierre Martin',
                  'Voyageur d\'affaires',
                ),
                _buildTestimonialCard(
                  'Prix compétitifs et large choix d\'hébergements. GoReserve est devenu mon site de référence.',
                  'Sophie Laurent',
                  'Voyageuse régulière',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestimonialCard(String text, String name, String title) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16), // Réduit de 20 à 16
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // Ajouté pour optimiser l'espace
        children: [
          const Icon(
            Icons.format_quote,
            color: Color(0xFF5143D9),
            size: 28, // Réduit de 32 à 28
          ),
          const SizedBox(height: 12), // Réduit de 16 à 12
          Flexible( // Changé de Text à Flexible pour éviter l'overflow
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15, // Réduit de 16 à 15
                color: Color(0xFF0B0A12),
                height: 1.4, // Réduit de 1.5 à 1.4
              ),
              textAlign: TextAlign.center,
              maxLines: 4, // Augmenté de 3 à 4 pour plus de flexibilité
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 12), // Réduit de 16 à 12
          Text(
            name,
            style: const TextStyle(
              fontSize: 15, // Réduit de 16 à 15
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 2), // Ajouté un petit espace
          Text(
            title,
            style: const TextStyle(
              fontSize: 13, // Réduit de 14 à 13
              color: Color(0xFF747579),
            ),
          ),
        ],
      ),
    );
  }

  // Section clients/partenaires
  Widget _buildClientsSection() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Text(
            'Nos Partenaires',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 20,
            runSpacing: 20,
            children: List.generate(6, (index) {
              return Container(
                width: 80,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFDFDFE3)),
                ),
                child: const Icon(
                  Icons.business,
                  color: Color(0xFF747579),
                  size: 30,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // Méthode pour construire l'URL complète de l'image
  String _buildImageUrl(String imagePath) {
    // Si l'image commence déjà par http, on la retourne telle quelle
    if (imagePath.startsWith('http')) {
      return imagePath;
    }
    
    // Sinon, on ajoute la base URL
    final baseUrl = ApiConfig.baseUrl;
    final fullUrl = '$baseUrl$imagePath';
    
    print('🖼️ Construction URL image:');
    print('   Chemin image: $imagePath');
    print('   Base URL: $baseUrl');
    print('   URL complète: $fullUrl');
    
    return fullUrl;
  }

  // Widget pour l'image par défaut
  Widget _buildDefaultImage() {
    return Container(
      color: const Color(0xFFF8F9FA),
      child: const Center(
        child: Icon(
          Icons.hotel,
          color: Color(0xFF747579),
          size: 40,
        ),
      ),
    );
  }
}

