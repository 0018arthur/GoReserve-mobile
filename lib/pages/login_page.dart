import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/login_request.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Créer la requête de connexion
        final loginRequest = LoginRequest(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

        // Appeler l'API
        final loginResponse = await ApiService().login(loginRequest);
        
        // Récupérer les informations de l'utilisateur
        final user = await ApiService().getCurrentUser();
        await ApiService().saveUser(user);

        setState(() {
          _isLoading = false;
        });

        // Afficher un message de succès
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Connexion réussie !'),
              backgroundColor: Colors.green,
            ),
          );
          
          // Navigation vers la page principale
          Navigator.pushReplacementNamed(context, '/home');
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
    if (error.contains('401') || error.contains('Unauthorized') || 
        error.contains('403') || error.contains('Forbidden')) {
      return 'Email ou mot de passe incorrect. Veuillez vérifier vos identifiants.';
    }
    
    if (error.contains('404') || error.contains('Not Found')) {
      return 'Service de connexion temporairement indisponible.';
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
    
    if (error.contains('FormatException') || error.contains('JSON')) {
      return 'Erreur de communication avec le serveur.';
    }
    
    // Messages spécifiques à votre API
    if (error.toLowerCase().contains('invalid credentials') || 
        error.toLowerCase().contains('bad credentials') ||
        error.toLowerCase().contains('identifiants incorrects')) {
      return 'Email ou mot de passe incorrect.';
    }
    
    if (error.toLowerCase().contains('user not found') || 
        error.toLowerCase().contains('utilisateur introuvable')) {
      return 'Aucun compte trouvé avec cet email.';
    }
    
    if (error.toLowerCase().contains('account locked') || 
        error.toLowerCase().contains('compte bloqué')) {
      return 'Votre compte est temporairement bloqué.';
    }
    
    // Message par défaut pour les erreurs non reconnues
    return 'Erreur de connexion. Vérifiez vos identifiants et réessayez.';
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
          constraints: const BoxConstraints(maxWidth: 500),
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
    
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 16.0 : 32.0),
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
            'Bienvenue',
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
                'Vous êtes nouveau ? ',
                style: TextStyle(
                  color: Color(0xFF747579),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/signup');
                },
                child: const Text(
                  'Créer un compte',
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
                // Champ email avec style Angular
                TextFormField(
                  controller: _emailController,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF0B0A12),
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    labelText: "Email",
                    labelStyle: const TextStyle(
                      color: Color(0xFF747579),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    hintText: "Entrez votre email",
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
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: Icon(
                        Icons.email_outlined,
                        color: Color(0xFF747579),
                        size: 20,
                      ),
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
                
                // Champ mot de passe avec style Angular
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF0B0A12),
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Mot de passe',
                    labelStyle: const TextStyle(
                      color: Color(0xFF747579),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    hintText: "Entrez votre mot de passe",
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
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez saisir votre mot de passe';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                
                // Bouton de connexion avec style Angular
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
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
                            'Se connecter',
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
