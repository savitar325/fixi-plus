import 'package:flutter/material.dart';
import '../../widgets/app_scaffold.dart';

class WhatIsFixiPage extends StatefulWidget {
  static const String routeName = '/what-is-fixi';

  const WhatIsFixiPage({super.key});

  @override
  State<WhatIsFixiPage> createState() => _WhatIsFixiPageState();
}

class _WhatIsFixiPageState extends State<WhatIsFixiPage> {
  Widget _buildBreadcrumb(bool isVerySmallScreen) {
    return Padding(
      padding: EdgeInsets.all(isVerySmallScreen ? 8 : 16),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pushNamed(context, '/'),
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
              'C\'est quoi FIXI+',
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

  Widget _buildContent(bool isSmallScreen, bool isVerySmallScreen) {
    return Container(
      padding: EdgeInsets.all(isVerySmallScreen
          ? 12
          : isSmallScreen
              ? 16
              : 24),
      margin: EdgeInsets.all(isVerySmallScreen
          ? 8
          : isSmallScreen
              ? 12
              : 16),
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
          Text(
            'C\'est quoi FIXI+ ?',
            style: TextStyle(
              fontSize: isVerySmallScreen
                  ? 18
                  : isSmallScreen
                      ? 20
                      : 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(
              height: isVerySmallScreen
                  ? 12
                  : isSmallScreen
                      ? 16
                      : 24),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: isVerySmallScreen
                    ? 13
                    : isSmallScreen
                        ? 14
                        : 16,
                color: const Color(0xFF1F2937),
                height: 1.5,
              ),
              children: const [
                TextSpan(
                  text: 'Bienvenue sur FIXI+',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text:
                      ', votre plateforme dédiée à la gestion simplifiée de vos besoins automobiles et administratifs.',
                ),
              ],
            ),
          ),
          SizedBox(
              height: isVerySmallScreen
                  ? 16
                  : isSmallScreen
                      ? 24
                      : 32),
          Text(
            'Avec FIXI+, accédez à une gamme complète de services conçus pour vous offrir une expérience fluide et intuitive :',
            style: TextStyle(
              fontSize: isVerySmallScreen
                  ? 13
                  : isSmallScreen
                      ? 14
                      : 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(
              height: isVerySmallScreen
                  ? 8
                  : isSmallScreen
                      ? 10
                      : 16),
          _buildFeatureItem(
            'Gérez vos documents :',
            'Ajoutez, organisez et suivez vos papiers personnels et administratifs, ainsi que ceux de votre véhicule. Recevez des alertes pour les échéances importantes.',
            isVerySmallScreen,
            isSmallScreen,
          ),
          _buildFeatureItem(
            'Découvrez nos garages partenaires :',
            'Trouvez facilement des garages de confiance dans votre ville et bénéficiez de services de qualité adaptés à vos besoins.',
            isVerySmallScreen,
            isSmallScreen,
          ),
          _buildFeatureItem(
            'Optimisez vos démarches :',
            'Simplifiez la gestion de vos opérations d\'entretien et de réparation grâce à des outils intuitifs et performants.',
            isVerySmallScreen,
            isSmallScreen,
          ),
          SizedBox(
              height: isVerySmallScreen
                  ? 16
                  : isSmallScreen
                      ? 24
                      : 32),
          Text(
            'Pourquoi choisir FIXI+ ?',
            style: TextStyle(
              fontSize: isVerySmallScreen
                  ? 16
                  : isSmallScreen
                      ? 18
                      : 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(
              height: isVerySmallScreen
                  ? 8
                  : isSmallScreen
                      ? 10
                      : 16),
          _buildFeatureItem(
            'Simplicité et praticité :',
            'Tout ce dont vous avez besoin est réuni sur une seule plateforme.',
            isVerySmallScreen,
            isSmallScreen,
          ),
          _buildFeatureItem(
            'Gain de temps :',
            'Localisez les garages les plus proches et suivez vos opérations en un clic.',
            isVerySmallScreen,
            isSmallScreen,
          ),
          _buildFeatureItem(
            'Confiance et fiabilité :',
            'Collaborations avec des garages agréés et des professionnels qualifiés.',
            isVerySmallScreen,
            isSmallScreen,
          ),
          SizedBox(
              height: isVerySmallScreen
                  ? 16
                  : isSmallScreen
                      ? 24
                      : 32),
          Text(
            'Rejoignez la communauté FIXI+ dès aujourd\'hui et profitez d\'une gestion moderne, intelligente et connectée de vos services automobiles !',
            style: TextStyle(
              fontSize: isVerySmallScreen
                  ? 13
                  : isSmallScreen
                      ? 14
                      : 16,
              fontStyle: FontStyle.italic,
              color: const Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String title, String description,
      bool isVerySmallScreen, bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: isVerySmallScreen
              ? 8
              : isSmallScreen
                  ? 12
                  : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: isVerySmallScreen ? 4 : 6),
            child: Icon(
              Icons.check_circle,
              color: Colors.red,
              size: isVerySmallScreen
                  ? 12
                  : isSmallScreen
                      ? 14
                      : 16,
            ),
          ),
          SizedBox(
              width: isVerySmallScreen
                  ? 6
                  : isSmallScreen
                      ? 8
                      : 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: isVerySmallScreen
                      ? 13
                      : isSmallScreen
                          ? 14
                          : 16,
                  color: const Color(0xFF1F2937),
                ),
                children: [
                  TextSpan(
                    text: title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: ' $description'),
                ],
              ),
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
    final isVerySmallScreen = screenWidth < 360;

    return AppScaffold(
      currentPage: AppPage.accueil,
      child: SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(isVerySmallScreen),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isVerySmallScreen
                    ? 12
                    : isSmallScreen
                        ? 16
                        : 24,
              ),
              child: _buildContent(isSmallScreen, isVerySmallScreen),
            ),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
          ],
        ),
      ),
    );
  }
}
