import 'package:flutter/material.dart';
import '../models/chambre_response.dart';
import '../config/api_config.dart';
import 'reservation_page.dart';

class ChambreDetailPage extends StatefulWidget {
  final ChambreResponse chambre;

  const ChambreDetailPage({
    super.key,
    required this.chambre,
  });

  @override
  State<ChambreDetailPage> createState() => _ChambreDetailPageState();
}

class _ChambreDetailPageState extends State<ChambreDetailPage> {
  int currentImageIndex = 0;
  final PageController _imageController = PageController();

  @override
  void dispose() {
    _imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // AppBar avec image de fond
          _buildSliverAppBar(),
          
          // Contenu principal
          SliverToBoxAdapter(
            child: _buildContent(),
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
            widget.chambre.images.isNotEmpty
                ? Image.network(
                    _buildImageUrl(widget.chambre.images.first),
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
                    'Chambre ${widget.chambre.numero}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.chambre.type,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getEtatColor(widget.chambre.etat),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.chambre.etat,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5143D9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${widget.chambre.prixParNuit.toInt()} FCFA',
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

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Galerie d'images
          if (widget.chambre.images.isNotEmpty) ...[
            _buildImageGallery(),
            const SizedBox(height: 20),
          ],
          
          // Informations principales
          _buildMainInfo(),
          const SizedBox(height: 20),
          
          // Détails de la chambre
          _buildChambreDetails(),
          const SizedBox(height: 20),
          
          // Équipements
          _buildEquipements(),
          const SizedBox(height: 20),
          
          // Actions
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildImageGallery() {
    return Column(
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
            itemCount: widget.chambre.images.length,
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
                    _buildImageUrl(widget.chambre.images[index]),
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
        if (widget.chambre.images.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.chambre.images.length,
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
    );
  }

  Widget _buildMainInfo() {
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
            'Informations principales',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Numéro', 'Chambre ${widget.chambre.numero}'),
          _buildInfoRow('Type', widget.chambre.type),
          _buildInfoRow('État', widget.chambre.etat),
          _buildInfoRow('Capacité', '${widget.chambre.capacite} personnes'),
          _buildInfoRow('Surface', '${widget.chambre.surface.toInt()} m²'),
          _buildInfoRow('Prix par nuit', '${widget.chambre.prixParNuit.toInt()} FCFA'),
          if (widget.chambre.vue.isNotEmpty)
            _buildInfoRow('Vue', widget.chambre.vue),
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
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF0B0A12),
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF747579),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChambreDetails() {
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
            'Détails de la chambre',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          if (widget.chambre.description.isNotEmpty) ...[
            const Text(
              'Description:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF0B0A12),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.chambre.description,
              style: const TextStyle(
                color: Color(0xFF747579),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ] else ...[
            const Text(
              'Aucune description disponible pour cette chambre.',
              style: TextStyle(
                color: Color(0xFF747579),
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEquipements() {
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
            'Équipements',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Fonctionnalité des équipements à venir...',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF747579),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  _showReservationDialog();
                },
                icon: const Icon(Icons.book_online, size: 20),
                label: const Text('Réserver'),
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
                  _showContactDialog();
                },
                icon: const Icon(Icons.phone, size: 20),
                label: const Text('Contacter'),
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
    );
  }

  Widget _buildDefaultImage() {
    return Container(
      color: const Color(0xFFF8F9FA),
      child: const Center(
        child: Icon(
          Icons.bed,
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

  void _showReservationDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReservationPage(chambre: widget.chambre),
      ),
    );
  }

  void _showContactDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Contacter pour Chambre ${widget.chambre.numero}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Chambre: ${widget.chambre.numero}'),
            const SizedBox(height: 8),
            Text('Type: ${widget.chambre.type}'),
            const SizedBox(height: 8),
            Text('État: ${widget.chambre.etat}'),
            const SizedBox(height: 8),
            Text('Prix: ${widget.chambre.prixParNuit.toInt()} FCFA/nuit'),
            const SizedBox(height: 16),
            const Text(
              'Fonctionnalité de contact à venir...',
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
                  content: Text('Contact pour Chambre ${widget.chambre.numero} - Fonctionnalité à venir'),
                  backgroundColor: const Color(0xFF5143D9),
                ),
              );
            },
            child: const Text('Contacter'),
          ),
        ],
      ),
    );
  }
}