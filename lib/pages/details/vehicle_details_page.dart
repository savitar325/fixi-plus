import 'package:fixi/models/vehicle_paper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../models/vehicle.dart';
import '../../models/operation.dart';
import '../../providers/app_state.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_card.dart';
import '../../theme/app_theme.dart';
import '../../services/vehicle_paper_api_service.dart';
import '../home/add_vehicle_paper_page.dart';
import '../home/add_operation_page.dart';
import '../edit/vehicle_edit_page.dart';
import 'vehicle_paper_details_page.dart';
import 'operation_details_page.dart';

class VehicleDetailsPage extends StatefulWidget {
  final Vehicle vehicle;

  const VehicleDetailsPage({
    super.key,
    required this.vehicle,
  });

  @override
  State<VehicleDetailsPage> createState() => _VehicleDetailsPageState();
}

class _VehicleDetailsPageState extends State<VehicleDetailsPage> {
  final VehiclePaperApiService _paperService = VehiclePaperApiService();
  static const String storageBaseUrl =
      'https://fixirec.com/fixiapp/storage/app/public';
  bool _isLoadingPapers = false;
  List<VehiclePaper> _papers = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPapers();
  }

  Future<void> _loadPapers() async {
    if (!mounted) return;

    setState(() {
      _isLoadingPapers = true;
      _error = null;
    });

    try {
      final result = await _paperService.getVehiclePapers(widget.vehicle.id);
      print('Got papers result: $result');

      if (!mounted) return;

      if (result['success'] == true && result['papers'] != null) {
        final papersList = result['papers'] as List;
        final papers = papersList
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
                  vehicleId: widget.vehicle.id,
                );
              } catch (e) {
                print('Error processing paper: $e');
                print('Paper data: $paper');
                return null;
              }
            })
            .where((paper) => paper != null)
            .cast<VehiclePaper>()
            .toList();

        setState(() {
          _papers = papers;
          _isLoadingPapers = false;
        });
      } else {
        setState(() {
          _error = result['message'] ?? 'Erreur lors du chargement des papiers';
          _isLoadingPapers = false;
        });
      }
    } catch (e) {
      print('Error in _loadPapers: $e');
      if (mounted) {
        setState(() {
          _error = 'Erreur lors du chargement des papiers';
          _isLoadingPapers = false;
        });
      }
    }
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Confirmation de suppression'),
          titleTextStyle: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
          content: const Text(
              'Êtes-vous sûr de vouloir supprimer ce véhicule et toutes ses données associées ?'),
          contentTextStyle:
              TextStyle(fontSize: 14, color: Colors.grey.shade700),
          actions: <Widget>[
            TextButton(
              child:
                  const Text('Annuler', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child:
                  const Text('Supprimer', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                try {
                  Provider.of<AppState>(context, listen: false)
                      .deleteVehicle(widget.vehicle.id);
                  Navigator.pop(context); // Go back to previous screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Véhicule supprimé'),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erreur lors de la suppression: $e'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(
      BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon,
              color: Theme.of(context).primaryColor.withOpacity(0.7), size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppTheme.textPrimaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, IconData icon, String title,
      {VoidCallback? onAdd}) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0, bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Theme.of(context).primaryColor, size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimaryColor,
                ),
              ),
            ],
          ),
          if (onAdd != null)
            IconButton(
              icon: const Icon(Icons.add_circle, size: 28),
              color: AppTheme.primaryColor,
              onPressed: onAdd,
              tooltip: 'Ajouter',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            )
        ],
      ),
    );
  }

  Widget _buildPapersSection(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            context,
            Icons.description_outlined,
            'Papiers du véhicule',
            onAdd: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddVehiclePaperPage(
                    vehicleId: widget.vehicle.id,
                  ),
                ),
              ).then((value) {
                if (value == true) {
                  _loadPapers();
                }
              });
            },
          ),
          if (_isLoadingPapers)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      _error!,
                      style: TextStyle(color: Colors.grey.shade600),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _loadPapers,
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
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Aucun papier ajouté',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _papers.length,
              itemBuilder: (context, index) =>
                  _buildPaperListItem(context, _papers[index]),
            ),
        ],
      ),
    );
  }

  Widget _buildPaperListItem(BuildContext context, VehiclePaper paper) {
    final bool isExpiringSoon =
        paper.expiryDate.difference(DateTime.now()).inDays <= 30;
    final Color statusColor = paper.isExpired
        ? Colors.red
        : isExpiringSoon
            ? Colors.orange
            : Colors.blue;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VehiclePaperDetailsPage(
              paper: paper,
              vehicleId: widget.vehicle.id,
              vehicle: widget.vehicle,
            ),
          ),
        ).then((value) {
          if (value == true) {
            _loadPapers();
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 4.0),
        decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(color: Colors.grey.shade200, width: 0.8)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                image: paper.imageUrl != null && paper.imageUrl!.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(paper.imageUrl!),
                        fit: BoxFit.cover,
                        onError: (error, stackTrace) {
                          print('Error loading image: $error');
                        },
                      )
                    : null,
              ),
              child: (paper.imageUrl == null || paper.imageUrl!.isEmpty)
                  ? Icon(
                      paper.name.toLowerCase().contains('assurance')
                          ? Icons.shield_outlined
                          : paper.name.toLowerCase().contains('technique')
                              ? Icons.car_repair_outlined
                              : paper.name.toLowerCase().contains('vignette')
                                  ? Icons.sticky_note_2_outlined
                                  : Icons.description_outlined,
                      size: 24,
                      color: statusColor,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    paper.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    paper.isExpired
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
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Expire le:',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatDate(paper.expiryDate),
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade800,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildOperationListItem(BuildContext context, Operation operation) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OperationDetailsPage(
                operation: operation, vehicleId: widget.vehicle.id),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 4.0),
        decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(color: Colors.grey.shade200, width: 0.8)),
        ),
        child: Row(
          children: [
            Icon(
                operation.category.toLowerCase() == 'maintenance'
                    ? Icons.build_outlined
                    : operation.category.toLowerCase() == 'repair'
                        ? Icons.car_repair_outlined
                        : operation.category.toLowerCase() == 'other'
                            ? Icons.settings_outlined
                            : Icons.construction,
                size: 20,
                color: Colors.grey.shade700),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(operation.name ?? 'N/A',
                      style: const TextStyle(fontSize: 15)),
                  if (operation.garage != null && operation.garage!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2.0),
                      child: Text(
                        operation.garage!,
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatDate(operation.date),
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade800,
                      fontWeight: FontWeight.w500),
                ),
                if (operation.cost != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2.0),
                    child: Text(
                      '${operation.cost!.toStringAsFixed(2)} €',
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 4),
            const Padding(
              padding: EdgeInsets.only(left: 8.0),
              child: Icon(Icons.chevron_right, color: Colors.grey, size: 22),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Non spécifiée';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final currentVehicle = appState.vehicles.firstWhere(
          (v) => v.id == widget.vehicle.id,
          orElse: () => widget.vehicle,
        );
        final vehicleOperations =
            appState.getOperationsForVehicle(currentVehicle.id);

        return AppScaffold(
          currentPage: AppPage.voitures,
          child: RefreshIndicator(
            onRefresh: _loadPapers,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Frame 1: Combined Vehicle Info + Actions
                  AppCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8.0),
                                child: currentVehicle.imageUrl != null &&
                                        currentVehicle.imageUrl!.isNotEmpty
                                    ? Image.network(
                                        currentVehicle.imageUrl!,
                                        width: 70,
                                        height: 70,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const Icon(Icons.directions_car,
                                                    size: 70,
                                                    color: Colors.grey),
                                      )
                                    : const Icon(Icons.directions_car,
                                        size: 70, color: Colors.grey),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      currentVehicle.name,
                                      style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "${currentVehicle.brand} "
                                              "${currentVehicle.model}"
                                          .trim(),
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Revert to circular background button style
                              Container(
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.blue, // Fixed blue color
                                ),
                                width: 40,
                                height: 40,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 20,
                                    color:
                                        Colors.white, // White icon for contrast
                                  ),
                                  tooltip: 'Modifier',
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  splashRadius: 24,
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => VehicleEditPage(
                                            vehicle: currentVehicle),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(
                                  width: 8), // Adjust spacing if needed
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
                                    color: Colors.red,
                                  ),
                                  tooltip: 'Supprimer',
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  splashRadius: 24,
                                  onPressed: () =>
                                      _showDeleteConfirmation(context),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20, thickness: 0.8),
                          // Detailed Info Rows
                          _buildDetailRow(
                              context,
                              Icons.confirmation_number_outlined,
                              'Immatriculation',
                              currentVehicle.name),
                          _buildDetailRow(
                            context,
                            Icons.directions_car_outlined,
                            "Marque",
                            currentVehicle.brand,
                          ),
                          _buildDetailRow(
                            context,
                            Icons.model_training_outlined,
                            "Modèle",
                            currentVehicle.model,
                          ),
                          _buildDetailRow(
                              context,
                              Icons.calendar_today_outlined,
                              '1ère Mise en Circ.',
                              _formatDate(
                                  currentVehicle.firstRegistrationDate)),
                          _buildDetailRow(
                              context,
                              Icons.speed_outlined,
                              'Kilométrage',
                              '${currentVehicle.mileage?.toString() ?? 'N/A'} km'),
                        ],
                      )),

                  const SizedBox(height: 24),

                  // Frame 2: Papers Section
                  _buildPapersSection(context),

                  const SizedBox(height: 24),

                  // Frame 3: Operations Section
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader(
                          context,
                          Icons.construction_outlined,
                          'Opérations',
                          onAdd: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddOperationPage(
                                    vehicleId: currentVehicle.id),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1, thickness: 0.8),
                        vehicleOperations.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24.0),
                                child: Center(
                                    child: Text(
                                        'Aucune opération ajoutée pour ce véhicule.',
                                        style: TextStyle(color: Colors.grey))),
                              )
                            : Column(
                                children: vehicleOperations
                                    .map((op) =>
                                        _buildOperationListItem(context, op))
                                    .toList(),
                              ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
