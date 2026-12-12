import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/jurisdiction_constants.dart';
import '../../../../core/constants/proclamation_rules.dart';
import '../../../../core/theme/portal_theme.dart';
import '../../../../core/routes/portal_router.dart';
import '../../../../core/widgets/portal_scaffold.dart';
import '../../../../core/models/compliance_metric.dart';
import '../bloc/compliance_bloc.dart';
import '../../auth/bloc/clerk_auth_bloc.dart';

class ProclamationComplianceScreen extends StatefulWidget {
  const ProclamationComplianceScreen({super.key});

  @override
  State<ProclamationComplianceScreen> createState() => _ProclamationComplianceScreenState();
}

class _ProclamationComplianceScreenState extends State<ProclamationComplianceScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedSubCity = 'Bole';
  String _selectedWoreda = 'Woreda 03';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final authState = context.read<ClerkAuthBloc>().state;
    if (authState is ClerkAuthenticated) {
      _selectedSubCity = authState.clerk.subCity;
      _selectedWoreda = authState.clerk.woreda;
    }
    _loadAudits();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadAudits() {
    context.read<ComplianceBloc>().add(
      ComplianceLoadRequested(subCity: _selectedSubCity, woreda: _selectedWoreda),
    );
  }

  void _dispatchNotice(ComplianceAuditRecord record) {
    context.read<ComplianceBloc>().add(
      ComplianceNoticeDispatched(
        auditRecordId: record.id,
        contractNumber: record.contractNumber,
        recipientName: record.landlordName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PortalScaffold(
      title: 'Proclamation No. 1320/2024 Compliance Desk',
      currentRoute: PortalRoutes.compliance,
      actions: [
        IconButton(
          tooltip: 'Refresh Compliance Audits',
          icon: const Icon(Icons.refresh, color: Colors.white, size: 22),
          onPressed: _loadAudits,
        ),
      ],
      body: BlocConsumer<ComplianceBloc, ComplianceState>(
        listener: (context, state) {
          if (state is ComplianceLoaded && state.noticeDispatchedMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.noticeDispatchedMessage!),
                backgroundColor: PortalTheme.statusCompliant,
                duration: const Duration(seconds: 4),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ComplianceLoading) {
            return const Center(
              child: CircularProgressIndicator(color: PortalTheme.primaryGreen),
            );
          }

          if (state is ComplianceLoaded) {
            final records = state.auditRecords;
            final nearBreachList = records.where((r) => r.daysElapsed >= 21 && r.daysElapsed <= 30).toList();
            final breachedList = records.where((r) => r.daysElapsed > 30).toList();
            final capViolationsList = records.where((r) => r.isCapViolated).toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Government Banner & Title
                  _buildHeaderBanner(),
                  const SizedBox(height: 20),

                  // 30-Day Statutory Registration Window Countdown Visualizer
                  _buildCountdownTrackerSection(records),
                  const SizedBox(height: 24),

                  // Tab navigation for specific compliance audits
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: PortalTheme.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TabBar(
                          controller: _tabController,
                          labelColor: PortalTheme.primaryGreenDark,
                          unselectedLabelColor: PortalTheme.textMuted,
                          indicatorColor: PortalTheme.primaryGreen,
                          indicatorWeight: 3,
                          tabs: [
                            Tab(
                              icon: const Icon(Icons.timer, size: 18),
                              text: '30-Day Urgency Queue (${nearBreachList.length + breachedList.length})',
                            ),
                            Tab(
                              icon: const Icon(Icons.trending_up, size: 18),
                              text: 'Rent Cap Violations >10% (${capViolationsList.length})',
                            ),
                            const Tab(
                              icon: Icon(Icons.menu_book, size: 18),
                              text: 'Proclamation 1320/2024 Legal Reference',
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 480,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildUrgencyQueueTab(records),
                              _buildRentCapViolationsTab(capViolationsList),
                              _buildLegalProvisionsTab(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: PortalTheme.primaryGreenDark,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: PortalTheme.nationalGold, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PortalTheme.primaryGreen,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: PortalTheme.nationalGold),
            ),
            child: const Icon(Icons.gavel, color: PortalTheme.nationalGold, size: 28),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STATUTORY LEASE COMPLIANCE & ENFORCEMENT DESK',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: PortalTheme.goldLight,
                    letterSpacing: 0.6,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Real-time automated auditing under FDRE Tenancy Proclamation No. 1320/2024. Monitoring statutory 30-day registration cutoffs and capping unlawful rent hikes.',
                  style: TextStyle(fontSize: 12.5, color: Colors.white, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownTrackerSection(List<ComplianceAuditRecord> records) {
    final safe = records.where((r) => r.daysElapsed <= 20).length;
    final nearBreach = records.where((r) => r.daysElapsed >= 21 && r.daysElapsed <= 25).length;
    final critical = records.where((r) => r.daysElapsed >= 26 && r.daysElapsed <= 30).length;
    final breached = records.where((r) => r.daysElapsed > 30).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '30-Day Mandatory Registration Window Spectrum',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: PortalTheme.primaryGreenDark),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Proclamation 1320/2024 Article 5 mandates municipal seal within 30 days of lease execution',
                      style: TextStyle(fontSize: 12, color: PortalTheme.textMuted),
                    ),
                  ],
                ),
                Text(
                  'Statutory Limit: 30 Calendar Days',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: PortalTheme.goldDark),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 4 Segment Visual Progression
            Row(
              children: [
                Expanded(
                  flex: safe > 0 ? safe : 1,
                  child: _buildSpectrumSegment(
                    title: 'Safe Window',
                    range: 'Days 0 - 20',
                    count: '$safe Leases',
                    color: PortalTheme.statusCompliant,
                    bgColor: PortalTheme.statusCompliantBg,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: nearBreach > 0 ? nearBreach : 1,
                  child: _buildSpectrumSegment(
                    title: 'Warning Window',
                    range: 'Days 21 - 25',
                    count: '$nearBreach Leases',
                    color: PortalTheme.statusNearBreach,
                    bgColor: PortalTheme.statusNearBreachBg,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: critical > 0 ? critical : 1,
                  child: _buildSpectrumSegment(
                    title: 'Critical Cutoff',
                    range: 'Days 26 - 30',
                    count: '$critical Leases',
                    color: const Color(0xFFC2410C),
                    bgColor: const Color(0xFFFFEDD5),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: breached > 0 ? breached : 1,
                  child: _buildSpectrumSegment(
                    title: 'Statutory Breach',
                    range: '> 30 Days',
                    count: '$breached Violations',
                    color: PortalTheme.statusBreached,
                    bgColor: PortalTheme.statusBreachedBg,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpectrumSegment({
    required String title,
    required String range,
    required String count,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
              Icon(Icons.circle, size: 10, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            count,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color),
          ),
          const SizedBox(height: 2),
          Text(range, style: TextStyle(fontSize: 11, color: color.withOpacity(0.85), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildUrgencyQueueTab(List<ComplianceAuditRecord> records) {
    final urgencyRecords = records.where((r) => r.daysElapsed >= 21).toList();

    if (urgencyRecords.isEmpty) {
      return const Center(
        child: Text(
          'All active contracts in this jurisdiction are within the safe 20-day registration window.',
          style: TextStyle(color: PortalTheme.textSecondary, fontSize: 13),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: DataTable(
        columns: const [
          DataColumn(label: Text('CONTRACT #')),
          DataColumn(label: Text('LANDLORD')),
          DataColumn(label: Text('PROPERTY')),
          DataColumn(label: Text('DAYS ELAPSED')),
          DataColumn(label: Text('STATUTORY STATUS')),
          DataColumn(label: Text('LEGAL REMEDY ACTION')),
        ],
        rows: urgencyRecords.map((r) {
          final isBreach = r.daysElapsed > 30;

          return DataRow(
            cells: [
              DataCell(Text(r.contractNumber, style: const TextStyle(fontWeight: FontWeight.bold))),
              DataCell(Text(r.landlordName)),
              DataCell(Text(r.propertyAddress)),
              DataCell(
                Text(
                  '${r.daysElapsed} Days',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isBreach ? PortalTheme.statusBreached : PortalTheme.statusNearBreach,
                  ),
                ),
              ),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isBreach ? PortalTheme.statusBreachedBg : PortalTheme.statusNearBreachBg,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isBreach ? 'BREACHED (>30d)' : 'WARNING (${ProclamationRules.statutoryDeadlineDays - r.daysElapsed}d remaining)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isBreach ? PortalTheme.statusBreached : PortalTheme.statusNearBreach,
                    ),
                  ),
                ),
              ),
              DataCell(
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isBreach ? PortalTheme.statusBreached : PortalTheme.statusNearBreach,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  icon: const Icon(Icons.send, size: 14),
                  label: Text(isBreach ? 'Issue Fine Notice 1320-A' : 'Send Urgency SMS', style: const TextStyle(fontSize: 11.5)),
                  onPressed: () => _dispatchNotice(r),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRentCapViolationsTab(List<ComplianceAuditRecord> violations) {
    final currencyFormatter = NumberFormat.currency(symbol: 'ETB ', decimalDigits: 0);

    if (violations.isEmpty) {
      return const Center(
        child: Text(
          'No rent cap violations flagged in current jurisdiction. All contracts conform to legal ceilings.',
          style: TextStyle(color: PortalTheme.textSecondary, fontSize: 13),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: DataTable(
        columns: const [
          DataColumn(label: Text('CONTRACT #')),
          DataColumn(label: Text('LANDLORD')),
          DataColumn(label: Text('PREVIOUS RENT')),
          DataColumn(label: Text('NEW RENT')),
          DataColumn(label: Text('INCREASE %')),
          DataColumn(label: Text('PROCLAMATION CAP')),
          DataColumn(label: Text('MUNICIPAL ENFORCEMENT')),
        ],
        rows: violations.map((v) {
          return DataRow(
            cells: [
              DataCell(Text(v.contractNumber, style: const TextStyle(fontWeight: FontWeight.bold))),
              DataCell(Text(v.landlordName)),
              DataCell(Text(v.previousRentETB != null ? currencyFormatter.format(v.previousRentETB!) : 'N/A')),
              DataCell(Text(currencyFormatter.format(v.currentRentETB), style: const TextStyle(fontWeight: FontWeight.bold))),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: PortalTheme.statusBreachedBg,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '+${v.increasePercentage.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: PortalTheme.statusBreached,
                    ),
                  ),
                ),
              ),
              DataCell(
                Text(
                  'Max ${ProclamationRules.maxAllowableRentIncreasePercentage.toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: PortalTheme.textSecondary),
                ),
              ),
              DataCell(
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PortalTheme.statusBreached,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  icon: const Icon(Icons.gavel, size: 14),
                  label: const Text('Summon for Rent Cap Rollback', style: TextStyle(fontSize: 11.5)),
                  onPressed: () => _dispatchNotice(v),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLegalProvisionsTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildLegalArticleCard(
          articleNumber: 'Article 5',
          title: 'Mandatory Registration of Tenancy Contracts',
          content:
              '1. Every residential or commercial lease contract executed in the jurisdiction of Addis Ababa or designated federal urban centers shall be registered with the competent Woreda Municipal Office within 30 (thirty) calendar days from the date of agreement execution.\n'
              '2. Any unregistered contract shall have no legal standing before administrative tribunals, utility providers, or judicial courts until the statutory registration fee and clearance seal are applied.',
        ),
        const SizedBox(height: 12),
        _buildLegalArticleCard(
          articleNumber: 'Article 7',
          title: 'Rent Increment Restrictions and Ceilings',
          content:
              '1. Landlords shall not increase monthly rent beyond the statutory ceiling established by the Ministry of Urban and Infrastructure (maximum allowable annual increment capped at 10.0%).\n'
              '2. Existing baseline rents registered in municipal ledgers serve as the benchmark. Unilateral rent escalations without registrar approval constitute administrative offences punishable by statutory fines.',
        ),
        const SizedBox(height: 12),
        _buildLegalArticleCard(
          articleNumber: 'Article 9',
          title: 'Statutory Notice for Lease Termination & Tenant Security',
          content:
              '1. No landlord may terminate a registered tenancy agreement without providing at least 60 (sixty) calendar days prior written notice to the tenant and filing a copy with the Woreda Municipal Office.\n'
              '2. Arbitrary eviction or withholding essential utility connections (water, electricity) during tenancy disputes is strictly prohibited.',
        ),
        const SizedBox(height: 12),
        _buildLegalArticleCard(
          articleNumber: 'Article 12',
          title: 'Municipal Registrar Enforcement Powers & Seal Authority',
          content:
              '1. Authorized Woreda registration clerks hold custody of the Municipal Tenancy Cadastre and verify Title Deed Carta ownership before affixing the official Digital Seal.\n'
              '2. Non-compliant parties failing to register within the 30-day window are subject to progressive administrative penalties starting at 5,000 ETB up to suspension of lease revenue escrow disbursements.',
        ),
      ],
    );
  }

  Widget _buildLegalArticleCard({
    required String articleNumber,
    required String title,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PortalTheme.surfaceSecondary,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: PortalTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: PortalTheme.primaryGreen,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  articleNumber,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: PortalTheme.primaryGreenDark),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(fontSize: 12.5, color: PortalTheme.textPrimary, height: 1.4),
          ),
        ],
      ),
    );
  }
}
