import 'package:flutter/material.dart';
import '../models/chambre_response.dart';
import '../models/reservation_request.dart';
import '../models/service_response.dart';
import '../services/api_service.dart';
import 'payment_page.dart';

// Classe pour gérer les services sélectionnés avec leurs paramètres
class SelectedService {
  final ServiceResponse service;
  int nombreJours;
  int nombrePersonnes;
  double total;

  SelectedService({
    required this.service,
    required this.nombreJours,
    required this.nombrePersonnes,
    required this.total,
  });

  // Calculer le total du service
  void calculateTotal() {
    if (service.prix > 0) {
      total = service.prix * nombreJours * nombrePersonnes;
    } else {
      total = 0;
    }
  }

  // Vérifier si le service est gratuit
  bool get isGratuit => service.prix == 0;

  // Obtenir le type de prix
  String get typePrix => isGratuit ? 'GRATUIT' : 'PAYANT';
}

class ReservationPage extends StatefulWidget {
  final ChambreResponse chambre;

  const ReservationPage({
    super.key,
    required this.chambre,
  });

  @override
  State<ReservationPage> createState() => _ReservationPageState();
}

class _ReservationPageState extends State<ReservationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _commentairesController = TextEditingController();
  
  DateTime? _dateArrivee;
  DateTime? _dateDepart;
  TimeOfDay _heureArrivee = const TimeOfDay(hour: 12, minute: 30);
  TimeOfDay _heureDepart = const TimeOfDay(hour: 16, minute: 30);
  int _nombreAdultes = 2;
  int _nombreEnfants = 0;
  String _moyenPaiement = 'especes';
  
  bool _isLoadingReservation = false;
  
  // Services disponibles et sélectionnés
  List<ServiceResponse> _availableServices = [];
  List<SelectedService> _selectedServices = [];
  bool _isLoadingServices = false;

  @override
  void initState() {
    super.initState();
    // Initialiser les dates par défaut
    _dateArrivee = DateTime.now();
    _dateDepart = DateTime.now().add(const Duration(days: 1));
    
    // Charger les services disponibles
    _loadAvailableServices();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    _commentairesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Réserver Chambre ${widget.chambre.numero}'),
        backgroundColor: const Color(0xFF5143D9),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec informations de la chambre
              _buildChambreHeader(),
              const SizedBox(height: 24),
              
              // Formulaire de réservation
              _buildReservationForm(),
              const SizedBox(height: 32),
              
              // Boutons d'action
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChambreHeader() {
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
                      'Chambre ${widget.chambre.numero}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B0A12),
                      ),
                    ),
                    Text(
                      widget.chambre.type,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF747579),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Informations de la chambre
          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  'Prix par nuit',
                  '${widget.chambre.prixParNuit.toInt()} FCFA',
                  Icons.attach_money,
                  const Color(0xFF5143D9),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInfoCard(
                  'Capacité',
                  '${widget.chambre.capacite} personnes',
                  Icons.people,
                  Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  'Surface',
                  '${widget.chambre.surface.toInt()} m²',
                  Icons.square_foot,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInfoCard(
                  'État',
                  widget.chambre.etat,
                  Icons.info,
                  _getEtatColor(widget.chambre.etat),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon, Color color) {
    return Container(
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
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF747579),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReservationForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Informations de réservation',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 20),
        
        // Dates
        _buildDateSection(),
        const SizedBox(height: 20),
        
        // Heures
        _buildTimeSection(),
        const SizedBox(height: 20),
        
        // Nombre de personnes
        _buildPersonsSection(),
        const SizedBox(height: 20),
        
        // Informations personnelles
        _buildPersonalInfoSection(),
        const SizedBox(height: 20),
        
        // Moyen de paiement
        _buildPaymentSection(),
        const SizedBox(height: 20),
        
        // Commentaires
        _buildCommentsSection(),
        const SizedBox(height: 20),
        
        // Services disponibles
        _buildServicesSection(),
        const SizedBox(height: 20),
        
        // Résumé de la réservation
        _buildReservationSummary(),
      ],
    );
  }

  Widget _buildDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dates de séjour',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildDateField(
                'Date d\'arrivée *',
                _dateArrivee,
                (date) {
                  setState(() {
                    _dateArrivee = date;
                    if (_dateDepart != null && _dateDepart!.isBefore(date.add(const Duration(days: 1)))) {
                      _dateDepart = date.add(const Duration(days: 1));
                    }
                    // Recalculer les services sélectionnés avec le nouveau nombre de nuits
                    _updateSelectedServicesForNewDates();
                  });
                },
                Icons.calendar_today,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildDateField(
                'Date de départ *',
                _dateDepart,
                (date) {
                  setState(() {
                    _dateDepart = date;
                    // Recalculer les services sélectionnés avec le nouveau nombre de nuits
                    _updateSelectedServicesForNewDates();
                  });
                },
                Icons.calendar_today,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Message d'erreur si les dates sont invalides
        if (_dateArrivee != null && _dateDepart != null && !_areDatesValid())
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning, color: Colors.red, size: 16),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'La date de départ doit être au moins le jour suivant de l\'arrivée',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDateField(String label, DateTime? date, Function(DateTime) onDateSelected, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final selectedDate = await showDatePicker(
              context: context,
              initialDate: date ?? DateTime.now(),
              firstDate: label.contains('arrivée') ? DateTime.now() : (_dateArrivee?.add(const Duration(days: 1)) ?? DateTime.now().add(const Duration(days: 1))),
              lastDate: DateTime.now().add(const Duration(days: 7)), // Maximum 7 jours à l'avance comme dans Angular
            );
            if (selectedDate != null) {
              onDateSelected(selectedDate);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFDFDFE3)),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: const Color(0xFF747579)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    date != null 
                        ? '${date.day}/${date.month}/${date.year}'
                        : 'Sélectionner une date',
                    style: TextStyle(
                      color: date != null ? const Color(0xFF0B0A12) : const Color(0xFF747579),
                      fontSize: 16,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Color(0xFF747579)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Heures',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTimeField(
                'Heure d\'arrivée',
                _heureArrivee,
                (time) {
                  setState(() {
                    _heureArrivee = time;
                  });
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTimeField(
                'Heure de départ',
                _heureDepart,
                (time) {
                  setState(() {
                    _heureDepart = time;
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimeField(String label, TimeOfDay time, Function(TimeOfDay) onTimeSelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final selectedTime = await showTimePicker(
              context: context,
              initialTime: time,
            );
            if (selectedTime != null) {
              onTimeSelected(selectedTime);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFDFDFE3)),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time, size: 20, color: Color(0xFF747579)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    time.format(context),
                    style: const TextStyle(
                      color: Color(0xFF0B0A12),
                      fontSize: 16,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Color(0xFF747579)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonsSection() {
    final supplements = _getSupplementDetails();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nombre de personnes',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildDropdownField<int>(
                'Nombre d\'adultes *',
                _nombreAdultes,
                [1, 2, 3, 4],
                (value) => '${value} Adulte${value > 1 ? 's' : ''}',
                (value) {
                  setState(() {
                    _nombreAdultes = value;
                    // Mettre à jour les services sélectionnés avec le nouveau nombre de personnes
                    _updateSelectedServicesForNewPersons();
                  });
                },
                Icons.person,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildDropdownField<int>(
                'Nombre d\'enfants',
                _nombreEnfants,
                [0, 1, 2, 3],
                (value) => '${value} Enfant${value > 1 ? 's' : ''}',
                (value) {
                  setState(() {
                    _nombreEnfants = value;
                    // Mettre à jour les services sélectionnés avec le nouveau nombre de personnes
                    _updateSelectedServicesForNewPersons();
                  });
                },
                Icons.child_care,
              ),
            ),
          ],
        ),
        
        // Indicateur de suppléments (comme Angular)
        if (supplements.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber,
                  color: Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Suppléments appliqués',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ...supplements.map((supplement) => Text(
                        '• ${supplement['description']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.orange,
                        ),
                      )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDropdownField<T>(
    String label,
    T value,
    List<T> items,
    String Function(T) itemText,
    Function(T) onChanged,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFDFDFE3)),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF747579)),
              items: items.map((T item) {
                return DropdownMenuItem<T>(
                  value: item,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 18, color: const Color(0xFF747579)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          itemText(item),
                          style: const TextStyle(
                            color: Color(0xFF0B0A12),
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (T? newValue) {
                if (newValue != null) {
                  onChanged(newValue);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Informations personnelles',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _nomController,
          label: 'Nom complet *',
          icon: Icons.person,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer votre nom complet';
            }
            if (value.length < 2) {
              return 'Le nom doit contenir au moins 2 caractères';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _emailController,
          label: 'Email *',
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer votre email';
            }
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'Veuillez entrer un email valide';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _telephoneController,
          label: 'Téléphone *',
          icon: Icons.phone,
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer votre téléphone';
            }
            if (value.length < 8) {
              return 'Le téléphone doit contenir au moins 8 caractères';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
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
        fillColor: Colors.white,
      ),
      validator: validator,
    );
  }

  Widget _buildPaymentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Moyen de paiement',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFDFDFE3)),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _moyenPaiement,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF747579)),
              items: const [
                DropdownMenuItem(value: 'especes', child: Text('Espèces')),
                DropdownMenuItem(value: 'carte', child: Text('Carte bancaire')),
                DropdownMenuItem(value: 'mobile_money', child: Text('Mobile Money')),
                DropdownMenuItem(value: 'virement', child: Text('Virement bancaire')),
              ],
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _moyenPaiement = newValue;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Commentaires ou demandes spéciales',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _commentairesController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Demandes spéciales, allergies, préférences...',
            prefixIcon: const Icon(Icons.comment),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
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
            fillColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Bouton principal de confirmation
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: (_isLoadingReservation || !_areDatesValid()) ? null : _submitReservation,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5143D9),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            icon: _isLoadingReservation
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.check_circle_outline, size: 22),
            label: _isLoadingReservation
                ? const Text(
                    'Création en cours...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : const Text(
                    'Confirmer la réservation',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        
        // Bouton secondaire d'annulation
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _isLoadingReservation ? null : () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF747579),
              side: const BorderSide(color: Color(0xFFDFDFE3)),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.close, size: 20),
            label: const Text(
              'Annuler',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        
        // Informations supplémentaires
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFDFDFE3)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: Color(0xFF5143D9),
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Vous recevrez une confirmation par email après validation de votre réservation.',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF747579),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _submitReservation() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_dateArrivee == null || _dateDepart == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner les dates d\'arrivée et de départ'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Vérifier que la date de départ est au moins le jour suivant de l'arrivée
    if (_dateDepart!.isBefore(_dateArrivee!.add(const Duration(days: 1)))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La date de départ doit être au moins le jour suivant de l\'arrivée'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Naviguer vers la page de paiement
    _navigateToPaymentPage();
  }

  // Naviguer vers la page de paiement
  void _navigateToPaymentPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentPage(
          chambre: widget.chambre,
          dateArrivee: _dateArrivee!,
          dateDepart: _dateDepart!,
          heureArrivee: _heureArrivee,
          heureDepart: _heureDepart,
          nombreAdultes: _nombreAdultes,
          nombreEnfants: _nombreEnfants,
          nomComplet: _nomController.text.trim(),
          email: _emailController.text.trim(),
          telephone: _telephoneController.text.trim(),
          commentaires: _commentairesController.text.trim(),
          selectedServices: _selectedServices,
          total: _calculateTotal(),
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

  // Charger les services disponibles
  Future<void> _loadAvailableServices() async {
    setState(() {
      _isLoadingServices = true;
    });

    try {
      final services = await ApiService().getServices(widget.chambre.etablissementTrackingId);
      setState(() {
        _availableServices = services;
        _isLoadingServices = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingServices = false;
      });
      print('Erreur lors du chargement des services: $e');
    }
  }

  // Ajouter un service à la réservation
  void _addServiceToReservation(ServiceResponse service) {
    if (!_selectedServices.any((s) => s.service.trackingId == service.trackingId)) {
      final nights = _calculateNights();
      final totalPersons = _nombreAdultes + _nombreEnfants;
      
      final selectedService = SelectedService(
        service: service,
        nombreJours: nights > 0 ? nights : 1,
        nombrePersonnes: totalPersons > 0 ? totalPersons : 1,
        total: 0,
      );
      selectedService.calculateTotal();
      
      setState(() {
        _selectedServices.add(selectedService);
      });
    }
  }

  // Retirer un service de la réservation
  void _removeServiceFromReservation(String serviceId) {
    setState(() {
      _selectedServices.removeWhere((selectedService) => selectedService.service.trackingId == serviceId);
    });
  }

  // Vérifier si un service est sélectionné
  bool _isServiceSelected(String serviceId) {
    return _selectedServices.any((selectedService) => selectedService.service.trackingId == serviceId);
  }

  // Mettre à jour le nombre de jours d'un service
  void _updateServiceDays(String serviceId, int nombreJours) {
    final nights = _calculateNights();
    final validDays = nombreJours.clamp(1, nights);
    
    setState(() {
      final index = _selectedServices.indexWhere((s) => s.service.trackingId == serviceId);
      if (index != -1) {
        _selectedServices[index].nombreJours = validDays;
        _selectedServices[index].calculateTotal();
      }
    });
  }

  // Mettre à jour le nombre de personnes d'un service
  void _updateServicePersons(String serviceId, int nombrePersonnes) {
    final totalPersons = _nombreAdultes + _nombreEnfants;
    final validPersons = nombrePersonnes.clamp(1, totalPersons);
    
    setState(() {
      final index = _selectedServices.indexWhere((s) => s.service.trackingId == serviceId);
      if (index != -1) {
        _selectedServices[index].nombrePersonnes = validPersons;
        _selectedServices[index].calculateTotal();
      }
    });
  }

  // Mettre à jour les services sélectionnés quand les dates changent
  void _updateSelectedServicesForNewDates() {
    final newNights = _calculateNights();
    final totalPersons = _getTotalPersons();
    
    // Mettre à jour le nombre de jours pour tous les services sélectionnés
    for (int i = 0; i < _selectedServices.length; i++) {
      // Ajuster le nombre de jours selon le nouveau nombre de nuits
      final validDays = _selectedServices[i].nombreJours.clamp(1, newNights);
      _selectedServices[i].nombreJours = validDays;
      
      // Ajuster le nombre de personnes selon le nouveau total
      final validPersons = _selectedServices[i].nombrePersonnes.clamp(1, totalPersons);
      _selectedServices[i].nombrePersonnes = validPersons;
      
      // Recalculer le total
      _selectedServices[i].calculateTotal();
    }
  }

  // Mettre à jour les services sélectionnés quand le nombre de personnes change
  void _updateSelectedServicesForNewPersons() {
    final totalPersons = _getTotalPersons();
    
    // Mettre à jour le nombre de personnes pour tous les services sélectionnés
    for (int i = 0; i < _selectedServices.length; i++) {
      // Ajuster le nombre de personnes selon le nouveau total
      final validPersons = _selectedServices[i].nombrePersonnes.clamp(1, totalPersons);
      _selectedServices[i].nombrePersonnes = validPersons;
      
      // Recalculer le total
      _selectedServices[i].calculateTotal();
    }
  }

  // Obtenir le nombre total de personnes
  int _getTotalPersons() {
    return _nombreAdultes + _nombreEnfants;
  }

  // Vérifier si les dates sont valides
  bool _areDatesValid() {
    if (_dateArrivee == null || _dateDepart == null) return false;
    
    // Normaliser les dates (enlever l'heure pour ne garder que la date)
    final dateArrivee = DateTime(_dateArrivee!.year, _dateArrivee!.month, _dateArrivee!.day);
    final dateDepart = DateTime(_dateDepart!.year, _dateDepart!.month, _dateDepart!.day);
    
    // La date de départ doit être au moins le jour suivant de l'arrivée
    return dateDepart.isAfter(dateArrivee) && 
           !dateDepart.isBefore(dateArrivee.add(const Duration(days: 1)));
  }

  // Calculer le nombre de nuits
  int _calculateNights() {
    if (_dateArrivee == null || _dateDepart == null) return 0;
    
    // Normaliser les dates (enlever l'heure pour ne garder que la date)
    final dateArrivee = DateTime(_dateArrivee!.year, _dateArrivee!.month, _dateArrivee!.day);
    final dateDepart = DateTime(_dateDepart!.year, _dateDepart!.month, _dateDepart!.day);
    
    // La date de départ doit être au moins le jour suivant de l'arrivée
    if (dateDepart.isBefore(dateArrivee.add(const Duration(days: 1)))) {
      return 0; // Dates invalides
    }
    
    // Pour les hôtels, on compte les nuits passées
    // Exemple: 8/10 → 9/10 = 1 nuit (arrivée le 8, départ le 9)
    // Exemple: 8/10 → 10/10 = 2 nuits (arrivée le 8, départ le 10)
    // Exemple: 8/10 → 11/10 = 3 nuits (arrivée le 8, départ le 11)
    
    // Calculer la différence en jours entre les dates normalisées
    final difference = dateDepart.difference(dateArrivee).inDays;
    
    // Debug: Afficher les calculs
    print('🔍 Calcul des nuits:');
    print('   Date arrivée: ${dateArrivee.day}/${dateArrivee.month}/${dateArrivee.year}');
    print('   Date départ: ${dateDepart.day}/${dateDepart.month}/${dateDepart.year}');
    print('   Différence en jours: $difference');
    print('   Nombre de nuits: $difference');
    
    // Le nombre de nuits = différence en jours
    return difference;
  }

  // Calculer le prix de base de l'hébergement (sans suppléments)
  double _calculateBasePrice() {
    final nights = _calculateNights();
    return widget.chambre.prixParNuit * nights;
  }

  // Calculer le sous-total avec suppléments (comme Angular)
  double _calculateSubtotal() {
    final nights = _calculateNights();
    final prixParNuit = widget.chambre.prixParNuit;
    
    // Calcul du prix de base
    double prixTotal = prixParNuit * nights;
    
    // Application des contraintes de prix (comme Angular)
    double tauxSupplement = 0;
    
    // +20% si plus de 2 adultes
    if (_nombreAdultes > 2) {
      tauxSupplement += 0.20;
    }
    
    // +30% s'il y a plus d'un enfant
    if (_nombreEnfants > 1) {
      tauxSupplement += 0.30;
    }
    
    // Application du supplément
    if (tauxSupplement > 0) {
      prixTotal += prixTotal * tauxSupplement;
    }
    
    return prixTotal;
  }

  // Obtenir les détails des suppléments appliqués (comme Angular)
  List<Map<String, dynamic>> _getSupplementDetails() {
    final supplements = <Map<String, dynamic>>[];
    final prixBase = _calculateBasePrice();
    
    // Supplément pour plus de 2 adultes
    if (_nombreAdultes > 2) {
      final supplementAdultes = (prixBase * 0.20).round();
      supplements.add({
        'description': 'Supplément pour $_nombreAdultes adultes (+20%)',
        'amount': supplementAdultes,
      });
    }
    
    // Supplément pour plus d'un enfant
    if (_nombreEnfants > 1) {
      final supplementEnfants = (prixBase * 0.30).round();
      supplements.add({
        'description': 'Supplément pour $_nombreEnfants enfants (+30%)',
        'amount': supplementEnfants,
      });
    }
    
    return supplements;
  }

  // Calculer le total des services
  double _calculateServicesTotal() {
    double total = 0;
    for (final selectedService in _selectedServices) {
      total += selectedService.total;
    }
    return total;
  }

  // Calculer le total général (comme Angular)
  double _calculateTotal() {
    return widget.chambre.prixReservation + _calculateSubtotal() + _calculateServicesTotal();
  }

  // Obtenir l'icône d'un service
  IconData _getServiceIcon(String category) {
    switch (category.toLowerCase()) {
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
      default:
        return Icons.room_service;
    }
  }

  // Section des services disponibles
  Widget _buildServicesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Services disponibles',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 12),
        
        if (_isLoadingServices)
          const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5143D9)),
            ),
          )
        else if (_availableServices.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDFDFE3)),
            ),
            child: const Text(
              'Aucun service disponible pour cet établissement.',
              style: TextStyle(
                color: Color(0xFF747579),
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        else
          Column(
            children: [
              // Liste des services disponibles
              ...(_availableServices.map((service) => _buildServiceCard(service))),
              
              // Services sélectionnés
              if (_selectedServices.isNotEmpty) ...[
                const SizedBox(height: 20),
                _buildSelectedServicesSection(),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildServiceCard(ServiceResponse service) {
    final isSelected = _isServiceSelected(service.trackingId ?? '');
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF5143D9).withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? const Color(0xFF5143D9) : const Color(0xFFDFDFE3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _getServiceIcon(service.categorie),
            color: isSelected ? const Color(0xFF5143D9) : const Color(0xFF747579),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.nom,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? const Color(0xFF5143D9) : const Color(0xFF0B0A12),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  service.description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF747579),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      service.prix > 0 ? '${service.prix.toInt()} FCFA' : 'GRATUIT',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: service.prix > 0 ? const Color(0xFF5143D9) : Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getStatusColor(service.statut).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        service.statut,
                        style: TextStyle(
                          fontSize: 12,
                          color: _getStatusColor(service.statut),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: isSelected 
                ? () => _removeServiceFromReservation(service.trackingId ?? '')
                : () => _addServiceToReservation(service),
            style: ElevatedButton.styleFrom(
              backgroundColor: isSelected ? Colors.red : const Color(0xFF5143D9),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              isSelected ? 'Retirer' : 'Ajouter',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedServicesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Services sélectionnés',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B0A12),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFDFDFE3)),
          ),
          child: Column(
            children: _selectedServices.map((selectedService) => _buildSelectedServiceItem(selectedService)).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedServiceItem(SelectedService selectedService) {
    final service = selectedService.service;
    final nights = _calculateNights();
    final totalPersons = _getTotalPersons();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFDFE3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête du service
          Row(
            children: [
              Icon(
                _getServiceIcon(service.categorie),
                color: const Color(0xFF5143D9),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  service.nom,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0B0A12),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _removeServiceFromReservation(service.trackingId ?? ''),
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Prix unitaire
          Row(
            children: [
              const Text(
                'Prix unitaire: ',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF747579),
                ),
              ),
              Text(
                selectedService.isGratuit ? 'GRATUIT' : '${service.prix.toInt()} FCFA',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: selectedService.isGratuit ? Colors.green : const Color(0xFF5143D9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Contrôles de jours et personnes
          Column(
            children: [
              // Nombre de jours
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nombre de jours',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF747579),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFDFDFE3)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: selectedService.nombreJours > 1 
                              ? () => _updateServiceDays(service.trackingId ?? '', selectedService.nombreJours - 1)
                              : null,
                          icon: const Icon(Icons.remove, size: 16),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        Expanded(
                          child: Text(
                            '${selectedService.nombreJours}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: selectedService.nombreJours < nights
                              ? () => _updateServiceDays(service.trackingId ?? '', selectedService.nombreJours + 1)
                              : null,
                          icon: const Icon(Icons.add, size: 16),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Max: $nights jours',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF747579),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Nombre de personnes
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nombre de personnes',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF747579),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFDFDFE3)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: selectedService.nombrePersonnes > 1 
                              ? () => _updateServicePersons(service.trackingId ?? '', selectedService.nombrePersonnes - 1)
                              : null,
                          icon: const Icon(Icons.remove, size: 16),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        Expanded(
                          child: Text(
                            '${selectedService.nombrePersonnes}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: selectedService.nombrePersonnes < totalPersons
                              ? () => _updateServicePersons(service.trackingId ?? '', selectedService.nombrePersonnes + 1)
                              : null,
                          icon: const Icon(Icons.add, size: 16),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Max: $totalPersons pers.',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF747579),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Total du service
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF5143D9).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!selectedService.isGratuit) ...[
                  Text(
                    '${service.prix.toInt()} FCFA × ${selectedService.nombreJours} jour(s) × ${selectedService.nombrePersonnes} personne(s)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF747579),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                ] else ...[
                  const Text(
                    'Service gratuit',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF747579),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0B0A12),
                      ),
                    ),
                    Text(
                      selectedService.isGratuit ? 'GRATUIT' : '${selectedService.total.toInt()} FCFA',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: selectedService.isGratuit ? Colors.green : const Color(0xFF5143D9),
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

  // Résumé de la réservation
  Widget _buildReservationSummary() {
    final nights = _calculateNights();
    final basePrice = _calculateBasePrice();
    final subtotal = _calculateSubtotal();
    final servicesTotal = _calculateServicesTotal();
    final total = _calculateTotal();
    final supplements = _getSupplementDetails();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF5143D9).withOpacity(0.05),
            const Color(0xFF5143D9).withOpacity(0.02),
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
              const Icon(
                Icons.calculate,
                color: Color(0xFF5143D9),
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'Résumé de la réservation',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B0A12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Hébergement
          _buildSummarySection(
            'Hébergement',
            Icons.bed,
            const Color(0xFF5143D9),
            [
              _buildSummaryItem('Prix de réservation', '${widget.chambre.prixReservation.toInt()} FCFA'),
              _buildSummaryItem('Prix par nuit', '${widget.chambre.prixParNuit.toInt()} FCFA'),
              _buildSummaryItem('Nombre de nuits', '$nights nuit${nights > 1 ? 's' : ''}'),
              _buildSummaryItem('Prix de base', '${basePrice.toInt()} FCFA'),
              
              // Suppléments (comme Angular)
              if (supplements.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Suppléments appliqués',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                ...supplements.map((supplement) => _buildSummaryItem(
                  supplement['description'],
                  '+${supplement['amount']} FCFA',
                  isSupplement: true,
                )),
                const SizedBox(height: 8),
                _buildSummaryItem('Sous-total hébergement', '${subtotal.toInt()} FCFA', isTotal: true),
              ] else ...[
                _buildSummaryItem('Sous-total hébergement', '${subtotal.toInt()} FCFA', isTotal: true),
              ],
            ],
          ),
          
          // Services
          if (_selectedServices.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildSummarySection(
              'Services',
              Icons.room_service,
              Colors.green,
              [
                ...(_selectedServices.map((selectedService) => _buildSummaryItem(
                  selectedService.service.nom,
                  selectedService.isGratuit ? 'GRATUIT' : '${selectedService.total.toInt()} FCFA',
                ))),
                _buildSummaryItem('Total services', '${servicesTotal.toInt()} FCFA', isTotal: true),
              ],
            ),
          ],
          
          // Total général (comme Angular)
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF5143D9).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF5143D9)),
            ),
            child: Column(
              children: [
                // Prix de réservation
                _buildSummaryItem('Prix de réservation', '${widget.chambre.prixReservation.toInt()} FCFA'),
                
                // Sous-total hébergement
                _buildSummaryItem('Sous-total hébergement', '${subtotal.toInt()} FCFA'),
                
                // Sous-total services (si applicable)
                if (_selectedServices.isNotEmpty)
                  _buildSummaryItem('Sous-total services', '${servicesTotal.toInt()} FCFA'),
                
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                
                // Total général
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total général',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B0A12),
                      ),
                    ),
                    Text(
                      '${total.toInt()} FCFA',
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
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(String title, IconData icon, Color color, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...items,
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value, {bool isTotal = false, bool isSupplement = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                color: isTotal ? const Color(0xFF0B0A12) : (isSupplement ? Colors.orange : const Color(0xFF747579)),
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 1,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: FontWeight.bold,
                color: isTotal ? const Color(0xFF5143D9) : (isSupplement ? Colors.orange : const Color(0xFF0B0A12)),
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIF':
        return Colors.green;
      case 'INACTIF':
        return Colors.red;
      case 'EN_ATTENTE':
        return Colors.orange;
      default:
        return const Color(0xFF747579);
    }
  }
}
