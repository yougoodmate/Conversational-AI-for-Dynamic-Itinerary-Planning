import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String initialLanguage = 'en';

  if (!kIsWeb) {
    try {
      final prefs = await SharedPreferences.getInstance();
      initialLanguage = prefs.getString('language') ?? 'en';
    } catch (e) {
      print('Error loading preferences: $e');
    }
  }

  runApp(
    ChangeNotifierProvider(
      create: (context) => LanguageProvider(initialLanguage: initialLanguage),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tamil Nadu Heritage',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'Poppins',
      ),
      home: const SplashScreen(),
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('ta', 'IN'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}

class LanguageProvider with ChangeNotifier {
  String _currentLanguage;
  final SharedPreferences? _prefs;

  LanguageProvider({required String initialLanguage, SharedPreferences? prefs})
      : _currentLanguage = initialLanguage,
        _prefs = prefs;

  String get currentLanguage => _currentLanguage;

  Future<void> setLanguage(String language) async {
    _currentLanguage = language;
    await _prefs?.setString('language', language);
    notifyListeners();
  }

  String translate(String englishText) {
    if (_currentLanguage == 'ta') {
      final translations = {
        'TAMIL NADU': 'தமிழ்நாடு',
        'HERITAGE APPLICATION': 'பாரம்பரிய பயன்பாடு',
        'Detecting your location...': 'உங்கள் இடத்தை கண்டறிகிறது...',
        'Location services are disabled. Please enable location in settings.':
            'இருப்பிட சேவைகள் முடக்கப்பட்டுள்ளன. அமைப்புகளில் இருப்பிடத்தை இயக்கவும்.',
        'Location permission denied': 'இருப்பிட அனுமதி மறுக்கப்பட்டது',
        'Location permissions are permanently denied. Please enable in app settings.':
            'இருப்பிட அனுமதிகள் நிரந்தரமாக மறுக்கப்பட்டுள்ளன. பயன்பாட்டு அமைப்புகளில் இயக்கவும்.',
        'Error getting location:': 'இருப்பிடத்தைப் பெறுவதில் பிழை:',
        'Retry': 'மீண்டும் முயற்சிக்கவும்',
        'Nearby Heritage Sites': 'அருகிலுள்ள பாரம்பரிய தளங்கள்',
        'Your location:': 'உங்கள் இருப்பிடம்:',
        'Opening Hours': 'திறந்த நேரம்',
        'Entry Fee': 'நுழைவு கட்டணம்',
        'Distance': 'தூரம்',
        'Coordinates': 'ஆள்கூறுகள்',
        'About': 'பற்றி',
        'GET DIRECTIONS': 'வழிகாட்டி பெறவும்',
        'VIEW ON MAP': 'வரைபடத்தில் காண்க',
        'Built:': 'கட்டப்பட்டது:',
        'Choose Language': 'மொழியைத் தேர்ந்தெடுக்கவும்',
        'English': 'ஆங்கிலம்',
        'Tamil': 'தமிழ்',
        'Heritage Guide': 'பாரம்பரிய வழிகாட்டி',
        'Ask about heritage sites...': 'பாரம்பரிய தளங்களைப் பற்றி கேளுங்கள்...',
        'Did you mean:': 'நீங்கள் சொன்னது:',
        'Sorry, I encountered an error. Please try again later.':
            'மன்னிக்கவும், ஒரு பிழை ஏற்பட்டது. பிறகு முயற்சிக்கவும்.',
        'Connection error. Please check your internet connection.':
            'இணைப்பு பிழை. உங்கள் இணைய இணைப்பை சரிபார்க்கவும்.',
        'No heritage information available for this location.':
            'இந்த இடத்திற்கான பாரம்பரிய தகவல் இல்லை.',
        'Similar places in our database:':
            'எங்கள் தரவுத்தளத்தில் ஒத்த இடங்கள்:',
      };
      return translations[englishText] ?? englishText;
    }
    return englishText;
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5)),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuad),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
            builder: (context) => const LanguageSelectionScreen()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFF7043), Color(0xFFFF5722)],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: _opacityAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.account_balance,
                        size: 80,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'TAMIL NADU',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        'HERITAGE APPLICATION',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFF7043), Color(0xFFFF5722)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                languageProvider.translate('Choose Language'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () async {
                  await languageProvider.setLanguage('en');
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                        builder: (context) => const LocationScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFFFF5722),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  languageProvider.translate('English'),
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  await languageProvider.setLanguage('ta');
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                        builder: (context) => const LocationScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFFFF5722),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  languageProvider.translate('Tamil'),
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LocationScreen extends StatefulWidget {
  const LocationScreen({Key? key}) : super(key: key);

  @override
  _LocationScreenState createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  bool _isLoading = true;
  Position? _currentPosition;
  String _locationMessage = "Detecting your location...";

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  Future<void> _checkLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _locationMessage = Provider.of<LanguageProvider>(context, listen: false)
            .translate(
                "Location services are disabled. Please enable location in settings.");
        _isLoading = false;
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _locationMessage =
              Provider.of<LanguageProvider>(context, listen: false)
                  .translate("Location permission denied");
          _isLoading = false;
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _locationMessage = Provider.of<LanguageProvider>(context, listen: false)
            .translate(
                "Location permissions are permanently denied. Please enable in app settings.");
        _isLoading = false;
      });
      return;
    }

    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
        _isLoading = false;
      });

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => HeritageSitesList(position: position),
        ),
      );
    } catch (e) {
      setState(() {
        _locationMessage = Provider.of<LanguageProvider>(context, listen: false)
                .translate("Error getting location:") +
            " $e";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFF7043), Color(0xFFFF5722)],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.location_on,
                  size: 80,
                  color: Colors.white,
                ),
                const SizedBox(height: 24),
                Text(
                  languageProvider.translate(_locationMessage),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if (_isLoading)
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                if (!_isLoading && _currentPosition == null)
                  ElevatedButton(
                    onPressed: _checkLocationPermission,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFFF5722),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                    child: Text(languageProvider.translate('Retry')),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HeritageSitesList extends StatelessWidget {
  final Position position;

  const HeritageSitesList({Key? key, required this.position}) : super(key: key);

  String _calculateDistance(double siteLat, double siteLong) {
    double distanceInMeters = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      siteLat,
      siteLong,
    );

    double distanceInKm = distanceInMeters / 1000;
    if (distanceInKm < 1) {
      return "${distanceInMeters.toStringAsFixed(0)} m";
    } else {
      return "${distanceInKm.toStringAsFixed(1)} km";
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    final List<HeritageSite> sites = [
      HeritageSite(
        name: "Brihadeeswarar Temple, Thanjavur",
        nameTamil: "பிரகதீஸ்வரர் கோவில், தஞ்சாவூர்",
        description:
            "UNESCO World Heritage Site built by Raja Raja Chola I in 1010 CE. Known for its massive vimana (temple tower) and architectural brilliance.",
        descriptionTamil:
            "ராஜ ராஜ சோழன் I ஆல் 1010 CE இல் கட்டப்பட்ட யுனெஸ்கோ உலக பாரம்பரிய தளம். இதன் பிரம்மாண்டமான விமானம் (கோவில் கோபுரம்) மற்றும் கட்டிடக்கலை பிரகாசத்திற்கு பெயர் பெற்றது.",
        distance: _calculateDistance(10.7828, 79.1318),
        imageAsset: 'assets/brihadeeswarar_temple.jpg',
        rating: 4.9,
        openingHours: "6:00 AM - 8:30 PM",
        openingHoursTamil: "காலை 6:00 - இரவு 8:30",
        entryFee: "₹50 for Indians, ₹200 for foreigners",
        entryFeeTamil: "இந்தியர்களுக்கு ₹50, வெளிநாட்டவர்களுக்கு ₹200",
        yearBuilt: "1010 CE",
        latitude: 10.7828,
        longitude: 79.1318,
      ),
      HeritageSite(
        name: "Meenakshi Amman Temple, Madurai",
        nameTamil: "மீனாக்ஷி அம்மன் கோவில், மதுரை",
        description:
            "Historic temple complex dedicated to Goddess Meenakshi (Parvati) and Sundareswarar (Shiva). Famous for its 14 colorful gopurams (gateway towers).",
        descriptionTamil:
            "தெய்வீக மீனாக்ஷி (பார்வதி) மற்றும் சுந்தரேஸ்வரர் (சிவன்) ஆகியோருக்கு அர்ப்பணிக்கப்பட்ட வரலாற்று கோவில் வளாகம். 14 வண்ணமயமான கோபுரங்களுக்கு (நுழைவாயில் கோபுரங்கள்) பெயர் பெற்றது.",
        distance: _calculateDistance(9.9195, 78.1193),
        imageAsset: 'assets/meenakshi_temple.jpg',
        rating: 4.8,
        openingHours: "5:00 AM - 9:30 PM",
        openingHoursTamil: "காலை 5:00 - இரவு 9:30",
        entryFee: "Free",
        entryFeeTamil: "இலவசம்",
        yearBuilt: "6th century CE (rebuilt 16th-17th century)",
        latitude: 9.9195,
        longitude: 78.1193,
      ),
      HeritageSite(
        name: "Shore Temple, Mahabalipuram",
        nameTamil: "கடற்கரை கோவில், மாமல்லபுரம்",
        description:
            "UNESCO World Heritage Site. Part of the Group of Monuments at Mahabalipuram built by the Pallava dynasty. Features a unique seaside location.",
        descriptionTamil:
            "யுனெஸ்கோ உலக பாரம்பரிய தளம். பல்லவர் வம்சத்தால் கட்டப்பட்ட மாமல்லபுரம் நினைவுச்சின்னங்களின் ஒரு பகுதி. தனித்துவமான கடற்கரை இடத்தைக் கொண்டுள்ளது.",
        distance: _calculateDistance(12.6167, 80.1917),
        imageAsset: 'assets/shore_temple.jpg',
        rating: 4.7,
        openingHours: "6:00 AM - 6:00 PM",
        openingHoursTamil: "காலை 6:00 - மாலை 6:00",
        entryFee: "₹40 for Indians, ₹600 for foreigners",
        entryFeeTamil: "இந்தியர்களுக்கு ₹40, வெளிநாட்டவர்களுக்கு ₹600",
        yearBuilt: "700-728 CE",
        latitude: 12.6167,
        longitude: 80.1917,
      ),
      HeritageSite(
        name: "Gangaikonda Cholapuram",
        nameTamil: "கங்கைகொண்ட சோழபுரம்",
        description:
            "Built by Rajendra Chola I as his new capital. The temple resembles the Brihadisvara temple at Thanjavur but in a more refined style.",
        descriptionTamil:
            "ராஜேந்திர சோழன் I ஆல் அவரது புதிய தலைநகரமாக கட்டப்பட்டது. இந்த கோவில் தஞ்சாவூரில் உள்ள பிரகதீஸ்வரர் கோவிலை ஒத்திருக்கிறது, ஆனால் மேலும் சுத்தமான பாணியில் உள்ளது.",
        distance: _calculateDistance(11.2056, 79.4508),
        imageAsset: 'assets/gangaikonda_cholapuram.jpg',
        rating: 4.6,
        openingHours: "7:00 AM - 7:00 PM",
        openingHoursTamil: "காலை 7:00 - மாலை 7:00",
        entryFee: "₹25 for Indians, ₹300 for foreigners",
        entryFeeTamil: "இந்தியர்களுக்கு ₹25, வெளிநாட்டவர்களுக்கு ₹300",
        yearBuilt: "1025 CE",
        latitude: 11.2056,
        longitude: 79.4508,
      ),
      HeritageSite(
        name: "Airavatesvara Temple, Darasuram",
        nameTamil: "ஐராவதேஸ்வரர் கோவில், தாராசுரம்",
        description:
            "UNESCO World Heritage Site. Built by Rajaraja Chola II in the 12th century. Known for its exquisite stone carvings and musical pillars.",
        descriptionTamil:
            "யுனெஸ்கோ உலக பாரம்பரிய தளம். 12ஆம் நூற்றாண்டில் இராஜராஜ சோழன் II ஆல் கட்டப்பட்டது. அதன் நேர்த்தியான கல் செதுக்கல்கள் மற்றும் இசை தூண்களுக்கு பெயர் பெற்றது.",
        distance: _calculateDistance(10.9481, 79.3569),
        imageAsset: 'assets/airavatesvara_temple.jpg',
        rating: 4.5,
        openingHours: "6:00 AM - 8:00 PM",
        openingHoursTamil: "காலை 6:00 - இரவு 8:00",
        entryFee: "₹30 for Indians, ₹250 for foreigners",
        entryFeeTamil: "இந்தியர்களுக்கு ₹30, வெளிநாட்டவர்களுக்கு ₹250",
        yearBuilt: "12th century CE",
        latitude: 10.9481,
        longitude: 79.3569,
      ),
      HeritageSite(
        name: "Ramanathaswamy Temple, Rameswaram",
        nameTamil: "ராமநாதசுவாமி கோவில், ராமேஸ்வரம்",
        description:
            "One of the twelve Jyotirlinga temples. Famous for its long corridors and theerthams (holy water tanks).",
        descriptionTamil:
            "பன்னிரண்டு ஜோதிர்லிங்க கோவில்களில் ஒன்று. நீண்ட தாழ்வாரங்கள் மற்றும் தீர்த்தங்களுக்கு (புனித நீர் தொட்டிகள்) பெயர் பெற்றது.",
        distance: _calculateDistance(9.2881, 79.3174),
        imageAsset: 'assets/ramanathaswamy_temple.jpg',
        rating: 4.7,
        openingHours: "5:00 AM - 1:00 PM, 3:00 PM - 9:00 PM",
        openingHoursTamil: "காலை 5:00 - பிற்பகல் 1:00, மாலை 3:00 - இரவு 9:00",
        entryFee: "Free",
        entryFeeTamil: "இலவசம்",
        yearBuilt: "12th century CE",
        latitude: 9.2881,
        longitude: 79.3174,
      ),
      HeritageSite(
        name: "Nataraja Temple, Chidambaram",
        nameTamil: "நடராஜர் கோவில், சிதம்பரம்",
        description:
            "Ancient temple dedicated to Lord Shiva as Nataraja, the cosmic dancer. One of the five Pancha Bhoota Stalams.",
        descriptionTamil:
            "நடராஜராக சிவனுக்கு அர்ப்பணிக்கப்பட்ட பழமையான கோவில், பிரபஞ்ச நடனக் கலைஞர். ஐந்து பஞ்ச பூத ஸ்தலங்களில் ஒன்று.",
        distance: _calculateDistance(11.3995, 79.6938),
        imageAsset: 'assets/nataraja_temple.jpg',
        rating: 4.6,
        openingHours: "6:00 AM - 12:00 PM, 4:30 PM - 10:00 PM",
        openingHoursTamil: "காலை 6:00 - பிற்பகல் 12:00, மாலை 4:30 - இரவு 10:00",
        entryFee: "Free",
        entryFeeTamil: "இலவசம்",
        yearBuilt: "10th century CE",
        latitude: 11.3995,
        longitude: 79.6938,
      ),
      HeritageSite(
        name: "Thirumalai Nayakkar Palace, Madurai",
        nameTamil: "திருமலை நாயக்கர் மகால், மதுரை",
        description:
            "17th-century palace built by King Thirumalai Nayak. Blend of Dravidian and Islamic architecture with massive pillars and arches.",
        descriptionTamil:
            "17ஆம் நூற்றாண்டில் திருமலை நாயக்கர் மன்னரால் கட்டப்பட்ட அரண்மனை. பிரம்மாண்டமான தூண்கள் மற்றும் வளைவுகளுடன் திராவிட மற்றும் இஸ்லாமிய கட்டிடக்கலையின் கலவை.",
        distance: _calculateDistance(9.9186, 78.1214),
        imageAsset: 'assets/thirumalai_nayakkar_palace.jpg',
        rating: 4.3,
        openingHours: "9:00 AM - 5:00 PM",
        openingHoursTamil: "காலை 9:00 - மாலை 5:00",
        entryFee: "₹50 for Indians, ₹200 for foreigners",
        entryFeeTamil: "இந்தியர்களுக்கு ₹50, வெளிநாட்டவர்களுக்கு ₹200",
        yearBuilt: "1636 CE",
        latitude: 9.9186,
        longitude: 78.1214,
      ),
      HeritageSite(
        name: "Vellore Fort",
        nameTamil: "வேலூர் கோட்டை",
        description:
            "16th-century fort built by Vijayanagara kings. Houses the Jalakanteswarar Temple and a church within its massive granite walls.",
        descriptionTamil:
            "16ஆம் நூற்றாண்டில் விஜயநகர மன்னர்களால் கட்டப்பட்ட கோட்டை. அதன் பிரம்மாண்டமான கருங்கல் சுவர்களுக்குள் ஜலகண்டேஸ்வரர் கோவில் மற்றும் ஒரு தேவாலயம் உள்ளது.",
        distance: _calculateDistance(12.9204, 79.1330),
        imageAsset: 'assets/vellore_fort.jpg',
        rating: 4.2,
        openingHours: "8:00 AM - 6:30 PM",
        openingHoursTamil: "காலை 8:00 - மாலை 6:30",
        entryFee: "Free",
        entryFeeTamil: "இலவசம்",
        yearBuilt: "16th century CE",
        latitude: 12.9204,
        longitude: 79.1330,
      ),
      HeritageSite(
        name: "Padmanabhapuram Palace",
        nameTamil: "பத்மநாபபுரம் அரண்மனை",
        description:
            "Wooden palace of the Travancore kings, known for its traditional Kerala architecture but located in Tamil Nadu.",
        descriptionTamil:
            "திருவிதாங்கூர் மன்னர்களின் மர அரண்மனை, பாரம்பரிய கேரள கட்டிடக்கலைக்கு பெயர் பெற்றது, ஆனால் தமிழ்நாட்டில் அமைந்துள்ளது.",
        distance: _calculateDistance(8.2443, 77.3258),
        imageAsset: 'assets/padmanabhapuram_palace.jpg',
        rating: 4.4,
        openingHours: "9:00 AM - 4:30 PM (Closed Mondays)",
        openingHoursTamil:
            "காலை 9:00 - மாலை 4:30 (திங்கட்கிழமைகளில் மூடப்பட்டிருக்கும்)",
        entryFee: "₹35 for Indians, ₹150 for foreigners",
        entryFeeTamil: "இந்தியர்களுக்கு ₹35, வெளிநாட்டவர்களுக்கு ₹150",
        yearBuilt: "16th century CE",
        latitude: 8.2443,
        longitude: 77.3258,
      ),
      HeritageSite(
        name: "Mahabalipuram Rathas",
        nameTamil: "மாமல்லபுரம் ரதங்கள்",
        description:
            "UNESCO World Heritage Site. Group of monolithic rock-cut temples shaped like chariots, built by the Pallavas.",
        descriptionTamil:
            "யுனெஸ்கோ உலக பாரம்பரிய தளம். பல்லவர்களால் கட்டப்பட்ட ரதங்களின் வடிவத்தில் ஒற்றைக் கல்லில் செதுக்கப்பட்ட கோவில்களின் குழு.",
        distance: _calculateDistance(12.6176, 80.1932),
        imageAsset: 'assets/mahabalipuram_rathas.jpg',
        rating: 4.5,
        openingHours: "6:00 AM - 6:00 PM",
        openingHoursTamil: "காலை 6:00 - மாலை 6:00",
        entryFee: "₹40 for Indians, ₹600 for foreigners",
        entryFeeTamil: "இந்தியர்களுக்கு ₹40, வெளிநாட்டவர்களுக்கு ₹600",
        yearBuilt: "7th-8th century CE",
        latitude: 12.6176,
        longitude: 80.1932,
      ),
      HeritageSite(
        name: "Thiruvannamalai Arunachaleswarar Temple",
        nameTamil: "திருவண்ணாமலை அருணாசலேஸ்வரர் கோவில்",
        description:
            "One of the largest temple complexes in India, dedicated to Lord Shiva. Famous for its gopurams and Girivalam (circumambulation path).",
        descriptionTamil:
            "இந்தியாவின் மிகப்பெரிய கோவில் வளாகங்களில் ஒன்று, சிவனுக்கு அர்ப்பணிக்கப்பட்டது. அதன் கோபுரங்கள் மற்றும் கிரிவலம் (சுற்றுப்பாதை) ஆகியவற்றிற்கு பெயர் பெற்றது.",
        distance: _calculateDistance(12.2319, 79.0676),
        imageAsset: 'assets/arunachaleswarar_temple.jpg',
        rating: 4.6,
        openingHours: "5:00 AM - 9:30 PM",
        openingHoursTamil: "காலை 5:00 - இரவு 9:30",
        entryFee: "Free",
        entryFeeTamil: "இலவசம்",
        yearBuilt: "9th century CE",
        latitude: 12.2319,
        longitude: 79.0676,
      ),
      HeritageSite(
        name: "Chettinad Mansions, Karaikudi",
        nameTamil: "செட்டிநாடு மாளிகைகள், காரைக்குடி",
        description:
            "Grand mansions built by the wealthy Chettiar community in the 19th century, featuring a unique blend of local and colonial architecture.",
        descriptionTamil:
            "19ஆம் நூற்றாண்டில் பணக்கார செட்டியார் சமூகத்தினரால் கட்டப்பட்ட பெரிய மாளிகைகள், உள்ளூர் மற்றும் காலனித்துவ கட்டிடக்கலையின் தனித்துவமான கலவையைக் கொண்டுள்ளன.",
        distance: _calculateDistance(10.0667, 78.7833),
        imageAsset: 'assets/chettinad_mansions.jpg',
        rating: 4.3,
        openingHours: "9:00 AM - 5:00 PM",
        openingHoursTamil: "காலை 9:00 - மாலை 5:00",
        entryFee: "Varies by mansion",
        entryFeeTamil: "மாளிகைக்கு மாளிகை மாறுபடும்",
        yearBuilt: "19th century CE",
        latitude: 10.0667,
        longitude: 78.7833,
      ),
      HeritageSite(
        name: "Tranquebar (Tharangambadi)",
        nameTamil: "தரங்கம்பாடி",
        description:
            "Historic Danish colonial settlement with well-preserved 17th-century buildings including Fort Dansborg and Zion Church.",
        descriptionTamil:
            "வரலாற்று டேனிஷ் காலனித்துவ குடியேற்றம், டான்ஸ்போர்க் கோட்டை மற்றும் சியோன் தேவாலயம் உள்ளிட்ட 17ஆம் நூற்றாண்டின் நன்கு பாதுகாக்கப்பட்ட கட்டிடங்களுடன்.",
        distance: _calculateDistance(11.0333, 79.8500),
        imageAsset: 'assets/tranquebar.jpg',
        rating: 4.2,
        openingHours: "8:00 AM - 6:00 PM",
        openingHoursTamil: "காலை 8:00 - மாலை 6:00",
        entryFee: "₹50 for Indians, ₹200 for foreigners (Fort)",
        entryFeeTamil: "இந்தியர்களுக்கு ₹50, வெளிநாட்டவர்களுக்கு ₹200 (கோட்டை)",
        yearBuilt: "1620 CE (Fort Dansborg)",
        latitude: 11.0333,
        longitude: 79.8500,
      ),
      HeritageSite(
        name: "Kallanai Dam (Grand Anicut)",
        nameTamil: "கல்லணை (பெரிய அணை)",
        description:
            "Ancient dam built by the Chola king Karikalan around 2nd century CE, one of the oldest water-diversion structures in the world still in use.",
        descriptionTamil:
            "கி.பி 2ஆம் நூற்றாண்டில் சோழ மன்னர் கரிகாலனால் கட்டப்பட்ட பழைய அணை, இன்னும் பயன்பாட்டில் உள்ள உலகின் மிகப் பழமையான நீர் வழிமாற்று கட்டமைப்புகளில் ஒன்று.",
        distance: _calculateDistance(10.8269, 78.8414),
        imageAsset: 'assets/kallanai_dam.jpg',
        rating: 4.1,
        openingHours: "Open 24 hours",
        openingHoursTamil: "24 மணி நேரமும் திறந்தது",
        entryFee: "Free",
        entryFeeTamil: "இலவசம்",
        yearBuilt: "2nd century CE",
        latitude: 10.8269,
        longitude: 78.8414,
      ),
      // ... (keep all your existing HeritageSite objects)
    ];

    sites.sort((a, b) {
      double distanceA = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        a.latitude,
        a.longitude,
      );

      double distanceB = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        b.latitude,
        b.longitude,
      );

      return distanceA.compareTo(distanceB);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(languageProvider.translate('Nearby Heritage Sites')),
        backgroundColor: const Color(0xFFFF5722),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatBotScreen()),
          );
        },
        backgroundColor: const Color(0xFFFF5722),
        child: const Icon(Icons.chat, color: Colors.white),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFFFF7043),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${languageProvider.translate("Your location:")} ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: sites.length,
              itemBuilder: (context, index) {
                final site = sites[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HeritageDetailScreen(site: site),
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            Container(
                              height: 180,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  topRight: Radius.circular(12),
                                ),
                              ),
                              child: ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(12),
                                    topRight: Radius.circular(12),
                                  ),
                                  child: Image.asset(
                                    site.imageAsset,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                      color: Colors.grey[200],
                                      child: Icon(Icons.image_not_supported,
                                          size: 50, color: Colors.grey),
                                    ),
                                  )),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star,
                                        color: Colors.amber, size: 16),
                                    const SizedBox(width: 4),
                                    Text(
                                      site.rating.toString(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                languageProvider.currentLanguage == 'ta'
                                    ? site.nameTamil
                                    : site.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.location_on,
                                      color: Colors.grey, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    site.distance,
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                  const SizedBox(width: 16),
                                  const Icon(Icons.access_time,
                                      color: Colors.grey, size: 16),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      languageProvider.currentLanguage == 'ta'
                                          ? site.openingHoursTamil
                                          : site.openingHours,
                                      style:
                                          const TextStyle(color: Colors.grey),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                languageProvider.currentLanguage == 'ta'
                                    ? site.descriptionTamil
                                    : site.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ChatBotScreen extends StatefulWidget {
  const ChatBotScreen({Key? key}) : super(key: key);

  @override
  _ChatBotScreenState createState() => _ChatBotScreenState();
}

class _ChatBotScreenState extends State<ChatBotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();
  late FlutterTts _flutterTts;
  late stt.SpeechToText _speechToText;
  bool _isListening = false;
  String _lastSpokenText = '';

  @override
  void initState() {
    super.initState();
    _initTts();
    _initSpeechToText();
  }

  Future<void> _initTts() async {
    _flutterTts = FlutterTts();
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    _flutterTts.setErrorHandler((msg) {
      print("TTS Error: $msg");
    });
  }

  Future<void> _initSpeechToText() async {
    _speechToText = stt.SpeechToText();
    bool available = await _speechToText.initialize();
    if (!available) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speech recognition not available')),
      );
    }
  }

  Future<void> _toggleListening() async {
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final currentLang = languageProvider.currentLanguage;

    if (!_isListening) {
      bool available = await _speechToText.initialize();
      if (available) {
        setState(() => _isListening = true);
        await _speechToText.listen(
          onResult: (result) {
            if (result.finalResult) {
              _messageController.text = result.recognizedWords;
              _sendMessage();
            }
          },
          localeId: currentLang == 'ta' ? 'ta_IN' : 'en_US',
        );
      }
    } else {
      setState(() => _isListening = false);
      await _speechToText.stop();
    }
  }

  Future<void> _speak(String text) async {
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final currentLang = languageProvider.currentLanguage;

    if (_lastSpokenText == text) return;
    _lastSpokenText = text;

    await _flutterTts.setLanguage(currentLang == 'ta' ? 'ta-IN' : 'en-US');
    await _flutterTts.speak(text);
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _messages.add({'text': message, 'sender': 'user'});
      _isLoading = true;
      _messageController.clear();
      _scrollToBottom();
    });

    try {
      final languageProvider =
          Provider.of<LanguageProvider>(context, listen: false);

      final response = await http
          .post(
            Uri.parse('http://127.0.0.1:5000/chat'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'query': message,
              'language': languageProvider.currentLanguage,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String botResponse;

        // Handle different response types
        if (data['type'] == 'error') {
          botResponse = data['response']['text'] ?? 'An error occurred';
        } else {
          // For direct matches, format the response
          botResponse = _formatHeritageResponse(data['response']);
        }

        setState(() {
          _messages.add({'text': botResponse.trim(), 'sender': 'bot'});
          _scrollToBottom();
        });

        _speak(botResponse);
      } else {
        final errorMsg = 'Server error: ${response.statusCode}';
        setState(() {
          _messages.add({'text': errorMsg, 'sender': 'bot'});
          _scrollToBottom();
        });
        _speak(errorMsg);
      }
    } catch (e) {
      final errorMsg = 'Connection error: ${e.toString()}';
      setState(() {
        _messages.add({'text': errorMsg, 'sender': 'bot'});
        _scrollToBottom();
      });
      _speak(errorMsg);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _formatHeritageResponse(Map<String, dynamic> response) {
    if (response.containsKey('text')) {
      return response['text'];
    }

    // Format the detailed heritage information into a readable string
    final buffer = StringBuffer();
    buffer.writeln(response['name'] ?? 'Heritage Site');
    buffer.writeln();

    if (response.containsKey('description')) {
      buffer.writeln(response['description']);
      buffer.writeln();
    }

    if (response.containsKey('historical_significance')) {
      buffer.writeln('Historical Significance:');
      buffer.writeln(response['historical_significance']);
      buffer.writeln();
    }

    if (response.containsKey('unique_features')) {
      buffer.writeln('Unique Features:');
      if (response['unique_features'] is List) {
        for (var feature in response['unique_features']) {
          buffer.writeln('- $feature');
        }
      } else {
        buffer.writeln(response['unique_features']);
      }
    }

    return buffer.toString();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _flutterTts.stop();
    _speechToText.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(languageProvider.translate('Heritage Guide')),
        backgroundColor: const Color(0xFFFF5722),
        actions: [
          IconButton(
            icon: Icon(_isListening ? Icons.mic_off : Icons.mic),
            onPressed: _toggleListening,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return Align(
                  alignment: message['sender'] == 'user'
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: message['sender'] == 'user'
                          ? const Color(0xFFFF7043)
                          : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message['text']!,
                          style: TextStyle(
                            color: message['sender'] == 'user'
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                        if (message['sender'] == 'bot')
                          IconButton(
                            icon: const Icon(Icons.volume_up, size: 20),
                            onPressed: () => _speak(message['text']!),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: languageProvider
                          .translate('Ask about heritage sites...'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Color(0xFFFF5722)),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HeritageDetailScreen extends StatelessWidget {
  final HeritageSite site;

  const HeritageDetailScreen({Key? key, required this.site}) : super(key: key);

  Future<void> _launchMaps(double destLat, double destLng) async {
    final Uri googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$destLat,$destLng&travelmode=driving',
    );

    final Uri appleMapsUrl = Uri.parse(
      'https://maps.apple.com/?daddr=$destLat,$destLng&dirflg=d',
    );

    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(appleMapsUrl)) {
      await launchUrl(appleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch maps';
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                languageProvider.currentLanguage == 'ta'
                    ? site.nameTamil
                    : site.name,
                style: const TextStyle(fontSize: 16),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    site.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[300],
                      child: Center(
                        child: Icon(Icons.broken_image,
                            size: 100, color: Colors.grey),
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star,
                                    color: Colors.white, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  site.rating.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Text(
                        "${languageProvider.translate("Built:")} ${site.yearBuilt}",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow(
                          context,
                          Icons.access_time,
                          languageProvider.translate("Opening Hours"),
                          languageProvider.currentLanguage == 'ta'
                              ? site.openingHoursTamil
                              : site.openingHours,
                        ),
                        const Divider(height: 24),
                        _buildInfoRow(
                          context,
                          Icons.monetization_on,
                          languageProvider.translate("Entry Fee"),
                          languageProvider.currentLanguage == 'ta'
                              ? site.entryFeeTamil
                              : site.entryFee,
                        ),
                        const Divider(height: 24),
                        _buildInfoRow(
                          context,
                          Icons.location_on,
                          languageProvider.translate("Distance"),
                          site.distance,
                        ),
                        const Divider(height: 24),
                        _buildInfoRow(
                          context,
                          Icons.gps_fixed,
                          languageProvider.translate("Coordinates"),
                          "${site.latitude.toStringAsFixed(4)}, ${site.longitude.toStringAsFixed(4)}",
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    languageProvider.translate("About"),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    languageProvider.currentLanguage == 'ta'
                        ? site.descriptionTamil
                        : site.description,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          await _launchMaps(site.latitude, site.longitude);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Could not open maps: $e')),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF5722),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.directions),
                          const SizedBox(width: 8),
                          Text(
                            languageProvider.translate("GET DIRECTIONS"),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () async {
                        try {
                          final Uri mapLocationUrl = Uri.parse(
                            'https://www.google.com/maps/search/?api=1&query=${site.latitude},${site.longitude}',
                          );

                          if (await canLaunchUrl(mapLocationUrl)) {
                            await launchUrl(mapLocationUrl,
                                mode: LaunchMode.externalApplication);
                          } else {
                            throw 'Could not launch maps';
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Could not open maps: $e')),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFF5722),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Color(0xFFFF5722)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.map),
                          const SizedBox(width: 8),
                          Text(
                            languageProvider.translate("VIEW ON MAP"),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildInfoRow(
      BuildContext context, IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFFF5722), size: 22),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class HeritageSite {
  final String name;
  final String nameTamil;
  final String description;
  final String descriptionTamil;
  final String distance;
  final String imageAsset;
  final double rating;
  final String openingHours;
  final String openingHoursTamil;
  final String entryFee;
  final String entryFeeTamil;
  final String yearBuilt;
  final double latitude;
  final double longitude;

  HeritageSite({
    required this.name,
    required this.nameTamil,
    required this.description,
    required this.descriptionTamil,
    required this.distance,
    required this.imageAsset,
    required this.rating,
    required this.openingHours,
    required this.openingHoursTamil,
    required this.entryFee,
    required this.entryFeeTamil,
    required this.yearBuilt,
    required this.latitude,
    required this.longitude,
  });
}
