import '../edit/conducteur_papier_edit_page.dart';
import '../../providers/app_state.dart';
import '../../widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../models/driver_paper.dart';
import '../../services/driver_paper_api_service.dart';
import '../home/papiers_conducteur_page.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';

class ConducteurPaperDetailsPage extends StatelessWidget {
  final DriverPaper paper;
  final String conducteurId;

  const ConducteurPaperDetailsPage({
    super.key,
    required this.paper,
    required this.conducteurId,
  });

  // Helper method to format dates
  String _formatDate(DateTime? date) {
    if (date == null) return 'Non spécifié';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  // Helper method to build detail rows
  Widget _buildDetailRow(
      BuildContext context, IconData icon, String label, String value,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              color: valueColor ?? const Color(0xFF1F2937),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to build status chip
  Widget _buildStatusChip(
      BuildContext context, bool isExpired, bool isExpiringSoon) {
    Color chipColor;
    String statusText;
    Color textColor;

    if (isExpired) {
      chipColor = Colors.red.shade50;
      statusText = 'Expiré';
      textColor = Colors.red;
    } else if (isExpiringSoon) {
      chipColor = Colors.orange.shade50;
      statusText = 'Expire bientôt';
      textColor = Colors.orange.shade700;
    } else {
      chipColor = Colors.green.shade50;
      statusText = 'Valide';
      textColor = Colors.green;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: chipColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // Map of paper types to their respective icons and colors
  static const Map<String, IconData> _paperTypeIcons = {
    'Permis de conduire': Icons.drive_eta_outlined,
    'Carte grise': Icons.article_outlined,
    'Assurance': Icons.security_outlined,
    'Visite technique': Icons.build_outlined,
    'Vignette': Icons.local_offer_outlined,
  };

  static const Map<String, Color> _paperTypeColors = {
    'Permis de conduire': Colors.blue,
    'Carte grise': Colors.purple,
    'Assurance': Colors.green,
    'Visite technique': Colors.orange,
    'Vignette': Colors.teal,
  };

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 400;

    // Determine status
    bool isExpired = paper.expiryDate.isBefore(DateTime.now());
    bool isExpiringSoon =
        !isExpired && paper.expiryDate.difference(DateTime.now()).inDays < 30;

    // Get visual elements for paper type
    final paperIcon = _paperTypeIcons[paper.name] ??
        Icons.description_outlined; // Default icon
    final paperColor =
        _paperTypeColors[paper.name] ?? AppTheme.primaryColor; // Default color

    return AppScaffold(
      currentPage: AppPage.papiersConducteur,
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
                  // Back button removed
                  Expanded(
                    child: Text(
                      'Détails du Document',
                      style: TextStyle(
                        fontSize:
                            isVerySmallScreen ? 20 : (isSmallScreen ? 22 : 24),
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1F2937),
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Action buttons (Edit/Delete)
                  Row(
                    children: [
                      // Edit Button
                      Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue,
                        ),
                        width: 40,
                        height: 40,
                        child: IconButton(
                          onPressed: () {
                            // Navigate to the edit page
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ConducteurPapierEditPage(
                                  paper: paper,
                                  conducteurId: conducteurId,
                                ),
                              ),
                            );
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
                      // Delete Button
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red.withOpacity(0.1),
                        ),
                        width: 40,
                        height: 40,
                        child: IconButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Confirmer la suppression'),
                                content: const Text(
                                    'Voulez-vous vraiment supprimer ce document conducteur ?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext),
                                    child: const Text('ANNULER'),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final apiService =
                                          DriverPaperApiService();

                                      try {
                                        final response = await apiService
                                            .deleteDriverPaper(paper.id);

                                        if (response['success'] == true) {
                                          Navigator.pop(
                                              dialogContext); // Close dialog

                                          // Navigate to PapiersConducteurPage and remove all previous routes
                                          if (context.mounted) {
                                            await Navigator.of(context)
                                                .pushAndRemoveUntil(
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const PapiersConducteurPage(),
                                              ),
                                              (route) => false,
                                            );

                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(response[
                                                        'message'] ??
                                                    'Document supprimé avec succès'),
                                                backgroundColor: Colors.green,
                                                behavior:
                                                    SnackBarBehavior.floating,
                                              ),
                                            );
                                          }
                                        } else {
                                          Navigator.pop(
                                              dialogContext); // Close dialog

                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(response[
                                                        'message'] ??
                                                    'Erreur lors de la suppression'),
                                                backgroundColor:
                                                    Colors.redAccent,
                                                behavior:
                                                    SnackBarBehavior.floating,
                                              ),
                                            );
                                          }
                                        }
                                      } catch (e) {
                                        Navigator.pop(
                                            dialogContext); // Close dialog

                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Erreur: ${e.toString()}'),
                                              backgroundColor: Colors.redAccent,
                                              behavior:
                                                  SnackBarBehavior.floating,
                                            ),
                                          );
                                        }
                                      }
                                    },
                                    style: TextButton.styleFrom(
                                        foregroundColor: Colors.red),
                                    child: const Text('SUPPRIMER'),
                                  ),
                                ],
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: Colors.red,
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
                    // Paper Type Header with Icon/Color
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.grey.shade200,
                              width: 1,
                            ),
                          ),
                          child: paper.imageUrl != null &&
                                  paper.imageUrl!.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    paper.imageUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: paperColor.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Icon(Icons.description_outlined,
                                            color: paperColor, size: 28),
                                      );
                                    },
                                  ),
                                )
                              : Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: paperColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(Icons.description_outlined,
                                      color: paperColor, size: 28),
                                ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Type de document',
                                  style: TextStyle(
                                      fontSize: 13, color: Colors.grey)),
                              const SizedBox(height: 4),
                              Text(
                                paper.name,
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32, thickness: 1),

                    // Details Rows
                    if (paper.startDate != null)
                      _buildDetailRow(context, Icons.calendar_today_outlined,
                          'Date d\'émission', _formatDate(paper.startDate)),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildDetailRow(
                            context,
                            Icons.event_busy_outlined,
                            'Date d\'expiration',
                            _formatDate(paper.expiryDate),
                            valueColor: isExpired
                                ? Colors.red
                                : (isExpiringSoon
                                    ? Colors.orange.shade700
                                    : null),
                          ),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.only(top: 30.0), // Align chip
                          child: _buildStatusChip(
                              context, isExpired, isExpiringSoon),
                        ),
                      ],
                    ),

                    if (paper.notes != null && paper.notes!.isNotEmpty)
                      _buildDetailRow(
                          context, Icons.notes_outlined, 'Notes', paper.notes!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24), // Bottom padding
          ],
        ),
      ),
    );
  }
}
