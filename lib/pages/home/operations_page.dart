import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/operation.dart';
import '../../models/vehicle.dart';
import '../../providers/app_state.dart';
import '../../widgets/app_scaffold.dart';
import '../details/operation_details_page.dart';
import 'add_operation_page.dart';

class OperationsPage extends StatefulWidget {
  const OperationsPage({super.key});

  @override
  State<OperationsPage> createState() => _OperationsPageState();
}

class _OperationsPageState extends State<OperationsPage> {
  Widget _buildBreadcrumb(BuildContext context, bool isVerySmallScreen) {
    return Padding(
      padding: EdgeInsets.all(isVerySmallScreen ? 8 : 16),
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
                fontSize: isVerySmallScreen ? 12 : 14,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isVerySmallScreen ? 4 : 8,
            ),
            child: Icon(
              Icons.chevron_right,
              color: Colors.grey,
              size: isVerySmallScreen ? 16 : 20,
            ),
          ),
          Text(
            'Mes opérations',
            style: TextStyle(
              color: const Color(0xFF1F2937),
              fontSize: isVerySmallScreen ? 12 : 14,
            ),
          ),
        ],
      ),
    );
  }

  // Map pour les couleurs des catégories
  final Map<String, Color> _categoryColors = const {
    'Mécanique': Color(0xFFF59E0B),
    'Lavage': Color(0xFF3B82F6),
    'Carrosserie': Color(0xFF10B981),
    'Pneumatique': Color(0xFFEF4444),
  };

  // Map pour les icônes des catégories
  final Map<String, IconData> _categoryIcons = const {
    'Mécanique': Icons.handyman_outlined,
    'Lavage': Icons.water_drop_outlined,
    'Carrosserie': Icons.car_repair,
    'Pneumatique': Icons.tire_repair,
  };

  Widget _buildOperationItem(
      Operation operation, Vehicle vehicle, bool isVerySmallScreen) {
    // Obtenir la couleur et l'icône de la catégorie
    final categoryColor = _categoryColors[operation.category] ?? Colors.grey;
    final categoryIcon =
        _categoryIcons[operation.category] ?? Icons.build_outlined;

    // Formater la date
    String formattedDate =
        '${operation.date.day.toString().padLeft(2, '0')}/${operation.date.month.toString().padLeft(2, '0')}/${operation.date.year}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            InkWell(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              onTap: null, // Désactivation de la redirection sur toute la carte
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête de la carte
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: categoryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            categoryIcon,
                            size: 20,
                            color: categoryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                operation.name ?? operation.category,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${vehicle.brand} ${vehicle.model} - ${vehicle.name}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Informations de l'opération
                    Row(
                      children: [
                        Icon(Icons.calendar_today_outlined,
                            size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Text(
                          formattedDate,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(width: 16),
                        if (operation.cost != null) ...[
                          Icon(Icons.payments_outlined,
                              size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 8),
                          Text(
                            '${operation.cost} DH',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[800],
                            ),
                          ),
                        ],
                      ],
                    ),

                    if (operation.description != null &&
                        operation.description!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        operation.description!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    if (operation.imageUrl != null &&
                        operation.imageUrl!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(operation.imageUrl!),
                          width: double.infinity,
                          height: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            height: 120,
                            width: double.infinity,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.broken_image,
                                color: Colors.grey),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Ajout du bouton Détails
            Container(
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OperationDetailsPage(
                          operation: operation,
                          vehicleId: vehicle.id,
                        ),
                      ),
                    );
                  },
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => OperationDetailsPage(
                                  operation: operation,
                                  vehicleId: vehicle.id,
                                ),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.blue,
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text('Details',
                              style: TextStyle(fontSize: 14)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;

    // Récupérer les opérations depuis l'App State
    final appState = Provider.of<AppState>(context);
    final operations = appState.operations;
    final vehicles = appState.vehicles;

    return AppScaffold(
      currentPage: AppPage.operations,
      child: Stack(
        children: [
          // Contenu principal
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBreadcrumb(context, isVerySmallScreen),

                // Titre de la page
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isVerySmallScreen ? 16 : 24,
                    vertical: isVerySmallScreen ? 8 : 12,
                  ),
                  child: Text(
                    'Mes opérations',
                    style: TextStyle(
                      fontSize: isVerySmallScreen ? 20 : 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                ),

                // Liste des opérations
                operations.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Column(
                            children: [
                              Icon(
                                Icons.build_circle_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Aucune opération enregistrée',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Ajoutez votre première opération depuis un véhicule',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isVerySmallScreen ? 16 : 24,
                          vertical: isVerySmallScreen ? 8 : 12,
                        ),
                        child: Column(
                          children: operations.map((operation) {
                            // Trouver le véhicule associé à cette opération
                            final vehicle = vehicles.firstWhere(
                              (v) => v.id == operation.vehicleId,
                              orElse: () => Vehicle(
                                id: 'unknown',
                                name: 'Inconnu',
                                brand: 'Véhicule',
                                model: 'inconnu',
                              ),
                            );

                            return _buildOperationItem(
                              operation,
                              vehicle,
                              isVerySmallScreen,
                            );
                          }).toList(),
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Méthode pour afficher le dialogue de sélection de véhicule
  Future<void> _showVehicleSelectionAndNavigate() async {
    final appState = Provider.of<AppState>(context, listen: false);
    final vehicles = appState.vehicles;

    if (vehicles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Aucun véhicule disponible. Veuillez d\'abord ajouter un véhicule.')),
      );
      return;
    }

    final Vehicle? selectedVehicle = await showDialog<Vehicle>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sélectionner un véhicule'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: vehicles.length,
              itemBuilder: (context, index) {
                final vehicle = vehicles[index];
                return ListTile(
                  leading: const Icon(Icons.directions_car),
                  title: Text('${vehicle.brand} ${vehicle.model}'),
                  subtitle: Text(vehicle.name),
                  onTap: () {
                    Navigator.of(context).pop(vehicle);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Annuler'),
            ),
          ],
        );
      },
    );

    if (selectedVehicle != null) {
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AddOperationPage(vehicleId: selectedVehicle.id),
        ),
      );
    }
  }
}
