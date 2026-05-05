import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/operation.dart';
import '../../models/vehicle.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_card.dart';
import '../edit/operation_edit_page.dart';

class OperationDetailsPage extends StatelessWidget {
  final Operation operation;
  final String vehicleId;

  const OperationDetailsPage({
    super.key,
    required this.operation,
    required this.vehicleId,
  });

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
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

  // Map pour les labels de catégories
  final Map<String, String> _categoryDescriptions = const {
    'Mécanique': 'Réparation et entretien mécanique du véhicule',
    'Lavage': 'Nettoyage et entretien esthétique',
    'Carrosserie': 'Travaux sur la carrosserie et la peinture',
    'Pneumatique': 'Entretien et remplacement des pneus',
  };

  Widget _buildBreadcrumb(bool isVerySmallScreen, BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(isVerySmallScreen ? 8 : 16),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              Navigator.pushReplacementNamed(context, '/operations');
            },
            child: Text(
              'Mes opérations',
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
            'Détails de l\'opération',
            style: TextStyle(
              color: const Color(0xFF1F2937),
              fontSize: isVerySmallScreen ? 12 : 14,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 400;

    // Récupérer le véhicule associé
    final appState = Provider.of<AppState>(context);
    final vehicle = appState.vehicles.firstWhere(
      (v) => v.id == vehicleId,
      orElse: () => Vehicle(
        id: 'unknown',
        name: 'Inconnu',
        brand: 'Véhicule',
        model: 'inconnu',
      ),
    );

    // Obtenir la couleur et l'icône de la catégorie
    final categoryColor = _categoryColors[operation.category] ?? Colors.grey;
    final categoryIcon =
        _categoryIcons[operation.category] ?? Icons.build_outlined;
    final categoryDescription = _categoryDescriptions[operation.category] ??
        'Opération de maintenance du véhicule';

    return AppScaffold(
      currentPage: AppPage.operations,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(isVerySmallScreen, context),

            // En-tête avec titre et boutons de modification et suppression
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isVerySmallScreen ? 16 : 24,
                vertical: isVerySmallScreen ? 8 : 12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Détails de l\'opération',
                      style: TextStyle(
                        fontSize:
                            isVerySmallScreen ? 20 : (isSmallScreen ? 22 : 24),
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  // Revert to Container-wrapped IconButtons
                  Row(
                    children: [
                      // Bouton de modification (circular background)
                      Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors
                              .blue, // Or AppTheme.primaryColor if preferred
                        ),
                        width: 40,
                        height: 40,
                        child: IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 20,
                            color: Colors.white,
                          ),
                          tooltip: 'Modifier',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          splashRadius: 24,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => OperationEditPage(
                                  operation: operation,
                                  vehicleId: vehicleId,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12), // Restore original spacing
                      // Bouton de suppression (circular background)
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red.withOpacity(0.1),
                        ),
                        width: 40,
                        height: 40,
                        child: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: Colors
                                .red, // Match icon color to original style
                          ),
                          tooltip: 'Supprimer',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          splashRadius: 24,
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Confirmer la suppression'),
                                content: const Text(
                                    'Voulez-vous vraiment supprimer cette opération ?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('ANNULER'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      final appState = Provider.of<AppState>(
                                          context,
                                          listen: false);
                                      appState.deleteOperation(operation.id);
                                      Navigator.pop(context); // Close dialog
                                      Navigator.pop(
                                          context); // Return to previous page
                                    },
                                    style: TextButton.styleFrom(
                                        foregroundColor: Colors.red),
                                    child: const Text('SUPPRIMER'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Information principale de l'opération
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isVerySmallScreen ? 16 : 24,
                vertical: isVerySmallScreen ? 8 : 12,
              ),
              child: AppCard(
                padding: EdgeInsets.all(isVerySmallScreen ? 16 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête avec catégorie et icône
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: isVerySmallScreen ? 60 : 70,
                          height: isVerySmallScreen ? 60 : 70,
                          decoration: BoxDecoration(
                            color: categoryColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Icon(
                              categoryIcon,
                              size: isVerySmallScreen ? 32 : 36,
                              color: categoryColor,
                            ),
                          ),
                        ),
                        SizedBox(width: isVerySmallScreen ? 16 : 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                operation.name ?? operation.category,
                                style: TextStyle(
                                  fontSize: isVerySmallScreen ? 16 : 18,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 6),
                              _buildDetailRow(
                                Icons.category_outlined,
                                'Catégorie',
                                operation.category,
                                isVerySmallScreen,
                              ),
                              const SizedBox(height: 4),
                              _buildDetailRow(
                                Icons.calendar_today_outlined,
                                'Date',
                                _formatDate(operation.date),
                                isVerySmallScreen,
                              ),
                              if (operation.cost != null) ...[
                                const SizedBox(height: 4),
                                _buildDetailRow(
                                  Icons.payments_outlined,
                                  'Coût',
                                  '${operation.cost} DH',
                                  isVerySmallScreen,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (operation.imageUrl != null &&
                        operation.imageUrl!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _buildOperationImage(
                          operation.imageUrl!,
                          isVerySmallScreen,
                        ),
                      ),
                    ],
                    if (operation.description != null &&
                        operation.description!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Description',
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 14 : 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        operation.description!,
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 13 : 15,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Informations sur le véhicule
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isVerySmallScreen ? 16 : 24,
                vertical: isVerySmallScreen ? 8 : 12,
              ),
              child: AppCard(
                padding: EdgeInsets.all(isVerySmallScreen ? 16 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.directions_car_outlined,
                          size: isVerySmallScreen ? 20 : 22,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Informations du véhicule',
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 15 : 17,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow(
                      Icons.directions_car,
                      'Véhicule',
                      '${vehicle.brand} ${vehicle.model}',
                      isVerySmallScreen,
                    ),
                    const SizedBox(height: 8),
                    _buildDetailRow(
                      Icons.pin,
                      'Nom',
                      vehicle.name,
                      isVerySmallScreen,
                    ),
                  ],
                ),
              ),
            ),

            // Détails supplémentaires de l'opération
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isVerySmallScreen ? 16 : 24,
                vertical: isVerySmallScreen ? 8 : 12,
              ),
              child: AppCard(
                padding: EdgeInsets.all(isVerySmallScreen ? 16 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outlined,
                          size: isVerySmallScreen ? 20 : 22,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Détails supplémentaires',
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 15 : 17,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (operation.mileage != null)
                      _buildDetailRow(
                        Icons.speed_outlined,
                        'Kilométrage',
                        '${operation.mileage} km',
                        isVerySmallScreen,
                      ),
                    if (operation.garage != null) ...[
                      if (operation.mileage != null) const SizedBox(height: 8),
                      _buildDetailRow(
                        Icons.store_outlined,
                        'Garage',
                        operation.garage!,
                        isVerySmallScreen,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
      IconData icon, String label, String value, bool isVerySmallScreen) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: isVerySmallScreen ? 16 : 18,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 12 : 13,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 13 : 15,
                  color: const Color(0xFF1F2937),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOperationImage(String imageUrl, bool isVerySmallScreen) {
    final imageWidget = imageUrl.startsWith('http')
        ? Image.network(
            imageUrl,
            height: isVerySmallScreen ? 200 : 300,
            width: double.infinity,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return SizedBox(
                height: isVerySmallScreen ? 200 : 300,
                child: Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) => Container(
              height: isVerySmallScreen ? 200 : 300,
              color: Colors.grey[200],
              child: Icon(
                Icons.broken_image,
                size: 40,
                color: Colors.grey[400],
              ),
            ),
          )
        : File(imageUrl).existsSync()
            ? Image.file(
                File(imageUrl),
                height: isVerySmallScreen ? 200 : 300,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: isVerySmallScreen ? 200 : 300,
                  color: Colors.grey[200],
                  child: Icon(
                    Icons.broken_image,
                    size: 40,
                    color: Colors.grey[400],
                  ),
                ),
              )
            : Container(
                // Fallback for non-existent local file
                height: isVerySmallScreen ? 200 : 300,
                color: Colors.grey[200],
                child: Icon(
                  Icons.broken_image,
                  size: 40,
                  color: Colors.grey[400],
                ),
              );

    return imageWidget;
  }
}
