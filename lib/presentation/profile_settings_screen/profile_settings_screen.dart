import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/logout_button_widget.dart';
import './widgets/profile_header_widget.dart';
import './widgets/settings_item_widget.dart';
import './widgets/settings_section_widget.dart';
import './widgets/toggle_settings_item_widget.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final ImagePicker _imagePicker = ImagePicker();

  // User Profile Data
  final String _userName = "Sarah Johnson";
  final String _userEmail = "sarah.johnson@email.com";
  String _avatarUrl =
      "https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1";
  final int _learningStreak = 15;

  // Settings State
  bool _studyReminders = true;
  bool _responseAlerts = true;
  bool _weeklyProgress = false;
  bool _dataSharing = false;
  bool _parentalControls = false;
  String _selectedTheme = "System";
  String _selectedFontSize = "Medium";
  String _selectedLanguage = "English";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Profile & Settings',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 6.w,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 2.h),

              // Profile Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: ProfileHeaderWidget(
                  userName: _userName,
                  userEmail: _userEmail,
                  avatarUrl: _avatarUrl,
                  learningStreak: _learningStreak,
                  onAvatarTap: _showAvatarOptions,
                ),
              ),

              SizedBox(height: 3.h),

              // Account Settings Section
              SettingsSectionWidget(
                title: "Account Settings",
                children: [
                  SettingsItemWidget(
                    iconName: 'lock',
                    title: 'Change Password',
                    subtitle: 'Update your account password',
                    onTap: _showChangePasswordDialog,
                  ),
                  SettingsItemWidget(
                    iconName: 'verified',
                    title: 'Email Verification',
                    subtitle: 'Verified',
                    trailing: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 2.w, vertical: 0.5.h),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.tertiary
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Verified',
                        style:
                            AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.tertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    showArrow: false,
                  ),
                  SettingsItemWidget(
                    iconName: 'link',
                    title: 'Connected Accounts',
                    subtitle: 'Manage social login connections',
                    onTap: _showConnectedAccounts,
                  ),
                ],
              ),

              SizedBox(height: 2.h),

              // Learning Preferences Section
              SettingsSectionWidget(
                title: "Learning Preferences",
                children: [
                  ToggleSettingsItemWidget(
                    iconName: 'notifications',
                    title: 'Study Reminders',
                    subtitle: 'Daily learning notifications',
                    value: _studyReminders,
                    onChanged: (value) =>
                        setState(() => _studyReminders = value),
                  ),
                  ToggleSettingsItemWidget(
                    iconName: 'chat',
                    title: 'Response Alerts',
                    subtitle: 'Notifications for AI responses',
                    value: _responseAlerts,
                    onChanged: (value) =>
                        setState(() => _responseAlerts = value),
                  ),
                  ToggleSettingsItemWidget(
                    iconName: 'analytics',
                    title: 'Weekly Progress',
                    subtitle: 'Weekly learning summary emails',
                    value: _weeklyProgress,
                    onChanged: (value) =>
                        setState(() => _weeklyProgress = value),
                  ),
                ],
              ),

              SizedBox(height: 2.h),

              // App Settings Section
              SettingsSectionWidget(
                title: "App Settings",
                children: [
                  SettingsItemWidget(
                    iconName: 'palette',
                    title: 'Theme',
                    subtitle: _selectedTheme,
                    onTap: _showThemeSelector,
                  ),
                  SettingsItemWidget(
                    iconName: 'text_fields',
                    title: 'Font Size',
                    subtitle: _selectedFontSize,
                    onTap: _showFontSizeSelector,
                  ),
                  SettingsItemWidget(
                    iconName: 'language',
                    title: 'Language',
                    subtitle: _selectedLanguage,
                    onTap: _showLanguageSelector,
                  ),
                ],
              ),

              SizedBox(height: 2.h),

              // Data Management Section
              SettingsSectionWidget(
                title: "Data Management",
                children: [
                  SettingsItemWidget(
                    iconName: 'download',
                    title: 'Export Chat History',
                    subtitle: 'Download your conversations',
                    onTap: _exportChatHistory,
                  ),
                  SettingsItemWidget(
                    iconName: 'cleaning_services',
                    title: 'Clear Cache',
                    subtitle: 'Free up storage space',
                    onTap: _showClearCacheDialog,
                  ),
                  SettingsItemWidget(
                    iconName: 'delete_forever',
                    title: 'Delete Account',
                    subtitle: 'Permanently delete your account',
                    iconColor: AppTheme.lightTheme.colorScheme.error,
                    onTap: _showDeleteAccountDialog,
                  ),
                ],
              ),

              SizedBox(height: 2.h),

              // Privacy Settings Section
              SettingsSectionWidget(
                title: "Privacy & Security",
                children: [
                  ToggleSettingsItemWidget(
                    iconName: 'share',
                    title: 'Data Sharing',
                    subtitle: 'Share usage data for improvements',
                    value: _dataSharing,
                    onChanged: (value) => setState(() => _dataSharing = value),
                  ),
                  ToggleSettingsItemWidget(
                    iconName: 'family_restroom',
                    title: 'Parental Controls',
                    subtitle: 'Enable content filtering',
                    value: _parentalControls,
                    onChanged: (value) =>
                        setState(() => _parentalControls = value),
                  ),
                  SettingsItemWidget(
                    iconName: 'privacy_tip',
                    title: 'Privacy Policy',
                    subtitle: 'View our privacy policy',
                    onTap: _showPrivacyPolicy,
                  ),
                ],
              ),

              SizedBox(height: 4.h),

              // Logout Button
              LogoutButtonWidget(
                onLogout: _handleLogout,
              ),

              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }

  void _showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Change Profile Picture',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAvatarOption(
                  icon: 'camera_alt',
                  label: 'Camera',
                  onTap: () => _pickImage(ImageSource.camera),
                ),
                _buildAvatarOption(
                  icon: 'photo_library',
                  label: 'Gallery',
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
                _buildAvatarOption(
                  icon: 'delete',
                  label: 'Remove',
                  onTap: _removeAvatar,
                  isDestructive: true,
                ),
              ],
            ),
            SizedBox(height: 3.h),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarOption({
    required String icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Column(
        children: [
          Container(
            width: 15.w,
            height: 15.w,
            decoration: BoxDecoration(
              color: isDestructive
                  ? AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.1)
                  : AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: icon,
                color: isDestructive
                    ? AppTheme.lightTheme.colorScheme.error
                    : AppTheme.lightTheme.primaryColor,
                size: 6.w,
              ),
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
              color: isDestructive
                  ? AppTheme.lightTheme.colorScheme.error
                  : AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        final permission = await Permission.camera.request();
        if (!permission.isGranted) {
          _showToast('Camera permission is required');
          return;
        }
      }

      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _avatarUrl = image.path;
        });
        _showToast('Profile picture updated successfully');
      }
    } catch (e) {
      _showToast('Failed to update profile picture');
    }
  }

  void _removeAvatar() {
    setState(() {
      _avatarUrl =
          "https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1";
    });
    _showToast('Profile picture removed');
  }

  void _showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Change Password',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Current Password',
                prefixIcon: CustomIconWidget(
                  iconName: 'lock',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 5.w,
                ),
              ),
            ),
            SizedBox(height: 2.h),
            TextField(
              controller: newPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'New Password',
                prefixIcon: CustomIconWidget(
                  iconName: 'lock_outline',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 5.w,
                ),
              ),
            ),
            SizedBox(height: 2.h),
            TextField(
              controller: confirmPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Confirm New Password',
                prefixIcon: CustomIconWidget(
                  iconName: 'lock_outline',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 5.w,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (newPasswordController.text ==
                  confirmPasswordController.text) {
                Navigator.pop(context);
                _showToast('Password changed successfully');
              } else {
                _showToast('Passwords do not match');
              }
            },
            child: Text('Change'),
          ),
        ],
      ),
    );
  }

  void _showConnectedAccounts() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Connected Accounts',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            _buildConnectedAccountItem('Google', 'Connected', true),
            _buildConnectedAccountItem('Facebook', 'Not Connected', false),
            _buildConnectedAccountItem('Apple', 'Not Connected', false),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectedAccountItem(
      String platform, String status, bool isConnected) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        children: [
          Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                platform[0],
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.lightTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  platform,
                  style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  status,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: isConnected
                        ? AppTheme.lightTheme.colorScheme.tertiary
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              _showToast(isConnected
                  ? '$platform disconnected'
                  : '$platform connected');
            },
            child: Text(isConnected ? 'Disconnect' : 'Connect'),
          ),
        ],
      ),
    );
  }

  void _showThemeSelector() {
    final themes = ['Light', 'Dark', 'System'];
    _showSelectionDialog('Select Theme', themes, _selectedTheme, (value) {
      setState(() => _selectedTheme = value);
    });
  }

  void _showFontSizeSelector() {
    final fontSizes = ['Small', 'Medium', 'Large', 'Extra Large'];
    _showSelectionDialog('Select Font Size', fontSizes, _selectedFontSize,
        (value) {
      setState(() => _selectedFontSize = value);
    });
  }

  void _showLanguageSelector() {
    final languages = ['English', 'Spanish', 'French', 'German', 'Chinese'];
    _showSelectionDialog('Select Language', languages, _selectedLanguage,
        (value) {
      setState(() => _selectedLanguage = value);
    });
  }

  void _showSelectionDialog(String title, List<String> options,
      String currentValue, Function(String) onSelected) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title,
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options
              .map((option) => RadioListTile<String>(
                    title: Text(option),
                    value: option,
                    groupValue: currentValue,
                    onChanged: (value) {
                      if (value != null) {
                        Navigator.pop(context);
                        onSelected(value);
                        _showToast('$title changed to $value');
                      }
                    },
                    activeColor: AppTheme.lightTheme.primaryColor,
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _exportChatHistory() {
    _showToast(
        'Chat history export started. You will receive an email when ready.');
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Clear Cache',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'This will clear temporary files and free up storage space. Your chat history will not be affected.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showToast('Cache cleared successfully');
            },
            child: Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'warning',
              color: AppTheme.lightTheme.colorScheme.error,
              size: 6.w,
            ),
            SizedBox(width: 2.w),
            Text(
              'Delete Account',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ],
        ),
        content: Text(
          'This action cannot be undone. All your data, including chat history and learning progress, will be permanently deleted.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showToast('Account deletion request submitted');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.error,
            ),
            child: Text(
              'Delete',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    _showToast('Opening privacy policy...');
  }

  void _handleLogout() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login-screen',
      (route) => false,
    );
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor:
          AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.8),
      textColor: AppTheme.lightTheme.colorScheme.surface,
      fontSize: 14.0,
    );
  }
}
