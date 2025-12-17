// File: services/translation_service.dart
// Centralized translation service for the entire app

class TranslationService {
  // Singleton pattern
  static final TranslationService _instance = TranslationService._internal();
  factory TranslationService() => _instance;
  TranslationService._internal();

  // Central translations map - all app translations in one place
  static final Map<String, Map<String, String>> _translations = {
    // Common/Shared translations
    'Settings': {'English': 'Settings', 'Tagalog': 'Mga Setting'},
    'Loading...': {'English': 'Loading...', 'Tagalog': 'Nag-loload...'},
    'Save': {'English': 'Save', 'Tagalog': 'I-save'},
    'Cancel': {'English': 'Cancel', 'Tagalog': 'Kanselahin'},
    'Back': {'English': 'Back', 'Tagalog': 'Bumalik'},
    'Next': {'English': 'Next', 'Tagalog': 'Susunod'},
    'Close': {'English': 'Close', 'Tagalog': 'Isara'},
    'Edit': {'English': 'Edit', 'Tagalog': 'I-edit'},
    'Delete': {'English': 'Delete', 'Tagalog': 'Tanggalin'},
    'Confirm': {'English': 'Confirm', 'Tagalog': 'Kumpirmahin'},
    'Yes': {'English': 'Yes', 'Tagalog': 'Oo'},
    'No': {'English': 'No', 'Tagalog': 'Hindi'},
    'Error': {'English': 'Error', 'Tagalog': 'Error'},
    'Success': {'English': 'Success', 'Tagalog': 'Tagumpay'},

    // Account/Settings Page
    'Account Details': {
      'English': 'Account Details',
      'Tagalog': 'Mga Detalye ng Account'
    },
    'First Name': {'English': 'First Name', 'Tagalog': 'Pangalan'},
    'Last Name': {'English': 'Last Name', 'Tagalog': 'Apelyido'},
    'Phone': {'English': 'Phone', 'Tagalog': 'Telepono'},
    'Email': {'English': 'Email', 'Tagalog': 'Email'},
    'Sign Out': {'English': 'Sign Out', 'Tagalog': 'Mag-sign Out'},
    'Are you sure you want to sign out?': {
      'English': 'Are you sure you want to sign out?',
      'Tagalog': 'Sigurado ka bang gusto mong mag-sign out?'
    },
    'Tap to change photo': {
      'English': 'Tap to change photo',
      'Tagalog': 'I-tap para palitan ang larawan'
    },
    'Choose Photo Source': {
      'English': 'Choose Photo Source',
      'Tagalog': 'Pumili ng Pinagmulan ng Larawan'
    },
    'Gallery': {'English': 'Gallery', 'Tagalog': 'Gallery'},
    'Camera': {'English': 'Camera', 'Tagalog': 'Camera'},
    'Profile picture updated successfully': {
      'English': 'Profile picture updated successfully',
      'Tagalog': 'Matagumpay na na-update ang profile picture'
    },
    'Error updating profile picture': {
      'English': 'Error updating profile picture',
      'Tagalog': 'Error sa pag-update ng profile picture'
    },
    'Profile updated successfully!': {
      'English': 'Profile updated successfully!',
      'Tagalog': 'Matagumpay na na-update ang profile!'
    },
    'Not set': {'English': 'Not set', 'Tagalog': 'Hindi nakatakda'},

    // Language Settings
    'Language / Wika': {
      'English': 'Language / Wika',
      'Tagalog': 'Wika / Language'
    },
    'Choose your preferred language': {
      'English': 'Choose your preferred language',
      'Tagalog': 'Pumili ng iyong gustong wika'
    },
    'English': {'English': 'English', 'Tagalog': 'English'},
    'Tagalog': {'English': 'Tagalog', 'Tagalog': 'Tagalog'},
    'Language changed to English': {
      'English': 'Language changed to English',
      'Tagalog': 'Binago ang wika sa English'
    },
    'Wika ay binago sa Tagalog': {
      'English': 'Language changed to Tagalog',
      'Tagalog': 'Wika ay binago sa Tagalog'
    },
    'Changing language...': {
      'English': 'Changing language...',
      'Tagalog': 'Binabago ang wika...'
    },
    'Error saving language preference': {
      'English': 'Error saving language preference',
      'Tagalog': 'Error sa pag-save ng preferred na wika'
    },

    // TTS (Text to Speech) Settings
    'Read Text Aloud': {
      'English': 'Read Text Aloud',
      'Tagalog': 'Basahin ang Teksto'
    },
    'Text will be read aloud when you long press on content': {
      'English': 'Text will be read aloud when you long press on content',
      'Tagalog': 'Babasahin ang teksto kapag matagal mong pinindot ang content'
    },
    'Enable to have text read aloud throughout the app': {
      'English': 'Enable to have text read aloud throughout the app',
      'Tagalog': 'I-enable para basahin ang teksto sa buong app'
    },
    'Test Voice': {'English': 'Test Voice', 'Tagalog': 'Subukan ang Boses'},
    'Text to speech enabled': {
      'English': 'Text to speech enabled',
      'Tagalog': 'Naka-enable ang text to speech'
    },
    'Text to speech disabled': {
      'English': 'Text to speech disabled',
      'Tagalog': 'Naka-disable ang text to speech'
    },
    'TTS On': {'English': 'TTS On', 'Tagalog': 'TTS Naka-on'},
    'Reading: ': {'English': 'Reading: ', 'Tagalog': 'Binabasa: '},
    'Enable "Read Text Aloud" above to use this feature': {
      'English': 'Enable "Read Text Aloud" above to use this feature',
      'Tagalog':
          'I-enable ang "Basahin ang Teksto" sa itaas para gamitin ang feature na ito'
    },
    'Disable text to speech': {
      'English': 'Disable text to speech',
      'Tagalog': 'I-disable ang text to speech'
    },
    'Enable text to speech': {
      'English': 'Enable text to speech',
      'Tagalog': 'I-enable ang text to speech'
    },
    'Stop Reading': {
      'English': 'Stop Reading',
      'Tagalog': 'Ihinto ang Pagbasa'
    },
    'Read This Step Aloud': {
      'English': 'Read This Step Aloud',
      'Tagalog': 'Basahin ang Hakbang na Ito'
    },

    // Font Size Settings
    'Text Size': {'English': 'Text Size', 'Tagalog': 'Laki ng Teksto'},
    'Applied!': {'English': 'Applied!', 'Tagalog': 'Na-apply na!'},
    'Font size applied to entire app!': {
      'English': 'Font size applied to entire app!',
      'Tagalog': 'Laki ng font ay na-apply na sa buong app!'
    },
    'Sample text: This shows how text appears throughout the app.': {
      'English': 'Sample text: This shows how text appears throughout the app.',
      'Tagalog':
          'Sample na teksto: Ito ay nagpapakita kung paano lumalabas ang teksto sa buong app.'
    },
    'Reset to Default': {
      'English': 'Reset to Default',
      'Tagalog': 'I-reset sa Default'
    },
    'Text & Audio Settings': {
      'English': 'Text & Audio Settings',
      'Tagalog': 'Mga Setting ng Teksto at Audio'
    },
    'Adjust text size and reading options': {
      'English': 'Adjust text size and reading options',
      'Tagalog': 'Ayusin ang laki ng teksto at mga opsyon sa pagbasa'
    },
    'Adjust text size for better reading': {
      'English': 'Adjust text size for better reading',
      'Tagalog': 'Ayusin ang laki ng teksto para sa mas magandang pagbasa'
    },
    'Current text size is ': {
      'English': 'Current text size is ',
      'Tagalog': 'Kasalukuyang laki ng teksto ay '
    },
    ' pixels': {'English': ' pixels', 'Tagalog': ' pixels'},

    // Tutorial - Common
    'Step': {'English': 'Step', 'Tagalog': 'Hakbang'},
    'of': {'English': 'of', 'Tagalog': 'ng'},
    'Next Step': {'English': 'Next Step', 'Tagalog': 'Susunod na Hakbang'},
    'Complete': {'English': 'Complete', 'Tagalog': 'Kumpletuhin'},
    'Helpful Tip': {
      'English': 'Helpful Tip',
      'Tagalog': 'Kapaki-pakinabang na Tip'
    },
    'Auto-Read Steps': {
      'English': 'Auto-Read Steps',
      'Tagalog': 'Kusang Basahin ang mga Hakbang'
    },
    'Automatically read each step aloud': {
      'English': 'Automatically read each step aloud',
      'Tagalog': 'Kusang basahin ng malakas ang bawat hakbang'
    },
    'Tutorial Complete! 🎉': {
      'English': 'Tutorial Complete! 🎉',
      'Tagalog': 'Kumpleto na ang Tutorial! 🎉'
    },
    'Back to Tutorials': {
      'English': 'Back to Tutorials',
      'Tagalog': 'Bumalik sa Tutorials'
    },

    // Google Meet Tutorial
    'Welcome to Google Meet Installation!': {
      'English': 'Welcome to Google Meet Installation!',
      'Tagalog': 'Maligayang pagdating sa pag-install ng Google Meet!'
    },
    'Let\'s learn how to install Google Meet step by step. This tutorial will guide you through the entire process.':
        {
      'English':
          'Let\'s learn how to install Google Meet step by step. This tutorial will guide you through the entire process.',
      'Tagalog':
          'Matuto tayo kung paano mag-install ng Google Meet hakbang-hakbang. Ang tutorial na ito ay gagabay sa iyo sa buong proseso.'
    },
    'Google Meet is a video calling app that helps you stay connected with family and friends. Don\'t worry - we\'ll take it slow and explain everything clearly!':
        {
      'English':
          'Google Meet is a video calling app that helps you stay connected with family and friends. Don\'t worry - we\'ll take it slow and explain everything clearly!',
      'Tagalog':
          'Ang Google Meet ay isang video calling app na tumutulong sa iyo na manatiling konektado sa pamilya at kaibigan. Huwag mag-alala - dahan-dahan lang at ipapaliwanag natin lahat ng malinaw!'
    },
    'Step 1: Find Your App Store': {
      'English': 'Step 1: Find Your App Store',
      'Tagalog': 'Hakbang 1: Hanapin ang Iyong App Store'
    },
    'First, we need to find where to download apps on your phone.': {
      'English': 'First, we need to find where to download apps on your phone.',
      'Tagalog':
          'Una, kailangan nating hanapin kung saan mag-download ng apps sa iyong telepono.'
    },
    'Look for the app store on your phone:\n\n• On Android phones: Look for \'Play Store\' (it has a colorful triangle icon)\n• On iPhones: Look for \'App Store\' (it has a blue icon with a white \'A\')\n\nTap on it to open. Don\'t worry if it takes a moment to load!':
        {
      'English':
          'Look for the app store on your phone:\n\n• On Android phones: Look for \'Play Store\' (it has a colorful triangle icon)\n• On iPhones: Look for \'App Store\' (it has a blue icon with a white \'A\')\n\nTap on it to open. Don\'t worry if it takes a moment to load!',
      'Tagalog':
          'Hanapin ang app store sa iyong telepono:\n\n• Sa Android phones: Hanapin ang \'Play Store\' (may makulay na triangle icon)\n• Sa iPhones: Hanapin ang \'App Store\' (may asul na icon na may puting \'A\')\n\nI-tap ito para buksan. Huwag mag-alala kung sandali lang bago mag-load!'
    },
    'Step 2: Search for Google Meet': {
      'English': 'Step 2: Search for Google Meet',
      'Tagalog': 'Hakbang 2: Maghanap ng Google Meet'
    },
    'Now we\'ll search for the Google Meet app.': {
      'English': 'Now we\'ll search for the Google Meet app.',
      'Tagalog': 'Ngayon ay maghahanap tayo ng Google Meet app.'
    },
    '1. Look at the top of your screen - you\'ll see a search bar (it looks like a white rectangle)\n\n2. Tap on this search bar\n\n3. Type \'Google Meet\' using your keyboard\n\n4. The app should appear in the search results. Look for the one made by \'Google LLC\'':
        {
      'English':
          '1. Look at the top of your screen - you\'ll see a search bar (it looks like a white rectangle)\n\n2. Tap on this search bar\n\n3. Type \'Google Meet\' using your keyboard\n\n4. The app should appear in the search results. Look for the one made by \'Google LLC\'',
      'Tagalog':
          '1. Tingnan ang itaas ng iyong screen - makikita mo ang search bar (mukhang puting rektangulo)\n\n2. I-tap ang search bar na ito\n\n3. I-type ang \'Google Meet\' gamit ang iyong keyboard\n\n4. Dapat lumabas ang app sa search results. Hanapin ang galing sa \'Google LLC\''
    },
    'Step 3: Install the App': {
      'English': 'Step 3: Install the App',
      'Tagalog': 'Hakbang 3: I-install ang App'
    },
    'Time to download and install Google Meet!': {
      'English': 'Time to download and install Google Meet!',
      'Tagalog': 'Oras na para i-download at i-install ang Google Meet!'
    },
    '1. Tap on the Google Meet app from the search results\n\n2. You\'ll see a button that says \'Install\' or \'Get\'\n\n3. Tap this button\n\n4. Your phone might ask for your password or fingerprint - this is normal!\n\n5. Wait for the app to download (you\'ll see a progress circle)':
        {
      'English':
          '1. Tap on the Google Meet app from the search results\n\n2. You\'ll see a button that says \'Install\' or \'Get\'\n\n3. Tap this button\n\n4. Your phone might ask for your password or fingerprint - this is normal!\n\n5. Wait for the app to download (you\'ll see a progress circle)',
      'Tagalog':
          '1. I-tap ang Google Meet app mula sa search results\n\n2. Makikita mo ang button na nagsasabing \'Install\' o \'Get\'\n\n3. I-tap ang button na ito\n\n4. Maaaring hilingin ng iyong telepono ang password o fingerprint - normal lang ito!\n\n5. Maghintay para mag-download ang app (makikita mo ang progress circle)'
    },
    'Step 4: Open Google Meet': {
      'English': 'Step 4: Open Google Meet',
      'Tagalog': 'Hakbang 4: Buksan ang Google Meet'
    },
    'Great! Now let\'s open your new app.': {
      'English': 'Great! Now let\'s open your new app.',
      'Tagalog': 'Magaling! Ngayon ay buksan natin ang iyong bagong app.'
    },
    '1. Once installation is complete, you\'ll see an \'Open\' button - tap it!\n\n2. OR you can find the Google Meet icon on your phone\'s home screen\n\n3. The Google Meet icon looks like a video camera with colorful background\n\n4. Tap the icon to open the app':
        {
      'English':
          '1. Once installation is complete, you\'ll see an \'Open\' button - tap it!\n\n2. OR you can find the Google Meet icon on your phone\'s home screen\n\n3. The Google Meet icon looks like a video camera with colorful background\n\n4. Tap the icon to open the app',
      'Tagalog':
          '1. Kapag tapos na ang installation, makikita mo ang \'Open\' button - i-tap ito!\n\n2. O maaari mong hanapin ang Google Meet icon sa home screen ng iyong telepono\n\n3. Ang Google Meet icon ay parang video camera na may makulay na background\n\n4. I-tap ang icon para buksan ang app'
    },
    'Congratulations! 🎉': {
      'English': 'Congratulations! 🎉',
      'Tagalog': 'Binabati kita! 🎉'
    },
    'You\'ve successfully installed Google Meet!': {
      'English': 'You\'ve successfully installed Google Meet!',
      'Tagalog': 'Matagumpay mong na-install ang Google Meet!'
    },
    'Well done! You now have Google Meet installed on your phone. \n\nNext steps:\n• The app might ask for permissions (camera, microphone) - these are needed for video calls\n• You can sign in with your Google account\n• You\'re ready to make video calls with family and friends!\n\nRemember: Take your time, and don\'t hesitate to ask for help if needed.':
        {
      'English':
          'Well done! You now have Google Meet installed on your phone. \n\nNext steps:\n• The app might ask for permissions (camera, microphone) - these are needed for video calls\n• You can sign in with your Google account\n• You\'re ready to make video calls with family and friends!\n\nRemember: Take your time, and don\'t hesitate to ask for help if needed.',
      'Tagalog':
          'Magaling! Mayroon ka nang Google Meet sa iyong telepono. \n\nSusunod na hakbang:\n• Maaaring hilingin ng app ang mga permission (camera, microphone) - kailangan ito para sa video calls\n• Maaari kang mag-sign in gamit ang iyong Google account\n• Handa ka nang gumawa ng video calls sa pamilya at kaibigan!\n\nTandaan: Dahan-dahan lang, at huwag mag-atubiling humingi ng tulong kung kailangan.'
    },

    // Tutorial Tips
    'Take your time with this tutorial. You can replay any step or use the \'Read Aloud\' feature!':
        {
      'English':
          'Take your time with this tutorial. You can replay any step or use the \'Read Aloud\' feature!',
      'Tagalog':
          'Maglaan ng oras sa tutorial na ito. Maaari mong ulitin ang anumang hakbang o gamitin ang \'Read Aloud\' feature!'
    },
    'Can\'t find the app store? Ask a family member to help you locate it on your phone.':
        {
      'English':
          'Can\'t find the app store? Ask a family member to help you locate it on your phone.',
      'Tagalog':
          'Hindi mahanap ang app store? Magtanong sa miyembro ng pamilya para tulungan kang hanapin ito sa iyong telepono.'
    },
    'Make sure you\'re connected to Wi-Fi for faster searching and downloading.':
        {
      'English':
          'Make sure you\'re connected to Wi-Fi for faster searching and downloading.',
      'Tagalog':
          'Siguraduhing konektado ka sa Wi-Fi para mas mabilis ang paghahanap at pag-download.'
    },
    'The download might take a few minutes depending on your internet speed. Be patient!':
        {
      'English':
          'The download might take a few minutes depending on your internet speed. Be patient!',
      'Tagalog':
          'Ang pag-download ay maaaring tumagal ng ilang minuto depende sa bilis ng iyong internet. Maging matiyaga!'
    },
    'You can also find Google Meet by swiping up from the bottom of your phone to see all apps.':
        {
      'English':
          'You can also find Google Meet by swiping up from the bottom of your phone to see all apps.',
      'Tagalog':
          'Maaari mo ring hanapin ang Google Meet sa pamamagitan ng pag-swipe pataas mula sa ibaba ng iyong telepono para makita ang lahat ng apps.'
    },
    'Congratulations! Remember, practice makes perfect. Don\'t worry about making mistakes.':
        {
      'English':
          'Congratulations! Remember, practice makes perfect. Don\'t worry about making mistakes.',
      'Tagalog':
          'Binabati kita! Tandaan, ang pagsasanay ay gumagawa ng perpekto. Huwag mag-alala sa paggawa ng mga pagkakamali.'
    },
    'You\'re doing great! Take breaks if you need them.': {
      'English': 'You\'re doing great! Take breaks if you need them.',
      'Tagalog': 'Magaling ka! Magpahinga kung kailangan mo.'
    },
    'Congratulations! You\'ve successfully learned how to install Google Meet. You\'re now ready to connect with family and friends through video calls!':
        {
      'English':
          'Congratulations! You\'ve successfully learned how to install Google Meet. You\'re now ready to connect with family and friends through video calls!',
      'Tagalog':
          'Binabati kita! Matagumpay mong natutunan kung paano mag-install ng Google Meet. Handa ka na ngayong makipag-ugnayan sa pamilya at kaibigan sa pamamagitan ng video calls!'
    },

    // Achievements Page
    'Achievements': {'English': 'Achievements', 'Tagalog': 'Mga Tagumpay'},
    'Retry': {'English': 'Retry', 'Tagalog': 'Subukan Muli'},
    'Failed to load achievements: ': {
      'English': 'Failed to load achievements: ',
      'Tagalog': 'Hindi ma-load ang mga tagumpay: '
    },
    'You have unlocked ': {
      'English': 'You have unlocked ',
      'Tagalog': 'Na-unlock mo ang '
    },
    ' out of ': {'English': ' out of ', 'Tagalog': ' sa kabuuang '},
    ' achievements. That is ': {
      'English': ' achievements. That is ',
      'Tagalog': ' mga tagumpay. Iyon ay '
    },
    ' percent complete.': {
      'English': ' percent complete.',
      'Tagalog': ' porsyento kumpleto.'
    },
    'Progress: ': {'English': 'Progress: ', 'Tagalog': 'Progreso: '},
    ' percent complete': {
      'English': ' percent complete',
      'Tagalog': ' porsyento kumpleto'
    },

    // Achievement Titles
    'Hello, Emma!': {'English': 'Hello, Emma!', 'Tagalog': 'Kumusta, Emma!'},
    'I Can See You!': {
      'English': 'I Can See You!',
      'Tagalog': 'Nakikita Kita!'
    },
    'Can You Hear Me Now?': {
      'English': 'Can You Hear Me Now?',
      'Tagalog': 'Naririnig Mo Ba Ako?'
    },
    'Family Reunion Host': {
      'English': 'Family Reunion Host',
      'Tagalog': 'Host ng Family Reunion'
    },
    'Memory Keeper': {
      'English': 'Memory Keeper',
      'Tagalog': 'Tagapag-alaga ng Alaala'
    },
    'Grandparents\' Club Member': {
      'English': 'Grandparents\' Club Member',
      'Tagalog': 'Miyembro ng Grandparents\' Club'
    },
    'Google Meet Graduate': {
      'English': 'Google Meet Graduate',
      'Tagalog': 'Graduate ng Google Meet'
    },
    'Star Collector': {
      'English': 'Star Collector',
      'Tagalog': 'Tagakolekta ng Bituin'
    },
    'Family Bridge Builder': {
      'English': 'Family Bridge Builder',
      'Tagalog': 'Tagapagtaguyod ng Pamilya'
    },
    'Digital Pioneer': {
      'English': 'Digital Pioneer',
      'Tagalog': 'Pioneering sa Digital'
    },

    // Achievement Descriptions
    'Successfully joined your first Google Meet call': {
      'English': 'Successfully joined your first Google Meet call',
      'Tagalog': 'Matagumpay na sumali sa iyong unang Google Meet call'
    },
    'Successfully turned on your camera for the first time': {
      'English': 'Successfully turned on your camera for the first time',
      'Tagalog': 'Matagumpay na binuksan ang iyong camera sa unang pagkakataon'
    },
    'Successfully turned on your microphone': {
      'English': 'Successfully turned on your microphone',
      'Tagalog': 'Matagumpay na binuksan ang iyong microphone'
    },
    'Added family members to a Google Meet call': {
      'English': 'Added family members to a Google Meet call',
      'Tagalog': 'Nag-add ng mga miyembro ng pamilya sa Google Meet call'
    },
    'Successfully shared your screen to show photos': {
      'English': 'Successfully shared your screen to show photos',
      'Tagalog':
          'Matagumpay na nag-share ng iyong screen para ipakita ang mga larawan'
    },
    'Joined a scheduled meeting using a meeting link': {
      'English': 'Joined a scheduled meeting using a meeting link',
      'Tagalog':
          'Sumali sa isang naka-iskedyul na meeting gamit ang meeting link'
    },
    'Completed all levels of the Google Meet Adventure': {
      'English': 'Completed all levels of the Google Meet Adventure',
      'Tagalog': 'Natapos ang lahat ng levels ng Google Meet Adventure'
    },
    'Earned 10 or more stars in the adventure game': {
      'English': 'Earned 10 or more stars in the adventure game',
      'Tagalog': 'Nakakuha ng 10 o higit pang bituin sa adventure game'
    },
    'Connected with all available family members': {
      'English': 'Connected with all available family members',
      'Tagalog': 'Nag-connect sa lahat ng available na miyembro ng pamilya'
    },
    'Completed the adventure game without hints': {
      'English': 'Completed the adventure game without hints',
      'Tagalog': 'Natapos ang adventure game nang walang hints'
    },
    'This achievement is unlocked!': {
      'English': 'This achievement is unlocked!',
      'Tagalog': 'Ang tagumpay na ito ay na-unlock na!'
    },
    'Not yet unlocked.': {
      'English': 'Not yet unlocked.',
      'Tagalog': 'Hindi pa na-unlock.'
    },
    'Achievement badge for ': {
      'English': 'Achievement badge for ',
      'Tagalog': 'Badge ng tagumpay para sa '
    },
    'Achievement unlocked checkmark': {
      'English': 'Achievement unlocked checkmark',
      'Tagalog': 'Checkmark ng na-unlock na tagumpay'
    },
    'Unlocked!': {'English': 'Unlocked!', 'Tagalog': 'Na-unlock na!'},
    'Completed!': {'English': 'Completed!', 'Tagalog': 'Natapos na!'},
    'Not yet achieved': {
      'English': 'Not yet achieved',
      'Tagalog': 'Hindi pa nakamit'
    },
    'Enable "Read Text Aloud" in Settings to use this feature': {
      'English': 'Enable "Read Text Aloud" in Settings to use this feature',
      'Tagalog':
          'I-enable ang "Basahin ang Teksto" sa Settings para gamitin ang feature na ito'
    },

    // HomePage
    'Welcome to Senior Surfers!': {
      'English': 'Welcome to Senior Surfers!',
      'Tagalog': 'Maligayang pagdating sa Senior Surfers!'
    },
    'Preparing your personalized experience...': {
      'English': 'Preparing your personalized experience...',
      'Tagalog': 'Inihahanda ang iyong personalized na karanasan...'
    },
    'Welcome Home': {
      'English': 'Welcome Home',
      'Tagalog': 'Maligayang Pagdating'
    },
    'Welcome Back!': {
      'English': 'Welcome Back!',
      'Tagalog': 'Maligayang Pagbabalik!'
    },
    'Ready to learn something new today? Explore our latest tutorials and connect with your community.':
        {
      'English':
          'Ready to learn something new today? Explore our latest tutorials and connect with your community.',
      'Tagalog':
          'Handa ka bang matuto ng bagong bagay ngayong araw? Tuklasin ang aming pinakabagong mga tutorial at makipag-ugnayan sa iyong komunidad.'
    },
    'Continue Learning': {
      'English': 'Continue Learning',
      'Tagalog': 'Magpatuloy sa Pag-aaral'
    },
    'Quick Start': {'English': 'Quick Start', 'Tagalog': 'Mabilis na Simula'},
    'Start Learning': {
      'English': 'Start Learning',
      'Tagalog': 'Magsimula ng Pag-aaral'
    },
    'Begin with easy tutorials': {
      'English': 'Begin with easy tutorials',
      'Tagalog': 'Magsimula sa madaling tutorials'
    },
    'Tech Glossary': {
      'English': 'Tech Glossary',
      'Tagalog': 'Talasalitaan ng Teknolohiya'
    },
    'Learn technology terms': {
      'English': 'Learn technology terms',
      'Tagalog': 'Matuto ng mga terminong teknolohiya'
    },
    'News': {
      'English': 'News',
      'Tagalog': 'Balita',
    },
    'Play Games': {'English': 'Play Games', 'Tagalog': 'Maglaro ng Mga Laro'},
    'Fun learning activities': {
      'English': 'Fun learning activities',
      'Tagalog': 'Masayang mga aktibidad sa pag-aaral'
    },
    'Join Community': {
      'English': 'Join Community',
      'Tagalog': 'Sumali sa Komunidad'
    },
    'Connect with others': {
      'English': 'Connect with others',
      'Tagalog': 'Makipag-ugnayan sa iba'
    },
    'Featured for You': {
      'English': 'Featured for You',
      'Tagalog': 'Itinampok para sa Iyo'
    },
    'See All': {'English': 'See All', 'Tagalog': 'Tingnan Lahat'},
    'No tutorials available yet': {
      'English': 'No tutorials available yet',
      'Tagalog': 'Walang available na tutorials pa'
    },
    'Check back later for new content!': {
      'English': 'Check back later for new content!',
      'Tagalog': 'Bumalik mamaya para sa bagong content!'
    },
    'Could not open tutorial': {
      'English': 'Could not open tutorial',
      'Tagalog': 'Hindi mabuksan ang tutorial'
    },
    'Tutorial': {'English': 'Tutorial', 'Tagalog': 'Tutorial'},
    'Untitled': {'English': 'Untitled', 'Tagalog': 'Walang Pamagat'},
    'PDF Guide': {'English': 'PDF Guide', 'Tagalog': 'PDF Guide'},
    'Interactive': {'English': 'Interactive', 'Tagalog': 'Interactive'},
    "Today's Tip": {'English': "Today's Tip", 'Tagalog': 'Tip para Ngayon'},
    'You have text-to-speech enabled! Long press on any text to hear it read aloud. This makes learning easier and more accessible.':
        {
      'English':
          'You have text-to-speech enabled! Long press on any text to hear it read aloud. This makes learning easier and more accessible.',
      'Tagalog':
          'Naka-enable ang text-to-speech! Matagal na pindutin ang kahit anong teksto para marinig itong binabasa. Ginagawa nitong mas madali at mas accessible ang pag-aaral.'
    },
    "Did you know you can make text larger throughout this entire app? Go to Settings and adjust the 'Text Size' slider to make reading easier on your eyes! You can also enable 'Read Text Aloud' to have text spoken to you.":
        {
      'English':
          "Did you know you can make text larger throughout this entire app? Go to Settings and adjust the 'Text Size' slider to make reading easier on your eyes! You can also enable 'Read Text Aloud' to have text spoken to you.",
      'Tagalog':
          "Alam mo ba na maaari mong palakihin ang teksto sa buong app na ito? Pumunta sa Settings at i-adjust ang 'Text Size' slider para gawing mas madali ang pagbabasa sa iyong mga mata! Maaari mo ring i-enable ang 'Basahin ang Teksto' para marinig ang teksto."
    },
    'Enable Read Aloud': {
      'English': 'Enable Read Aloud',
      'Tagalog': 'I-enable ang Basahin'
    },
  };

  /// Main translation method
  /// Usage: TranslationService.translate('Hello', 'Tagalog')
  static String translate(String key, String language) {
    // Return the translation if it exists, otherwise return the key itself
    return _translations[key]?[language] ?? key;
  }

  /// Check if a translation exists
  static bool hasTranslation(String key, String language) {
    return _translations[key]?.containsKey(language) ?? false;
  }

  /// Get all available languages
  static List<String> get availableLanguages => ['English', 'Tagalog'];

  /// Add a new translation at runtime (useful for dynamic content)
  static void addTranslation(String key, Map<String, String> translations) {
    _translations[key] = translations;
  }

  /// Bulk add translations
  static void addTranslations(Map<String, Map<String, String>> translations) {
    _translations.addAll(translations);
  }

  /// Get all translations for debugging
  static Map<String, Map<String, String>> get allTranslations => _translations;
}
