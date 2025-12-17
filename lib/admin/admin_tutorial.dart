import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';

class AddTutorialPage extends StatefulWidget {
  const AddTutorialPage({super.key});

  @override
  State<AddTutorialPage> createState() => _AddTutorialPageState();
}

class _AddTutorialPageState extends State<AddTutorialPage>
    with SingleTickerProviderStateMixin {
  final _supabase = Supabase.instance.client;
  late TabController _tabController;

  // STEP-BY-STEP TUTORIAL FIELDS
  final TextEditingController _tutorialTitleEnController = TextEditingController();
  final TextEditingController _tutorialTitleTlController = TextEditingController();
  final TextEditingController _tutorialDescEnController = TextEditingController();
  final TextEditingController _tutorialDescTlController = TextEditingController();
  String? selectedTutorialPlatform;
  PlatformFile? _tutorialThumbnailFile;
  PlatformFile? _tutorialVideoFile; // Video for WHOLE tutorial only
  List<TutorialStepData> tutorialSteps = [];

  // STANDALONE VIDEO FIELDS
  final TextEditingController _videoTitleEnController = TextEditingController();
  final TextEditingController _videoTitleTlController = TextEditingController();
  final TextEditingController _videoDescEnController = TextEditingController();
  final TextEditingController _videoDescTlController = TextEditingController();
  final TextEditingController _videoTagsController = TextEditingController();
  String? selectedVideoCategory;
  PlatformFile? _videoFile;
  PlatformFile? _videoThumbnailFile;
  bool _isVideoPublished = true;

  // UI State
  bool isUploading = false;
  double uploadProgress = 0.0;
  String uploadStatus = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _addNewStep();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _tutorialTitleEnController.dispose();
    _tutorialTitleTlController.dispose();
    _tutorialDescEnController.dispose();
    _tutorialDescTlController.dispose();
    _videoTitleEnController.dispose();
    _videoTitleTlController.dispose();
    _videoDescEnController.dispose();
    _videoDescTlController.dispose();
    _videoTagsController.dispose();
    for (var step in tutorialSteps) {
      step.dispose();
    }
    super.dispose();
  }

  void _addNewStep() => setState(() => tutorialSteps.add(TutorialStepData()));

  void _removeStep(int index) {
    if (tutorialSteps.length > 1) {
      setState(() {
        tutorialSteps[index].dispose();
        tutorialSteps.removeAt(index);
      });
    }
  }

  void _reorderSteps(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final step = tutorialSteps.removeAt(oldIndex);
      tutorialSteps.insert(newIndex, step);
    });
  }

  // FILE PICKERS
  Future<void> _pickFile(Function(PlatformFile) onPicked, List<String> extensions) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: extensions,
        withData: true,
      );
      if (result != null) setState(() => onPicked(result.files.first));
    } catch (e) {
      _showError('Error picking file: $e');
    }
  }

  Future<void> _pickStepImage(int index) async {
    await _pickFile(
      (file) => tutorialSteps[index].imageFile = file,
      ['jpg', 'jpeg', 'png', 'webp', 'gif'],
    );
  }

  // FILE UPLOAD
  Future<String?> _uploadFile(PlatformFile file, String bucketName) async {
    try {
      final ext = file.name.split('.').last.toLowerCase();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.name}';
      final contentType = _getContentType(ext);

      if (kIsWeb || file.path == null) {
        if (file.bytes != null) {
          await _supabase.storage.from(bucketName).uploadBinary(
            fileName, file.bytes!,
            fileOptions: FileOptions(contentType: contentType, upsert: true),
          );
        } else {
          throw Exception('No file data available');
        }
      } else {
        final fileObj = File(file.path!);
        if (await fileObj.exists()) {
          await _supabase.storage.from(bucketName).upload(
            fileName, fileObj,
            fileOptions: FileOptions(contentType: contentType, upsert: true),
          );
        }
      }
      return _supabase.storage.from(bucketName).getPublicUrl(fileName);
    } catch (e) {
      throw Exception('Upload failed: $e');
    }
  }

  String _getContentType(String ext) {
    const types = {
      'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png',
      'webp': 'image/webp', 'gif': 'image/gif', 'mp4': 'video/mp4',
      'mov': 'video/quicktime', 'avi': 'video/x-msvideo', 'webm': 'video/webm',
    };
    return types[ext] ?? 'application/octet-stream';
  }

  // UPLOAD TUTORIAL
  Future<void> _uploadStepTutorial() async {
    if (_tutorialTitleEnController.text.trim().isEmpty || selectedTutorialPlatform == null) {
      _showError('Please provide English title and select a platform.');
      return;
    }
    if (tutorialSteps.isEmpty || tutorialSteps.any((s) => !s.isValid())) {
      _showError('Please ensure all steps have title and description.');
      return;
    }

    setState(() { isUploading = true; uploadProgress = 0.0; uploadStatus = 'Starting...'; });

    try {
      int total = 1 + (_tutorialThumbnailFile != null ? 1 : 0) + 
                  (_tutorialVideoFile != null ? 1 : 0) +
                  tutorialSteps.where((s) => s.imageFile != null).length;
      int current = 0;

      // Upload thumbnail
      String? thumbnailUrl;
      if (_tutorialThumbnailFile != null) {
        setState(() => uploadStatus = 'Uploading thumbnail...');
        thumbnailUrl = await _uploadFile(_tutorialThumbnailFile!, 'tutorial-thumbnails');
        setState(() => uploadProgress = ++current / total);
      }

      // Upload video for whole tutorial
      String? videoUrl;
      if (_tutorialVideoFile != null) {
        setState(() => uploadStatus = 'Uploading tutorial video...');
        videoUrl = await _uploadFile(_tutorialVideoFile!, 'tutorial-videos');
        setState(() => uploadProgress = ++current / total);
      }

      // Upload step images
      List<Map<String, dynamic>> stepDataList = [];
      for (int i = 0; i < tutorialSteps.length; i++) {
        final step = tutorialSteps[i];
        String? imageUrl;
        if (step.imageFile != null) {
          setState(() => uploadStatus = 'Uploading step ${i + 1} image...');
          imageUrl = await _uploadFile(step.imageFile!, 'tutorial-step-images');
          setState(() => uploadProgress = ++current / total);
        }

        final stepTitleEn = step.titleEnController.text.trim();
        final stepTitleTl = step.titleTlController.text.trim().isEmpty 
            ? stepTitleEn 
            : step.titleTlController.text.trim();
        final stepDescEn = step.descEnController.text.trim();
        final stepDescTl = step.descTlController.text.trim().isEmpty
            ? stepDescEn
            : step.descTlController.text.trim();
        final stepContentEn = step.contentEnController.text.trim();
        final stepContentTl = step.contentTlController.text.trim();

        stepDataList.add({
          'step_number': i + 1,
          'title': stepTitleEn, // Required column
          'title_en': stepTitleEn,
          'title_tl': stepTitleTl,
          'description': stepDescEn, // Required column
          'description_en': stepDescEn,
          'description_tl': stepDescTl,
          'content': stepContentEn.isNotEmpty ? stepContentEn : stepDescEn, // Required - fallback to description
          'content_en': stepContentEn,
          'content_tl': stepContentTl,
          'icon_name': step.selectedIcon,
          'color_value': step.selectedColor.value,
          'image_url': imageUrl,
          'helpful_tip_en': step.tipEnController.text.trim(),
          'helpful_tip_tl': step.tipTlController.text.trim(),
        });
      }

      // Save to database
      setState(() => uploadStatus = 'Saving to database...');
      final titleEn = _tutorialTitleEnController.text.trim();
      final titleTl = _tutorialTitleTlController.text.trim().isEmpty
          ? titleEn
          : _tutorialTitleTlController.text.trim();
      
      final response = await _supabase.from('tutorials').insert({
        'title': titleEn, // Required column
        'title_en': titleEn,
        'title_tl': titleTl,
        'description': _tutorialDescEnController.text.trim(),
        'description_en': _tutorialDescEnController.text.trim(),
        'description_tl': _tutorialDescTlController.text.trim().isEmpty
            ? _tutorialDescEnController.text.trim()
            : _tutorialDescTlController.text.trim(),
        'platform': selectedTutorialPlatform,
        'thumbnail_url': thumbnailUrl,
        'video_url': videoUrl,
        'tutorial_type': 'structured', // Valid values: 'simple' or 'structured'
        'created_at': DateTime.now().toIso8601String(),
        'created_by': _supabase.auth.currentUser?.id,
        'is_active': true,
        'total_steps': tutorialSteps.length,
      }).select().single();

      for (var stepData in stepDataList) {
        stepData['tutorial_id'] = response['id'];
        await _supabase.from('tutorial_steps').insert(stepData);
      }

      _showSuccess('Tutorial uploaded with ${tutorialSteps.length} steps!');
      _clearTutorialForm();
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() { isUploading = false; uploadProgress = 0; uploadStatus = ''; });
    }
  }

  void _clearTutorialForm() {
    _tutorialTitleEnController.clear();
    _tutorialTitleTlController.clear();
    _tutorialDescEnController.clear();
    _tutorialDescTlController.clear();
    setState(() {
      selectedTutorialPlatform = null;
      _tutorialThumbnailFile = null;
      _tutorialVideoFile = null;
      for (var s in tutorialSteps) s.dispose();
      tutorialSteps.clear();
    });
    _addNewStep();
  }

  void _showError(String msg) => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Row(children: [Icon(Icons.error, color: Colors.red), SizedBox(width: 8), Text('Error')]),
      content: Text(msg),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('OK'))],
    ),
  );

  void _showSuccess(String msg) => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Row(children: [Icon(Icons.check_circle, color: Colors.green), SizedBox(width: 8), Text('Success')]),
      content: Text(msg),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('OK'))],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FF),
      appBar: AppBar(
        title: const Text('Admin Tutorial Manager'),
        backgroundColor: const Color(0xFF3B6EA5),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.format_list_numbered), text: 'Step Tutorial'),
            Tab(icon: Icon(Icons.video_library), text: 'Standalone Video'),
          ],
        ),
      ),
      body: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            children: [_buildStepTutorialTab(), _buildStandaloneVideoTab()],
          ),
          if (isUploading) _buildUploadOverlay(),
        ],
      ),
    );
  }

  Widget _buildUploadOverlay() => Container(
    color: Colors.black54,
    child: Center(
      child: Card(
        margin: const EdgeInsets.all(32),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(value: uploadProgress > 0 ? uploadProgress : null),
              const SizedBox(height: 16),
              Text(uploadStatus, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              if (uploadProgress > 0) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(value: uploadProgress),
                Text('${(uploadProgress * 100).toInt()}%'),
              ],
            ],
          ),
        ),
      ),
    ),
  );

  Widget _buildStepTutorialTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Tutorial Info Card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tutorial Information', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF27445D))),
                  const SizedBox(height: 20),
                  TextField(controller: _tutorialTitleEnController, decoration: InputDecoration(labelText: 'Title (English) *', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  TextField(controller: _tutorialTitleTlController, decoration: InputDecoration(labelText: 'Title (Tagalog) - Optional', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  TextField(controller: _tutorialDescEnController, decoration: InputDecoration(labelText: 'Description (English)', border: OutlineInputBorder()), maxLines: 2),
                  const SizedBox(height: 12),
                  TextField(controller: _tutorialDescTlController, decoration: InputDecoration(labelText: 'Description (Tagalog)', border: OutlineInputBorder()), maxLines: 2),
                  const SizedBox(height: 16),
                  
                  // Platform
                  ElevatedButton.icon(
                    onPressed: () => _showPlatformDialog(),
                    icon: Icon(Icons.devices),
                    label: Text(selectedTutorialPlatform?.replaceAll('_', ' ').toUpperCase() ?? 'Select Platform *'),
                    style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF3B6EA5), foregroundColor: Colors.white, padding: EdgeInsets.all(16)),
                  ),
                  const SizedBox(height: 16),
                  
                  // Thumbnail
                  _buildFilePicker('Tutorial Thumbnail', _tutorialThumbnailFile, 
                    () => _pickFile((f) => _tutorialThumbnailFile = f, ['jpg', 'jpeg', 'png', 'webp']),
                    () => setState(() => _tutorialThumbnailFile = null), true),
                  const SizedBox(height: 12),
                  
                  // Video for whole tutorial
                  _buildFilePicker('Tutorial Video (Optional)', _tutorialVideoFile,
                    () => _pickFile((f) => _tutorialVideoFile = f, ['mp4', 'mov', 'webm']),
                    () => setState(() => _tutorialVideoFile = null), false),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Steps Card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Tutorial Steps (${tutorialSteps.length})', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF27445D))),
                      ElevatedButton.icon(
                        onPressed: _addNewStep,
                        icon: Icon(Icons.add),
                        label: Text('Add Step'),
                        style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF2A9D8F), foregroundColor: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Each step can have an image. Drag to reorder.', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 16),
                  
                  ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: tutorialSteps.length,
                    onReorder: _reorderSteps,
                    itemBuilder: (context, index) => StepCard(
                      key: ValueKey(tutorialSteps[index].id),
                      stepData: tutorialSteps[index],
                      stepNumber: index + 1,
                      onRemove: tutorialSteps.length > 1 ? () => _removeStep(index) : null,
                      onImagePick: () => _pickStepImage(index),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _addNewStep,
                    icon: Icon(Icons.add_circle_outline),
                    label: Text('Add Step ${tutorialSteps.length + 1}'),
                    style: OutlinedButton.styleFrom(foregroundColor: Color(0xFF2A9D8F)),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Upload Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isUploading ? null : _uploadStepTutorial,
              icon: Icon(Icons.cloud_upload),
              label: Text('Upload Tutorial (${tutorialSteps.length} Steps)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF2A9D8F), foregroundColor: Colors.white, padding: EdgeInsets.all(20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildFilePicker(String label, PlatformFile? file, VoidCallback onPick, VoidCallback onClear, bool isImage) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onPick,
                icon: Icon(file != null ? Icons.check_circle : Icons.add, color: file != null ? Colors.green : null),
                label: Text(file?.name ?? 'Select File', overflow: TextOverflow.ellipsis),
                style: OutlinedButton.styleFrom(padding: EdgeInsets.all(12), side: BorderSide(color: file != null ? Colors.green : Colors.grey)),
              ),
            ),
            if (file != null) IconButton(icon: Icon(Icons.close, color: Colors.red), onPressed: onClear),
          ],
        ),
        if (file != null && file.bytes != null && isImage) ...[
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.memory(file.bytes!, height: 100, fit: BoxFit.contain)),
        ],
        if (file != null && !isImage) ...[
          const SizedBox(height: 4),
          Text('${(file.size / 1024 / 1024).toStringAsFixed(2)} MB', style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ],
    );
  }

  void _showPlatformDialog() {
    String? temp = selectedTutorialPlatform;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, setState2) => AlertDialog(
          title: Text('Select Platform'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['google_meet', 'zoom', 'gmail', 'viber', 'whatsapp', 'cliqq', 'facebook', 'general']
                .map((p) => RadioListTile<String>(
                      title: Text(p.replaceAll('_', ' ').toUpperCase()),
                      value: p,
                      groupValue: temp,
                      onChanged: (v) => setState2(() => temp = v),
                    ))
                .toList(),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
            TextButton(onPressed: () { setState(() => selectedTutorialPlatform = temp); Navigator.pop(ctx); }, child: Text('Confirm')),
          ],
        ),
      ),
    );
  }

  Widget _buildStandaloneVideoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Standalone Video', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF27445D))),
              const SizedBox(height: 20),
              TextField(controller: _videoTitleEnController, decoration: InputDecoration(labelText: 'Title (English) *', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: _videoTitleTlController, decoration: InputDecoration(labelText: 'Title (Tagalog)', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: _videoDescEnController, decoration: InputDecoration(labelText: 'Description', border: OutlineInputBorder()), maxLines: 2),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _showCategoryDialog(),
                icon: Icon(Icons.category),
                label: Text(selectedVideoCategory?.toUpperCase() ?? 'Select Category *'),
                style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF3B6EA5), foregroundColor: Colors.white, padding: EdgeInsets.all(16)),
              ),
              const SizedBox(height: 16),
              _buildFilePicker('Video File *', _videoFile, () => _pickFile((f) => _videoFile = f, ['mp4', 'mov', 'webm']), () => setState(() => _videoFile = null), false),
              const SizedBox(height: 12),
              _buildFilePicker('Thumbnail', _videoThumbnailFile, () => _pickFile((f) => _videoThumbnailFile = f, ['jpg', 'jpeg', 'png']), () => setState(() => _videoThumbnailFile = null), true),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isUploading ? null : _uploadStandaloneVideo,
                  icon: Icon(Icons.cloud_upload),
                  label: Text('Upload Video', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF2A9D8F), foregroundColor: Colors.white, padding: EdgeInsets.all(20)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _uploadStandaloneVideo() async {
    if (_videoTitleEnController.text.isEmpty || selectedVideoCategory == null || _videoFile == null) {
      _showError('Please fill required fields'); return;
    }
    setState(() { isUploading = true; uploadStatus = 'Uploading...'; });
    try {
      final videoUrl = await _uploadFile(_videoFile!, 'tutorial-videos');
      String? thumbUrl;
      if (_videoThumbnailFile != null) thumbUrl = await _uploadFile(_videoThumbnailFile!, 'tutorial-thumbnails');
      
      await _supabase.from('videos').insert({
        'title_en': _videoTitleEnController.text.trim(),
        'title_tl': _videoTitleTlController.text.trim(),
        'description_en': _videoDescEnController.text.trim(),
        'category': selectedVideoCategory,
        'video_path': videoUrl,
        'thumbnail_path': thumbUrl,
        'is_published': _isVideoPublished,
        'uploaded_by': _supabase.auth.currentUser?.id,
        'created_at': DateTime.now().toIso8601String(),
      });
      _showSuccess('Video uploaded!');
      _videoTitleEnController.clear(); _videoTitleTlController.clear(); _videoDescEnController.clear();
      setState(() { _videoFile = null; _videoThumbnailFile = null; selectedVideoCategory = null; });
    } catch (e) { _showError('Error: $e'); }
    finally { setState(() { isUploading = false; uploadStatus = ''; }); }
  }

  void _showCategoryDialog() {
    String? temp = selectedVideoCategory;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, setState2) => AlertDialog(
          title: Text('Select Category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['gmeet', 'zoom', 'gmail', 'viber', 'whatsapp', 'facebook', 'general']
                .map((c) => RadioListTile<String>(title: Text(c.toUpperCase()), value: c, groupValue: temp, onChanged: (v) => setState2(() => temp = v)))
                .toList(),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
            TextButton(onPressed: () { setState(() => selectedVideoCategory = temp); Navigator.pop(ctx); }, child: Text('Confirm')),
          ],
        ),
      ),
    );
  }
}

// ============================================
// STEP DATA MODEL (IMAGE ONLY - NO VIDEO)
// ============================================
class TutorialStepData {
  static int _counter = 0;
  late final String id;
  final titleEnController = TextEditingController();
  final titleTlController = TextEditingController();
  final descEnController = TextEditingController();
  final descTlController = TextEditingController();
  final contentEnController = TextEditingController();
  final contentTlController = TextEditingController();
  final tipEnController = TextEditingController();
  final tipTlController = TextEditingController();
  String selectedIcon = 'info';
  Color selectedColor = Colors.blue;
  PlatformFile? imageFile; // Image only - no video per step

  TutorialStepData() { id = 'step_${DateTime.now().microsecondsSinceEpoch}_${++_counter}'; }
  bool isValid() => titleEnController.text.trim().isNotEmpty && descEnController.text.trim().isNotEmpty;
  void dispose() {
    titleEnController.dispose(); titleTlController.dispose();
    descEnController.dispose(); descTlController.dispose();
    contentEnController.dispose(); contentTlController.dispose();
    tipEnController.dispose(); tipTlController.dispose();
  }
}

// ============================================
// STEP CARD WIDGET
// ============================================
class StepCard extends StatefulWidget {
  final TutorialStepData stepData;
  final int stepNumber;
  final VoidCallback? onRemove;
  final VoidCallback onImagePick;

  const StepCard({super.key, required this.stepData, required this.stepNumber, this.onRemove, required this.onImagePick});

  @override
  State<StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<StepCard> {
  bool isExpanded = true;
  final colors = [Colors.blue, Colors.green, Colors.orange, Colors.purple, Colors.teal, Colors.pink, Colors.red, Colors.amber, Colors.indigo, Colors.cyan];

  @override
  Widget build(BuildContext context) {
    final hasImage = widget.stepData.imageFile != null;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: widget.stepData.selectedColor.withOpacity(0.3))),
      child: Column(
        children: [
          // Header
          Container(
            decoration: BoxDecoration(color: widget.stepData.selectedColor.withOpacity(0.1), borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: widget.stepData.selectedColor, child: Text('${widget.stepNumber}', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              title: Text(widget.stepData.titleEnController.text.isEmpty ? 'Step ${widget.stepNumber}' : widget.stepData.titleEnController.text, style: TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: hasImage ? Row(children: [Icon(Icons.image, size: 14, color: Colors.green), SizedBox(width: 4), Text('Image added', style: TextStyle(color: Colors.green, fontSize: 12))]) : Text('Tap to edit'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: Icon(isExpanded ? Icons.expand_less : Icons.expand_more), onPressed: () => setState(() => isExpanded = !isExpanded)),
                  if (widget.onRemove != null) IconButton(icon: Icon(Icons.delete_outline, color: Colors.red), onPressed: widget.onRemove),
                  ReorderableDragStartListener(index: widget.stepNumber - 1, child: Icon(Icons.drag_handle, color: Colors.grey)),
                ],
              ),
              onTap: () => setState(() => isExpanded = !isExpanded),
            ),
          ),
          
          // Content
          if (isExpanded) ...[
            Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // IMAGE PICKER (prominent)
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green.shade200)),
                    child: Column(
                      children: [
                        Row(children: [Icon(Icons.image, color: Colors.green.shade700), SizedBox(width: 8), Text('Step Image', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Spacer(), Container(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(12)), child: Text('Recommended', style: TextStyle(fontSize: 10, color: Colors.orange.shade700, fontWeight: FontWeight.bold)))]),
                        SizedBox(height: 8),
                        Text('Add a screenshot to help seniors understand this step.', style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                        SizedBox(height: 12),
                        Row(children: [
                          Expanded(child: ElevatedButton.icon(onPressed: widget.onImagePick, icon: Icon(hasImage ? Icons.check_circle : Icons.add_photo_alternate), label: Text(hasImage ? 'Change Image' : 'Add Image'), style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white))),
                          if (hasImage) IconButton(icon: Icon(Icons.close, color: Colors.red), onPressed: () => setState(() => widget.stepData.imageFile = null)),
                        ]),
                        if (hasImage && widget.stepData.imageFile!.bytes != null) ...[
                          SizedBox(height: 12),
                          ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.memory(widget.stepData.imageFile!.bytes!, height: 150, fit: BoxFit.contain)),
                        ],
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Text fields
                  TextField(controller: widget.stepData.titleEnController, decoration: InputDecoration(labelText: 'Title (English) *', border: OutlineInputBorder()), onChanged: (_) => setState(() {})),
                  SizedBox(height: 12),
                  TextField(controller: widget.stepData.titleTlController, decoration: InputDecoration(labelText: 'Title (Tagalog)', border: OutlineInputBorder())),
                  SizedBox(height: 12),
                  TextField(controller: widget.stepData.descEnController, decoration: InputDecoration(labelText: 'Description (English) *', border: OutlineInputBorder()), maxLines: 2, onChanged: (_) => setState(() {})),
                  SizedBox(height: 12),
                  TextField(controller: widget.stepData.descTlController, decoration: InputDecoration(labelText: 'Description (Tagalog)', border: OutlineInputBorder()), maxLines: 2),
                  SizedBox(height: 12),
                  TextField(controller: widget.stepData.contentEnController, decoration: InputDecoration(labelText: 'Detailed Content (Optional)', border: OutlineInputBorder()), maxLines: 3),
                  SizedBox(height: 12),
                  TextField(controller: widget.stepData.tipEnController, decoration: InputDecoration(labelText: 'Helpful Tip (Optional)', border: OutlineInputBorder(), filled: true, fillColor: Colors.amber.shade50)),
                  
                  SizedBox(height: 16),
                  
                  // Color picker
                  Text('Step Color:', style: TextStyle(fontWeight: FontWeight.w500)),
                  SizedBox(height: 8),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: colors.map((c) => GestureDetector(
                      onTap: () => setState(() => widget.stepData.selectedColor = c),
                      child: Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: widget.stepData.selectedColor == c ? Colors.black : Colors.grey, width: widget.stepData.selectedColor == c ? 3 : 1)),
                        child: widget.stepData.selectedColor == c ? Icon(Icons.check, color: Colors.white, size: 16) : null,
                      ),
                    )).toList(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}