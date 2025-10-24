import 'package:flutter/material.dart';
import '../models/reservation_response.dart';
import '../services/api_service.dart';
import 'reservation_detail_page.dart';

class MyReservationsPage extends StatefulWidget {
  const MyReservationsPage({super.key});

  @override
  State<MyReservationsPage> createState() => _MyReservationsPageState();
}

class _MyReservationsPageState extends State<MyReservationsPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  
  List<ReservationResponse> _reservations = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadReservations();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadReservations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final reservations = await ApiService().getUserReservations();
      setState(() {
        _reservations = reservations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Réservations'),
        backgroundColor: const Color(0xFF5143D9),
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, size: 18),
                  const SizedBox(width: 8),
                  Text('Actives (${_getActiveReservations().length})'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cancel, size: 18),
                  const SizedBox(width: 8),
                  Text('Annulées (${_getCancelledReservations().length})'),
                ],
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? _buildLoadingWidget()
          : _errorMessage != null
              ? _buildErrorWidget()
              : _reservations.isEmpty
                  ? _buildEmptyWidget()
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildReservationsList(_getActiveReservations()),
                        _buildReservationsList(_getCancelledReservations()),
                      ],
                    ),
    );
  }

  List<ReservationResponse> _getActiveReservations() {
    return _reservations.where((reservation) => 
      reservation.statut == 'CONFIRMEE' || reservation.statut == 'EN_ATTENTE'
    ).toList();
  }

  List<ReservationResponse> _getCancelledReservations() {
    return _reservations.where((reservation) => 
      reservation.statut == 'ANNULEE'
    ).toList();
  }

  Widget _buildLoadingWidget() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
          ),
          SizedBox(height: 16),
          Text(
            'Chargement de vos réservations...',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF747579),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Erreur de chargement',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0B0A12),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Une erreur inattendue s\'est produite',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF747579),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadReservations,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5143D9),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 64,
              color: Color(0xFF747579),
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucune réservation',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0B0A12),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Vous n\'avez pas encore de réservations.\nCommencez par explorer nos hôtels !',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF747579),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5143D9),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.explore),
              label: const Text('Explorer les hôtels'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReservationsList(List<ReservationResponse> reservations) {
    if (reservations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _tabController.index == 0 ? Icons.check_circle_outline : Icons.cancel_outlined,
                size: 64,
                color: const Color(0xFF747579),
              ),
              const SizedBox(height: 16),
              Text(
                _tabController.index == 0 ? 'Aucune réservation active' : 'Aucune réservation annulée',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B0A12),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _tabController.index == 0 
                    ? 'Vos réservations confirmées apparaîtront ici'
                    : 'Vos réservations annulées apparaîtront ici',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF747579),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadReservations,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reservations.length,
        itemBuilder: (context, index) {
          return _buildReservationCard(reservations[index]);
        },
      ),
    );
  }

  Widget _buildReservationCard(ReservationResponse reservation) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: InkWell(
        onTap: () => _showReservationDetails(reservation),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec statut
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reservation.etablissementNom ?? reservation.chambre?.etablissementNom ?? 'Hôtel',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0B0A12),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Chambre ${reservation.numeroChambre ?? reservation.chambre?.numero ?? 'N/A'} - ${reservation.typeChambre ?? reservation.chambre?.type ?? 'N/A'}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF747579),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: _buildStatusChip(reservation.statut),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Dates
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Color(0xFF747579)),
                  const SizedBox(width: 8),
                  Text(
                    '${_formatDate(reservation.dateArrivee)} → ${_formatDate(reservation.dateDepart)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF0B0A12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Personnes
              Row(
                children: [
                  const Icon(Icons.people, size: 16, color: Color(0xFF747579)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${reservation.nombreAdultes} adulte${reservation.nombreAdultes > 1 ? 's' : ''}${reservation.nombreEnfants > 0 ? ', ${reservation.nombreEnfants} enfant${reservation.nombreEnfants > 1 ? 's' : ''}' : ''}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF0B0A12),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Prix
              Row(
                children: [
                  const Icon(Icons.attach_money, size: 16, color: Color(0xFF5143D9)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${reservation.prixTotal.toInt()} FCFA',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5143D9),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Actions
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showReservationDetails(reservation),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF5143D9),
                    side: const BorderSide(color: Color(0xFF5143D9)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.visibility, size: 18),
                  label: const Text(
                    'Voir les détails',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;
    
    switch (status.toUpperCase()) {
      case 'CONFIRMEE':
        color = Colors.green;
        label = 'Confirmée';
        break;
      case 'EN_ATTENTE':
        color = Colors.orange;
        label = 'En attente';
        break;
      case 'ANNULEE':
        color = Colors.red;
        label = 'Annulée';
        break;
      case 'TERMINEE':
        color = Colors.blue;
        label = 'Terminée';
        break;
      default:
        color = const Color(0xFF747579);
        label = status;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  void _showReservationDetails(ReservationResponse reservation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReservationDetailPage(reservation: reservation),
      ),
    );
  }
}
