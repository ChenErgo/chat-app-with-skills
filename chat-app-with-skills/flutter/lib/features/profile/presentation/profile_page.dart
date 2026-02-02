import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;
import '../../../core/utils/api_error.dart';
import '../../../core/providers.dart';
import '../../../core/config/env.dart';
import 'profile_controller.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  late Future<String> _deviceIdFuture;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _deviceIdFuture = ref.read(deviceStorageProvider).getOrCreateDeviceId();
    Future.microtask(() => ref.read(profileControllerProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final state = ref.watch(profileControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(strings.t('profile')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<String>(
              future: _deviceIdFuture,
              builder: (context, snapshot) {
                final currentDeviceId = snapshot.data;
                final data = state.data ?? {};
                final avatarId = int.tryParse('${data['avatar_media_id'] ?? data['avatarMediaId'] ?? ''}');
                final avatarUrl = avatarId == null || avatarId <= 0
                    ? null
                    : '${Env.baseUrl}/media/file/$avatarId/crop';
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(2),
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
                            Row(
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: avatarUrl == null
                                      ? Icon(Icons.person, size: 32, color: Theme.of(context).primaryColor)
                                      : ClipRRect(
                                          borderRadius: BorderRadius.circular(2),
                                          child: Image.network(avatarUrl, fit: BoxFit.cover),
                                        ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        data['nickname']?.toString() ?? strings.t('user'),
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${strings.t('user_id')}: ${data['user_id'] ?? data['userId'] ?? '-'}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => _editProfile(data),
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                  label: Text(strings.t('edit')),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Icon(Icons.description_outlined, size: 16, color: Colors.grey[600]),
                                const SizedBox(width: 8),
                                Text(
                                  strings.t('bio'),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    data['bio'] ?? strings.t('no_bio'),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black87,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.location_on_outlined, size: 16, color: Colors.grey[600]),
                                const SizedBox(width: 8),
                                Text(
                                  strings.t('region'),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  data['region'] ?? '-',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        strings.t('devices'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...state.devices.map((item) {
                        final deviceId = (item['device_id'] ?? item['deviceId'] ?? '').toString();
                        final platform = (item['platform'] ?? '').toString();
                      final platformLabel = _platformLabel(platform, strings);
                                          final lastSeen = (item['last_seen'] ?? item['lastSeen'] ?? '-').toString();
                                          final isCurrent = currentDeviceId != null && deviceId == currentDeviceId;
                                          return Container(
                                            margin: const EdgeInsets.only(bottom: 8),
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(2),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.05),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(_getPlatformIcon(platform), size: 20, color: Theme.of(context).primaryColor),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        '$platform  •  $deviceId',
                                                        style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w500,
                                                          color: Colors.black87,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        '${strings.t('last_seen')}: $lastSeen',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.grey[600],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                if (isCurrent)
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                                                      borderRadius: BorderRadius.circular(2),
                                                    ),
                                                    child: Text(
                                                      strings.t('current_device'),
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: Theme.of(context).primaryColor,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                  )
                                                else
                                                  TextButton(
                                                    onPressed: deviceId.isEmpty
                                                        ? null
                                                        : () => ref.read(profileControllerProvider.notifier).revoke(deviceId),
                                                    child: Text(strings.t('revoke_device')),
                                                  ),
                                              ],
                                            ),
                                          );                      }),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextButton.icon(
                          onPressed: () => context.push('/settings'),
                          icon: const Icon(Icons.settings_outlined, color: Colors.grey),
                          label: Text(
                            strings.t('settings'),
                            style: const TextStyle(color: Colors.black87),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextButton.icon(
                          onPressed: () async {
                            final deviceId = await ref.read(deviceStorageProvider).getOrCreateDeviceId();
                            await ref.read(authApiProvider).logout(deviceId);
                            await ref.read(tokenStorageProvider).clear();
                            ref.read(wsServiceProvider).close();
                            if (context.mounted) {
                              context.go('/login');
                            }
                          },
                          icon: const Icon(Icons.logout, color: Colors.red),
                          label: Text(
                            strings.t('logout'),
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  IconData _getPlatformIcon(String platform) {
    final p = platform.toLowerCase();
    if (p.contains('ios') || p.contains('iphone')) return Icons.phone_iphone;
    if (p.contains('android')) return Icons.phone_android;
    if (p.contains('web')) return Icons.web;
    if (p.contains('windows')) return Icons.laptop_windows;
    if (p.contains('mac')) return Icons.laptop_mac;
    return Icons.devices;
  }


  String _platformLabel(String platform, dynamic strings) {
    final value = platform.toLowerCase();
    if (value.contains('ios')) return strings.t('platform_ios');
    if (value.contains('android')) return strings.t('platform_android');
    if (value.contains('web')) return strings.t('platform_web');
    return strings.t('platform_unknown');
  }

  Future<void> _editProfile(Map<String, dynamic> data) async {
    if (!mounted) return;
    context.push('/profile/edit', extra: data);
  }

  Future<String?> _cropImage(String imagePath) async {
    return await showDialog<String>(
      context: context,
      builder: (context) => _CropImageDialog(imagePath: imagePath),
    );
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class ProfileEditPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> data;
  const ProfileEditPage({super.key, required this.data});

  @override
  ConsumerState<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends ConsumerState<ProfileEditPage> {
  final _picker = ImagePicker();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _regionCtrl;
  int _gender = 0;
  int? _avatarMediaId;
  bool _uploading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.data['nickname']?.toString() ?? '');
    _bioCtrl = TextEditingController(text: widget.data['bio']?.toString() ?? '');
    _regionCtrl = TextEditingController(text: widget.data['region']?.toString() ?? '');
    _gender = int.tryParse('${widget.data['gender'] ?? 0}') ?? 0;
    _avatarMediaId = int.tryParse('${widget.data['avatar_media_id'] ?? widget.data['avatarMediaId'] ?? ''}');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    _regionCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final success = await ref.read(profileControllerProvider.notifier).update(
          nickname: _nameCtrl.text.trim(),
          bio: _bioCtrl.text.trim(),
          region: _regionCtrl.text.trim(),
          gender: _gender,
          avatarMediaId: _avatarMediaId,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ref.read(stringsProvider).t('save'))),
      );
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/profile');
      }
    } else {
      final err = ref.read(profileControllerProvider).error;
      final strings = ref.read(stringsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err ?? strings.t('error_unknown'))),
      );
    }
  }

  Future<void> _pickAvatar() async {
    if (_uploading) return;
    final strings = ref.read(stringsProvider);
    XFile? file;
    try {
      file = await _picker.pickImage(source: ImageSource.gallery);
    } on PlatformException catch (e) {
      _showSnack(e.message ?? strings.t('photo_access_denied'));
      return;
    } catch (_) {
      _showSnack(strings.t('pick_image_failed'));
      return;
    }
    if (file == null) return;
    setState(() => _uploading = true);
    try {
      final croppedPath = await _cropImage(file.path);
      if (croppedPath != null) {
        final res = await ref.read(mediaApiProvider).uploadImage(croppedPath);
        _avatarMediaId = int.tryParse('${res['media_id'] ?? res['mediaId']}');
        setState(() {});
      }
    } catch (e) {
      _showSnack(parseApiError(e, strings: strings));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<String?> _cropImage(String imagePath) async {
    return await showDialog<String>(
      context: context,
      builder: (context) => _CropImageDialog(imagePath: imagePath),
    );
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;
    final currentAvatarId = _avatarMediaId;
    final avatarUrl = currentAvatarId == null || currentAvatarId <= 0
        ? null
        : '${Env.baseUrl}/media/file/$currentAvatarId/crop';

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.t('edit_profile')),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(strings.t('save')),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: avatarUrl == null
                        ? Icon(Icons.person, size: 40, color: primaryColor)
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: Image.network(avatarUrl, fit: BoxFit.cover),
                          ),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: _uploading ? null : _pickAvatar,
                    icon: _uploading
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator())
                        : const Icon(Icons.image),
                    label: Text(strings.t('change_avatar')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(strings.t('nickname'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: primaryContainer,
                borderRadius: BorderRadius.circular(2),
              ),
              child: TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  hintText: strings.t('enter_nickname'),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  hintStyle: TextStyle(color: Colors.grey[500]),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(strings.t('bio'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: primaryContainer,
                borderRadius: BorderRadius.circular(2),
              ),
              child: TextField(
                controller: _bioCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: strings.t('enter_bio'),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  hintStyle: TextStyle(color: Colors.grey[500]),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(strings.t('region'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: primaryContainer,
                borderRadius: BorderRadius.circular(2),
              ),
              child: TextField(
                controller: _regionCtrl,
                decoration: InputDecoration(
                  hintText: strings.t('enter_region'),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  hintStyle: TextStyle(color: Colors.grey[500]),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(strings.t('gender'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: primaryContainer,
                borderRadius: BorderRadius.circular(2),
              ),
              child: DropdownButtonFormField<int>(
                key: ValueKey(_gender),
                initialValue: _gender,
                decoration: InputDecoration(
                  hintText: strings.t('select_gender'),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  hintStyle: TextStyle(color: Colors.grey[500]),
                ),
                items: [
                  DropdownMenuItem(value: 0, child: Text(strings.t('gender_unknown'))),
                  DropdownMenuItem(value: 1, child: Text(strings.t('gender_male'))),
                  DropdownMenuItem(value: 2, child: Text(strings.t('gender_female'))),
                ],
                onChanged: (val) => setState(() => _gender = val ?? 0),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              child: Text(strings.t('save')),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropImageDialog extends StatefulWidget {
  final String imagePath;

  const _CropImageDialog({required this.imagePath});

  @override
  State<_CropImageDialog> createState() => _CropImageDialogState();
}

class _CropImageDialogState extends State<_CropImageDialog> {
  final TransformationController _transformationController = TransformationController();
  late final Image _image;
  bool _isLoading = true;
  double _imageAspectRatio = 1.0;
  final GlobalKey _imageKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    final bytes = await File(widget.imagePath).readAsBytes();
    final decodedImage = await decodeImageFromList(bytes);
    setState(() {
      _image = Image.memory(bytes);
      _imageAspectRatio = decodedImage.width / decodedImage.height;
      _isLoading = false;
    });
  }

  Future<String?> _performCrop() async {
    final RenderBox? renderBox = _imageKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return null;

    final imageBytes = await File(widget.imagePath).readAsBytes();
    final originalImage = img.decodeImage(imageBytes);
    if (originalImage == null) return null;

    final screenSize = renderBox.size;
    final cropSize = 300.0;
    final cropRect = Rect.fromCenter(
      center: Offset(screenSize.width / 2, screenSize.height / 2),
      width: cropSize,
      height: cropSize,
    );

    final transform = _transformationController.value;
    final matrix = transform.clone();

    final inverseMatrix = Matrix4.inverted(matrix);
    
    final topLeft = inverseMatrix.transform3(Vector3(cropRect.left, cropRect.top, 0));
    final bottomRight = inverseMatrix.transform3(Vector3(cropRect.right, cropRect.bottom, 0));

    final scaleX = originalImage.width / screenSize.width;
    final scaleY = originalImage.height / screenSize.height;

    final srcX = (topLeft.x * scaleX).clamp(0.0, originalImage.width.toDouble()).toInt();
    final srcY = (topLeft.y * scaleY).clamp(0.0, originalImage.height.toDouble()).toInt();
    final srcW = ((bottomRight.x - topLeft.x) * scaleX).clamp(1.0, (originalImage.width - srcX).toDouble()).toInt();
    final srcH = ((bottomRight.y - topLeft.y) * scaleY).clamp(1.0, (originalImage.height - srcY).toDouble()).toInt();

    final croppedImage = img.copyCrop(
      originalImage,
      x: srcX,
      y: srcY,
      width: srcW,
      height: srcH,
    );

    final resizedImage = img.copyResize(croppedImage, width: 300, height: 300);

    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/cropped_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await tempFile.writeAsBytes(img.encodeJpg(resizedImage, quality: 90));

    return tempFile.path;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;
    final strings = ProviderScope.containerOf(context).read(stringsProvider);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.t('crop_avatar'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const SizedBox(height: 400, child: Center(child: CircularProgressIndicator()))
            else
              SizedBox(
                height: 400,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        color: Colors.black,
                        child: InteractiveViewer(
                          transformationController: _transformationController,
                          minScale: 0.5,
                          maxScale: 3.0,
                          child: Center(
                            child: Image(
                              key: _imageKey,
                              image: _image.image,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _CropOverlayPainter(primaryColor),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    final currentScale = _transformationController.value.getMaxScaleOnAxis();
                    if (currentScale > 0.5) {
                      _transformationController.value = Matrix4.identity()..scale(currentScale - 0.2);
                    }
                  },
                  icon: const Icon(Icons.zoom_out),
                ),
                Expanded(
                  child: Slider(
                    value: _transformationController.value.getMaxScaleOnAxis(),
                    min: 0.5,
                    max: 3.0,
                    onChanged: (value) {
                      _transformationController.value = Matrix4.identity()..scale(value);
                    },
                  ),
                ),
                IconButton(
                  onPressed: () {
                    final currentScale = _transformationController.value.getMaxScaleOnAxis();
                    if (currentScale < 3.0) {
                      _transformationController.value = Matrix4.identity()..scale(currentScale + 0.2);
                    }
                  },
                  icon: const Icon(Icons.zoom_in),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, null),
                    child: Text(strings.t('cancel')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final croppedPath = await _performCrop();
                      if (croppedPath != null && context.mounted) {
                        Navigator.pop(context, croppedPath);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    child: Text(strings.t('confirm')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CropOverlayPainter extends CustomPainter {
  final Color primaryColor;
  _CropOverlayPainter(this.primaryColor);
  @override
  void paint(Canvas canvas, Size size) {
    final cropSize = 300.0;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: cropSize,
      height: cropSize,
    );

    final overlayPaint = Paint()..color = Colors.black.withOpacity(0.5);
    final path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final cropPath = Path()..addRect(rect);
    path.addPath(cropPath, Offset.zero);
    path.fillType = PathFillType.evenOdd;
    canvas.drawPath(path, overlayPaint);

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(rect, borderPaint);

    final cornerSize = 20.0;
    final cornerPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawLine(Offset(rect.left, rect.top + cornerSize), Offset(rect.left, rect.top), cornerPaint);
    canvas.drawLine(Offset(rect.left, rect.top), Offset(rect.left + cornerSize, rect.top), cornerPaint);

    canvas.drawLine(Offset(rect.right - cornerSize, rect.top), Offset(rect.right, rect.top), cornerPaint);
    canvas.drawLine(Offset(rect.right, rect.top), Offset(rect.right, rect.top + cornerSize), cornerPaint);

    canvas.drawLine(Offset(rect.left, rect.bottom - cornerSize), Offset(rect.left, rect.bottom), cornerPaint);
    canvas.drawLine(Offset(rect.left, rect.bottom), Offset(rect.left + cornerSize, rect.bottom), cornerPaint);

    canvas.drawLine(Offset(rect.right - cornerSize, rect.bottom), Offset(rect.right, rect.bottom), cornerPaint);
    canvas.drawLine(Offset(rect.right, rect.bottom), Offset(rect.right, rect.bottom - cornerSize), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
