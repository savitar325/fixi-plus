import 'dart:io'; // Added import
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; // Import intl

import '../../widgets/app_scaffold.dart';
import '../../theme/app_theme.dart'; // Import AppTheme
import '../../providers/app_state.dart';
import '../../models/driver_paper.dart';
import '../../services/driver_paper_api_service.dart';
import 'add_driver_paper_page.dart'; // Import for navigation
import '../details/conducteur_paper_details_page.dart'; // Import for ConducteurPaperDetailsPage

class PapiersConducteurPage extends StatefulWidget {
  const PapiersConducteurPage({super.key});

  @override
  State<PapiersConducteurPage> createState() => _PapiersConducteurPageState();
}

class _PapiersConducteurPageState extends State<PapiersConducteurPage> {
  final DriverPaperApiService _apiService = DriverPaperApiService();
  List<DriverPaper> _papers = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPapers();
  }

  Future<void> _loadPapers() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final response = await _apiService.getDriverPapers();

      if (response['success'] == true) {
        final List<dynamic> papersData = response['papers'];
        setState(() {
          _papers = papersData.map((paperData) {
            return DriverPaper(
              id: paperData['id'],
              name: paperData['name'],
              startDate: paperData['startDate'] != null
                  ? DateTime.parse(paperData['startDate'])
                  : null,
              expiryDate: DateTime.parse(paperData['expiryDate']),
              imageUrl: paperData['imageUrl'],
              notes: paperData['notes'],
              isExpired: paperData['isExpired'] ?? false,
            );
          }).toList();
          _isLoading = false;
        });

        // Update AppState
        final appState = Provider.of<AppState>(context, listen: false);
        appState.updateDriverPapers(_papers);
      } else {
        setState(() {
          _error =
              response['message'] ?? 'Erreur lors du chargement des papiers';
          _isLoading = false;
        });

        if (response['needsReauth'] == true) {
          Navigator.of(context).pushReplacementNamed('/login');
          return;
        }
      }
    } catch (e) {
      print('Error loading papers: $e');
      setState(() {
        _error = 'Erreur lors du chargement des papiers: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Widget _buildBreadcrumb(BuildContext context, bool isVerySmallScreen) {
    return Padding(
      padding: EdgeInsets.all(isVerySmallScreen ? 8 : 16),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pushReplacementNamed(context, '/'),
            child: Text(
              'Accueil',
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontSize: isVerySmallScreen ? 12 : 14,
              ),
            ),
          ),
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 4 : 8),
            child: Icon(Icons.chevron_right,
                size: isVerySmallScreen ? 16 : 20, color: Colors.grey),
          ),
          Text(
            'Papiers du conducteur',
            style: TextStyle(
              color: const Color(0xFF1F2937),
              fontSize: isVerySmallScreen ? 12 : 14,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, bool isSmallScreen, bool isVerySmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: isVerySmallScreen
              ? 12
              : isSmallScreen
                  ? 16
                  : 20,
          vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              'Papiers du conducteur',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          FloatingActionButton.small(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const AddDriverPaperPage()),
              );
              _loadPapers();
            },
            backgroundColor: AppTheme.primaryColor,
            tooltip: 'Ajouter un papier',
            elevation: 2,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Non définie';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  int? _calculateDaysUntilExpiration(DateTime expiryDate) {
    final now = DateTime.now();
    if (expiryDate.isBefore(now)) return null;
    return expiryDate.difference(now).inDays;
  }

  // Refactored Card Widget
  Widget _buildDriverPaperCard(
      BuildContext context, DriverPaper paper, bool isVerySmallScreen) {
    final daysUntilExpiration = _calculateDaysUntilExpiration(paper.expiryDate);
    final isExpired = paper.isExpired ||
        (daysUntilExpiration != null && daysUntilExpiration < 0);

    Color statusColor = Colors.green;
    IconData statusIcon = Icons.check_circle_outline;
    String statusText = "Valide";

    if (isExpired) {
      statusColor = Colors.red;
      statusIcon = Icons.error_outline;
      statusText = "Expiré";
    } else if (daysUntilExpiration != null && daysUntilExpiration <= 60) {
      statusColor = Colors.orange;
      statusIcon = Icons.warning_amber_rounded;
      statusText = "Expire dans $daysUntilExpiration j";
    }

    return Card(
      margin: EdgeInsets.symmetric(
          horizontal: isVerySmallScreen ? 8 : 12, vertical: 6),
      elevation: 1,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          // Main content area (clickable)
          InkWell(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            onTap: null, // Keep this null or handle tap for main info if needed
            child: Padding(
              padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Header
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, color: statusColor, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Paper Type and Image Placeholder
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          paper.name, // Use paper.name for type
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 15 : 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimaryColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: isVerySmallScreen ? 32 : 40,
                        height: isVerySmallScreen ? 32 : 40,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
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
                                ? Icon(Icons.badge_outlined,
                                    size: isVerySmallScreen ? 16 : 20,
                                    color: Colors.grey[600])
                                : null,
                      )
                    ],
                  ),
                  SizedBox(height: isVerySmallScreen ? 10 : 14),
                  // Dates
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildDateColumn('Date Début',
                          _formatDate(paper.startDate), isVerySmallScreen),
                      _buildDateColumn('Date Fin',
                          _formatDate(paper.expiryDate), isVerySmallScreen,
                          isExpired: isExpired),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Divider and Details Button
          const Divider(height: 1, thickness: 1),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  final appState =
                      Provider.of<AppState>(context, listen: false);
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
                child: const Text('Détails',
                    style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w500,
                        fontSize: 14)),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  // Helper for date columns
  Widget _buildDateColumn(String label, String date, bool isVerySmallScreen,
      {bool isExpired = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
        ),
        const SizedBox(height: 2),
        Text(
          date,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isExpired ? Colors.red : AppTheme.textPrimaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(bool isVerySmallScreen) {
    return Container(
      padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
      margin: EdgeInsets.symmetric(
          vertical: 20, horizontal: isVerySmallScreen ? 8 : 16),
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
            Icon(Icons.badge_outlined,
                size: isVerySmallScreen ? 36 : 48, color: Colors.grey.shade400),
            SizedBox(height: isVerySmallScreen ? 12 : 16),
            Text(
              'Aucun papier du conducteur',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 14 : 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 6 : 8),
            Text(
              'Ajoutez vos papiers du conducteur ici',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 12 : 14,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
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
    final appState = Provider.of<AppState>(context, listen: false);

    if (_isLoading) {
      return AppScaffold(
        currentPage: AppPage.papiersConducteur,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return AppScaffold(
        currentPage: AppPage.papiersConducteur,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadPapers,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    return AppScaffold(
      currentPage: AppPage.papiersConducteur,
      child: RefreshIndicator(
        onRefresh: _loadPapers,
        child: SingleChildScrollView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBreadcrumb(context, isVerySmallScreen),
              _buildHeader(context, isSmallScreen, isVerySmallScreen),
              SizedBox(height: isVerySmallScreen ? 8 : 12),
              if (_papers.isEmpty)
                _buildEmptyState(isVerySmallScreen)
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _papers.length,
                  padding: EdgeInsets.symmetric(
                      horizontal: isVerySmallScreen ? 0 : 8),
                  itemBuilder: (ctx, index) {
                    final paper = _papers[index];
                    return _buildDriverPaperCard(
                        context, paper, isVerySmallScreen);
                  },
                ),
              SizedBox(height: isVerySmallScreen ? 16 : 24),
            ],
          ),
        ),
      ),
    );
  }
}
