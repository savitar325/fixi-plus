import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/promotion.dart';
import '../../providers/app_state.dart';
import '../../widgets/app_scaffold.dart';
import '../../theme/app_theme.dart';

class PromotionsPage extends StatelessWidget {
  const PromotionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final promotions = appState.promotions;
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 400;

    return AppScaffold(
      currentPage: AppPage.promotions,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isVerySmallScreen ? 8 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(context, isVerySmallScreen),
            const SizedBox(height: 16),
            Container(
              width: double.infinity, // Ensure container takes full width
              padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Promotions pour votre ville', // Title from image
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimaryColor,
                        ),
                  ),
                  const SizedBox(height: 24),
                  promotions.isEmpty
                      ? _buildEmptyState(
                          isVerySmallScreen) // Show empty state from image
                      : _buildPromotionsList(promotions, isVerySmallScreen),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreadcrumb(BuildContext context, bool isVerySmallScreen) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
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
            child: Icon(
              Icons.chevron_right,
              color: Colors.grey,
              size: isVerySmallScreen ? 16 : 20,
            ),
          ),
          Text(
            'List des promotions', // Breadcrumb text from image
            style: TextStyle(
              color: const Color(0xFF1F2937),
              fontSize: isVerySmallScreen ? 12 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromotionsList(
      List<Promotion> promotions, bool isVerySmallScreen) {
    // Display promotions in a list or grid
    return ListView.builder(
      shrinkWrap: true, // Important inside SingleChildScrollView
      physics:
          const NeverScrollableScrollPhysics(), // Disable scrolling of the list itself
      itemCount: promotions.length,
      itemBuilder: (context, index) {
        final promotion = promotions[index];
        return _buildPromotionCard(context, promotion, isVerySmallScreen);
      },
    );
  }

  Widget _buildPromotionCard(
      BuildContext context, Promotion promotion, bool isVerySmallScreen) {
    // Simple card design for promotions
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias, // Clip the image
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (promotion.imageUrl != null)
            // Use placeholder if image fails to load
            Image.asset(
              promotion.imageUrl!,
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 150,
                  color: Colors.grey.shade200,
                  child: Center(
                      child: Icon(Icons.image_not_supported,
                          color: Colors.grey.shade400)),
                );
              },
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  promotion.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Garage: ${promotion.garageName}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  promotion.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {/* TODO: Add action */},
                    child: Text('Voir les détails',
                        style:
                            TextStyle(color: Theme.of(context).primaryColor)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isVerySmallScreen) {
    return Container(
      padding: const EdgeInsets.symmetric(
          vertical: 48.0), // Add padding around the text
      alignment: Alignment.center,
      child: Text(
        'Aucune promotion disponible.', // Text from image
        style: TextStyle(
          fontSize: isVerySmallScreen ? 14 : 16,
          color: Colors.grey.shade500,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
