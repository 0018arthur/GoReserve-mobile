import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/etablissement_response.dart';
import '../config/api_config.dart';
import 'restaurant_detail_page.dart';

class RestaurantsListPage extends StatefulWidget {
  const RestaurantsListPage({super.key});

  @override
  State<RestaurantsListPage> createState() => _RestaurantsListPageState();
}

class _RestaurantsListPageState extends State<RestaurantsListPage> {
  List<EtablissementResponse> restaurants = [];
  List<EtablissementResponse> filteredRestaurants = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';
  String selectedCategory = 'Toutes';
  String sortBy = 'Nom';
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadRestaurants();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadRestaurants() async {
    try {
      final etablissements = await ApiService().getEtablissements();
      final restaurantsList = etablissements.where((etab) => etab.type == 'RESTAURANT').toList();
      setState(() {
        restaurants = restaurantsList;
        filteredRestaurants = restaurantsList;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Erreur lors du chargement des restaurants: $e';
        isLoading = false;
      });
    }
  }

  void _filterRestaurants() {
    setState(() {
      filteredRestaurants = restaurants.where((restaurant) {
        // Filtrage par recherche
        bool matchesSearch = searchQuery.isEmpty ||
            restaurant.nom.toLowerCase().contains(searchQuery.toLowerCase()) ||
            restaurant.localisation.toLowerCase().contains(searchQuery.toLowerCase());
        
        // Filtrage par catégorie
        bool matchesCategory = selectedCategory == 'Toutes' ||
            restaurant.categorie == selectedCategory;
        
        return matchesSearch && matchesCategory;
      }).toList();
      
      // Tri des résultats
      _sortRestaurants();
    });
  }

  void _sortRestaurants() {
    switch (sortBy) {
      case 'Nom':
        filteredRestaurants.sort((a, b) => a.nom.compareTo(b.nom));
        break;
      case 'Localisation':
        filteredRestaurants.sort((a, b) => a.localisation.compareTo(b.localisation));
        break;
      case 'Catégorie':
        filteredRestaurants.sort((a, b) => a.categorie.compareTo(b.categorie));
        break;
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      searchQuery = query;
    });
    _filterRestaurants();
  }

  void _onCategoryChanged(String category) {
    setState(() {
      selectedCategory = category;
    });
    _filterRestaurants();
  }

  void _onSortChanged(String sort) {
    setState(() {
      sortBy = sort;
    });
    _sortRestaurants();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Restaurants',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B0A12),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0B0A12)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Color(0xFF0B0A12)),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        },
        backgroundColor: const Color(0xFF5143D9),
        child: const Icon(Icons.keyboard_arrow_up, color: Colors.white),
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Barre de recherche
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Rechercher un restaurant...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF747579)),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Color(0xFF747579)),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFDFDFE3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFDFDFE3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF5143D9)),
              ),
              filled: true,
              fillColor: const Color(0xFFF8F9FA),
            ),
          ),
          const SizedBox(height: 12),
          // Filtres rapides
          Row(
            children: [
              Expanded(
                child: _buildFilterChip('Toutes', selectedCategory == 'Toutes'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildFilterChip('Gastronomique', selectedCategory == 'Gastronomique'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildFilterChip('Fast-Food', selectedCategory == 'Fast-Food'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return GestureDetector(
      onTap: () => _onCategoryChanged(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF5143D9) : const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF5143D9) : const Color(0xFFDFDFE3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF747579),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFDFDFE3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filtres et Tri',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0B0A12),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Trier par:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0B0A12),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...['Nom', 'Localisation', 'Catégorie'].map((sort) => 
                    RadioListTile<String>(
                      title: Text(sort),
                      value: sort,
                      groupValue: sortBy,
                      onChanged: (value) {
                        if (value != null) {
                          _onSortChanged(value);
                          Navigator.pop(context);
                        }
                      },
                      activeColor: const Color(0xFF5143D9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
        ),
      );
    }

    if (errorMessage != null) {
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
              errorMessage!,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF747579),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadRestaurants,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5143D9),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (filteredRestaurants.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.restaurant,
              size: 64,
              color: Color(0xFF747579),
            ),
            const SizedBox(height: 16),
            Text(
              searchQuery.isNotEmpty || selectedCategory != 'Toutes'
                  ? 'Aucun restaurant trouvé pour votre recherche'
                  : 'Aucun restaurant disponible',
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF747579),
                fontWeight: FontWeight.w500,
              ),
            ),
            if (searchQuery.isNotEmpty || selectedCategory != 'Toutes') ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  _searchController.clear();
                  _onSearchChanged('');
                  _onCategoryChanged('Toutes');
                },
                child: const Text('Réinitialiser les filtres'),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRestaurants,
      color: const Color(0xFF5143D9),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: filteredRestaurants.length,
        itemBuilder: (context, index) {
          return _buildRestaurantCard(filteredRestaurants[index]);
        },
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
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Image du restaurant avec overlay
            Stack(
              children: [
                Container(
                  height: 220,
                  width: double.infinity,
                  color: const Color(0xFFF8F9FA),
                  child: restaurant.imagesEtablissement.isNotEmpty
                      ? Image.network(
                          _buildImageUrl(restaurant.imagesEtablissement.first),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            print('❌ Erreur de chargement d\'image: $error');
                            print('🔍 URL tentée: ${_buildImageUrl(restaurant.imagesEtablissement.first)}');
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
                // Overlay avec informations rapides
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          '4.5',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Badge catégorie
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5143D9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      restaurant.categorie,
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
            // Informations du restaurant
            Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom du restaurant
                  Text(
                    restaurant.nom,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0B0A12),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  
                  // Localisation
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Color(0xFF5143D9),
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          restaurant.localisation,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF747579),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Contact
                  Row(
                    children: [
                      const Icon(
                        Icons.phone,
                        color: Color(0xFF5143D9),
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          restaurant.contact,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF747579),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Action - Voir les détails
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RestaurantDetailPage(restaurant: restaurant),
                          ),
                        );
                      },
                      icon: const Icon(Icons.visibility, size: 18),
                      label: const Text(
                        'Voir les détails',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5143D9),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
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

  Widget _buildDefaultImage() {
    return Container(
      color: const Color(0xFFF8F9FA),
      child: const Center(
        child: Icon(
          Icons.restaurant,
          color: Color(0xFF747579),
          size: 48,
        ),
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

}
