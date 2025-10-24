import 'package:flutter/material.dart';
import '../models/chambre_response.dart';
import '../models/reservation_request.dart';
import '../models/service_response.dart';
import '../services/api_service.dart';
import 'reservation_page.dart';

class PaymentPage extends StatefulWidget {
  final ChambreResponse chambre;
  final DateTime dateArrivee;
  final DateTime dateDepart;
  final TimeOfDay heureArrivee;
  final TimeOfDay heureDepart;
  final int nombreAdultes;
  final int nombreEnfants;
  final String nomComplet;
  final String email;
  final String telephone;
  final String commentaires;
  final List<SelectedService> selectedServices;
  final double total;

  const PaymentPage({
    super.key,
    required this.chambre,
    required this.dateArrivee,
    required this.dateDepart,
    required this.heureArrivee,
    required this.heureDepart,
    required this.nombreAdultes,
    required this.nombreEnfants,
    required this.nomComplet,
    required this.email,
    required this.telephone,
    required this.commentaires,
    required this.selectedServices,
    required this.total,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String _selectedPaymentMethod = 'especes';
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Finaliser le paiement'),
        backgroundColor: const Color(0xFF5143D9),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            _buildHeader(),
            const SizedBox(height: 24),
            
            // Résumé de la réservation
            _buildReservationSummary(),
            const SizedBox(height: 24),
            
            // Options de paiement
            _buildPaymentOptions(),
            const SizedBox(height: 32),
            
            // Bouton de confirmation
            _buildConfirmButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF5143D9).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.payment,
              color: Color(0xFF5143D9),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Finalisation du paiement',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B0A12),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Chambre ${widget.chambre.numero} - ${widget.chambre.type}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF747579),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReservationSummary() {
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
              const Icon(Icons.receipt, color: Color(0xFF5143D9), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Résumé de votre réservation',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B0A12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Détails de la chambre
          _buildSummaryItem('Chambre', '${widget.chambre.numero} - ${widget.chambre.type}'),
          _buildSummaryItem('Dates', '${widget.dateArrivee.day}/${widget.dateArrivee.month}/${widget.dateArrivee.year} → ${widget.dateDepart.day}/${widget.dateDepart.month}/${widget.dateDepart.year}'),
          _buildSummaryItem('Nuits', '${_calculateNights()} nuit${_calculateNights() > 1 ? 's' : ''}'),
          _buildSummaryItem('Heures', '${widget.heureArrivee.format(context)} → ${widget.heureDepart.format(context)}'),
          _buildSummaryItem('Personnes', '${widget.nombreAdultes} adulte${widget.nombreAdultes > 1 ? 's' : ''}${widget.nombreEnfants > 0 ? ', ${widget.nombreEnfants} enfant${widget.nombreEnfants > 1 ? 's' : ''}' : ''}'),
          
          // Services sélectionnés
          if (widget.selectedServices.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Services sélectionnés:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0B0A12),
              ),
            ),
            const SizedBox(height: 8),
            ...(widget.selectedServices.map((service) => Padding(
              padding: const EdgeInsets.only(left: 8, top: 4),
              child: Row(
                children: [
                  const Text('• ', style: TextStyle(color: Color(0xFF747579))),
                  Expanded(
                    child: Text(
                      '${service.service.nom} (${service.nombreJours} jour${service.nombreJours > 1 ? 's' : ''}) - ${service.total.toInt()} FCFA',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF747579),
                      ),
                    ),
                  ),
                ],
              ),
            ))),
          ],
          
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          
          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total à payer:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B0A12),
                ),
              ),
              Text(
                '${widget.total.toInt()} FCFA',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5143D9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF747579),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF0B0A12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choisissez votre mode de paiement',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 16),
        
        // Paiement en espèces
        _buildPaymentOption(
          value: 'especes',
          icon: Icons.money,
          title: 'Paiement en espèces',
          subtitle: 'Payez à l\'arrivée à l\'hôtel',
          description: 'Vous paierez le montant total à votre arrivée à l\'hôtel.',
        ),
        
        const SizedBox(height: 12),
        
        // Paiement par carte
        _buildPaymentOption(
          value: 'carte',
          icon: Icons.credit_card,
          title: 'Carte bancaire',
          subtitle: 'Paiement sécurisé en ligne',
          description: 'Paiement immédiat et sécurisé avec votre carte bancaire.',
        ),
        
        const SizedBox(height: 12),
        
        // Mobile Money
        _buildPaymentOption(
          value: 'mobile_money',
          icon: Icons.phone_android,
          title: 'Mobile Money',
          subtitle: 'Orange Money, MTN Money, etc.',
          description: 'Paiement via votre portefeuille mobile.',
        ),
        
        const SizedBox(height: 12),
        
        // Virement bancaire
        _buildPaymentOption(
          value: 'virement',
          icon: Icons.account_balance,
          title: 'Virement bancaire',
          subtitle: 'Transfert vers notre compte',
          description: 'Effectuez un virement vers notre compte bancaire.',
        ),
      ],
    );
  }

  Widget _buildPaymentOption({
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
    required String description,
  }) {
    final isSelected = _selectedPaymentMethod == value;
    
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF5143D9).withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? const Color(0xFF5143D9) : const Color(0xFFDFDFE3),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF5143D9) : const Color(0xFF747579),
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? const Color(0xFF5143D9) : const Color(0xFF0B0A12),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF747579),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF747579),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF5143D9),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isProcessing ? null : _processPayment,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF5143D9),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        icon: _isProcessing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.payment, size: 22),
        label: _isProcessing
            ? const Text(
                'Traitement en cours...',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              )
            : Text(
                'Confirmer le paiement (${widget.total.toInt()} FCFA)',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  int _calculateNights() {
    // Normaliser les dates (enlever l'heure pour ne garder que la date)
    final dateArrivee = DateTime(widget.dateArrivee.year, widget.dateArrivee.month, widget.dateArrivee.day);
    final dateDepart = DateTime(widget.dateDepart.year, widget.dateDepart.month, widget.dateDepart.day);
    
    // La date de départ doit être au moins le jour suivant de l'arrivée
    if (dateDepart.isBefore(dateArrivee.add(const Duration(days: 1)))) {
      return 0; // Dates invalides
    }
    
    // Calculer la différence en jours entre les dates normalisées
    final difference = dateDepart.difference(dateArrivee).inDays;
    
    // Le nombre de nuits = différence en jours
    return difference;
  }

  Future<void> _processPayment() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      // Récupérer l'ID de l'utilisateur connecté
      final userId = await ApiService().getCurrentUserId();
      if (userId == null) {
        throw Exception('Impossible de récupérer l\'ID de l\'utilisateur. Veuillez vous reconnecter.');
      }

      // Calculer le nombre de nuits
      final nombreNuits = _calculateNights();
      
      // Préparer les données de la réservation (comme dans Angular)
      final reservationData = ReservationRequest(
        chambreId: widget.chambre.trackingId,
        utilisateurTrackingId: userId, // Changé de utilisateurId
        dateArrivee: _formatDateForApi(widget.dateArrivee),
        dateDepart: _formatDateForApi(widget.dateDepart),
        heureArrivee: widget.heureArrivee.format(context),
        heureDepart: widget.heureDepart.format(context),
        nombreAdultes: widget.nombreAdultes,
        nombreEnfants: widget.nombreEnfants,
        nomComplet: widget.nomComplet,
        email: widget.email,
        telephone: widget.telephone,
        moyenPaiement: _selectedPaymentMethod,
        commentaires: widget.commentaires.isNotEmpty ? widget.commentaires : null,
        services: widget.selectedServices.isNotEmpty 
            ? widget.selectedServices.map((s) => {
                'serviceTrackingId': s.service.trackingId,
                'nom': s.service.nom,
                'prix': s.service.prix,
                'nombreJours': s.nombreJours,
                'total': s.total,
              }).toList()
            : null,
        total: widget.total,
        nombreNuits: nombreNuits,
        statut: 'EN_ATTENTE', // Statut initial comme dans Angular
        montantPayeEnLigne: _selectedPaymentMethod == 'especes' ? widget.chambre.prixReservation : widget.total,
        montantAPayerALArrivee: _selectedPaymentMethod == 'especes' ? (widget.total - widget.chambre.prixReservation) : 0.0,
      );

      print('🏨 Création de la réservation...');
      print('🔐 Utilisateur ID: $userId');
      print('🔗 Chambre ID: ${widget.chambre.trackingId}');
      print('📅 Dates: ${reservationData.dateArrivee} → ${reservationData.dateDepart}');
      print('💰 Total: ${widget.total} FCFA');
      print('💳 Mode de paiement: $_selectedPaymentMethod');

      // Créer la réservation via l'API
      final createdReservation = await ApiService().createReservation(reservationData);
      
      print('✅ Réservation créée avec succès: ${createdReservation['id']}');

      setState(() {
        _isProcessing = false;
      });

      // Afficher le message de succès
      _showSuccessDialog();
      
    } catch (e) {
      print('❌ Erreur lors de la création de la réservation: $e');
      
      setState(() {
        _isProcessing = false;
      });

      // Afficher un message d'erreur spécifique selon le type d'erreur
      String errorMessage = e.toString();
      if (errorMessage.contains('Accès refusé')) {
        _showPermissionErrorDialog();
      } else {
        _showErrorDialog(errorMessage);
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 28),
              const SizedBox(width: 8),
              const Text('Paiement réussi !'),
            ],
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.9,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              Text(
                _getSuccessMessage(),
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Détails de votre réservation:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildAlignedDetailRow('Chambre', '${widget.chambre.numero} - ${widget.chambre.type}'),
                    _buildAlignedDetailRow('Dates', '${widget.dateArrivee.day}/${widget.dateArrivee.month}/${widget.dateArrivee.year} → ${widget.dateDepart.day}/${widget.dateDepart.month}/${widget.dateDepart.year}'),
                    _buildAlignedDetailRow('Nuits', '${_calculateNights()} nuit${_calculateNights() > 1 ? 's' : ''}'),
                    _buildAlignedDetailRow('Personnes', '${widget.nombreAdultes} adulte${widget.nombreAdultes > 1 ? 's' : ''}${widget.nombreEnfants > 0 ? ', ${widget.nombreEnfants} enfant${widget.nombreEnfants > 1 ? 's' : ''}' : ''}'),
                    _buildAlignedDetailRow('Total', '${widget.total.toInt()} FCFA'),
                    _buildAlignedDetailRow('Mode de paiement', _getPaymentMethodName()),
                  ],
                ),
              ),
            ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Fermer le dialog de succès
                Navigator.of(context).pop(); // Retourner à la page précédente
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5143D9),
                foregroundColor: Colors.white,
              ),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  String _getSuccessMessage() {
    switch (_selectedPaymentMethod) {
      case 'especes':
        return 'Votre réservation pour la chambre ${widget.chambre.numero} a été confirmée. Vous paierez à l\'arrivée à l\'hôtel.';
      case 'carte':
        return 'Votre réservation pour la chambre ${widget.chambre.numero} a été confirmée avec paiement par carte.';
      case 'mobile_money':
        return 'Votre réservation pour la chambre ${widget.chambre.numero} a été confirmée avec Mobile Money.';
      case 'virement':
        return 'Votre réservation pour la chambre ${widget.chambre.numero} a été confirmée. Effectuez le virement bancaire.';
      default:
        return 'Votre réservation pour la chambre ${widget.chambre.numero} a été confirmée.';
    }
  }

  String _getPaymentMethodName() {
    switch (_selectedPaymentMethod) {
      case 'especes':
        return 'Paiement en espèces';
      case 'carte':
        return 'Carte bancaire';
      case 'mobile_money':
        return 'Mobile Money';
      case 'virement':
        return 'Virement bancaire';
      default:
        return 'Inconnu';
    }
  }

  Widget _buildAlignedDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF747579),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF0B0A12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateForApi(DateTime date) {
    // Formater la date au format ISO (YYYY-MM-DD) comme dans Angular
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _showErrorDialog(String errorMessage) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.error, color: Colors.red, size: 28),
              const SizedBox(width: 8),
              const Text('Erreur de réservation'),
            ],
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Une erreur est survenue lors de la création de votre réservation.',
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      errorMessage,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _processPayment(); // Réessayer
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5143D9),
                foregroundColor: Colors.white,
              ),
              child: const Text('Réessayer'),
            ),
          ],
        );
      },
    );
  }

  void _showPermissionErrorDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.lock, color: Colors.orange, size: 28),
              const SizedBox(width: 8),
              const Text('Permissions insuffisantes'),
            ],
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.85,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Vous n\'avez pas les permissions nécessaires pour créer des réservations.',
                    style: TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.info, color: Colors.orange, size: 24),
                        const SizedBox(height: 8),
                        const Text(
                          'Solutions possibles :',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '• Vérifiez que votre compte a les permissions de réservation\n'
                          '• Contactez l\'administrateur pour activer votre compte\n'
                          '• Essayez de vous reconnecter',
                          style: TextStyle(fontSize: 11),
                          textAlign: TextAlign.left,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Optionnel : rediriger vers la page de connexion
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5143D9),
                foregroundColor: Colors.white,
              ),
              child: const Text('Se reconnecter'),
            ),
          ],
        );
      },
    );
  }
}


