import 'package:fixi/models/vehicle.dart';
import 'package:fixi/models/vehicle_paper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_card.dart';
import 'add_vehicle_paper_page.dart';
import '../details/vehicle_paper_details_page.dart';
import '../../services/vehicle_paper_api_service.dart';

class PapiersVehiculePage extends StatefulWidget {
  const PapiersVehiculePage({
    super.key,
  });

  @override
  State<PapiersVehiculePage> createState() => _PapiersVehiculePageState();
}

class _PapiersVehiculePageState extends State<PapiersVehiculePage> {
  final VehiclePaperApiService _vehiclePaperService = VehiclePaperApiService();
  static const String storageBaseUrl =
      'https://fixirec.com/fixiapp/storage/app/public';
  List<VehiclePaper> _papers = [];
  bool _isLoading = true;
  String? _error;
  Map<String, Vehicle> _vehiclesMap = {};

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadPapers();
  }

  Future<void> _checkAuthAndLoadPapers() async {
    try {
      final storage = FlutterSecureStorage();
      final token = await storage.read(key: 'token');

      if (token == null) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
        return;
      }

      await _loadAllPapers();
    } catch (e) {
      print('Error checking auth and loading papers: $e');
      if (mounted) {
        setState(() {
          _error = 'Erreur d\'authentification';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadAllPapers() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Get all vehicles from AppState
      final appState = Provider.of<AppState>(context, listen: false);
      final vehicles = appState.vehicles;

      // Create a map of vehicle IDs to vehicles for easy lookup
      _vehiclesMap = {for (var v in vehicles) v.id: v};

      List<VehiclePaper> allPapers = [];

      // Load papers for each vehicle
      for (final vehicle in vehicles) {
        try {
          final result =
              await _vehiclePaperService.getVehiclePapers(vehicle.id);

          if (result['success'] == true && result['papers'] != null) {
            final papersList = result['papers'] as List;
            final vehiclePapers = papersList
                .map((paper) {
                  try {
                    return VehiclePaper(
                      id: paper['id'].toString(),
                      name: paper['type'] ?? 'Sans nom',
                      startDate: paper['date_debut'] != null
                          ? DateTime.parse(paper['date_debut'])
                          : null,
                      expiryDate: paper['date_fin'] != null
                          ? DateTime.parse(paper['date_fin'])
                          : DateTime.now().add(const Duration(days: 365)),
                      imageUrl: paper['photo'] != null
                          ? '$storageBaseUrl${paper['photo']}'
                          : null,
                      notes: paper['note'],
                      vehicleId: vehicle
                          .id, // Add vehicleId to track which vehicle this paper belongs to
                    );
                  } catch (e) {
                    print(
                        'Error processing paper for vehicle ${vehicle.id}: $e');
                    return null;
                  }
                })
                .where((paper) => paper != null)
                .cast<VehiclePaper>()
                .toList();

            allPapers.addAll(vehiclePapers);
          }
        } catch (e) {
          print('Error loading papers for vehicle ${vehicle.id}: $e');
        }
      }

      if (mounted) {
        setState(() {
          _papers = allPapers;
          _papers.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error in _loadAllPapers: $e');
      if (mounted) {
        setState(() {
          _error = 'Erreur lors du chargement des papiers';
          _isLoading = false;
        });
      }
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  Widget _buildPaperCard(VehiclePaper paper) {
    final bool isExpired = paper.expiryDate.isBefore(DateTime.now());
    final bool isExpiringSoon =
        !isExpired && paper.expiryDate.difference(DateTime.now()).inDays <= 30;
    final vehicle = _vehiclesMap[paper.vehicleId];

    final Color statusColor = isExpired
        ? Colors.red
        : isExpiringSoon
            ? Colors.orange
            : Colors.blue;

    IconData getIconForPaperType() {
      final name = paper.name.toLowerCase();
      if (name.contains('assurance')) return Icons.shield_outlined;
      if (name.contains('technique')) return Icons.car_repair_outlined;
      if (name.contains('vignette')) return Icons.sticky_note_2_outlined;
      return Icons.description_outlined;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        getIconForPaperType(),
                        color: statusColor,
                        size: 24,
                      ),
                    ),
                    if (paper.imageUrl != null && paper.imageUrl!.isNotEmpty)
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            paper.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              print('Error loading thumbnail: $error');
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        paper.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      if (vehicle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${vehicle.brand} ${vehicle.model} (${vehicle.name})',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        'Expire le ${_formatDate(paper.expiryDate)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: isExpired
                              ? Colors.red
                              : isExpiringSoon
                                  ? Colors.orange
                                  : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isExpired
                        ? 'Expiré'
                        : isExpiringSoon
                            ? 'Expire bientôt'
                            : 'Valide',
                    style: TextStyle(
                      fontSize: 12,
                      color: statusColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Colors.grey.shade200,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (paper.startDate != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0),
                    child: Text(
                      'Date début: ${_formatDate(paper.startDate!)}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  )
                else
                  const SizedBox(),
                TextButton(
                  onPressed: () {
                    if (vehicle != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VehiclePaperDetailsPage(
                            paper: paper,
                            vehicleId: vehicle.id,
                            vehicle: vehicle,
                          ),
                        ),
                      ).then((value) {
                        if (value == true) {
                          _loadAllPapers();
                        }
                      });
                    }
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'Détails',
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentPage: AppPage.papiersVehicule,
      child: RefreshIndicator(
        onRefresh: _loadAllPapers,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Breadcrumb
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pushReplacementNamed(context, '/'),
                      child: Text(
                        'Accueil',
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.chevron_right,
                          color: Colors.grey, size: 20),
                    ),
                    Expanded(
                      child: Text(
                        'Tous les papiers',
                        style: const TextStyle(
                          color: Color(0xFF1F2937),
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tous les papiers',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    if (_vehiclesMap.isNotEmpty)
                      FloatingActionButton.small(
                        onPressed: () async {
                          // Show dialog to select vehicle first
                          final vehicle = await showDialog<Vehicle>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Choisir un véhicule'),
                              content: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: _vehiclesMap.values.map((vehicle) {
                                    return ListTile(
                                      title: Text(
                                          '${vehicle.brand} ${vehicle.model}'),
                                      subtitle: Text(vehicle.name),
                                      onTap: () =>
                                          Navigator.pop(context, vehicle),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          );

                          if (vehicle != null && mounted) {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddVehiclePaperPage(
                                  vehicleId: vehicle.id,
                                ),
                              ),
                            );
                            if (result == true) {
                              _loadAllPapers();
                            }
                          }
                        },
                        backgroundColor: Theme.of(context).primaryColor,
                        child: const Icon(Icons.add, color: Colors.white),
                      ),
                  ],
                ),
              ),

              // Content
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_error != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _error!,
                          style: TextStyle(color: Colors.grey.shade600),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        TextButton.icon(
                          onPressed: _loadAllPapers,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (_papers.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Aucun papier ajouté',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ajoutez les papiers de vos véhicules pour suivre leurs dates d\'expiration',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _papers.length,
                    itemBuilder: (context, index) =>
                        _buildPaperCard(_papers[index]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
