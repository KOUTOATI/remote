// ...existing code...
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/config_service.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../logic/auth_cubit/auth_cubit.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/error_dialog.dart';
import '../../widgets/loading_spinner.dart';
import '../remote/remote_screen.dart';
import 'qr_scan_screen.dart';

/// Main authentication screen
class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _pinController;
  late TextEditingController _serverController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _pinController = TextEditingController();
    _serverController = TextEditingController();
    // Pré-remplir avec la baseUrl courante (sans schéma)
    final current = ConfigService.instance.baseUrl;
    var display = current;
    if (display.startsWith('http://')) display = display.replaceFirst('http://', '');
    if (display.startsWith('https://')) display = display.replaceFirst('https://', '');
    _serverController.text = display;
    _pinController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pinController.dispose();
    _serverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.authTitle),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            _pinController.clear();
            if (context.mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) =>
                      RemoteScreen(authResponse: state.response),
                ),
              );
            }
          } else if (state is AuthFailureState) {
            _pinController.clear();
            if (context.mounted) {
              showErrorDialog(
                context,
                title: 'Erreur d\'authentification',
                message: state.message,
                onRetry: () {
                  context.read<AuthCubit>().reset();
                  Navigator.of(context).pop();
                },
              );
            }
          }
        },
        child: Column(
          children: [
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              indicatorColor: AppColors.primary,
              tabs: const [
                Tab(
                  icon: Icon(Icons.qr_code),
                  text: 'Scan QR',
                ),
                Tab(
                  icon: Icon(Icons.password),
                  text: 'Code PIN',
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildQRCodeTab(),
                  _buildPINTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQRCodeTab() {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading) {
          return const LoadingSpinner(
            message: AppStrings.loading,
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.1),
              Icon(
                Icons.qr_code_2,
                size: 80,
                color: AppColors.primary.withOpacity(0.5),
              ),
              SizedBox(height: AppSizes.spaceL),
              Text(
                AppStrings.scanQrCode,
                style: const TextStyle(
                  fontSize: AppSizes.fontXL,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSizes.spaceM),
              const Text(
                'Utilisez votre caméra pour scanner le code QR fourni par le serveur.',
                style: TextStyle(
                  fontSize: AppSizes.fontM,
                  color: AppColors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSizes.spaceL),
              CustomButton(
                label: 'Lancer le scanner',
                onPressed: () async {
                  final qrCode = await Navigator.of(context).push<String>(
                    MaterialPageRoute(
                      builder: (context) => const QRScanScreen(),
                    ),
                  );

                  if (qrCode != null && qrCode.trim().isNotEmpty && context.mounted) {
                    context.read<AuthCubit>().verifyAuth(challengeId: qrCode.trim());
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPINTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.1),
          Icon(
            Icons.lock,
            size: 80,
            color: AppColors.primary.withOpacity(0.5),
          ),
          SizedBox(height: AppSizes.spaceL),
          Text(
            AppStrings.enterPin,
            style: const TextStyle(
              fontSize: AppSizes.fontXL,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSizes.spaceL),
          _buildPINInputForm(),
        ],
      ),
    );
  }

  Widget _buildPINInputForm() {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        final isPinComplete = _pinController.text.trim().length == 6;
        return Column(
          children: [
            // Server address input
            TextField(
              controller: _serverController,
              keyboardType: TextInputType.url,
              enabled: !isLoading,
              decoration: const InputDecoration(
                labelText: 'Adresse du serveur',
                hintText: 'ex: 192.168.1.10:8000 ou example.com:8000',
              ),
            ),
            SizedBox(height: AppSizes.spaceL),
            TextField(
              controller: _pinController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              obscureText: true,
              enabled: !isLoading,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: AppSizes.fontXXL,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
              decoration: InputDecoration(
                hintText: '000000',
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusL),
                  borderSide: const BorderSide(color: AppColors.greyLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusL),
                  borderSide: const BorderSide(color: AppColors.greyLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusL),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: AppSizes.paddingM),
              ),
            ),
            SizedBox(height: AppSizes.spaceL),
            CustomButton(
              label: AppStrings.verify,
              isLoading: isLoading,
              isEnabled: !isLoading && isPinComplete,
              onPressed: () async {
                final pin = _pinController.text.trim();
                if (pin.length == 6 && RegExp(r'^\d{6}$').hasMatch(pin)) {
                  // Sauvegarde de l'adresse du serveur avant l'appel
                  final serverInput = _serverController.text.trim();
                  if (serverInput.isNotEmpty) {
                    await ConfigService.instance.setBaseUrl(serverInput);
                  }

                  context.read<AuthCubit>().verifyAuth(pin: pin);
                } else {
                  showErrorDialog(
                    context,
                    message: 'Le PIN doit contenir exactement 6 chiffres',
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }
}
// ...existing code...