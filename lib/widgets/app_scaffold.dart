import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../pages/details/profile_page.dart';
import 'app_drawer.dart';

enum AppPage {
  accueil,
  voitures,
  rdv,
  operations,
  papiersVehicule,
  papiersConducteur,
  garages,
  promotions,
  profile,
  whatIsFixi,
  about,
  ajouterPapierVehicule,
  ajouterPapierConducteur,
  ajouterVoiture,
}

class AppScaffold extends StatefulWidget {
  final Widget child;
  final String? title;
  final AppPage currentPage;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const AppScaffold({
    super.key,
    required this.child,
    this.title,
    required this.currentPage,
    this.actions,
    this.floatingActionButton,
  });

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ApiService _apiService = ApiService();
  String _userName = '';
  String? _userImageUrl;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final result = await _apiService.getUserProfile();
      if (result['success'] == true && result['data'] != null) {
        final userData = result['data']['user'];
        setState(() {
          _userName = userData['name'] ?? '';
          // Get profile image from provider_token if using Google auth
          _userImageUrl = userData['provider'] == 'google'
              ? userData['provider_token']
              : null;
        });

        // Debug print
        print('User profile loaded:');
        print('Name: $_userName');
        print('Image URL: $_userImageUrl');
      }
    } catch (e) {
      print('Error loading user profile: $e');
    }
  }

  void _openDrawer() {
    if (_scaffoldKey.currentState != null) {
      _scaffoldKey.currentState!.openDrawer();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 56.0,
        leading: IconButton(
          icon: Icon(Icons.menu, size: 20, color: const Color(0xFF374151)),
          onPressed: _openDrawer,
        ),
        title: Text(
          widget.title ?? _getPageTitle(widget.currentPage),
          style: const TextStyle(
            color: Color(0xFF111827),
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        actions: widget.actions ??
            [
              // Notification Icon
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notifications coming soon!')),
                  );
                },
                color: const Color(0xFF374151),
              ),
              // Profile Icon
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: IconButton(
                  icon: const Icon(Icons.person_outline),
                  onPressed: () {
                    Navigator.pushNamed(context, '/profile');
                  },
                  color: const Color(0xFF374151),
                ),
              ),
            ],
      ),
      drawer: AppDrawer(
        key: const PageStorageKey('app_drawer'),
        currentPage: widget.currentPage,
        userName: _userName,
        userImageUrl: _userImageUrl,
        onLogout: () async {
          await _apiService.handleLogout();
          if (mounted) {
            Navigator.of(context).pushNamedAndRemoveUntil(
              '/login',
              (route) => false,
            );
          }
        },
        onUrlLaunch: (url) async {
          try {
            final uri = Uri.parse(url);
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } catch (e) {
            debugPrint('Could not launch $url: $e');
          }
        },
      ),
      body: widget.child,
      floatingActionButton: widget.floatingActionButton,
    );
  }

  String _getPageTitle(AppPage page) {
    switch (page) {
      case AppPage.accueil:
        return 'Accueil';
      case AppPage.voitures:
        return 'Mes voitures';
      case AppPage.rdv:
        return 'Mes RDV';
      case AppPage.operations:
        return 'Mes opérations';
      case AppPage.papiersVehicule:
        return 'Papiers de véhicule';
      case AppPage.papiersConducteur:
        return 'Papiers du conducteur';
      case AppPage.garages:
        return 'Garages partenaires';
      case AppPage.promotions:
        return 'Promotions';
      case AppPage.profile:
        return 'Mon profil';
      case AppPage.whatIsFixi:
        return 'C\'est quoi FIXI+';
      case AppPage.about:
        return 'À propos';
      case AppPage.ajouterPapierVehicule:
        return 'Ajouter un papier de voiture';
      case AppPage.ajouterPapierConducteur:
        return 'Ajouter un papier du conducteur';
      case AppPage.ajouterVoiture:
        return 'Ajouter une voiture';
    }
  }
}
