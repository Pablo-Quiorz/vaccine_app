import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_vaccine_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:my_vaccine_app/features/auth/presentation/providers/user_image_provider.dart';
import 'package:my_vaccine_app/features/shared/widgets/custom_filled_button.dart';

class SideMenu extends ConsumerStatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const SideMenu({super.key, required this.scaffoldKey});

  @override
  SideMenuState createState() => SideMenuState();
}

class SideMenuState extends ConsumerState<SideMenu> {
  int _getSelectedIndex(String location) {
    if (location.startsWith('/dependents')) return 1;
    if (location.startsWith('/family-groups')) return 2;
    if (location.startsWith('/vaccine-records')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final hasNotch = MediaQuery.of(context).viewPadding.top > 35;
    final textStyles = Theme.of(context).textTheme;
    final authState = ref.watch(authProvider);
    final userImage = ref.watch(userImageProvider);
    final currentLocation = GoRouterState.of(context).matchedLocation;
    final selectedIndex = _getSelectedIndex(currentLocation);

    final ImageProvider? profileImage = userImage != null
        ? FileImage(userImage)
        : authState.userPhotoProfile?.image;

    return NavigationDrawer(
      elevation: 1,
      selectedIndex: selectedIndex,
      onDestinationSelected: (value) {
        widget.scaffoldKey.currentState?.closeDrawer();

        switch (value) {
          case 0:
            context.go('/home');
            break;
          case 1:
            context.go('/dependents');
            break;
          case 2:
            context.go('/family-groups');
            break;
          case 3:
            context.go('/vaccine-records');
            break;
        }
      },
      children: [
        const SizedBox(height: 16),
        Center(
          child: Stack(
            children: [
              CircleAvatar(
                radius: 85,
                backgroundImage: profileImage ??
                    const AssetImage('assets/images/no-image.jpg'),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () async {
                      final picked = await _showImageSourceActionSheet(context);
                      if (!picked) return;

                      try {
                        await ref
                            .read(userImageProvider.notifier)
                            .uploadImage(authState.token ?? '');
                        final localFile = ref.read(userImageProvider);
                        if (localFile != null) {
                          ref
                              .read(authProvider.notifier)
                              .updateLocalProfilePhoto(Image.file(localFile));
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Foto de perfil actualizada correctamente',
                              ),
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'No se pudo subir la imagen de perfil',
                              ),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, hasNotch ? 12 : 20, 16, 0),
          child: Text('¡Hola!', style: textStyles.titleMedium),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
          child: Text(
            '${authState.user?.firstName ?? ''} ${authState.user?.lastName ?? ''}'
                .trim(),
            style: textStyles.titleSmall,
          ),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.home_outlined),
          label: Text('Home'),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.child_care_outlined),
          label: Text('Dependents'),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.family_restroom),
          label: Text('Family Group'),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.vaccines_outlined),
          label: Text('Vaccination Records'),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(28, 16, 28, 10),
          child: Divider(),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(28, 10, 16, 10),
          child: Text('Otras opciones'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: CustomFilledButton(
            onPressed: () {
              ref.read(userImageProvider.notifier).clearImage();
              ref.read(authProvider.notifier).logout(null);
            },
            text: 'Cerrar sesión',
          ),
        ),
      ],
    );
  }

  Future<bool> _showImageSourceActionSheet(BuildContext context) async {
    final result = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Cámara'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galería'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      return await ref.read(userImageProvider.notifier).pickImage(result);
    }
    return false;
  }
}
