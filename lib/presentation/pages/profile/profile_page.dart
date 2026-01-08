import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_ordering_app/presentation/providers/auth_provider.dart';
import 'package:food_ordering_app/presentation/providers/cart_provider.dart';
import 'package:food_ordering_app/presentation/providers/notification_provider.dart';
import 'package:food_ordering_app/presentation/providers/profile_photo_provider.dart';
import 'package:food_ordering_app/presentation/providers/settings_provider.dart';
import 'package:food_ordering_app/presentation/providers/user_profile_provider.dart';
import 'package:food_ordering_app/presentation/theme/app_colors.dart';
import 'package:food_ordering_app/presentation/theme/app_typography.dart';
import 'package:food_ordering_app/presentation/widgets/bottom_nav_bar.dart';
import 'package:food_ordering_app/presentation/widgets/settings_section.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:food_ordering_app/utils/local_file_image.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final ProviderSubscription<UserProfileState> _profileSub;

  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();

    final authState = ref.read(authProvider);
    final userId = authState.user?.id ?? '1';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userProfileProvider.notifier).loadUserProfile(userId);
      _loadPackageInfo();
    });

    _profileSub = ref.listenManual<UserProfileState>(
      userProfileProvider,
      (previous, next) {
        final user = next.user;
        if (user == null) return;
        _nameController.text = user.name ?? '';
        _emailController.text = user.email;
      },
    );
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _packageInfo = info);
  }

  @override
  void dispose() {
    _profileSub.close();
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _reloadProfile() async {
    final authState = ref.read(authProvider);
    final userId = authState.user?.id ?? '1';
    await ref.read(userProfileProvider.notifier).loadUserProfile(userId);
  }

  Future<void> _saveProfile() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final current = ref.read(userProfileProvider).user;
    if (current == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile not loaded yet.')),
      );
      return;
    }

    final updated = current.copyWith(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
    );

    await ref.read(userProfileProvider.notifier).updateUserProfile(updated);
    if (!mounted) return;

    final err = ref.read(userProfileProvider).error;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err == null ? 'Profile updated.' : 'Update failed. Try again.',
        ),
      ),
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (file == null) return;
    await ref.read(profilePhotoProvider.notifier).setPath(file.path);
  }

  Future<void> _showPhotoOptions() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Profile photo', style: AppTypography.titleMedium),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined,
                      color: AppColors.primary),
                  title: const Text('Take a photo'),
                  onTap: () {
                    Navigator.of(context).pop();
                    _pickPhoto(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined,
                      color: AppColors.primary),
                  title: const Text('Choose from gallery'),
                  onTap: () {
                    Navigator.of(context).pop();
                    _pickPhoto(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading:
                      const Icon(Icons.delete_outline, color: AppColors.error),
                  title: Text(
                    'Remove photo',
                    style: AppTypography.titleMedium
                        .copyWith(color: AppColors.error),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    ref.read(profilePhotoProvider.notifier).clear();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showLanguagePicker(String current) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Language', style: AppTypography.titleMedium),
                const SizedBox(height: 8),
                _langTile('English', 'en', current),
                _langTile('Sinhala', 'si', current),
                _langTile('Tamil', 'ta', current),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null) return;
    await ref.read(settingsProvider.notifier).setLocaleCode(selected);
  }

  Widget _langTile(String label, String code, String current) {
    final selected = code == current;
    return ListTile(
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: selected ? AppColors.primary : AppColors.textSecondary,
      ),
      title: Text(label),
      onTap: () => Navigator.of(context).pop(code),
    );
  }

  Future<void> _showChangePasswordDialog() async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final changed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Change password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: currentController,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Current password'),
                  validator: (v) {
                    if ((v ?? '').isEmpty) return 'Enter current password';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: newController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'New password'),
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.length < 8) {
                      return 'Use at least 8 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmController,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Confirm password'),
                  validator: (v) {
                    if ((v ?? '') != newController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final ok = formKey.currentState?.validate() ?? false;
                if (!ok) return;
                final result =
                    await ref.read(authProvider.notifier).changePassword(
                          currentPassword: currentController.text,
                          newPassword: newController.text,
                        );
                if (!context.mounted) return;
                if (result) {
                  Navigator.of(context).pop(true);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Current password is wrong.')),
                  );
                }
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );

    currentController.dispose();
    newController.dispose();
    confirmController.dispose();

    if (!mounted) return;
    if (changed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated.')),
      );
    }
  }

  Future<void> _confirmLogout() async {
    await ref.read(authProvider.notifier).logout();
    if (!mounted) return;
    GoRouter.of(context).go('/login');
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete account?'),
          content: const Text(
            'This will remove your local profile data and settings from this device. This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;

    final prefs = await SharedPreferences.getInstance();
    final authState = ref.read(authProvider);
    final email = authState.user?.email ?? 'test@example.com';
    final userId = authState.user?.id ?? '1';

    await prefs.remove('user_profile_$userId');
    await prefs.remove('profile_photo_path');
    await prefs.remove('settings_theme_mode');
    await prefs.remove('settings_locale_code');
    await prefs.remove('settings_notifications_enabled');
    await prefs.remove('notifications_v1');
    await prefs.remove('auth_password_$email');

    ref.read(cartProvider.notifier).clearCart();
    await ref.read(notificationProvider.notifier).clearAll();
    await ref.read(profilePhotoProvider.notifier).clear();
    await ref.read(authProvider.notifier).logout();

    if (!mounted) return;
    GoRouter.of(context).go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final settings = ref.watch(settingsProvider);
    final photoAsync = ref.watch(profilePhotoProvider);

    final user = profile.user;
    final locale = settings.valueOrNull?.localeCode ?? 'en';
    final notificationsEnabled =
        settings.valueOrNull?.notificationsEnabled ?? true;
    final themeMode = settings.valueOrNull?.themeMode ?? ThemeMode.light;
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: _reloadProfile,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: profile.isLoading && user == null
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _reloadProfile,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  children: [
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: _showPhotoOptions,
                              borderRadius: BorderRadius.circular(40),
                              child: _ProfilePhoto(
                                photoPath: photoAsync.valueOrNull,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?.name ?? 'User',
                                    style: AppTypography.titleLarge,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    user?.email ?? '',
                                    style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.textSecondary),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tap photo to update',
                                    style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SettingsSection(
                      title: 'Account',
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextFormField(
                                  controller: _nameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Name',
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                  validator: (value) {
                                    if ((value ?? '').trim().isEmpty) {
                                      return 'Please enter your name';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: Icon(Icons.email_outlined),
                                  ),
                                  validator: (value) {
                                    final v = (value ?? '').trim();
                                    if (v.isEmpty) {
                                      return 'Please enter your email';
                                    }
                                    if (!RegExp(
                                      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                                    ).hasMatch(v)) {
                                      return 'Please enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed:
                                        profile.isLoading ? null : _saveProfile,
                                    child: profile.isLoading
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.white,
                                            ),
                                          )
                                        : const Text('Save changes'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.lock_outline,
                              color: AppColors.primary),
                          title: const Text('Change password',
                              style: AppTypography.titleMedium),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: _showChangePasswordDialog,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SettingsSection(
                      title: 'Preferences',
                      children: [
                        SwitchListTile(
                          secondary: const Icon(Icons.dark_mode_outlined,
                              color: AppColors.primary),
                          title: const Text('Dark theme',
                              style: AppTypography.titleMedium),
                          value: isDark,
                          onChanged: (value) {
                            ref.read(settingsProvider.notifier).setThemeMode(
                                value ? ThemeMode.dark : ThemeMode.light);
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.language_outlined,
                              color: AppColors.primary),
                          title: const Text('Language',
                              style: AppTypography.titleMedium),
                          subtitle: Text(locale.toUpperCase()),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () => _showLanguagePicker(locale),
                        ),
                        SwitchListTile(
                          secondary: const Icon(
                              Icons.notifications_active_outlined,
                              color: AppColors.primary),
                          title: const Text('Notifications',
                              style: AppTypography.titleMedium),
                          value: notificationsEnabled,
                          onChanged: (value) {
                            ref
                                .read(settingsProvider.notifier)
                                .setNotificationsEnabled(value);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SettingsSection(
                      title: 'About',
                      children: [
                        ListTile(
                          leading: const Icon(Icons.info_outline,
                              color: AppColors.primary),
                          title: const Text('App version',
                              style: AppTypography.titleMedium),
                          subtitle: Text(
                            _packageInfo == null
                                ? 'Loadingâ€¦'
                                : '${_packageInfo!.version} (${_packageInfo!.buildNumber})',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SettingsSection(
                      title: 'Orders',
                      children: [
                        ListTile(
                          leading: const Icon(Icons.receipt_long,
                              color: AppColors.primary),
                          title: const Text(
                            'Order history',
                            style: AppTypography.titleMedium,
                          ),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            GoRouter.of(context).go('/order-history');
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SettingsSection(
                      title: 'Security',
                      children: [
                        ListTile(
                          leading:
                              const Icon(Icons.logout, color: AppColors.error),
                          title: Text(
                            'Logout',
                            style: AppTypography.titleMedium
                                .copyWith(color: AppColors.error),
                          ),
                          onTap: _confirmLogout,
                        ),
                        ListTile(
                          leading: const Icon(Icons.delete_forever_outlined,
                              color: AppColors.error),
                          title: Text(
                            'Delete account',
                            style: AppTypography.titleMedium
                                .copyWith(color: AppColors.error),
                          ),
                          subtitle: Text(
                            'Removes local data on this device',
                            style: AppTypography.bodySmall
                                .copyWith(color: AppColors.textSecondary),
                          ),
                          onTap: _confirmDeleteAccount,
                        ),
                      ],
                    ),
                    if (profile.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          'Some actions failed. Pull to refresh.',
                          style: AppTypography.bodySmall
                              .copyWith(color: AppColors.error),
                        ),
                      ),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 3),
    );
  }
}

class _ProfilePhoto extends StatelessWidget {
  final String? photoPath;

  const _ProfilePhoto({required this.photoPath});

  @override
  Widget build(BuildContext context) {
    const radius = 34.0;

    final fallback = Container(
      width: radius * 2,
      height: radius * 2,
      color: AppColors.lightGrey,
      alignment: Alignment.center,
      child: const Icon(
        Icons.person,
        color: AppColors.textSecondary,
        size: 34,
      ),
    );

    final path = photoPath;
    if (path == null || path.isEmpty) {
      return ClipOval(child: fallback);
    }

    return ClipOval(
      child: localFileImage(
        path: path,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        fallback: fallback,
      ),
    );
  }
}
