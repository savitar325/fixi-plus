import 'dart:io';
import 'package:fixi/models/vehicle_paper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; // Import intl for date formatting

import '../../models/vehicle.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_card.dart';
import '../edit/vehicle_paper_edit_page.dart';
import '../../services/vehicle_paper_api_service.dart';

class VehiclePaperDetailsPage extends StatefulWidget {
  final VehiclePaper paper;
  final String vehicleId;
  final Vehicle vehicle;

  const VehiclePaperDetailsPage({
    super.key,
    required this.paper,
    required this.vehicleId,
    required this.vehicle,
  });

  @override
  State<VehiclePaperDetailsPage> createState() =>
      _VehiclePaperDetailsPageState();
}

class _VehiclePaperDetailsPageState extends State<VehiclePaperDetailsPage> {
  final VehiclePaperApiService _paperService = VehiclePaperApiService();
  bool _isLoading = false;

  // Consistent date formatting
  String _formatDate(DateTime? date) {
    if (date == null) return 'Non spécifiée';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  // Reusable detail row builder similar to OperationDetailsPage
  Widget _buildDetailRow(
      BuildContext context, IconData icon, String label, String value,
      {Color? valueColor}) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 8.0 : 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    color: valueColor ??
                        Colors.black87, // Use provided color or default
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Breadcrumb widget similar to OperationDetailsPage
  Widget _buildBreadcrumb(bool isVerySmallScreen, BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(isVerySmallScreen ? 8 : 16),
      child: Row(
        children: [
          // Removing the "Détails du document" text completely
        ],
      ),
    );
  }

  // Status chip builder
  Widget _buildStatusChip(
      BuildContext context, bool isExpired, bool isExpiringSoon) {
    String text;
    Color bgColor;
    Color textColor;
    IconData icon;

    if (isExpired) {
      text = 'Expiré';
      bgColor = Colors.red.shade50;
      textColor = Colors.red.shade700;
      icon = Icons.warning_amber_rounded;
    } else if (isExpiringSoon) {
      int daysLeft = widget.paper.expiryDate.difference(DateTime.now()).inDays;
      text = 'Expire dans $daysLeft j';
      bgColor = Colors.orange.shade50;
      textColor = Colors.orange.shade700;
      icon = Icons.timelapse_rounded;
    } else {
      text = 'Valide';
      bgColor = Colors.green.shade50;
      textColor = Colors.green.shade700;
      icon = Icons.check_circle_outline_rounded;
    }

    return Chip(
      avatar: Icon(icon, color: textColor, size: 16),
      label: Text(text),
      labelStyle: TextStyle(
          color: textColor, fontWeight: FontWeight.w500, fontSize: 12),
      backgroundColor: bgColor,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  Future<void> _deletePaper() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmation'),
        content: const Text('Voulez-vous vraiment supprimer ce document ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ANNULER'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('SUPPRIMER'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);

      try {
        final result = await _paperService.deleteVehiclePaper(
            widget.vehicleId, widget.paper.id);

        if (mounted) {
          if (result['success'] == true) {
            // Update local state
            context
                .read<AppState>()
                .deleteVehiclePaper(widget.vehicleId, widget.paper.id);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Document supprimé avec succès'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context, true);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text(result['message'] ?? 'Erreur lors de la suppression'),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur: ${e.toString()}'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final vehicle = appState.vehicles.firstWhere(
      (v) => v.id == widget.vehicleId,
      orElse: () => Vehicle(
        id: 'unknown',
        name: 'Inconnu',
        brand: 'Véhicule',
        model: 'inconnu',
      ),
    );

    bool isExpired = widget.paper.expiryDate.isBefore(DateTime.now());
    bool isExpiringSoon = !isExpired &&
        widget.paper.expiryDate.difference(DateTime.now()).inDays < 30;

    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 400;

    Widget _buildDocumentImage() {
      print('Building document image with URL: ${widget.paper.imageUrl}');
      if (widget.paper.imageUrl == null || widget.paper.imageUrl!.isEmpty) {
        print('No image URL available');
        return const SizedBox();
      }
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          widget.paper.imageUrl!,
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              print('Image loaded successfully');
              return child;
            }
            print(
                'Image loading progress: ${loadingProgress.cumulativeBytesLoaded}/${loadingProgress.expectedTotalBytes}');
            return Container(
              width: 100,
              height: 100,
              color: Colors.grey.shade200,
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
          errorBuilder: (context, error, stackTrace) {
            print('Error loading image: $error');
            print('Stack trace: $stackTrace');
            return Container(
              width: 100,
              height: 100,
              color: Colors.grey.shade200,
              child: const Center(
                  child:
                      Icon(Icons.broken_image, color: Colors.grey, size: 30)),
            );
          },
        ),
      );
    }

    return AppScaffold(
      currentPage: AppPage.papiersVehicule,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Title and Action Buttons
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
                      'Détails du Document',
                      style: TextStyle(
                        fontSize:
                            isVerySmallScreen ? 20 : (isSmallScreen ? 22 : 24),
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1F2937),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue,
                        ),
                        width: 40,
                        height: 40,
                        child: IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VehiclePaperEditPage(
                                  paper: widget.paper,
                                  vehicleId: widget.vehicleId,
                                  vehicleName:
                                      '${vehicle.brand} ${vehicle.model}',
                                ),
                              ),
                            ).then((value) {
                              if (value == true) {
                                Navigator.pop(context, true);
                              }
                            });
                          },
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 20,
                            color: Colors.white,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          splashRadius: 24,
                          tooltip: 'Modifier',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        width: 40,
                        height: 40,
                        child: IconButton(
                          onPressed: _isLoading ? null : _deletePaper,
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: Colors.white,
                                ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          splashRadius: 24,
                          tooltip: 'Supprimer',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Main Details Card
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
                    // Type de document with image
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Type de document',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.paper.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (widget.paper.imageUrl != null &&
                            widget.paper.imageUrl!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: _buildDocumentImage(),
                          ),
                      ],
                    ),
                    _buildDetailRow(
                      context,
                      Icons.directions_car_filled_outlined,
                      'Véhicule',
                      '${vehicle.brand} ${vehicle.model} (${vehicle.name})',
                    ),
                    if (widget.paper.startDate != null)
                      _buildDetailRow(
                        context,
                        Icons.calendar_today_outlined,
                        'Date d\'émission',
                        _formatDate(widget.paper.startDate),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildDetailRow(
                            context,
                            Icons.event_busy_outlined,
                            'Date d\'expiration',
                            _formatDate(widget.paper.expiryDate),
                            valueColor: isExpired
                                ? Colors.red
                                : (isExpiringSoon
                                    ? Colors.orange.shade700
                                    : null),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 30.0),
                          child: _buildStatusChip(
                              context, isExpired, isExpiringSoon),
                        ),
                      ],
                    ),
                    if (widget.paper.notes != null &&
                        widget.paper.notes!.isNotEmpty)
                      _buildDetailRow(
                        context,
                        Icons.notes_outlined,
                        'Notes',
                        widget.paper.notes!,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
