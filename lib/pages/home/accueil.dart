import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../models/vehicle.dart';
import '../../models/driver_paper.dart';
import '../../models/notification.dart';
import '../../models/appointment.dart';
import '../../models/operation.dart';
import '../../services/vehicle_api_service.dart';
import '../../services/driver_paper_api_service.dart';
import '../../services/api_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_button.dart';
import '../details/conducteur_paper_details_page.dart';
import '../details/vehicle_details_page.dart';
import 'voitures_page.dart';
import 'papiers_conducteur_page.dart';
import 'add_vehicle_page.dart';
import 'add_driver_paper_page.dart';

class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  final VehicleApiService _vehicleService = VehicleApiService();
  final DriverPaperApiService _driverPaperService = DriverPaperApiService();
  final ApiService _apiService = ApiService();
  bool _isLoadingVehicles = true;
  bool _isLoadingPapers = true;
  bool _isLoadingProfile = true;
  String? _vehiclesError;
  String? _papersError;
  String? _profileError;
  List<DriverPaper> _papers = [];
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      await Future.wait([
        _loadVehicles(),
        _loadPapers(),
        _loadUserProfile(),
      ]);
    } catch (e) {
      print('Error loading initial data: $e');
      if (e.toString().contains('401') ||
          e.toString().contains('Unauthorized')) {
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/login');
        }
      }
    }
  }

  Future<void> _loadUserProfile() async {
    if (!mounted) return;

    try {
      setState(() {
        _isLoadingProfile = true;
        _profileError = null;
      });

      final result = await _apiService.getUserProfile();

      if (!mounted) return;

      if (result['success'] == true) {
        setState(() {
          _userName = result['data']['user']['name'] ?? '';
          _isLoadingProfile = false;
        });
      } else {
        setState(() {
          _profileError =
              result['message'] ?? 'Erreur lors du chargement du profil';
          _isLoadingProfile = false;
        });

        if (result['needsReauth'] == true) {
          Navigator.of(context).pushReplacementNamed('/login');
          return;
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _profileError = 'Erreur lors du chargement du profil: $e';
        _isLoadingProfile = false;
      });

      if (e.toString().contains('401') ||
          e.toString().contains('Unauthorized')) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  Future<void> _loadVehicles() async {
    if (!mounted) return;

    try {
      setState(() {
        _isLoadingVehicles = true;
        _vehiclesError = null;
      });

      final result = await _vehicleService.getVehicles();

      if (!mounted) return;

      if (result['success'] == true) {
        final vehicles = (result['vehicles'] as List).map((vehicleData) {
          // Parse dates safely
          DateTime? parseDate(String? dateStr) {
            if (dateStr == null || dateStr.isEmpty) return null;
            try {
              return DateTime.parse(dateStr);
            } catch (e) {
              print('Error parsing date: $dateStr');
              return null;
            }
          }

          return Vehicle(
            id: vehicleData['id']?.toString() ?? '',
            name: vehicleData['numero_immatriculation']?.toString() ??
                'Sans immatriculation',
            brand: vehicleData['marque']?.toString() ?? '',
            model: vehicleData['modele']?.toString() ?? '',
            imageUrl: vehicleData['photo']?.toString(),
            firstRegistrationDate: parseDate(
                vehicleData['date_de_première_mise_en_circulation']
                    ?.toString()),
            purchaseDate: parseDate(vehicleData['date_achat']?.toString()),
            customsDate:
                parseDate(vehicleData['date_dedouanement']?.toString()),
            mileage: vehicleData['kilometrage'] != null
                ? int.tryParse(vehicleData['kilometrage'].toString())
                : null,
            fuelType: vehicleData['type_carburant']?.toString(),
            fuelConsumption: vehicleData['consommation_carburant'] != null
                ? double.tryParse(
                    vehicleData['consommation_carburant'].toString())
                : null,
            driverId: vehicleData['conducteur_id']?.toString(),
          );
        }).toList();

        // Update AppState
        final appState = Provider.of<AppState>(context, listen: false);
        appState.updateVehicles(vehicles);

        setState(() {
          _isLoadingVehicles = false;
        });
      } else {
        setState(() {
          _vehiclesError =
              result['message'] ?? 'Erreur lors du chargement des véhicules';
          _isLoadingVehicles = false;
        });

        if (result['needsReauth'] == true) {
          Navigator.of(context).pushReplacementNamed('/login');
          return;
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _vehiclesError = 'Erreur lors du chargement des véhicules: $e';
        _isLoadingVehicles = false;
      });

      if (e.toString().contains('401') ||
          e.toString().contains('Unauthorized')) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  Future<void> _loadPapers() async {
    if (!mounted) return;

    try {
      setState(() {
        _isLoadingPapers = true;
        _papersError = null;
      });

      final response = await _driverPaperService.getDriverPapers();

      if (!mounted) return;

      if (response['success'] == true) {
        final papersData = response['papers'] as List;
        final papers = papersData.map((paperData) {
          DateTime? startDate;
          DateTime expiryDate;

          try {
            if (paperData['startDate'] != null) {
              startDate = DateTime.parse(paperData['startDate']);
            }
            expiryDate = DateTime.parse(paperData['expiryDate']);
          } catch (e) {
            print('Error parsing dates: $e');
            expiryDate = DateTime.now().add(const Duration(days: 365));
          }

          return DriverPaper(
            id: paperData['id'],
            name: paperData['name'],
            startDate: startDate,
            expiryDate: expiryDate,
            imageUrl: paperData['imageUrl'],
            notes: paperData['notes'],
            isExpired: paperData['isExpired'] ?? false,
          );
        }).toList();

        setState(() {
          _papers = papers;
          _isLoadingPapers = false;
        });

        // Update AppState
        final appState = Provider.of<AppState>(context, listen: false);
        appState.updateDriverPapers(papers);
      } else {
        setState(() {
          _papersError =
              response['message'] ?? 'Erreur lors du chargement des papiers';
          _isLoadingPapers = false;
        });

        if (response['needsReauth'] == true) {
          Navigator.of(context).pushReplacementNamed('/login');
          return;
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _papersError = 'Erreur lors du chargement des papiers: $e';
        _isLoadingPapers = false;
      });

      if (e.toString().contains('401') ||
          e.toString().contains('Unauthorized')) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFFE31E24),
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: const BorderRadius.all(Radius.circular(12)),
            ),
            child: const Icon(
              Icons.directions_car,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Bonjour, ${_userName.toUpperCase()} 👋',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Gérez vos véhicules et documents en toute simplicité',
            style: TextStyle(
              fontSize: 15,
              color: Colors.white,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const AddVehiclePage()),
                  );
                },
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add,
                        color: Color(0xFFE31E24),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'AJOUTER UNE VOITURE',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFE31E24),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Notifications',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
              TextButton(
                onPressed: () {
                  // Handle afficher tous
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Afficher tous',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFE31E24),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildNotificationItem(
            icon: Icons.check_circle_outline,
            iconColor: Colors.green,
            message: 'Vous avouez ajouté le document Visite technique',
            time: 'Il y a 3 jours',
          ),
          const SizedBox(height: 16),
          _buildNotificationItem(
            icon: Icons.warning_amber_rounded,
            iconColor: Colors.orange,
            message:
                'Le document \'Visite technique\' a expiré il y a 3 jour(s).',
            time: 'Il y a 3 jours',
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required Color iconColor,
    required String message,
    required String time,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF1F2937),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                time,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticsSection(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final vehicles = appState.vehicles;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.calendar_today_outlined,
                      color: Colors.blue,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '2',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  Text(
                    'RDV\'s',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.directions_car_outlined,
                      color: Colors.green,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    vehicles.length.toString(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  Text(
                    'Voitures',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.build_outlined,
                      color: Colors.orange,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '0',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  Text(
                    'Opérations',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentPage: AppPage.accueil,
      child: RefreshIndicator(
        onRefresh: _loadInitialData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              _buildWelcomeSection(context),
              const SizedBox(height: 24),
              _buildNotificationsSection(context),
              const SizedBox(height: 24),
              _buildStatisticsSection(context),
              const SizedBox(height: 24),
              _buildVehiclesSection(context),
              const SizedBox(height: 24),
              _buildDriverPapersSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVehiclesSection(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final vehicles = appState.vehicles;
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: isVerySmallScreen ? 16 : 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Mes véhicules',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                if (vehicles.isNotEmpty) ...[
                  TextButton(
                    onPressed: () {
                      // Handle voir tout
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFE31E24),
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Voir tout',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFE31E24),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (vehicles.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.directions_car_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Aucun véhicule ajouté',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: vehicles.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final vehicle = vehicles[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                VehicleDetailsPage(vehicle: vehicle),
                          ),
                        );
                      },
                      contentPadding: const EdgeInsets.all(12),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade200,
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: vehicle.imageUrl != null &&
                                vehicle.imageUrl!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  vehicle.imageUrl!,
                                  fit: BoxFit.cover,
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Center(
                                      child: CircularProgressIndicator(
                                        value: loadingProgress
                                                    .expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                    .cumulativeBytesLoaded /
                                                loadingProgress
                                                    .expectedTotalBytes!
                                            : null,
                                        strokeWidth: 2,
                                        color: Colors.grey[400],
                                      ),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) {
                                    print(
                                        'Error loading image: ${vehicle.imageUrl}');
                                    print('Error details: $error');
                                    return Icon(
                                      Icons.directions_car_outlined,
                                      size: 20,
                                      color: Colors.grey[600],
                                    );
                                  },
                                ),
                              )
                            : Icon(
                                Icons.directions_car_outlined,
                                size: 20,
                                color: Colors.grey[600],
                              ),
                      ),
                      title: Text(
                        vehicle.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      subtitle: Text(
                        vehicle.model ?? '',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDriverPapersSection(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final papers = appState.driverPapers;
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: isVerySmallScreen ? 16 : 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Papiers du conducteur',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Handle voir tout
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFE31E24),
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Voir tout',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFE31E24),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (papers.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.description_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Aucun papier ajouté',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: papers.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final paper = papers[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ConducteurPaperDetailsPage(
                              paper: paper,
                              conducteurId: appState.currentDriverId ?? '',
                            ),
                          ),
                        );
                      },
                      contentPadding: const EdgeInsets.all(12),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade200,
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                          image: paper.imageUrl != null &&
                                  paper.imageUrl!.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(paper.imageUrl!),
                                  fit: BoxFit.cover,
                                  onError: (error, stackTrace) {
                                    print('Error loading image: $error');
                                  },
                                )
                              : null,
                        ),
                        child:
                            (paper.imageUrl == null || paper.imageUrl!.isEmpty)
                                ? Icon(
                                    Icons.description_outlined,
                                    size: 20,
                                    color: paper.isExpired
                                        ? Colors.red
                                        : Colors.grey[600],
                                  )
                                : null,
                      ),
                      title: Text(
                        paper.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      subtitle: Text(
                        'Expire le ${DateFormat('dd/MM/yyyy').format(paper.expiryDate)}',
                        style: TextStyle(
                          fontSize: 12,
                          color:
                              paper.isExpired ? Colors.red : Colors.grey[600],
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
