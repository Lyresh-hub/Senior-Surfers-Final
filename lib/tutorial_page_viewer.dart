import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'providers/font_size_provider.dart';
import 'services/tts_service.dart';

class TutorialViewerPage extends StatefulWidget {
  final String tutorialId;

  const TutorialViewerPage({super.key, required this.tutorialId});

  @override
  State<TutorialViewerPage> createState() => _TutorialViewerPageState();
}

class _TutorialViewerPageState extends State<TutorialViewerPage> {
  final _supabase = Supabase.instance.client;
  final PageController _pageController = PageController();

  Map<String, dynamic>? tutorial;
  List<Map<String, dynamic>> steps = [];
  bool isLoading = true;
  int currentStep = 0;
  bool _isTtsEnabled = false;
  String _currentLanguage = 'English';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _fetchTutorialWithSteps();
  }

  @override
  void dispose() {
    _pageController.dispose();
    TTSService().stop();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user != null) {
        final response = await _supabase
            .from('users')
            .select('preferred_language, tts_enabled')
            .eq('id', user.id)
            .single();

        if (mounted) {
          setState(() {
            _currentLanguage = response['preferred_language'] ?? 'English';
            _isTtsEnabled = response['tts_enabled'] ?? false;
          });
        }
      }
    } catch (e) {
      print('Error loading preferences: $e');
    }
  }

  Future<void> _fetchTutorialWithSteps() async {
    setState(() => isLoading = true);

    try {
      // Fetch tutorial
      final tutorialResponse = await _supabase
          .from('tutorials')
          .select()
          .eq('id', widget.tutorialId)
          .single();

      // Fetch steps
      final stepsResponse = await _supabase
          .from('tutorial_steps')
          .select()
          .eq('tutorial_id', widget.tutorialId)
          .order('step_number', ascending: true);

      setState(() {
        tutorial = tutorialResponse;
        steps = List<Map<String, dynamic>>.from(stepsResponse);
        isLoading = false;
      });

      // Auto-read first step if TTS is enabled
      if (_isTtsEnabled && steps.isNotEmpty) {
        _speakCurrentStep();
      }
    } catch (e) {
      print('Error fetching tutorial: $e');
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading tutorial: $e')),
        );
      }
    }
  }

  String _getLocalizedText(Map<String, dynamic> data, String field) {
    if (_currentLanguage == 'Tagalog') {
      return data['${field}_tl']?.toString().isNotEmpty == true
          ? data['${field}_tl']
          : data['${field}_en'] ?? '';
    }
    return data['${field}_en'] ?? '';
  }

  Future<void> _speakCurrentStep() async {
    if (!_isTtsEnabled || steps.isEmpty || currentStep >= steps.length) return;

    final step = steps[currentStep];
    final title = _getLocalizedText(step, 'title');
    final description = _getLocalizedText(step, 'description');
    final content = _getLocalizedText(step, 'content');
    final tip = _getLocalizedText(step, 'helpful_tip');

    String textToSpeak = 'Step ${currentStep + 1}: $title. $description';
    if (content.isNotEmpty) textToSpeak += ' $content';
    if (tip.isNotEmpty) textToSpeak += ' Tip: $tip';

    await TTSService().speak(textToSpeak);
  }

  void _goToStep(int stepIndex) {
    if (stepIndex >= 0 && stepIndex < steps.length) {
      _pageController.animateToPage(
        stepIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _nextStep() {
    if (currentStep < steps.length - 1) {
      _goToStep(currentStep + 1);
    }
  }

  void _previousStep() {
    if (currentStep > 0) {
      _goToStep(currentStep - 1);
    }
  }

  double _getFontSize(BuildContext context, {double multiplier = 1.0}) {
    try {
      return Provider.of<FontSizeProvider>(context, listen: false).fontSize * multiplier;
    } catch (e) {
      return 16.0 * multiplier;
    }
  }

  Color _getStepColor(Map<String, dynamic> step) {
    final colorValue = step['color_value'];
    if (colorValue != null) {
      return Color(colorValue);
    }
    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : tutorial == null
              ? _buildErrorState()
              : _buildContent(),
      bottomNavigationBar: !isLoading && steps.isNotEmpty ? _buildBottomNav() : null,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final title = tutorial != null ? _getLocalizedText(tutorial!, 'title') : 'Tutorial';
    
    return AppBar(
      backgroundColor: const Color(0xFF27445D),
      foregroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
          if (steps.isNotEmpty)
            Text('Step ${currentStep + 1} of ${steps.length}', style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.8))),
        ],
      ),
      actions: [
        // TTS toggle
        IconButton(
          icon: Icon(_isTtsEnabled ? Icons.volume_up : Icons.volume_off),
          onPressed: () {
            setState(() => _isTtsEnabled = !_isTtsEnabled);
            if (_isTtsEnabled) {
              _speakCurrentStep();
            } else {
              TTSService().stop();
            }
          },
          tooltip: _isTtsEnabled ? 'Disable audio' : 'Enable audio',
        ),
        // Replay audio
        if (_isTtsEnabled)
          IconButton(
            icon: const Icon(Icons.replay),
            onPressed: _speakCurrentStep,
            tooltip: 'Replay audio',
          ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text('Tutorial not found', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Go Back'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (steps.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hourglass_empty, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text('No steps available', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Progress indicator
        _buildProgressIndicator(),

        // Step content
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() => currentStep = index);
              if (_isTtsEnabled) _speakCurrentStep();
            },
            itemCount: steps.length,
            itemBuilder: (context, index) => _buildStepContent(steps[index], index),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Column(
        children: [
          // Step dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(steps.length, (index) {
              final isActive = index == currentStep;
              final isCompleted = index < currentStep;
              final stepColor = _getStepColor(steps[index]);

              return GestureDetector(
                onTap: () => _goToStep(index),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isActive ? 32 : 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: isActive ? stepColor : (isCompleted ? stepColor.withOpacity(0.5) : Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (currentStep + 1) / steps.length,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(_getStepColor(steps[currentStep])),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent(Map<String, dynamic> step, int index) {
    final stepColor = _getStepColor(step);
    final title = _getLocalizedText(step, 'title');
    final description = _getLocalizedText(step, 'description');
    final content = _getLocalizedText(step, 'content');
    final tip = _getLocalizedText(step, 'helpful_tip');
    final imageUrl = step['image_url'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: stepColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: stepColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: stepColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(fontSize: _getFontSize(context, multiplier: 1.3), fontWeight: FontWeight.bold, color: const Color(0xFF27445D)),
                      ),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(description, style: TextStyle(fontSize: _getFontSize(context, multiplier: 0.95), color: Colors.grey.shade700)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Step image
          if (imageUrl != null && imageUrl.isNotEmpty)
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 300),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (_, __) => Container(
                    height: 200,
                    color: Colors.grey.shade100,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    height: 200,
                    color: Colors.grey.shade100,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_not_supported, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        Text('Image not available', style: TextStyle(color: Colors.grey.shade500)),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Detailed content
          if (content.isNotEmpty) ...[
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                content,
                style: TextStyle(fontSize: _getFontSize(context), color: Colors.grey.shade800, height: 1.6),
              ),
            ),
          ],

          // Helpful tip
          if (tip.isNotEmpty) ...[
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb, color: Colors.amber.shade700, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentLanguage == 'Tagalog' ? 'Tip' : 'Helpful Tip',
                          style: TextStyle(fontSize: _getFontSize(context, multiplier: 0.9), fontWeight: FontWeight.bold, color: Colors.amber.shade800),
                        ),
                        const SizedBox(height: 4),
                        Text(tip, style: TextStyle(fontSize: _getFontSize(context, multiplier: 0.95), color: Colors.amber.shade900, height: 1.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 100), // Space for bottom nav
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final isFirstStep = currentStep == 0;
    final isLastStep = currentStep == steps.length - 1;
    final stepColor = _getStepColor(steps[currentStep]);

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, -2))],
      ),
      child: Row(
        children: [
          // Previous button
          Expanded(
            child: ElevatedButton.icon(
              onPressed: isFirstStep ? null : _previousStep,
              icon: const Icon(Icons.arrow_back),
              label: Text(_currentLanguage == 'Tagalog' ? 'Bumalik' : 'Previous'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade200,
                foregroundColor: Colors.grey.shade700,
                disabledBackgroundColor: Colors.grey.shade100,
                disabledForegroundColor: Colors.grey.shade400,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Next / Finish button
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: isLastStep ? () => _completeTutorial() : _nextStep,
              icon: Icon(isLastStep ? Icons.check_circle : Icons.arrow_forward),
              label: Text(
                isLastStep
                    ? (_currentLanguage == 'Tagalog' ? 'Tapos Na!' : 'Finish!')
                    : (_currentLanguage == 'Tagalog' ? 'Susunod' : 'Next'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isLastStep ? Colors.green : stepColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _completeTutorial() {
    TTSService().stop();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.celebration, color: Colors.amber.shade600, size: 32),
            const SizedBox(width: 12),
            Text(_currentLanguage == 'Tagalog' ? 'Binabati Kita!' : 'Congratulations!'),
          ],
        ),
        content: Text(
          _currentLanguage == 'Tagalog'
              ? 'Natapos mo na ang tutorial na ito!'
              : 'You have completed this tutorial!',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _goToStep(0); // Restart
            },
            child: Text(_currentLanguage == 'Tagalog' ? 'Ulitin' : 'Restart'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop(); // Go back to tutorials list
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text(_currentLanguage == 'Tagalog' ? 'Tapos Na' : 'Done', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}