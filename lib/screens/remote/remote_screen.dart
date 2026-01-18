import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/auth_models.dart';
import '../../data/models/command_models.dart';
import '../../logic/remote_cubit/remote_cubit.dart';
import '../../widgets/command_button.dart';
import '../../widgets/error_dialog.dart';
import '../../widgets/loading_spinner.dart';
import '../../widgets/websocket_indicator.dart';
import '../auth/auth_screen.dart';

/// Remote control screen
class RemoteScreen extends StatefulWidget {
  final VerifyAuthResponse authResponse;

  const RemoteScreen({
    Key? key,
    required this.authResponse,
  }) : super(key: key);

  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  late RemoteCubit _remoteCubit;

  @override
  void initState() {
    super.initState();
    _remoteCubit = context.read<RemoteCubit>();
    _remoteCubit.initialize(widget.authResponse.deviceToken);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.remoteTitle),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          BlocBuilder<RemoteCubit, RemoteState>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                child: WebSocketIndicator(
                  isConnected: state is RemoteConnected ||
                      state is RemoteSendingCommand ||
                      state is RemoteCommandSuccess,
                ),
              );
            },
          ),
        ],
      ),
      body: BlocListener<RemoteCubit, RemoteState>(
        listener: (context, state) {
          if (state is RemoteError) {
            showErrorDialog(
              context,
              title: 'Erreur de contrôle',
              message: state.message,
              onRetry: () {
                _remoteCubit.initialize(widget.authResponse.deviceToken);
              },
            );
          } else if (state is RemoteCommandFailure) {
            showErrorDialog(
              context,
              title: 'Erreur de commande',
              message: state.message,
            );
          }
        },
        child: BlocBuilder<RemoteCubit, RemoteState>(
          builder: (context, state) {
            if (state is RemoteInitial || state is RemoteConnecting) {
              return const LoadingSpinner(
                message: 'Connexion au serveur...',
              );
            }

            if (state is RemoteDisconnected) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_off,
                      size: 80,
                      color: AppColors.error.withOpacity(0.5),
                    ),
                    SizedBox(height: AppSizes.spaceL),
                    const Text(
                      'Non connecté',
                      style: TextStyle(
                        fontSize: AppSizes.fontXL,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: AppSizes.spaceM),
                    ElevatedButton.icon(
                      onPressed: () {
                        _remoteCubit.initialize(
                          widget.authResponse.deviceToken,
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reconnecter'),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Navigation section
                  _buildSectionTitle('Navigation'),
                  SizedBox(height: AppSizes.spaceM),
                  _buildNavigationControls(context),
                  SizedBox(height: AppSizes.spaceL),

                  // Media section
                  _buildSectionTitle('Média'),
                  SizedBox(height: AppSizes.spaceM),
                  _buildMediaControls(context),
                  SizedBox(height: AppSizes.spaceL),

                  // Keyboard section
                  _buildSectionTitle('Clavier'),
                  SizedBox(height: AppSizes.spaceM),
                  _buildKeyboardControls(context),
                  SizedBox(height: AppSizes.spaceL),

                  // Presentation section
                  _buildSectionTitle('Présentation'),
                  SizedBox(height: AppSizes.spaceM),
                  _buildPresentationControls(context),
                  SizedBox(height: AppSizes.spaceL),

                  // Disconnect button
                  ElevatedButton.icon(
                    onPressed: () {
                      _remoteCubit.disconnect();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const AuthScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                    ),
                    icon: const Icon(Icons.logout),
                    label: const Text('Déconnexion'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: AppSizes.fontL,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildNavigationControls(BuildContext context) {
    return Column(
      children: [
        Center(
          child: CommandButton(
            command: AvailableCommand.up,
            onPressed: () =>
                context.read<RemoteCubit>().sendCommand(AvailableCommand.up),
            customLabel: 'Haut',
          ),
        ),
        SizedBox(height: AppSizes.spaceM),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CommandButton(
              command: AvailableCommand.left,
              onPressed: () => context
                  .read<RemoteCubit>()
                  .sendCommand(AvailableCommand.left),
              customLabel: 'Gauche',
            ),
            SizedBox(width: AppSizes.spaceL),
            CommandButton(
              command: AvailableCommand.enter,
              onPressed: () => context
                  .read<RemoteCubit>()
                  .sendCommand(AvailableCommand.enter),
              customLabel: 'OK',
            ),
            SizedBox(width: AppSizes.spaceL),
            CommandButton(
              command: AvailableCommand.right,
              onPressed: () => context
                  .read<RemoteCubit>()
                  .sendCommand(AvailableCommand.right),
              customLabel: 'Droite',
            ),
          ],
        ),
        SizedBox(height: AppSizes.spaceM),
        Center(
          child: CommandButton(
            command: AvailableCommand.down,
            onPressed: () =>
                context.read<RemoteCubit>().sendCommand(AvailableCommand.down),
            customLabel: 'Bas',
          ),
        ),
      ],
    );
  }

  Widget _buildMediaControls(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        CommandButton(
          command: AvailableCommand.volumeDown,
          onPressed: () => context
              .read<RemoteCubit>()
              .sendCommand(AvailableCommand.volumeDown),
          customLabel: 'Vol -',
        ),
        CommandButton(
          command: AvailableCommand.mute,
          onPressed: () =>
              context.read<RemoteCubit>().sendCommand(AvailableCommand.mute),
          customLabel: 'Mute',
        ),
        CommandButton(
          command: AvailableCommand.volumeUp,
          onPressed: () => context
              .read<RemoteCubit>()
              .sendCommand(AvailableCommand.volumeUp),
          customLabel: 'Vol +',
        ),
      ],
    );
  }

  Widget _buildKeyboardControls(BuildContext context) {
    return Wrap(
      spacing: AppSizes.spaceM,
      runSpacing: AppSizes.spaceM,
      alignment: WrapAlignment.center,
      children: [
        CommandButton(
          command: AvailableCommand.copy,
          onPressed: () =>
              context.read<RemoteCubit>().sendCommand(AvailableCommand.copy),
          customLabel: 'Copier',
        ),
        CommandButton(
          command: AvailableCommand.paste,
          onPressed: () =>
              context.read<RemoteCubit>().sendCommand(AvailableCommand.paste),
          customLabel: 'Coller',
        ),
        CommandButton(
          command: AvailableCommand.selectAll,
          onPressed: () => context
              .read<RemoteCubit>()
              .sendCommand(AvailableCommand.selectAll),
          customLabel: 'Sélect.',
        ),
        CommandButton(
          command: AvailableCommand.altTab,
          onPressed: () =>
              context.read<RemoteCubit>().sendCommand(AvailableCommand.altTab),
          customLabel: 'Alt+Tab',
        ),
      ],
    );
  }

  Widget _buildPresentationControls(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        CommandButton(
          command: AvailableCommand.startPresentation,
          onPressed: () => context
              .read<RemoteCubit>()
              .sendCommand(AvailableCommand.startPresentation),
          customLabel: 'Démarrer',
        ),
        CommandButton(
          command: AvailableCommand.endPresentation,
          onPressed: () => context
              .read<RemoteCubit>()
              .sendCommand(AvailableCommand.endPresentation),
          customLabel: 'Arrêter',
        ),
      ],
    );
  }
}
