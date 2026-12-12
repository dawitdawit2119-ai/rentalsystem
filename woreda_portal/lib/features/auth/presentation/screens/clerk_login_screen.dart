import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/jurisdiction_constants.dart';
import '../../../../core/theme/portal_theme.dart';
import '../../../../core/routes/portal_router.dart';
import '../../bloc/clerk_auth_bloc.dart';

class ClerkLoginScreen extends StatefulWidget {
  const ClerkLoginScreen({super.key});

  @override
  State<ClerkLoginScreen> createState() => _ClerkLoginScreenState();
}

class _ClerkLoginScreenState extends State<ClerkLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _badgeController = TextEditingController(text: 'WRD-BOL-2024-001');
  final _passwordController = TextEditingController(text: 'ClerkPass2024!');

  String _selectedSubCity = 'Bole';
  late String _selectedWoreda;
  bool _obscurePassword = true;
  bool _affirmLegalDuty = true;

  @override
  void initState() {
    super.initState();
    _selectedWoreda = JurisdictionConstants.getWoredasForSubCity(_selectedSubCity).first;
  }

  @override
  void dispose() {
    _badgeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onSubCityChanged(String? newSubCity) {
    if (newSubCity != null && newSubCity != _selectedSubCity) {
      setState(() {
        _selectedSubCity = newSubCity;
        final woredas = JurisdictionConstants.getWoredasForSubCity(newSubCity);
        _selectedWoreda = woredas.first;
      });
    }
  }

  void _submitLogin() {
    if (_formKey.currentState?.validate() ?? false) {
      if (!_affirmLegalDuty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You must affirm your official legal duty under Proclamation No. 1320/2024'),
            backgroundColor: PortalTheme.statusBreached,
          ),
        );
        return;
      }

      context.read<ClerkAuthBloc>().add(
        ClerkLoginRequested(
          badgeId: _badgeController.text.trim(),
          password: _passwordController.text.trim(),
          subCity: _selectedSubCity,
          woreda: _selectedWoreda,
        ),
      );
    }
  }

  void _applyQuickPreset(String badge, String subCity, String woreda) {
    setState(() {
      _badgeController.text = badge;
      _selectedSubCity = subCity;
      _selectedWoreda = woreda;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 800;

    return Scaffold(
      backgroundColor: PortalTheme.primaryGreenDark,
      body: BlocConsumer<ClerkAuthBloc, ClerkAuthState>(
        listener: (context, state) {
          if (state is ClerkAuthenticated) {
            Navigator.pushReplacementNamed(context, PortalRoutes.dashboard);
          } else if (state is ClerkAuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: PortalTheme.statusBreached,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is ClerkAuthLoading;

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 24,
                        offset: Offset(0, 12),
                      ),
                    ],
                    border: Border.all(color: PortalTheme.nationalGold, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildEmblemHeader(),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(36, 28, 36, 36),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Woreda Clerk Authentication',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: PortalTheme.primaryGreenDark,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Access is restricted to authorized municipal registration clerks with active Sub-City jurisdiction credentials.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: PortalTheme.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // Badge ID
                                const Text(
                                  'OFFICIAL BADGE ID',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: PortalTheme.textPrimary,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _badgeController,
                                  decoration: const InputDecoration(
                                    hintText: 'e.g. WRD-BOL-2024-001',
                                    prefixIcon: Icon(Icons.badge_outlined, color: PortalTheme.primaryGreen),
                                  ),
                                  validator: (v) => (v == null || v.trim().isEmpty)
                                      ? 'Badge ID is mandatory'
                                      : null,
                                ),
                                const SizedBox(height: 18),

                                // Sub-City & Woreda Selectors
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'SUB-CITY JURISDICTION',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: PortalTheme.textPrimary,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          DropdownButtonFormField<String>(
                                            value: _selectedSubCity,
                                            decoration: const InputDecoration(
                                              prefixIcon: Icon(Icons.location_city, color: PortalTheme.primaryGreen),
                                            ),
                                            items: JurisdictionConstants.subCities.map((city) {
                                              return DropdownMenuItem(
                                                value: city,
                                                child: Text(city, style: const TextStyle(fontSize: 13.5)),
                                              );
                                            }).toList(),
                                            onChanged: _onSubCityChanged,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'ASSIGNED WOREDA',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: PortalTheme.textPrimary,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          DropdownButtonFormField<String>(
                                            value: _selectedWoreda,
                                            decoration: const InputDecoration(
                                              prefixIcon: Icon(Icons.domain, color: PortalTheme.primaryGreen),
                                            ),
                                            items: JurisdictionConstants.getWoredasForSubCity(_selectedSubCity)
                                                .map((woreda) {
                                              return DropdownMenuItem(
                                                value: woreda,
                                                child: Text(woreda, style: const TextStyle(fontSize: 13.5)),
                                              );
                                            }).toList(),
                                            onChanged: (newWoreda) {
                                              if (newWoreda != null) {
                                                setState(() => _selectedWoreda = newWoreda);
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),

                                // Password / PIN
                                const Text(
                                  'REGISTRAR ACCESS KEY / PIN',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: PortalTheme.textPrimary,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  decoration: InputDecoration(
                                    hintText: 'Enter municipal security key',
                                    prefixIcon: const Icon(Icons.lock_outline, color: PortalTheme.primaryGreen),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                        color: PortalTheme.textMuted,
                                      ),
                                      onPressed: () {
                                        setState(() => _obscurePassword = !_obscurePassword);
                                      },
                                    ),
                                  ),
                                  validator: (v) => (v == null || v.trim().isEmpty)
                                      ? 'Security key is required'
                                      : null,
                                ),
                                const SizedBox(height: 16),

                                // Statutory affirmation
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: PortalTheme.primaryGreenSurface,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: PortalTheme.primaryGreen.withOpacity(0.3)),
                                  ),
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: _affirmLegalDuty,
                                        activeColor: PortalTheme.primaryGreen,
                                        onChanged: (v) => setState(() => _affirmLegalDuty = v ?? false),
                                      ),
                                      const Expanded(
                                        child: Text(
                                          'I certify that I am an authorized registrar acting under Proclamation No. 1320/2024 with legal custody of Woreda Title Carta verification.',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: PortalTheme.primaryGreenDark,
                                            height: 1.3,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 22),

                                // Submit Button
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: ElevatedButton(
                                    onPressed: isLoading ? null : _submitLogin,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: PortalTheme.primaryGreen,
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                    ),
                                    child: isLoading
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2.5,
                                            ),
                                          )
                                        : const Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.login, size: 20),
                                              SizedBox(width: 8),
                                              Text(
                                                'Authenticate & Enter Woreda Portal',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Demo quick presets
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: PortalTheme.surfaceSecondary,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: PortalTheme.borderLight),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(Icons.bolt, color: PortalTheme.nationalGold, size: 16),
                                          SizedBox(width: 6),
                                          Text(
                                            'Quick Demo Registrar Profiles:',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: PortalTheme.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: [
                                          ActionChip(
                                            label: const Text('Bole • Woreda 03 (Senior Registrar)', style: TextStyle(fontSize: 11)),
                                            backgroundColor: Colors.white,
                                            side: const BorderSide(color: PortalTheme.borderLight),
                                            onPressed: () => _applyQuickPreset('WRD-BOL-2024-001', 'Bole', 'Woreda 03'),
                                          ),
                                          ActionChip(
                                            label: const Text('Kirkos • Woreda 02 (Compliance)', style: TextStyle(fontSize: 11)),
                                            backgroundColor: Colors.white,
                                            side: const BorderSide(color: PortalTheme.borderLight),
                                            onPressed: () => _applyQuickPreset('WRD-KIR-2024-042', 'Kirkos', 'Woreda 02'),
                                          ),
                                          ActionChip(
                                            label: const Text('Yeka • Woreda 05 (Registrar)', style: TextStyle(fontSize: 11)),
                                            backgroundColor: Colors.white,
                                            side: const BorderSide(color: PortalTheme.borderLight),
                                            onPressed: () => _applyQuickPreset('WRD-YEK-2024-019', 'Yeka', 'Woreda 05'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmblemHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: const BoxDecoration(
        color: PortalTheme.primaryGreen,
        border: Border(
          bottom: BorderSide(color: PortalTheme.nationalGold, width: 3),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: PortalTheme.primaryGreenDark,
                  shape: BoxShape.circle,
                  border: Border.all(color: PortalTheme.nationalGold, width: 1.5),
                ),
                child: const Icon(
                  Icons.account_balance,
                  color: PortalTheme.nationalGold,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FEDERAL DEMOCRATIC REPUBLIC OF ETHIOPIA',
                    style: TextStyle(
                      color: PortalTheme.goldLight,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'MINISTRY OF URBAN & INFRASTRUCTURE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: PortalTheme.primaryGreenDark,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PortalTheme.nationalGold.withOpacity(0.5)),
            ),
            child: const Text(
              'RENT CONTROL PROCLAMATION NO. 1320/2024 PORTAL',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
