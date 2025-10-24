import 'package:flutter/material.dart';
import '../models/reservation_response.dart';

class ReservationDetailPage extends StatelessWidget {
  final ReservationResponse reservation;

  const ReservationDetailPage({
    super.key,
    required this.reservation,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Détails de la réservation'),
        backgroundColor: const Color(0xFF5143D9),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec statut
            _buildHeaderCard(),
            const SizedBox(height: 20),
            
            // Informations de la chambre
            _buildChambreCard(),
            const SizedBox(height: 20),
            
            // Dates et heures
            _buildDatesCard(),
            const SizedBox(height: 20),
            
            // Informations des invités
            _buildGuestsCard(),
            const SizedBox(height: 20),
            
            // Informations de contact
            _buildContactCard(),
            const SizedBox(height: 20),
            
            // Informations de paiement
            _buildPaymentCard(),
            const SizedBox(height: 20),
            
            // Services (si disponibles)
            if (reservation.services != null && reservation.services!.isNotEmpty)
              _buildServicesCard(),
            if (reservation.services != null && reservation.services!.isNotEmpty)
              const SizedBox(height: 20),
            
            // Commentaires (si disponibles)
            if (reservation.commentaires != null && reservation.commentaires!.isNotEmpty)
              _buildCommentsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF5143D9).withOpacity(0.1),
            const Color(0xFF5143D9).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF5143D9).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF5143D9).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.bed,
                  color: Color(0xFF5143D9),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Réservation #${reservation.id.substring(0, 8).toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B0A12),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${reservation.numeroChambre ?? reservation.chambre?.numero ?? 'N/A'} - ${reservation.typeChambre ?? reservation.chambre?.type ?? 'N/A'}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF747579),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusChip(reservation.statut),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChambreCard() {
    return _buildInfoCard(
      'Informations de la chambre',
      Icons.bed,
      const Color(0xFF5143D9),
      [
        _buildInfoRow('Numéro', '${reservation.numeroChambre ?? reservation.chambre?.numero ?? 'N/A'}'),
        _buildInfoRow('Type', '${reservation.typeChambre ?? reservation.chambre?.type ?? 'N/A'}'),
        if (reservation.etablissementNom != null || reservation.chambre?.etablissementNom != null)
          _buildInfoRow('Établissement', '${reservation.etablissementNom ?? reservation.chambre?.etablissementNom ?? 'N/A'}'),
        if (reservation.nombreNuits != null)
          _buildInfoRow('Nombre de nuits', '${reservation.nombreNuits}'),
      ],
    );
  }

  Widget _buildDatesCard() {
    return _buildInfoCard(
      'Dates et heures',
      Icons.calendar_today,
      Colors.blue,
      [
        _buildInfoRow('Date d\'arrivée', _formatDate(reservation.dateArrivee)),
        _buildInfoRow('Date de départ', _formatDate(reservation.dateDepart)),
        if (reservation.heureArrivee.isNotEmpty)
          _buildInfoRow('Heure d\'arrivée', reservation.heureArrivee),
        if (reservation.heureDepart.isNotEmpty)
          _buildInfoRow('Heure de départ', reservation.heureDepart),
      ],
    );
  }

  Widget _buildGuestsCard() {
    return _buildInfoCard(
      'Invités',
      Icons.people,
      Colors.green,
      [
        _buildInfoRow('Adultes', '${reservation.nombreAdultes}'),
        _buildInfoRow('Enfants', '${reservation.nombreEnfants}'),
        _buildInfoRow('Total', '${reservation.nombreAdultes + reservation.nombreEnfants} personnes'),
      ],
    );
  }

  Widget _buildContactCard() {
    return _buildInfoCard(
      'Informations de contact',
      Icons.person,
      Colors.orange,
      [
        _buildInfoRow('Nom complet', reservation.nomComplet),
        _buildInfoRow('Email', reservation.email),
        _buildInfoRow('Téléphone', reservation.telephone),
      ],
    );
  }

  Widget _buildPaymentCard() {
    return _buildInfoCard(
      'Paiement',
      Icons.payment,
      Colors.purple,
      [
        _buildInfoRow('Moyen de paiement', _getPaymentMethodName(reservation.moyenPaiement)),
        _buildInfoRow('Prix total', '${reservation.prixTotal.toInt()} FCFA'),
        if (reservation.montantPayeEnLigne != null)
          _buildInfoRow('Montant payé en ligne', '${reservation.montantPayeEnLigne!.toInt()} FCFA'),
        if (reservation.montantAPayerALArrivee != null)
          _buildInfoRow('À payer à l\'arrivée', '${reservation.montantAPayerALArrivee!.toInt()} FCFA'),
      ],
    );
  }

  Widget _buildServicesCard() {
    return _buildInfoCard(
      'Services sélectionnés',
      Icons.room_service,
      Colors.teal,
      reservation.services!.map((service) => 
        _buildInfoRow(service.nom, '${service.prix.toInt()} FCFA')
      ).toList(),
    );
  }

  Widget _buildCommentsCard() {
    return _buildInfoCard(
      'Commentaires',
      Icons.comment,
      Colors.brown,
      [
        _buildInfoRow('Demandes spéciales', reservation.commentaires!),
      ],
    );
  }


  Widget _buildInfoCard(String title, IconData icon, Color color, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF747579),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF0B0A12),
              ),
            ),
          ),
        ],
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

  String _getPaymentMethodName(String method) {
    switch (method.toLowerCase()) {
      case 'especes':
        return 'Espèces';
      case 'carte':
        return 'Carte bancaire';
      case 'mobile_money':
        return 'Mobile Money';
      case 'virement':
        return 'Virement bancaire';
      default:
        return method;
    }
  }
}
