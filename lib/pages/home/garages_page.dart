import 'package:flutter/material.dart';
import '../../widgets/app_scaffold.dart';

// Image assets used in this file:
// - assets/polish.jpg - Image for Kech Polish garage
// - assets/vroom.jpg - Image for Auto Vroom garage
// - assets/def.jpg - Placeholder for otomobile garage and auto marrakech chafii garage

class GaragesPage extends StatefulWidget {
  const GaragesPage({super.key});

  @override
  State<GaragesPage> createState() => _GaragesPageState();
}

class _GaragesPageState extends State<GaragesPage> {
  String selectedCity = 'Marrakech (4)';

  final List<String> cities = [
    'Tous les villes',
    'Casablanca (0)',
    'Rabat (0)',
    'Fes (0)',
    'Marrakech (4)',
    'Tanger (0)',
    'Agadir (0)',
    'Meknès (0)',
    'Oujda (0)',
    'Tetouan (0)',
    'Safi (0)',
  ];

  Widget _buildBreadcrumb(bool isVerySmallScreen) {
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
            padding:
                EdgeInsets.symmetric(horizontal: isVerySmallScreen ? 4 : 8),
            child: Icon(
              Icons.chevron_right,
              color: Colors.grey,
              size: isVerySmallScreen ? 16 : 20,
            ),
          ),
          Flexible(
            child: Text(
              'Garages partenaires',
              style: TextStyle(
                color: const Color(0xFF1F2937),
                fontSize: isVerySmallScreen ? 12 : 14,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.all(isVerySmallScreen ? 8 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Garages partenaires',
            style: TextStyle(
              fontSize: isVerySmallScreen ? 20 : 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: isVerySmallScreen ? 12 : 16),
          isSmallScreen
              ? Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedCity,
                          isExpanded: true,
                          items: cities.map((String city) {
                            return DropdownMenuItem<String>(
                              value: city,
                              child: Text(
                                city,
                                style: TextStyle(
                                  fontSize: isVerySmallScreen ? 13 : 14,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                selectedCity = newValue;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: isVerySmallScreen ? 10 : 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: IconButton(
                              icon:
                                  const Icon(Icons.search, color: Colors.white),
                              onPressed: () {},
                              iconSize: isVerySmallScreen ? 20 : 24,
                              padding:
                                  EdgeInsets.all(isVerySmallScreen ? 10 : 12),
                            ),
                          ),
                        ),
                        SizedBox(width: isVerySmallScreen ? 8 : 10),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.filter_list,
                                  color: Colors.white),
                              onPressed: () {},
                              iconSize: isVerySmallScreen ? 20 : 24,
                              padding:
                                  EdgeInsets.all(isVerySmallScreen ? 10 : 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedCity,
                            isExpanded: true,
                            items: cities.map((String city) {
                              return DropdownMenuItem<String>(
                                value: city,
                                child: Text(city),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                setState(() {
                                  selectedCity = newValue;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.search, color: Colors.white),
                        onPressed: () {},
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        icon:
                            const Icon(Icons.filter_list, color: Colors.white),
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildGarageCard({
    required String name,
    required String image,
    required String location,
    required String address,
    required List<String> services,
    required bool isVerySmallScreen,
    required VoidCallback onDetailPressed,
  }) {
    return Container(
      margin: EdgeInsets.only(
        bottom: 16,
        left: isVerySmallScreen ? 8 : 16,
        right: isVerySmallScreen ? 8 : 16,
      ),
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
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.asset(
              image,
              width: double.infinity,
              height: 160,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                SizedBox(height: isVerySmallScreen ? 6 : 8),
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: isVerySmallScreen ? 14 : 16,
                      color: Colors.grey[600],
                    ),
                    SizedBox(width: isVerySmallScreen ? 4 : 6),
                    Text(
                      location,
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 12 : 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isVerySmallScreen ? 4 : 6),
                Text(
                  address,
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 12 : 14,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: isVerySmallScreen ? 8 : 12),
                Wrap(
                  spacing: isVerySmallScreen ? 6 : 8,
                  runSpacing: isVerySmallScreen ? 6 : 8,
                  children: services.map((service) {
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isVerySmallScreen ? 8 : 10,
                        vertical: isVerySmallScreen ? 4 : 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        service,
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 10 : 12,
                          color: Colors.grey[700],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: isVerySmallScreen ? 12 : 16),
                // "Plus de détails" button
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton(
                    onPressed: onDetailPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: isVerySmallScreen ? 12 : 16,
                        vertical: isVerySmallScreen ? 6 : 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Plus de détails',
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 11 : 12,
                        fontWeight: FontWeight.w500,
                      ),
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

  Widget _buildEmptyState(bool isVerySmallScreen) {
    return Builder(builder: (context) {
      return Container(
        padding: EdgeInsets.all(isVerySmallScreen ? 16 : 24),
        margin: EdgeInsets.all(isVerySmallScreen ? 8 : 16),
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
              Icon(Icons.store,
                  size: isVerySmallScreen ? 36 : 48,
                  color: Colors.grey.shade400),
              SizedBox(height: isVerySmallScreen ? 12 : 16),
              Text(
                'Aucun garage trouvé',
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 14 : 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: isVerySmallScreen ? 6 : 8),
              Text(
                'Essayez de changer de ville ou de filtres',
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 12 : 14,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;

    return AppScaffold(
      currentPage: AppPage.garages,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(isVerySmallScreen),
            _buildSearchBar(isVerySmallScreen, isSmallScreen),
            const SizedBox(height: 8),
            if (selectedCity == 'Marrakech (4)')
              ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [
                  _buildGarageCard(
                    name: 'Kech Polish',
                    image: 'assets/polish.jpg',
                    location: 'Marrakech',
                    address: 'Magasin A, 429 lotissement, Marrakech 40000',
                    services: [
                      'Carrosserie',
                      'Lavage',
                      'Mécanique',
                      'Pneumatique',
                      'Dépannage'
                    ],
                    isVerySmallScreen: isVerySmallScreen,
                    onDetailPressed: () {
                      // Show an image dialog instead of navigating to a detail page
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return Dialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(12),
                                  ),
                                  child: Image.asset(
                                    'assets/polish.jpg',
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Text(
                                    'Kech Polish',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 16.0,
                                    right: 16.0,
                                    bottom: 16.0,
                                  ),
                                  child: ElevatedButton(
                                    onPressed: () => Navigator.pop(context),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey[800],
                                      foregroundColor: Colors.white,
                                      minimumSize:
                                          const Size(double.infinity, 40),
                                    ),
                                    child: const Text('FERMER'),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                  _buildGarageCard(
                    name: 'Auto Vroom',
                    image: 'assets/vroom.jpg',
                    location: 'Marrakech - El Massar',
                    address:
                        'El massar, à coté marchés de gros de fruits et légumes, Marrakech',
                    services: [
                      'Carrosserie',
                      'Lavage',
                      'Pneumatique',
                      'Dépannage'
                    ],
                    isVerySmallScreen: isVerySmallScreen,
                    onDetailPressed: () {
                      // Show an image dialog instead of navigating to a detail page
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return Dialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(12),
                                  ),
                                  child: Image.asset(
                                    'assets/vroom.jpg',
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Text(
                                    'Auto Vroom',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 16.0,
                                    right: 16.0,
                                    bottom: 16.0,
                                  ),
                                  child: ElevatedButton(
                                    onPressed: () => Navigator.pop(context),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey[800],
                                      foregroundColor: Colors.white,
                                      minimumSize:
                                          const Size(double.infinity, 40),
                                    ),
                                    child: const Text('FERMER'),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                  _buildGarageCard(
                    name: 'otomobile - garage auto & 4×4',
                    image: 'assets/def.jpg', // Updated image
                    location: 'Marrakech - El Massar',
                    address: '2 bis lot Al Massar n°795, 40000',
                    services: ['Carrosserie', 'Lavage'],
                    isVerySmallScreen: isVerySmallScreen,
                    onDetailPressed: () {
                      // TODO: Navigate to detail page when created
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Page détaillée en construction'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  _buildGarageCard(
                    name: 'auto marrakech chafii',
                    image: 'assets/def.jpg', // Updated image
                    location: 'Marrakech - El Massar',
                    address: '824 lotiss. Al Massar I q.i. rte de Safi',
                    services: ['Carrosserie', 'Lavage', 'Mécanique'],
                    isVerySmallScreen: isVerySmallScreen,
                    onDetailPressed: () {
                      // TODO: Navigate to detail page when created
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Page détaillée en construction'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ],
              )
            else
              _buildEmptyState(isVerySmallScreen),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
          ],
        ),
      ),
    );
  }
}
