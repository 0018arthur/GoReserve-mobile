import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/register_user_request.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _adresseController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _passwordMismatch = false;

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    _adresseController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _toggleConfirmPasswordVisibility() {
    setState(() {
      _obscureConfirmPassword = !_obscureConfirmPassword;
    });
  }

  void _checkPasswordMatch() {
    setState(() {
      _passwordMismatch = _passwordController.text != _confirmPasswordController.text;
    });
  }

  // Helper pour créer des champs avec le style Angular
  Widget _buildAngularTextField({
    required TextEditingController controller,
    required String labelText,
    String? hintText,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    Widget? prefixIcon,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(
        fontSize: 16,
        color: Color(0xFF0B0A12),
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: const TextStyle(
          color: Color(0xFF747579),
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Color(0xFFC5C5C7),
          fontSize: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFFDFDFE3),
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFFDFDFE3),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFF5143D9),
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFFD6293E),
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFFD6293E),
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
      ),
      validator: validator,
    );
  }

  void _signup() async {
    if (_formKey.currentState!.validate()) {
      if (_passwordController.text != _confirmPasswordController.text) {
        setState(() {
          _passwordMismatch = true;
        });
        return;
      }

      setState(() {
        _isLoading = true;
        _passwordMismatch = false;
      });

      try {
        // Créer la requête d'inscription
        final registerRequest = RegisterUserRequest(
          nom: _nomController.text.trim(),
          prenom: _prenomController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          adresse: _adresseController.text.trim(),
          telephone: _telephoneController.text.trim(),
          role: 'CLIENT', // Rôle par défaut
          typeDeDemande: 'INSCRIPTION',
          soumisFormulaireDemande: true,
        );

        // Appeler l'API
        final user = await ApiService().register(registerRequest);

        setState(() {
          _isLoading = false;
        });

        // Afficher un message de succès
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Inscription réussie ! Vous pouvez maintenant vous connecter.'),
              backgroundColor: Colors.green,
            ),
          );
          
          // Navigation vers la page de connexion
          Navigator.pushReplacementNamed(context, '/login');
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        // Afficher un message d'erreur convivial
        if (mounted) {
          String errorMessage = _getErrorMessage(e.toString());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    }
  }

  // Méthode pour convertir les erreurs techniques en messages conviviaux
  String _getErrorMessage(String error) {
    // Vérifier les codes d'erreur HTTP courants
    if (error.contains('400') || error.contains('Bad Request')) {
      return 'Informations invalides. Vérifiez tous les champs.';
    }
    
    if (error.contains('409') || error.contains('Conflict')) {
      return 'Un compte existe déjà avec cet email.';
    }
    
    if (error.contains('422') || error.contains('Unprocessable Entity')) {
      return 'Format d\'email invalide ou mot de passe trop faible.';
    }
    
    if (error.contains('500') || error.contains('Internal Server Error')) {
      return 'Erreur du serveur. Veuillez réessayer dans quelques instants.';
    }
    
    if (error.contains('timeout') || error.contains('TimeoutException')) {
      return 'Connexion trop lente. Vérifiez votre connexion internet.';
    }
    
    if (error.contains('SocketException') || error.contains('NetworkException')) {
      return 'Problème de connexion réseau. Vérifiez votre WiFi ou données mobiles.';
    }
    
    // Messages spécifiques à l'inscription
    if (error.toLowerCase().contains('email already exists') || 
        error.toLowerCase().contains('email déjà utilisé')) {
      return 'Cet email est déjà utilisé. Essayez de vous connecter.';
    }
    
    if (error.toLowerCase().contains('invalid email') || 
        error.toLowerCase().contains('email invalide')) {
      return 'Format d\'email invalide.';
    }
    
    if (error.toLowerCase().contains('password too weak') || 
        error.toLowerCase().contains('mot de passe trop faible')) {
      return 'Mot de passe trop faible. Utilisez au moins 8 caractères.';
    }
    
    if (error.toLowerCase().contains('phone number invalid') || 
        error.toLowerCase().contains('numéro invalide')) {
      return 'Numéro de téléphone invalide.';
    }
    
    // Message par défaut pour les erreurs non reconnues
    return 'Erreur lors de l\'inscription. Vérifiez vos informations et réessayez.';
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1024;
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: isDesktop ? _buildDesktopLayout() : _buildMobileLayout(),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: _buildFormContent(),
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      child: Container(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: _buildFormContent(),
      ),
    );
  }

  Widget _buildFormContent() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 400;
    
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 32.0,
        horizontal: isVerySmallScreen ? 8.0 : 16.0,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo GoReserve simple
          Center(
            child: Image.asset(
              'assets/images/logo-ico.png',
              height: 100,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 40),
          
          // Titre avec style Angular
          const Text(
            'Créer un nouveau compte',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0A12),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          
          // Sous-titre avec lien style Angular
          Row(
            children: [
              const Text(
                'Vous avez déjà un compte ? ',
                style: TextStyle(
                  color: Color(0xFF747579),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/login');
                },
                child: const Text(
                  'Se connecter',
                  style: TextStyle(
                    color: Color(0xFF5143D9),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          
          // Formulaire
          Form(
            key: _formKey,
            child: Column(
              children: [
                // Nom et Prénom avec style Angular
                isSmallScreen 
                  ? Column(
                      children: [
                        _buildAngularTextField(
                          controller: _nomController,
                          labelText: "Nom",
                          hintText: "Entrez votre nom",
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Icon(
                              Icons.person_outline,
                              color: Color(0xFF747579),
                              size: 20,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez saisir votre nom';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        _buildAngularTextField(
                          controller: _prenomController,
                          labelText: "Prénom",
                          hintText: "Entrez votre prénom",
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Icon(
                              Icons.person_outline,
                              color: Color(0xFF747579),
                              size: 20,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez saisir votre prénom';
                            }
                            return null;
                          },
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Flexible(
                          flex: 1,
                          child: _buildAngularTextField(
                            controller: _nomController,
                            labelText: "Nom",
                            hintText: "Entrez votre nom",
                            prefixIcon: const Padding(
                              padding: EdgeInsets.all(12.0),
                              child: Icon(
                                Icons.person_outline,
                                color: Color(0xFF747579),
                                size: 20,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez saisir votre nom';
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(width: isVerySmallScreen ? 4 : 8),
                        Flexible(
                          flex: 1,
                          child: _buildAngularTextField(
                            controller: _prenomController,
                            labelText: "Prénom",
                            hintText: "Entrez votre prénom",
                            prefixIcon: const Padding(
                              padding: EdgeInsets.all(12.0),
                              child: Icon(
                                Icons.person_outline,
                                color: Color(0xFF747579),
                                size: 20,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez saisir votre prénom';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                const SizedBox(height: 16),
                
                // Email et Téléphone avec style Angular
                isSmallScreen 
                  ? Column(
                      children: [
                        _buildAngularTextField(
                          controller: _emailController,
                          labelText: "Adresse e-mail",
                          hintText: "Entrez votre email",
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Icon(
                              Icons.email_outlined,
                              color: Color(0xFF747579),
                              size: 20,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez saisir votre email';
                            }
                            if (!value.contains('@')) {
                              return 'Veuillez saisir un email valide';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        _buildAngularTextField(
                          controller: _telephoneController,
                          labelText: "Téléphone",
                          hintText: "Entrez votre téléphone",
                          keyboardType: TextInputType.phone,
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Icon(
                              Icons.phone_outlined,
                              color: Color(0xFF747579),
                              size: 20,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez saisir votre téléphone';
                            }
                            return null;
                          },
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Flexible(
                          flex: 1,
                          child: _buildAngularTextField(
                            controller: _emailController,
                            labelText: "Adresse e-mail",
                            hintText: "Entrez votre email",
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez saisir votre email';
                              }
                              if (!value.contains('@')) {
                                return 'Veuillez saisir un email valide';
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(width: isVerySmallScreen ? 4 : 8),
                        Flexible(
                          flex: 1,
                          child: _buildAngularTextField(
                            controller: _telephoneController,
                            labelText: "Téléphone",
                            hintText: "Entrez votre téléphone",
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez saisir votre téléphone';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                const SizedBox(height: 16),
                
                // Champ Adresse
                _buildAngularTextField(
                  controller: _adresseController,
                  labelText: "Adresse",
                  hintText: "Entrez votre adresse complète",
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF747579),
                      size: 20,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez saisir votre adresse';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Mot de passe et Confirmation avec style Angular
                isSmallScreen 
                  ? Column(
                      children: [
                        _buildAngularTextField(
                          controller: _passwordController,
                          labelText: "Mot de passe",
                          hintText: "Entrez votre mot de passe",
                          obscureText: _obscurePassword,
                          onChanged: (value) => _checkPasswordMatch(),
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Icon(
                              Icons.lock_outline,
                              color: Color(0xFF747579),
                              size: 20,
                            ),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: const Color(0xFF747579),
                              size: 20,
                            ),
                            onPressed: _togglePasswordVisibility,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez saisir un mot de passe';
                            }
                            if (value.length < 6) {
                              return 'Le mot de passe doit contenir au moins 6 caractères';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        _buildAngularTextField(
                          controller: _confirmPasswordController,
                          labelText: "Confirmez mot de passe",
                          hintText: "Confirmez votre mot de passe",
                          obscureText: _obscureConfirmPassword,
                          onChanged: (value) => _checkPasswordMatch(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: const Color(0xFF747579),
                              size: 20,
                            ),
                            onPressed: _toggleConfirmPasswordVisibility,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez confirmer votre mot de passe';
                            }
                            if (value != _passwordController.text) {
                              return 'Les mots de passe ne correspondent pas';
                            }
                            return null;
                          },
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Flexible(
                          flex: 1,
                          child: _buildAngularTextField(
                            controller: _passwordController,
                            labelText: "Mot de passe",
                            hintText: "Entrez votre mot de passe",
                            obscureText: _obscurePassword,
                            onChanged: (value) => _checkPasswordMatch(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: const Color(0xFF747579),
                                size: 20,
                              ),
                              onPressed: _togglePasswordVisibility,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez saisir un mot de passe';
                              }
                              if (value.length < 6) {
                                return 'Le mot de passe doit contenir au moins 6 caractères';
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(width: isVerySmallScreen ? 4 : 8),
                        Flexible(
                          flex: 1,
                          child: _buildAngularTextField(
                            controller: _confirmPasswordController,
                            labelText: "Confirmez mot de passe",
                            hintText: "Confirmez votre mot de passe",
                            obscureText: _obscureConfirmPassword,
                            onChanged: (value) => _checkPasswordMatch(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: const Color(0xFF747579),
                                size: 20,
                              ),
                              onPressed: _toggleConfirmPasswordVisibility,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez confirmer votre mot de passe';
                              }
                              if (value != _passwordController.text) {
                                return 'Les mots de passe ne correspondent pas';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                if (_passwordMismatch)
                  const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text(
                      'Les mots de passe ne correspondent pas.',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 14,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                
                // Bouton d'inscription avec style Angular
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _signup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5143D9),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                      shadowColor: Colors.transparent,
                    ).copyWith(
                      overlayColor: MaterialStateProperty.resolveWith<Color?>(
                        (Set<MaterialState> states) {
                          if (states.contains(MaterialState.pressed)) {
                            return const Color(0xFF392F98);
                          }
                          if (states.contains(MaterialState.hovered)) {
                            return const Color(0xFF392F98).withOpacity(0.1);
                          }
                          return null;
                        },
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            'S\'inscrire',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          // Copyright
          const Center(
            child: Text(
              'Copyrights ©2024. Build by GoReserve.',
              style: TextStyle(
                color: Color(0xFF747579),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
