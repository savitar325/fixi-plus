import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/appointment.dart';
import '../../providers/app_state.dart';
import '../../widgets/app_scaffold.dart';
import '../../theme/app_theme.dart';

class RdvPage extends StatelessWidget {
  const RdvPage({super.key});

  // Helpers to format date and time
  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String _formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final appointments = appState.appointments;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen =
        screenWidth < 600; // Use this for mobile portrait check
    final isVerySmallScreen = screenWidth < 400;

    return AppScaffold(
      currentPage: AppPage.rdv,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isVerySmallScreen ? 8 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(context, isVerySmallScreen),
            const SizedBox(height: 16),
            Container(
              width: double.infinity, // Ensure container takes full width
              padding: EdgeInsets.all(isVerySmallScreen ? 12 : 20),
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
                    'Liste des RDV',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimaryColor),
                  ),
                  const SizedBox(height: 20),
                  appointments.isEmpty
                      ? _buildEmptyState(isVerySmallScreen)
                      : isSmallScreen
                          ? _buildMobileList(
                              context, appointments, isVerySmallScreen)
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                return SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                        minWidth: constraints.maxWidth),
                                    child: _buildDataTable(context,
                                        appointments, isVerySmallScreen),
                                  ),
                                );
                              },
                            ),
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
      padding:
          const EdgeInsets.only(bottom: 8.0), // Add padding below breadcrumb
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
            'Mes RDV',
            style: TextStyle(
              color: const Color(0xFF1F2937),
              fontSize: isVerySmallScreen ? 12 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileList(BuildContext context, List<Appointment> appointments,
      bool isVerySmallScreen) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final rdv = appointments[index];
        return _buildRdvCardMobile(context, rdv, isVerySmallScreen);
      },
    );
  }

  Widget _buildRdvCardMobile(
      BuildContext context, Appointment rdv, bool isVerySmallScreen) {
    final textTheme = Theme.of(context).textTheme;
    final primaryColor = Theme.of(context).primaryColor;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    rdv.garageName,
                    style: textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildStatusChip(context, rdv),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'REF: ${rdv.garageRef}',
              style: textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            _buildInfoRow(context, Icons.category_outlined, 'Catégorie',
                rdv.category, isVerySmallScreen),
            _buildInfoRow(context, Icons.calendar_today_outlined, 'Date',
                _formatDate(rdv.date), isVerySmallScreen),
            _buildInfoRow(context, Icons.access_time_outlined, 'Heure',
                _formatTime(rdv.date), isVerySmallScreen),
            const Divider(height: 24),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  // TODO: Implement details navigation
                },
                child: Text('Voir les Détails',
                    style: TextStyle(
                        color: primaryColor, fontWeight: FontWeight.w500)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label,
      String value, bool isVerySmallScreen) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text('$label:',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataTable(BuildContext context, List<Appointment> appointments,
      bool isVerySmallScreen) {
    final headerStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: Colors.grey.shade600,
      fontSize: isVerySmallScreen ? 11 : 12,
    );
    final cellStyle = TextStyle(
      color: AppTheme.textPrimaryColor,
      fontSize: isVerySmallScreen ? 12 : 13,
    );

    return DataTable(
      columnSpacing: isVerySmallScreen ? 10 : 20, // Adjust spacing
      headingRowHeight: 40,
      dataRowMinHeight: 50,
      dataRowMaxHeight: 60,
      headingTextStyle: headerStyle,
      dataTextStyle: cellStyle,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      border: TableBorder.all(
          color: Colors.grey.shade200,
          width: 1,
          borderRadius: BorderRadius.circular(8)),
      columns: const [
        DataColumn(label: Text('GARAGE')),
        DataColumn(label: Text('GARAGE REF')),
        DataColumn(label: Text('CATEGORIE DE SERVICE')),
        DataColumn(label: Text('DATE DU RENDEZ-VOUS')),
        DataColumn(label: Text('HEURE DU RENDEZ-VOUS')),
        DataColumn(label: Text('STATUS')),
        DataColumn(label: Text('ACTION')),
      ],
      rows: appointments.map((rdv) {
        return DataRow(
          cells: [
            DataCell(Text(rdv.garageName)),
            DataCell(Text(rdv.garageRef)),
            DataCell(Text(rdv.category)),
            DataCell(Text(_formatDate(rdv.date))),
            DataCell(_buildTimeChip(context, _formatTime(rdv.date))),
            DataCell(_buildStatusChip(context, rdv)),
            DataCell(
              TextButton(
                onPressed: () {
                  // TODO: Implement details navigation
                },
                child: Text('Détails',
                    style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildTimeChip(BuildContext context, String time) {
    return Chip(
      label: Text(time),
      avatar: Icon(Icons.access_time,
          size: 16, color: Theme.of(context).primaryColor),
      labelStyle: TextStyle(
          fontSize: 12,
          color: Theme.of(context).primaryColor,
          fontWeight: FontWeight.w500),
      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      visualDensity: VisualDensity.compact,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
              color: Theme.of(context).primaryColor.withOpacity(0.3))),
    );
  }

  Widget _buildStatusChip(BuildContext context, Appointment rdv) {
    return Chip(
      label: Text(rdv.statusText),
      labelStyle: TextStyle(
        color: rdv.statusTextColor,
        fontWeight: FontWeight.w500,
        fontSize: 12,
      ),
      backgroundColor: rdv.statusColor,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      visualDensity: VisualDensity.compact,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: rdv.statusTextColor.withOpacity(0.3))),
    );
  }

  Widget _buildEmptyState(bool isVerySmallScreen) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_month_outlined,
              size: 50,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun RDV planifié',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 15 : 17,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Vous n\'avez pas encore de rendez-vous enregistrés.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isVerySmallScreen ? 12 : 14,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
