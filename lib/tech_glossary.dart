import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'providers/font_size_provider.dart';
import 'dashboardsidebar.dart';

// Translations map for Tech Glossary page
class TechGlossaryTranslations {
  static Map<String, Map<String, String>> translations = {
    'Tech Glossary': {
      'English': 'Tech Glossary',
      'Tagalog': 'Talasalitaan ng Teknolohiya',
    },
    'TTS On': {
      'English': 'TTS On',
      'Tagalog': 'TTS Naka-on',
    },
    'No terms found': {
      'English': 'No terms found',
      'Tagalog': 'Walang nakitang termino',
    },
    // Glossary Terms
    'App (Application)': {
      'English': 'App (Application)',
      'Tagalog': 'App (Aplikasyon)',
    },
    'Browser': {
      'English': 'Browser',
      'Tagalog': 'Browser',
    },
    'Click / Tap': {
      'English': 'Click / Tap',
      'Tagalog': 'I-click / I-tap',
    },
    'Computer': {
      'English': 'Computer',
      'Tagalog': 'Computer',
    },
    'Delete': {
      'English': 'Delete',
      'Tagalog': 'I-delete',
    },
    'Email': {
      'English': 'Email',
      'Tagalog': 'Email',
    },
    'File': {
      'English': 'File',
      'Tagalog': 'File',
    },
    'GPS (Global Positioning System)': {
      'English': 'GPS (Global Positioning System)',
      'Tagalog': 'GPS (Global Positioning System)',
    },
    'Help Button': {
      'English': 'Help Button',
      'Tagalog': 'Help Button',
    },
    'Internet': {
      'English': 'Internet',
      'Tagalog': 'Internet',
    },
    'JPEG': {
      'English': 'JPEG',
      'Tagalog': 'JPEG',
    },
    'Keyboard': {
      'English': 'Keyboard',
      'Tagalog': 'Keyboard',
    },
    'Link': {
      'English': 'Link',
      'Tagalog': 'Link',
    },
    'Menu': {
      'English': 'Menu',
      'Tagalog': 'Menu',
    },
    'Network': {
      'English': 'Network',
      'Tagalog': 'Network',
    },
    'Online': {
      'English': 'Online',
      'Tagalog': 'Online',
    },
    'Password': {
      'English': 'Password',
      'Tagalog': 'Password',
    },
    'QR Code': {
      'English': 'QR Code',
      'Tagalog': 'QR Code',
    },
    'Router': {
      'English': 'Router',
      'Tagalog': 'Router',
    },
    'Save': {
      'English': 'Save',
      'Tagalog': 'I-save',
    },
    'Search': {
      'English': 'Search',
      'Tagalog': 'Maghanap',
    },
    'Settings': {
      'English': 'Settings',
      'Tagalog': 'Mga Setting',
    },
    'Smartphone': {
      'English': 'Smartphone',
      'Tagalog': 'Smartphone',
    },
    'Tech Support': {
      'English': 'Tech Support',
      'Tagalog': 'Tech Support',
    },
    'Upload': {
      'English': 'Upload',
      'Tagalog': 'Mag-upload',
    },
    'Video Call': {
      'English': 'Video Call',
      'Tagalog': 'Video Call',
    },
    'WiFi': {
      'English': 'WiFi',
      'Tagalog': 'WiFi',
    },
    'XML': {
      'English': 'XML',
      'Tagalog': 'XML',
    },
    'YouTube': {
      'English': 'YouTube',
      'Tagalog': 'YouTube',
    },
    'Zoom': {
      'English': 'Zoom',
      'Tagalog': 'Zoom',
    },
    // Definitions
    'A program on your phone or tablet that helps you do specific tasks, like sending messages or watching videos.':
        {
      'English':
          'A program on your phone or tablet that helps you do specific tasks, like sending messages or watching videos.',
      'Tagalog':
          'Isang programa sa iyong phone o tablet na tumutulong sa iyo na gumawa ng mga partikular na gawain, tulad ng pagpapadala ng mga mensahe o panonood ng mga video.',
    },
    'Software used to access websites on the internet, like Chrome, Safari, or Firefox.':
        {
      'English':
          'Software used to access websites on the internet, like Chrome, Safari, or Firefox.',
      'Tagalog':
          'Software na ginagamit para mag-access ng mga website sa internet, tulad ng Chrome, Safari, o Firefox.',
    },
    'Click – Pressing a button on a computer mouse. Tap – Touching the screen with your finger on a phone or tablet.':
        {
      'English':
          'Click – Pressing a button on a computer mouse. Tap – Touching the screen with your finger on a phone or tablet.',
      'Tagalog':
          'I-click – Ang pagpindot ng button sa computer mouse. I-tap – Ang paghawak sa screen gamit ang iyong daliri sa phone o tablet.',
    },
    'A machine used to browse the internet, type documents, watch videos, and more.':
        {
      'English':
          'A machine used to browse the internet, type documents, watch videos, and more.',
      'Tagalog':
          'Isang makina na ginagamit para mag-browse sa internet, mag-type ng mga dokumento, manood ng mga video, at iba pa.',
    },
    'To remove something from your device or app.': {
      'English': 'To remove something from your device or app.',
      'Tagalog': 'Ang pag-alis ng isang bagay mula sa iyong device o app.',
    },
    'A way to send and receive digital letters over the internet.': {
      'English': 'A way to send and receive digital letters over the internet.',
      'Tagalog':
          'Isang paraan para magpadala at makatanggap ng digital na mga liham sa internet.',
    },
    'A digital document, picture, or other data stored on a computer or mobile device.':
        {
      'English':
          'A digital document, picture, or other data stored on a computer or mobile device.',
      'Tagalog':
          'Isang digital na dokumento, larawan, o ibang data na naka-imbak sa computer o mobile device.',
    },
    'Technology that uses satellites to find your exact location on Earth, used in maps and navigation apps.':
        {
      'English':
          'Technology that uses satellites to find your exact location on Earth, used in maps and navigation apps.',
      'Tagalog':
          'Teknolohiya na gumagamit ng mga satellite para hanapin ang iyong eksaktong lokasyon sa Earth, ginagamit sa mga mapa at navigation apps.',
    },
    'A button you press when you need help or want to ask a question in the app.':
        {
      'English':
          'A button you press when you need help or want to ask a question in the app.',
      'Tagalog':
          'Isang button na pipindutin mo kapag kailangan mo ng tulong o gusto mong magtanong sa app.',
    },
    'A network that connects computers and phones to websites and apps all over the world.':
        {
      'English':
          'A network that connects computers and phones to websites and apps all over the world.',
      'Tagalog':
          'Isang network na nag-uugnay ng mga computer at phone sa mga website at apps sa buong mundo.',
    },
    'A common file format used for photos and images that compresses the file to make it smaller.':
        {
      'English':
          'A common file format used for photos and images that compresses the file to make it smaller.',
      'Tagalog':
          'Isang karaniwang file format na ginagamit para sa mga litrato at imahe na nag-compress ng file para gawing mas maliit.',
    },
    'The set of buttons you use to type on a computer or the digital version that appears on your phone screen.':
        {
      'English':
          'The set of buttons you use to type on a computer or the digital version that appears on your phone screen.',
      'Tagalog':
          'Ang set ng mga button na ginagamit mo para mag-type sa computer o ang digital na bersyon na lumalabas sa screen ng iyong phone.',
    },
    'Text or an image you can click or tap that takes you to another webpage or section.':
        {
      'English':
          'Text or an image you can click or tap that takes you to another webpage or section.',
      'Tagalog':
          'Teksto o imahe na maaari mong i-click o i-tap na magdadala sa iyo sa ibang webpage o seksyon.',
    },
    'A list of options or commands you can select in an app or website.': {
      'English':
          'A list of options or commands you can select in an app or website.',
      'Tagalog':
          'Isang listahan ng mga opsyon o mga command na maaari mong piliin sa isang app o website.',
    },
    'A system that connects computers and devices together, like WiFi or cellular data.':
        {
      'English':
          'A system that connects computers and devices together, like WiFi or cellular data.',
      'Tagalog':
          'Isang sistema na nag-uugnay ng mga computer at devices, tulad ng WiFi o cellular data.',
    },
    'Being connected to the internet and able to access websites and services.':
        {
      'English':
          'Being connected to the internet and able to access websites and services.',
      'Tagalog':
          'Ang pagkakakonekta sa internet at kakayahang mag-access ng mga website at serbisyo.',
    },
    'A secret word or phrase that keeps your accounts safe. Only you should know it!':
        {
      'English':
          'A secret word or phrase that keeps your accounts safe. Only you should know it!',
      'Tagalog':
          'Isang lihim na salita o parirala na nagpapanatili ng iyong mga account na ligtas. Ikaw lang ang dapat makakaalam nito!',
    },
    'A square-shaped barcode that can be scanned with your phone camera to open a website or app.':
        {
      'English':
          'A square-shaped barcode that can be scanned with your phone camera to open a website or app.',
      'Tagalog':
          'Isang parisukat na barcode na maaaring i-scan gamit ang camera ng iyong phone para buksan ang isang website o app.',
    },
    'A device that allows multiple computers and phones to connect to the internet at the same time.':
        {
      'English':
          'A device that allows multiple computers and phones to connect to the internet at the same time.',
      'Tagalog':
          'Isang device na nagpapahintulot sa maraming computers at phones na kumonekta sa internet nang sabay-sabay.',
    },
    'To keep your work or information so you can look at it again later.': {
      'English':
          'To keep your work or information so you can look at it again later.',
      'Tagalog':
          'Ang pag-iingat ng iyong trabaho o impormasyon para tingnan mo muli sa ibang pagkakataon.',
    },
    'To look for something on your phone, computer, or the internet.': {
      'English':
          'To look for something on your phone, computer, or the internet.',
      'Tagalog':
          'Ang paghahanap ng isang bagay sa iyong phone, computer, o sa internet.',
    },
    'A place in your phone, computer, or app where you can change how things work.':
        {
      'English':
          'A place in your phone, computer, or app where you can change how things work.',
      'Tagalog':
          'Isang lugar sa iyong phone, computer, o app kung saan maaari mong baguhin kung paano gumagana ang mga bagay.',
    },
    'A phone that can connect to the internet and run apps, take pictures, and do many things a computer can do.':
        {
      'English':
          'A phone that can connect to the internet and run apps, take pictures, and do many things a computer can do.',
      'Tagalog':
          'Isang phone na maaaring kumonekta sa internet at magpatakbo ng apps, kumuha ng mga larawan, at gumawa ng maraming bagay na magagawa ng computer.',
    },
    'People who help you fix problems with your computer, phone, or apps.': {
      'English':
          'People who help you fix problems with your computer, phone, or apps.',
      'Tagalog':
          'Mga taong tumutulong sa iyo na ayusin ang mga problema sa iyong computer, phone, o apps.',
    },
    'To send files, photos, or videos from your device to the internet or another service.':
        {
      'English':
          'To send files, photos, or videos from your device to the internet or another service.',
      'Tagalog':
          'Ang pagpapadala ng mga file, larawan, o video mula sa iyong device sa internet o iba pang serbisyo.',
    },
    'A call where you can see and talk to someone using your camera and internet.':
        {
      'English':
          'A call where you can see and talk to someone using your camera and internet.',
      'Tagalog':
          'Isang tawag kung saan makikita mo at makakausap ang isang tao gamit ang iyong camera at internet.',
    },
    'A wireless way to connect your devices to the internet without using cables.':
        {
      'English':
          'A wireless way to connect your devices to the internet without using cables.',
      'Tagalog':
          'Isang wireless na paraan para ikonekta ang iyong mga device sa internet nang walang gumagamit ng mga kable.',
    },
    'A formatting language used to structure data on websites and in apps.': {
      'English':
          'A formatting language used to structure data on websites and in apps.',
      'Tagalog':
          'Isang formatting language na ginagamit para sa istruktura ng data sa mga website at sa mga apps.',
    },
    'A website and app where you can watch, create, and share videos.': {
      'English':
          'A website and app where you can watch, create, and share videos.',
      'Tagalog':
          'Isang website at app kung saan maaari kang manood, lumikha, at magbahagi ng mga video.',
    },
    'A video calling app used for meetings, classes, and talking with friends and family online.':
        {
      'English':
          'A video calling app used for meetings, classes, and talking with friends and family online.',
      'Tagalog':
          'Isang video calling app na ginagamit para sa mga meeting, klase, at pakikipag-usap sa mga kaibigan at pamilya online.',
    },
  };

  static String translate(String key, String language) {
    return translations[key]?[language] ?? key;
  }
}

class TechGlossaryPage extends StatefulWidget {
  const TechGlossaryPage({super.key});

  @override
  State<TechGlossaryPage> createState() => _TechGlossaryPageState();
}

class _TechGlossaryPageState extends State<TechGlossaryPage> {
  final FlutterTts _tts = FlutterTts();
  final supabase = Supabase.instance.client;
  String? _activeLetterFilter;
  bool _isPlaying = false;
  String? _playingTerm;
  bool _isTtsEnabled = false;
  String _selectedLanguage = 'English';

  // Helper method to get translated text
  String t(String key) {
    return TechGlossaryTranslations.translate(key, _selectedLanguage);
  }

  @override
  void initState() {
    super.initState();
    _loadUserPreferences();
    _initTts();
  }

  // Load both TTS and language preferences
  Future<void> _loadUserPreferences() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final response = await supabase
            .from('users')
            .select('tts_enabled, preferred_language')
            .eq('id', user.id)
            .single();

        String fetchedLanguage = response['preferred_language'] ?? 'English';
        if (fetchedLanguage != 'English' && fetchedLanguage != 'Tagalog') {
          fetchedLanguage = 'English';
        }

        setState(() {
          _isTtsEnabled = response['tts_enabled'] ?? false;
          _selectedLanguage = fetchedLanguage;
        });
      }
    } catch (e) {
      print('Error loading user preferences: $e');
    }
  }

  void _initTts() async {
    await _tts.setLanguage("en-US");
    await _tts.setPitch(1.0);
    _tts.setCompletionHandler(() {
      setState(() {
        _isPlaying = false;
        _playingTerm = null;
      });
    });
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _speakDefinition(String term, String definition) async {
    if (_isPlaying) {
      await _tts.stop();

      if (_playingTerm == term) {
        setState(() {
          _isPlaying = false;
          _playingTerm = null;
        });
        return;
      }
    }

    setState(() {
      _isPlaying = true;
      _playingTerm = term;
    });

    await _tts.speak(definition);
  }

  // Get translated glossary data
  List<Map<String, String>> getGlossaryData() {
    return glossaryData.map((entry) {
      return {
        'term': t(entry['term']!),
        'definition': t(entry['definition']!),
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return SidebarLayoutWrapper(
      currentPage: '/techglossary',
      pageTitle: t('Tech Glossary'),
      child: Stack(
        children: [
          _buildGlossaryList(),
          // TTS Indicator when enabled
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
  }

  Widget _buildGlossaryList() {
    final translatedGlossary = getGlossaryData();
    Map<String, List<Map<String, String>>> groupedGlossary = {};

    for (var entry in translatedGlossary) {
      final letter = entry['term']![0].toUpperCase();
      if (!groupedGlossary.containsKey(letter)) {
        groupedGlossary[letter] = [];
      }
      groupedGlossary[letter]!.add(entry);
    }

    final List<String> availableLetters = groupedGlossary.keys.toList()..sort();

    return Row(
      children: [
        _buildAlphabetSidebar(availableLetters),
        Expanded(
          child: _activeLetterFilter != null
              ? _buildFilteredList(groupedGlossary)
              : _buildFullGlossaryList(groupedGlossary, availableLetters),
        ),
      ],
    );
  }

  Widget _buildAlphabetSidebar(List<String> availableLetters) {
    return Container(
      width: 40,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: ListView.builder(
        itemCount: 26,
        itemBuilder: (context, index) {
          String letter = String.fromCharCode(65 + index);
          bool isAvailable = availableLetters.contains(letter);
          bool isActive = letter == _activeLetterFilter;

          return InkWell(
            onTap: isAvailable
                ? () => setState(() {
                      _activeLetterFilter = isActive ? null : letter;
                    })
                : null,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: isActive
                    ? Theme.of(context).colorScheme.primaryContainer
                    : null,
                borderRadius: BorderRadius.circular(4),
              ),
              alignment: Alignment.center,
              child: Text(
                letter,
                style: TextStyle(
                  fontWeight: isAvailable ? FontWeight.bold : FontWeight.normal,
                  color: isAvailable
                      ? (isActive
                          ? Theme.of(context).colorScheme.primary
                          : null)
                      : Colors.grey[400],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilteredList(
    Map<String, List<Map<String, String>>> groupedGlossary,
  ) {
    if (_activeLetterFilter == null ||
        !groupedGlossary.containsKey(_activeLetterFilter)) {
      return Center(child: Text(t('No terms found')));
    }

    final terms = groupedGlossary[_activeLetterFilter]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _activeLetterFilter!,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: terms.length,
            itemBuilder: (context, index) {
              final term = terms[index]['term']!;
              final definition = terms[index]['definition']!;
              final isPlaying = _isPlaying && _playingTerm == term;

              return _buildGlossaryCard(term, definition, isPlaying);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFullGlossaryList(
    Map<String, List<Map<String, String>>> groupedGlossary,
    List<String> sortedLetters,
  ) {
    return ListView.builder(
      itemCount: sortedLetters.length,
      itemBuilder: (context, letterIndex) {
        final letter = sortedLetters[letterIndex];
        final terms = groupedGlossary[letter]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            ...terms.map((entry) {
              final term = entry['term']!;
              final definition = entry['definition']!;
              final isPlaying = _isPlaying && _playingTerm == term;

              return _buildGlossaryCard(term, definition, isPlaying);
            }).toList(),
          ],
        );
      },
    );
  }

  Widget _buildGlossaryCard(String term, String definition, bool isPlaying) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    term,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    isPlaying ? Icons.stop : Icons.volume_up,
                    color: isPlaying
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey[600],
                  ),
                  onPressed: () => _speakDefinition(term, definition),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(definition, style: TextStyle(color: Colors.grey[800])),
          ],
        ),
      ),
    );
  }
}

// Original glossary data (untranslated)
final List<Map<String, String>> glossaryData = [
  {
    'term': 'App (Application)',
    'definition':
        'A program on your phone or tablet that helps you do specific tasks, like sending messages or watching videos.',
  },
  {
    'term': 'Browser',
    'definition':
        'Software used to access websites on the internet, like Chrome, Safari, or Firefox.',
  },
  {
    'term': 'Click / Tap',
    'definition':
        'Click – Pressing a button on a computer mouse. Tap – Touching the screen with your finger on a phone or tablet.',
  },
  {
    'term': 'Computer',
    'definition':
        'A machine used to browse the internet, type documents, watch videos, and more.',
  },
  {
    'term': 'Delete',
    'definition': 'To remove something from your device or app.',
  },
  {
    'term': 'Email',
    'definition':
        'A way to send and receive digital letters over the internet.',
  },
  {
    'term': 'File',
    'definition':
        'A digital document, picture, or other data stored on a computer or mobile device.',
  },
  {
    'term': 'GPS (Global Positioning System)',
    'definition':
        'Technology that uses satellites to find your exact location on Earth, used in maps and navigation apps.',
  },
  {
    'term': 'Help Button',
    'definition':
        'A button you press when you need help or want to ask a question in the app.',
  },
  {
    'term': 'Internet',
    'definition':
        'A network that connects computers and phones to websites and apps all over the world.',
  },
  {
    'term': 'JPEG',
    'definition':
        'A common file format used for photos and images that compresses the file to make it smaller.',
  },
  {
    'term': 'Keyboard',
    'definition':
        'The set of buttons you use to type on a computer or the digital version that appears on your phone screen.',
  },
  {
    'term': 'Link',
    'definition':
        'Text or an image you can click or tap that takes you to another webpage or section.',
  },
  {
    'term': 'Menu',
    'definition':
        'A list of options or commands you can select in an app or website.',
  },
  {
    'term': 'Network',
    'definition':
        'A system that connects computers and devices together, like WiFi or cellular data.',
  },
  {
    'term': 'Online',
    'definition':
        'Being connected to the internet and able to access websites and services.',
  },
  {
    'term': 'Password',
    'definition':
        'A secret word or phrase that keeps your accounts safe. Only you should know it!',
  },
  {
    'term': 'QR Code',
    'definition':
        'A square-shaped barcode that can be scanned with your phone camera to open a website or app.',
  },
  {
    'term': 'Router',
    'definition':
        'A device that allows multiple computers and phones to connect to the internet at the same time.',
  },
  {
    'term': 'Save',
    'definition':
        'To keep your work or information so you can look at it again later.',
  },
  {
    'term': 'Search',
    'definition':
        'To look for something on your phone, computer, or the internet.',
  },
  {
    'term': 'Settings',
    'definition':
        'A place in your phone, computer, or app where you can change how things work.',
  },
  {
    'term': 'Smartphone',
    'definition':
        'A phone that can connect to the internet and run apps, take pictures, and do many things a computer can do.',
  },
  {
    'term': 'Tech Support',
    'definition':
        'People who help you fix problems with your computer, phone, or apps.',
  },
  {
    'term': 'Upload',
    'definition':
        'To send files, photos, or videos from your device to the internet or another service.',
  },
  {
    'term': 'Video Call',
    'definition':
        'A call where you can see and talk to someone using your camera and internet.',
  },
  {
    'term': 'WiFi',
    'definition':
        'A wireless way to connect your devices to the internet without using cables.',
  },
  {
    'term': 'XML',
    'definition':
        'A formatting language used to structure data on websites and in apps.',
  },
  {
    'term': 'YouTube',
    'definition':
        'A website and app where you can watch, create, and share videos.',
  },
  {
    'term': 'Zoom',
    'definition':
        'A video calling app used for meetings, classes, and talking with friends and family online.',
  },
];
