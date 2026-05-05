import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../providers/app_state.dart';
import '../pages/home/accueil.dart';
import '../pages/home/voitures_page.dart';
import '../pages/home/rdv_page.dart';
import '../pages/home/operations_page.dart';
import '../pages/home/papiers_vehicule_page.dart';
import '../pages/home/papiers_conducteur_page.dart';
import '../pages/home/garages_page.dart';
import '../pages/home/promotions_page.dart';
import '../pages/home/add_vehicle_page.dart';
import '../pages/home/add_vehicle_paper_page.dart';
import '../pages/home/add_driver_paper_page.dart';
import '../pages/home/what_is_fixi_page.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_scaffold.dart';

class AppDrawer extends StatefulWidget {
  final AppPage currentPage;
  final String? userName;
  final String? userImageUrl;
  final VoidCallback onLogout;
  final Function(String) onUrlLaunch;

  const AppDrawer({
    super.key,
    required this.currentPage,
    required this.userName,
    required this.userImageUrl,
    required this.onLogout,
    required this.onUrlLaunch,
  });

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primaryColor.withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(
          icon,
          color: textColor ??
              (isSelected ? AppTheme.primaryColor : const Color(0xFF6B7280)),
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ??
                (isSelected ? AppTheme.primaryColor : const Color(0xFF374151)),
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final topPadding = MediaQuery.of(context).padding.top;

    return Drawer(
      width: screenWidth * 0.80,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
      ),
      child: Column(
        children: [
          // Drawer Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, topPadding + 20, 20, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.primaryColor.withOpacity(0.8),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: widget.userImageUrl != null
                        ? ClipOval(
                            child: Image.network(
                              widget.userImageUrl!,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.person_outline,
                                      color: Colors.white, size: 40),
                            ),
                          )
                        : const Icon(Icons.person_outline,
                            color: Colors.white, size: 40),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    widget.userName?.isNotEmpty == true
                        ? widget.userName!
                        : 'Utilisateur',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Menu Items
          Expanded(
            child: ListView(
              key: const PageStorageKey('drawer_list'),
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(28, 8, 28, 8),
                  child: Text(
                    'MENU PRINCIPAL',
                    style: TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                _buildMenuItem(
                  icon: Icons.home_outlined,
                  title: 'Accueil',
                  isSelected: widget.currentPage == AppPage.accueil,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AccueilPage()),
                    );
                  },
                ),
                _buildMenuItem(
                  icon: Icons.directions_car_outlined,
                  title: 'Mes voitures',
                  isSelected: widget.currentPage == AppPage.voitures,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const VoituresPage()),
                    );
                  },
                ),
                _buildMenuItem(
                  icon: Icons.calendar_today_outlined,
                  title: 'Mes RDV',
                  isSelected: widget.currentPage == AppPage.rdv,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const RdvPage()),
                    );
                  },
                ),
                _buildMenuItem(
                  icon: Icons.build_outlined,
                  title: 'Mes opérations',
                  isSelected: widget.currentPage == AppPage.operations,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const OperationsPage()),
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.fromLTRB(28, 8, 28, 8),
                  child: Text(
                    'DOCUMENTS',
                    style: TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                _buildMenuItem(
                  icon: Icons.description_outlined,
                  title: 'Papiers de véhicule',
                  isSelected: widget.currentPage == AppPage.papiersVehicule,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PapiersVehiculePage(),
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  icon: Icons.badge_outlined,
                  title: 'Papiers du conducteur',
                  isSelected: widget.currentPage == AppPage.papiersConducteur,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const PapiersConducteurPage()),
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.fromLTRB(28, 8, 28, 8),
                  child: Text(
                    'SERVICES',
                    style: TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                _buildMenuItem(
                  icon: Icons.garage_outlined,
                  title: 'Garages partenaires',
                  isSelected: widget.currentPage == AppPage.garages,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const GaragesPage()),
                    );
                  },
                ),
                _buildMenuItem(
                  icon: Icons.local_offer_outlined,
                  title: 'Promotions',
                  isSelected: widget.currentPage == AppPage.promotions,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const PromotionsPage()),
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.fromLTRB(28, 8, 28, 8),
                  child: Text(
                    'ACTIONS RAPIDES',
                    style: TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                _buildMenuItem(
                  icon: Icons.add_circle_outline,
                  title: 'Ajouter une voiture',
                  isSelected: widget.currentPage == AppPage.ajouterVoiture,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AddVehiclePage()),
                    );
                  },
                ),
                _buildMenuItem(
                  icon: Icons.note_add_outlined,
                  title: 'Ajouter un papier de voiture',
                  isSelected:
                      widget.currentPage == AppPage.ajouterPapierVehicule,
                  onTap: () {
                    Navigator.of(context).pop();
                    final appState =
                        Provider.of<AppState>(context, listen: false);
                    if (appState.vehicles.isNotEmpty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddVehiclePaperPage(
                            vehicleId: appState.vehicles.first.id,
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content:
                              Text('Veuillez d\'abord ajouter une voiture'),
                        ),
                      );
                    }
                  },
                ),
                _buildMenuItem(
                  icon: Icons.note_add_outlined,
                  title: 'Ajouter un papier du conducteur',
                  isSelected:
                      widget.currentPage == AppPage.ajouterPapierConducteur,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AddDriverPaperPage()),
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.fromLTRB(28, 8, 28, 8),
                  child: Text(
                    'AIDE',
                    style: TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                _buildMenuItem(
                  icon: Icons.help_outline,
                  title: 'C\'est quoi FIXI+',
                  isSelected: widget.currentPage == AppPage.whatIsFixi,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const WhatIsFixiPage()),
                    );
                  },
                ),
                _buildMenuItem(
                  icon: Icons.info_outline,
                  title: 'À propos',
                  isSelected: widget.currentPage == AppPage.about,
                  onTap: () {
                    Navigator.of(context).pop();
                    widget.onUrlLaunch('https://fixi.ma/a-propos/');
                  },
                ),
              ],
            ),
          ),
          // Logout Button
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.grey.withOpacity(0.2)),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _buildMenuItem(
              icon: Icons.logout_outlined,
              title: 'Se déconnecter',
              isSelected: false,
              textColor: const Color(0xFFEF4444),
              onTap: () {
                Navigator.of(context).pop();
                _showLogoutConfirmation(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: const Text('Confirmer la déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('ANNULER'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              widget.onLogout();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('SE DÉCONNECTER'),
          ),
        ],
      ),
    );
  }
}
