import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../providers/app_state.dart';
import '../../models/vehicle.dart';
import '../../services/vehicle_api_service.dart';
import 'add_vehicle_page.dart';
import '../../pages/details/vehicle_details_page.dart';
import '../login_page.dart';

class VoituresPage extends StatefulWidget {
  const VoituresPage({super.key});

  @override
  State<VoituresPage> createState() => _VoituresPageState();
}

class _VoituresPageState extends State<VoituresPage> {
  final VehicleApiService _vehicleService = VehicleApiService();
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final result = await _vehicleService.getVehicles();

      if (mounted) {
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

            // Parse numeric values safely
            int? parseInteger(String? value) {
              if (value == null || value.isEmpty) return null;
              return int.tryParse(value);
            }

            double? parseDouble(String? value) {
              if (value == null || value.isEmpty) return null;
              return double.tryParse(value);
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
              mileage: parseInteger(vehicleData['kilometrage']?.toString()),
              fuelType: vehicleData['type_carburant']?.toString(),
              fuelConsumption: parseDouble(
                  vehicleData['consommation_carburant']?.toString()),
              driverId: vehicleData['conducteur_id']?.toString(),
            );
          }).toList();

          // Update the AppState with the fetched vehicles
          final appState = Provider.of<AppState>(context, listen: false);
          appState.updateVehicles(vehicles);
        } else {
          setState(() {
            _error = result['message'] ?? 'Une erreur est survenue';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Une erreur est survenue lors du chargement des véhicules';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final vehicles = appState.vehicles;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return AppScaffold(
      currentPage: AppPage.voitures,
      child: RefreshIndicator(
        onRefresh: _loadVehicles,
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
                      onTap: () {
                        Navigator.pushReplacementNamed(context, '/');
                      },
                      child: Text(
                        'Accueil',
                        style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontSize: 14),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.chevron_right,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ),
                    const Text(
                      'Mes voitures',
                      style: TextStyle(color: Color(0xFF1F2937), fontSize: 14),
                    ),
                  ],
                ),
              ),

              // Header with title and add button
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Liste des voitures',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    FloatingActionButton.small(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddVehiclePage(),
                          ),
                        );
                        if (result == true) {
                          _loadVehicles();
                        }
                      },
                      backgroundColor: const Color(0xFFEF4444),
                      elevation: 2,
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  ],
                ),
              ),

              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_error != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Text(_error!,
                            style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadVehicles,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                // Cars list
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: isSmallScreen
                      ? _buildMobileVehiclesList(context, vehicles)
                      : _buildDesktopVehiclesTable(context, vehicles),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileVehiclesList(
      BuildContext context, List<Vehicle> vehicles) {
    if (vehicles.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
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
        child: Center(
          child: Column(
            children: [
              Icon(Icons.directions_car_outlined,
                  size: 48, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                'Aucune voiture disponible',
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Text(
                'Commencez par ajouter une voiture',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: vehicles.length,
      itemBuilder: (context, index) {
        final vehicle = vehicles[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: vehicle.imageUrl != null &&
                            vehicle.imageUrl!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              vehicle.imageUrl!,
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Center(
                                  child: CircularProgressIndicator(
                                    value: loadingProgress.expectedTotalBytes !=
                                            null
                                        ? loadingProgress
                                                .cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                        : null,
                                    strokeWidth: 2,
                                    color: Colors.grey[400],
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                print(
                                    'Error loading image in mobile view: ${vehicle.imageUrl}');
                                print('Error details: $error');
                                return Icon(
                                  Icons.directions_car_outlined,
                                  color: Colors.grey[400],
                                  size: 32,
                                );
                              },
                            ),
                          )
                        : Icon(
                            Icons.directions_car_outlined,
                            color: Colors.grey[400],
                            size: 32,
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${vehicle.brand} ${vehicle.model}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: Colors.grey.shade200),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Date 1ère circ.',
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          vehicle.firstRegistrationDate != null
                              ? '${vehicle.firstRegistrationDate!.day}/${vehicle.firstRegistrationDate!.month}/${vehicle.firstRegistrationDate!.year}'
                              : 'N/A',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (vehicle.mileage != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kilométrage',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${vehicle.mileage} km',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (vehicle.fuelType != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Carburant',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            vehicle.fuelType!,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              VehicleDetailsPage(vehicle: vehicle),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.blue,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Details'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDesktopVehiclesTable(
      BuildContext context, List<Vehicle> vehicles) {
    if (vehicles.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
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
        child: Center(
          child: Column(
            children: [
              Icon(Icons.directions_car_outlined,
                  size: 48, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                'Aucune voiture disponible',
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Text(
                'Commencez par ajouter une voiture',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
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
          // Table header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 60),
                Expanded(
                  flex: 2,
                  child: Text(
                    'NOM',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'MARQUE/MODÈLE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'DATE DE PREMIÈRE CIRCULATION',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'KILOMÉTRAGE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'CARBURANT',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                const SizedBox(width: 100),
              ],
            ),
          ),

          // Table rows
          ...vehicles.map((vehicle) => _buildCarRow(context, vehicle)).toList(),
        ],
      ),
    );
  }

  Widget _buildCarRow(BuildContext context, Vehicle vehicle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: vehicle.imageUrl != null && vehicle.imageUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        vehicle.imageUrl!,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              strokeWidth: 2,
                              color: Colors.grey[400],
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          print(
                              'Error loading image in desktop view: ${vehicle.imageUrl}');
                          print('Error details: $error');
                          return Icon(
                            Icons.directions_car_outlined,
                            color: Colors.grey[400],
                            size: 20,
                          );
                        },
                      ),
                    )
                  : Icon(
                      Icons.directions_car_outlined,
                      color: Colors.grey[400],
                      size: 20,
                    ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              vehicle.name,
              style: const TextStyle(
                color: Color(0xFF1F2937),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${vehicle.brand} ${vehicle.model}',
              style: const TextStyle(color: Color(0xFF1F2937), fontSize: 14),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              vehicle.firstRegistrationDate != null
                  ? '${vehicle.firstRegistrationDate!.day}/${vehicle.firstRegistrationDate!.month}/${vehicle.firstRegistrationDate!.year}'
                  : 'N/A',
              style: const TextStyle(color: Color(0xFF1F2937), fontSize: 14),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              vehicle.mileage != null ? '${vehicle.mileage} km' : 'N/A',
              style: const TextStyle(color: Color(0xFF1F2937), fontSize: 14),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              vehicle.fuelType ?? 'N/A',
              style: const TextStyle(color: Color(0xFF1F2937), fontSize: 14),
            ),
          ),
          SizedBox(
            width: 100,
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VehicleDetailsPage(vehicle: vehicle),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Details'),
            ),
          ),
        ],
      ),
    );
  }
}
