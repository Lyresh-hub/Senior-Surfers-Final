import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:typed_data';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'providers/font_size_provider.dart';
import 'providers/language_provider.dart';
import 'dashboardsidebar.dart';
import 'widgets/scaled_text.dart';
import 'services/tts_service.dart';
import 'services/translation_service.dart'; // Import the centralized service

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String? profilePictureUrl;
  String _firstName = '';
  String _lastName = '';
  String _phoneNumber = '';
  String _email = '';
  bool _isLoading = true;
  bool _isUploadingImage = false;
  bool _isFontSizeChanged = false;
  bool _isTtsEnabled = false;
  bool _isChangingLanguage = false;

  final picker = ImagePicker();
  final SupabaseClient supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();
  bool isEditable = false;

  // Simplified translation helper using the service
  String t(String key) {
    final language =
        Provider.of<LanguageProvider>(context, listen: false).language;
    return TranslationService.translate(key, language);
  }

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _fetchUserData();
  }

  Future<void> _speakText(String text) async {
    if (_isTtsEnabled && text.isNotEmpty) {
      try {
        await TTSService().speak(text);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.volume_up, color: Colors.white),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${t('Reading: ')}${text.length > 30 ? text.substring(0, 30) + "..." : text}',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
              backgroundColor: Color(0xFF27445D),
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        print('Error in TTS: $e');
      }
    } else if (!_isTtsEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.volume_off, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t('Enable "Read Text Aloud" above to use this feature'),
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.orange.shade600,
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Widget _buildLongPressText({
    required String text,
    required double baseFontSize,
    FontWeight? fontWeight,
    Color? color,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
    double? height,
  }) {
    return Consumer<FontSizeProvider>(
      builder: (context, fontProvider, child) {
        return GestureDetector(
          onLongPress: () => _speakText(text),
          child: Container(
            child: ScaledText(
              text,
              baseFontSize: baseFontSize,
              fontWeight: fontWeight,
              color: color,
              textAlign: textAlign,
              maxLines: maxLines,
              overflow: overflow,
              height: height,
            ),
          ),
        );
      },
    );
  }

  void _toggleTts() async {
    setState(() {
      _isTtsEnabled = !_isTtsEnabled;
    });

    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        await supabase
            .from('users')
            .update({'tts_enabled': _isTtsEnabled}).eq('id', user.id);
      }
    } catch (e) {
      print('Error saving TTS preference: $e');
    }

    if (_isTtsEnabled) {
      await TTSService().speak("Text to speech is now enabled");
    } else {
      await TTSService().stop();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isTtsEnabled
              ? t('Text to speech enabled')
              : t('Text to speech disabled'),
        ),
        backgroundColor: _isTtsEnabled ? Colors.green : Colors.orange,
      ),
    );
  }

  void _changeLanguage(String language) async {
    if (language != 'English' && language != 'Tagalog') {
      print('Invalid language: $language');
      return;
    }

    // Show loading state
    setState(() {
      _isChangingLanguage = true;
    });

    // Update language provider - this will notify all listeners immediately
    await Provider.of<LanguageProvider>(context, listen: false)
        .setLanguage(language);

    // Add a small delay to ensure everything updates
    await Future.delayed(Duration(milliseconds: 500));

    // Announce language change with TTS
    if (_isTtsEnabled) {
      if (language == 'English') {
        await TTSService().speak("Language changed to English");
      } else {
        await TTSService().speak("Wika ay binago sa Tagalog");
      }
    }

    if (mounted) {
      setState(() {
        _isChangingLanguage = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t(language == 'English'
              ? 'Language changed to English'
              : 'Wika ay binago sa Tagalog')),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _onFontSizeChanged(double newSize) {
    Provider.of<FontSizeProvider>(context, listen: false).setFontSize(newSize);
    setState(() {
      _isFontSizeChanged = true;
    });
  }

  Future<void> _requestPermissions() async {
    if (Platform.isAndroid || Platform.isIOS) {
      Map<Permission, PermissionStatus> statuses = await [
        Permission.photos,
        Permission.storage,
        Permission.camera,
      ].request();
      print('Permission statuses: $statuses');
    }
  }

  Future<void> _fetchUserData() async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final response = await supabase
          .from('users')
          .select(
            'profile_picture_url, first_name, last_name, phone, email, tts_enabled, preferred_language',
          )
          .eq('id', user.id)
          .single();

      if (mounted) {
        String? pictureUrl = response['profile_picture_url'];
        if (pictureUrl != null) {
          pictureUrl = pictureUrl.contains('?')
              ? '$pictureUrl&_cache=${DateTime.now().millisecondsSinceEpoch}'
              : '$pictureUrl?_cache=${DateTime.now().millisecondsSinceEpoch}';
        }

        setState(() {
          profilePictureUrl = pictureUrl;
          _firstName = response['first_name'] ?? '';
          _lastName = response['last_name'] ?? '';
          _phoneNumber = response['phone'] ?? '';
          _email = response['email'] ?? '';
          _isTtsEnabled = response['tts_enabled'] ?? false;
          _isLoading = false;
        });

        // Load language into provider
        String fetchedLanguage = response['preferred_language'] ?? 'English';
        if (fetchedLanguage != 'English' && fetchedLanguage != 'Tagalog') {
          fetchedLanguage = 'English';
        }
        await Provider.of<LanguageProvider>(context, listen: false)
            .setLanguage(fetchedLanguage);

        print('Loaded user data - Language: $fetchedLanguage');
      }
    } catch (e) {
      print('Error fetching user data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _pickAndUploadImage() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLongPressText(
                  text: t('Choose Photo Source'),
                  baseFontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onLongPress: () => _speakText(t('Gallery')),
                  child: ListTile(
                    leading: const Icon(Icons.photo_library, size: 32),
                    title: ScaledText(t('Gallery'), baseFontSize: 16),
                    onTap: () {
                      Navigator.pop(context);
                      _getAndUploadImage(ImageSource.gallery, user);
                    },
                  ),
                ),
                GestureDetector(
                  onLongPress: () => _speakText(t('Camera')),
                  child: ListTile(
                    leading: const Icon(Icons.camera_alt, size: 32),
                    title: ScaledText(t('Camera'), baseFontSize: 16),
                    onTap: () {
                      Navigator.pop(context);
                      _getAndUploadImage(ImageSource.camera, user);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _getAndUploadImage(ImageSource source, User user) async {
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 800,
      );

      if (pickedFile == null) return;

      setState(() {
        _isUploadingImage = true;
      });

      final Uint8List bytes = await pickedFile.readAsBytes();
      final String fileName =
          'profile_${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await supabase.storage.from('profiles').uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      String imageUrl =
          supabase.storage.from('profiles').getPublicUrl(fileName);
      imageUrl = imageUrl.contains('?')
          ? '$imageUrl&t=$timestamp'
          : '$imageUrl?t=$timestamp';

      await supabase
          .from('users')
          .update({'profile_picture_url': imageUrl}).eq('id', user.id);

      if (mounted) {
        setState(() {
          profilePictureUrl = imageUrl;
          _isUploadingImage = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t('Profile picture updated successfully')),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${t('Error updating profile picture')}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _toggleEditability() {
    setState(() {
      isEditable = !isEditable;
    });
  }

  Future<void> _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final user = supabase.auth.currentUser;
      if (user == null) return;

      setState(() {
        _isLoading = true;
      });

      try {
        await supabase.from('users').update({
          'first_name': _firstName,
          'last_name': _lastName,
          'phone': _phoneNumber,
        }).eq('id', user.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t('Profile updated successfully!')),
              backgroundColor: Colors.green,
            ),
          );
          setState(() {
            isEditable = false;
            _isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: _buildLongPressText(
            text: t('Sign Out'),
            baseFontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          content: _buildLongPressText(
            text: t('Are you sure you want to sign out?'),
            baseFontSize: 16,
          ),
          actions: [
            GestureDetector(
              onLongPress: () => _speakText(t('Cancel')),
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: ScaledText(t('Cancel'), baseFontSize: 16),
              ),
            ),
            GestureDetector(
              onLongPress: () => _speakText(t('Sign Out')),
              child: ElevatedButton(
                onPressed: () async {
                  await supabase.auth.signOut();
                  if (mounted) {
                    context.go('/');
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: ScaledText(
                  t('Sign Out'),
                  baseFontSize: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<FontSizeProvider, LanguageProvider>(
      builder: (context, fontProvider, languageProvider, child) {
        return SidebarLayoutWrapper(
          currentPage: '/settingsD',
          pageTitle: t('Settings'), // Using the centralized service!
          child: Stack(
            children: [
              _buildSettingsContent(fontProvider),
              if (_isTtsEnabled)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(0xFF27445D),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.volume_up, size: 16, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          t('TTS On'),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSettingsContent(FontSizeProvider fontProvider) {
    final isLargeScreen = MediaQuery.of(context).size.width > 900;

    return _isLoading || _isChangingLanguage
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  _isChangingLanguage
                      ? t('Changing language...')
                      : t('Loading...'),
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ],
            ),
          )
        : RefreshIndicator(
            onRefresh: _fetchUserData,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: isLargeScreen
                      ? _buildLargeScreenLayout(fontProvider)
                      : _buildSmallScreenLayout(fontProvider),
                ),
              ),
            ),
          );
  }

  Widget _buildLargeScreenLayout(FontSizeProvider fontProvider) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
          child: Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  _buildProfilePicture(),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: GestureDetector(
                      onLongPress: () => _speakText(t('Sign Out')),
                      child: ElevatedButton.icon(
                        onPressed: _showLogoutDialog,
                        icon: const Icon(Icons.logout),
                        label: ScaledText(t('Sign Out'), baseFontSize: 16),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(flex: 2, child: _buildAccountDetails(fontProvider)),
      ],
    );
  }

  Widget _buildSmallScreenLayout(FontSizeProvider fontProvider) {
    return Column(
      children: [
        _buildProfilePicture(),
        const SizedBox(height: 24),
        _buildAccountDetails(fontProvider),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: GestureDetector(
            onLongPress: () => _speakText(t('Sign Out')),
            child: ElevatedButton.icon(
              onPressed: _showLogoutDialog,
              icon: const Icon(Icons.logout),
              label: ScaledText(t('Sign Out'), baseFontSize: 16),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfilePicture() {
    return Column(
      children: [
        Stack(
          children: [
            GestureDetector(
              onTap: _isUploadingImage ? null : _pickAndUploadImage,
              onLongPress: () => _speakText(t('Tap to change photo')),
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[200],
                  border: Border.all(color: const Color(0xFF27445D), width: 3),
                ),
                child: _isUploadingImage
                    ? const Center(child: CircularProgressIndicator())
                    : ClipOval(
                        child: profilePictureUrl != null
                            ? Image.network(
                                profilePictureUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.person, size: 70);
                                },
                              )
                            : const Icon(Icons.person, size: 70),
                      ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFF27445D),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildLongPressText(
          text: t('Tap to change photo'),
          baseFontSize: 14,
          color: Colors.grey,
        ),
      ],
    );
  }

  Widget _buildAccountDetails(FontSizeProvider fontProvider) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildLongPressText(
                        text: t('Account Details'),
                        baseFontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    isEditable
                        ? GestureDetector(
                            onLongPress: () => _speakText(t('Save')),
                            child: ElevatedButton.icon(
                              onPressed: _saveChanges,
                              icon: const Icon(Icons.save, size: 16),
                              label: ScaledText(t('Save'), baseFontSize: 14),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                              ),
                            ),
                          )
                        : GestureDetector(
                            onLongPress: () => _speakText(t('Edit')),
                            child: ElevatedButton.icon(
                              onPressed: _toggleEditability,
                              icon: const Icon(Icons.edit, size: 16),
                              label: ScaledText(t('Edit'), baseFontSize: 14),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF27445D),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                              ),
                            ),
                          ),
                  ],
                ),
                const Divider(height: 32),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildTextField(
                        label: t('First Name'),
                        value: _firstName,
                        enabled: isEditable,
                        onSaved: (value) => _firstName = value ?? '',
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: t('Last Name'),
                        value: _lastName,
                        enabled: isEditable,
                        onSaved: (value) => _lastName = value ?? '',
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: t('Phone'),
                        value: _phoneNumber,
                        enabled: isEditable,
                        onSaved: (value) => _phoneNumber = value ?? '',
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: t('Email'),
                        value: _email,
                        enabled: false,
                        onSaved: (value) => _email = value ?? '',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Language Settings Section
                GestureDetector(
                  onLongPress: () => _speakText(
                    '${t('Language settings. Current language is ')}${languageProvider.language}',
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.purple.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.language,
                              color: const Color(0xFF27445D),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildLongPressText(
                                text: t('Language / Wika'),
                                baseFontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildLongPressText(
                          text: t('Choose your preferred language'),
                          baseFontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onLongPress: () => _speakText(t('English')),
                                child: ElevatedButton(
                                  onPressed: _isChangingLanguage
                                      ? null
                                      : () => _changeLanguage('English'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        languageProvider.language == 'English'
                                            ? const Color(0xFF27445D)
                                            : Colors.grey.shade300,
                                    foregroundColor:
                                        languageProvider.language == 'English'
                                            ? Colors.white
                                            : Colors.grey.shade700,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: _isChangingLanguage
                                      ? SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                          ),
                                        )
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            if (languageProvider.language ==
                                                'English')
                                              const Icon(Icons.check, size: 18),
                                            if (languageProvider.language ==
                                                'English')
                                              const SizedBox(width: 8),
                                            ScaledText(
                                              t('English'),
                                              baseFontSize: 16,
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onLongPress: () => _speakText(t('Tagalog')),
                                child: ElevatedButton(
                                  onPressed: _isChangingLanguage
                                      ? null
                                      : () => _changeLanguage('Tagalog'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        languageProvider.language == 'Tagalog'
                                            ? const Color(0xFF27445D)
                                            : Colors.grey.shade300,
                                    foregroundColor:
                                        languageProvider.language == 'Tagalog'
                                            ? Colors.white
                                            : Colors.grey.shade700,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: _isChangingLanguage
                                      ? SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                          ),
                                        )
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            if (languageProvider.language ==
                                                'Tagalog')
                                              const Icon(Icons.check, size: 18),
                                            if (languageProvider.language ==
                                                'Tagalog')
                                              const SizedBox(width: 8),
                                            ScaledText(
                                              t('Tagalog'),
                                              baseFontSize: 16,
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // TTS Settings Section
                GestureDetector(
                  onLongPress: () => _speakText(
                    _isTtsEnabled
                        ? t('Read Text Aloud is enabled. Text will be read aloud when you tap on content.')
                        : t('Read Text Aloud is disabled. Enable to have text read aloud throughout the app.'),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _isTtsEnabled
                                  ? Icons.volume_up
                                  : Icons.volume_off,
                              color: const Color(0xFF27445D),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildLongPressText(
                                text: t('Read Text Aloud'),
                                baseFontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            GestureDetector(
                              onLongPress: () => _speakText(
                                _isTtsEnabled
                                    ? t('Disable text to speech')
                                    : t('Enable text to speech'),
                              ),
                              child: Switch(
                                value: _isTtsEnabled,
                                onChanged: (value) => _toggleTts(),
                                activeColor: const Color(0xFF27445D),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildLongPressText(
                          text: _isTtsEnabled
                              ? t('Text will be read aloud when you long press on content')
                              : t('Enable to have text read aloud throughout the app'),
                          baseFontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                        if (_isTtsEnabled) ...[
                          const SizedBox(height: 16),
                          Center(
                            child: GestureDetector(
                              onLongPress: () => _speakText(t('Test Voice')),
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  await TTSService().speak(
                                    "This is a test of the text to speech feature. You can now hear content read aloud throughout the Senior Surfers app.",
                                  );
                                },
                                icon: const Icon(Icons.play_arrow, size: 16),
                                label: ScaledText(
                                  t('Test Voice'),
                                  baseFontSize: 14,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF27445D),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Font Size Settings
                GestureDetector(
                  onLongPress: () => _speakText(
                    t('Text Size settings. Use the slider to adjust text size throughout the app.'),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.text_fields,
                                color: Color(0xFF27445D)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildLongPressText(
                                text: t('Text Size'),
                                baseFontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_isFontSizeChanged)
                              GestureDetector(
                                onLongPress: () => _speakText(t('Applied!')),
                                child: ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      _isFontSizeChanged = false;
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          t('Font size applied to entire app!'),
                                        ),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                  ),
                                  child: ScaledText(
                                    t('Applied!'),
                                    baseFontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildLongPressText(text: 'A', baseFontSize: 12),
                            Expanded(
                              child: Slider(
                                value: fontProvider.fontSize,
                                min: fontProvider.minFontSize,
                                max: fontProvider.maxFontSize,
                                divisions: 20,
                                activeColor: const Color(0xFF27445D),
                                onChanged: _onFontSizeChanged,
                              ),
                            ),
                            _buildLongPressText(text: 'A', baseFontSize: 18),
                            const SizedBox(width: 16),
                            GestureDetector(
                              onLongPress: () => _speakText(
                                '${t('Current text size is ')}${fontProvider.fontSize.round()}${t(' pixels')}',
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF27445D),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: ScaledText(
                                  '${fontProvider.fontSize.round()}px',
                                  baseFontSize: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onLongPress: () => _speakText(
                            t('Sample text: This shows how text appears throughout the app.'),
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: ScaledText(
                              t('Sample text: This shows how text appears throughout the app.'),
                              baseFontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: GestureDetector(
                            onLongPress: () =>
                                _speakText(t('Reset to Default')),
                            child: TextButton(
                              onPressed: () {
                                fontProvider.resetToDefault();
                                setState(() {
                                  _isFontSizeChanged = true;
                                });
                              },
                              child: ScaledText(
                                t('Reset to Default'),
                                baseFontSize: 14,
                                color: Color(0xFF27445D),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField({
    required String label,
    required String value,
    required bool enabled,
    required Function(String?) onSaved,
  }) {
    return GestureDetector(
      onLongPress: () =>
          _speakText('$label: ${value.isEmpty ? t("Not set") : value}'),
      child: TextFormField(
        initialValue: value,
        enabled: enabled,
        onSaved: onSaved,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF27445D), width: 2),
          ),
          filled: true,
          fillColor: enabled ? Colors.white : Colors.grey.shade100,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        style: TextStyle(
          color: enabled ? Colors.black87 : Colors.grey.shade600,
          fontSize: 16,
        ),
      ),
    );
  }
}