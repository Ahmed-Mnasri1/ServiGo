import '../l10n/strings.dart';

/// Choices of the professional profile: services of each trade, cities of
/// each governorate, working days and parts of the day.

/// trade id -> service key -> [French, Arabic]
const Map<String, Map<String, List<String>>> servicesByTrade = {
  'plomberie': {
    'leaks': ['Fuites d\'eau', 'تسرّب المياه'],
    'heater': ['Chauffe-eau', 'سخّان الماء'],
    'bathroom': ['Salle de bain', 'بيت الحمّام'],
    'pipes': ['Canalisations bouchées', 'انسداد القنوات'],
  },
  'electricite': {
    'outage': ['Pannes de courant', 'انقطاع الكهرباء'],
    'sockets': ['Prises et lumières', 'المقابس والإنارة'],
    'panel': ['Tableau électrique', 'لوحة الكهرباء'],
    'install': ['Nouvelle installation', 'تركيب جديد'],
  },
  'climatisation': {
    'ac_install': ['Installation', 'التركيب'],
    'ac_service': ['Entretien', 'الصيانة'],
    'ac_gas': ['Recharge de gaz', 'تعبئة الغاز'],
    'ac_repair': ['Réparation', 'الإصلاح'],
  },
  'electromenager': {
    'washer': ['Machine à laver', 'آلة الغسيل'],
    'fridge': ['Réfrigérateur', 'الثلاجة'],
    'oven': ['Four et cuisinière', 'الفرن والطبّاخ'],
    'dishwasher': ['Lave-vaisselle', 'غسّالة الصحون'],
  },
  'menuiserie': {
    'doors': ['Portes et fenêtres', 'الأبواب والنوافذ'],
    'furniture': ['Meubles sur mesure', 'أثاث حسب الطلب'],
    'kitchen': ['Cuisines', 'المطابخ'],
    'wood_repair': ['Réparation', 'الإصلاح'],
  },
  'peinture': {
    'indoor': ['Intérieur', 'دهن داخلي'],
    'outdoor': ['Extérieur', 'دهن خارجي'],
    'damp': ['Traitement de l\'humidité', 'معالجة الرطوبة'],
    'decor': ['Décoration', 'الديكور'],
  },
};

/// governorate -> city (French name) -> Arabic name
const Map<String, Map<String, String>> citiesByGovernorate = {
  'Ariana': {
    'Ariana Ville': 'أريانة المدينة',
    'La Soukra': 'سكرة',
    'Raoued': 'رواد',
    'Ettadhamen': 'التضامن',
    'Mnihla': 'المنيهلة',
    'Sidi Thabet': 'سيدي ثابت',
  },
  'Béja': {
    'Béja': 'باجة',
    'Medjez el-Bab': 'مجاز الباب',
    'Testour': 'تستور',
    'Nefza': 'نفزة',
  },
  'Ben Arous': {
    'Ben Arous': 'بن عروس',
    'Radès': 'رادس',
    'Mégrine': 'مقرين',
    'Ezzahra': 'الزهراء',
    'Hammam Lif': 'حمام الأنف',
    'Boumhel': 'بومهل',
    'Fouchana': 'فوشانة',
    'Mornag': 'مرناق',
  },
  'Bizerte': {
    'Bizerte': 'بنزرت',
    'Menzel Bourguiba': 'منزل بورقيبة',
    'Mateur': 'ماطر',
    'Ras Jebel': 'رأس الجبل',
  },
  'Gabès': {
    'Gabès': 'قابس',
    'El Hamma': 'الحامة',
    'Mareth': 'مارث',
    'Métouia': 'المطوية',
  },
  'Gafsa': {
    'Gafsa': 'قفصة',
    'Métlaoui': 'المتلوي',
    'Redeyef': 'الرديف',
    'El Ksar': 'القصر',
  },
  'Jendouba': {
    'Jendouba': 'جندوبة',
    'Tabarka': 'طبرقة',
    'Aïn Draham': 'عين دراهم',
    'Bou Salem': 'بوسالم',
  },
  'Kairouan': {
    'Kairouan': 'القيروان',
    'Haffouz': 'حفوز',
    'Sbikha': 'السبيخة',
    'Bou Hajla': 'بوحجلة',
  },
  'Kasserine': {
    'Kasserine': 'القصرين',
    'Sbeïtla': 'سبيطلة',
    'Fériana': 'فريانة',
    'Thala': 'تالة',
  },
  'Kébili': {'Kébili': 'قبلي', 'Douz': 'دوز', 'Souk Lahad': 'سوق الأحد'},
  'Le Kef': {'Le Kef': 'الكاف', 'Dahmani': 'الدهماني', 'Tajerouine': 'تاجروين'},
  'Mahdia': {
    'Mahdia': 'المهدية',
    'Ksour Essef': 'قصور الساف',
    'El Jem': 'الجم',
    'Chebba': 'الشابة',
  },
  'La Manouba': {
    'La Manouba': 'منوبة',
    'Den Den': 'الدندان',
    'Douar Hicher': 'دوار هيشر',
    'Oued Ellil': 'وادي الليل',
    'Tebourba': 'طبربة',
  },
  'Médenine': {
    'Médenine': 'مدنين',
    'Djerba Houmt Souk': 'جربة حومة السوق',
    'Djerba Midoun': 'جربة ميدون',
    'Zarzis': 'جرجيس',
  },
  'Monastir': {
    'Monastir': 'المنستير',
    'Moknine': 'المكنين',
    'Ksar Hellal': 'قصر هلال',
    'Jemmal': 'جمال',
  },
  'Nabeul': {
    'Nabeul': 'نابل',
    'Hammamet': 'الحمامات',
    'Korba': 'قربة',
    'Kélibia': 'قليبية',
    'Grombalia': 'قرمبالية',
  },
  'Sfax': {
    'Sfax Ville': 'صفاقس المدينة',
    'Sakiet Ezzit': 'ساقية الزيت',
    'Sakiet Eddaïer': 'ساقية الدائر',
    'Thyna': 'طينة',
    'Mahrès': 'المحرس',
  },
  'Sidi Bouzid': {
    'Sidi Bouzid': 'سيدي بوزيد',
    'Regueb': 'الرقاب',
    'Meknassy': 'المكناسي',
  },
  'Siliana': {'Siliana': 'سليانة', 'Makthar': 'مكثر', 'Gaâfour': 'قعفور'},
  'Sousse': {
    'Sousse Ville': 'سوسة المدينة',
    'Hammam Sousse': 'حمام سوسة',
    'Akouda': 'أكودة',
    'M\'saken': 'مساكن',
    'Sahloul': 'سهلول',
  },
  'Tataouine': {
    'Tataouine': 'تطاوين',
    'Ghomrassen': 'غمراسن',
    'Remada': 'رمادة',
  },
  'Tozeur': {'Tozeur': 'توزر', 'Nefta': 'نفطة', 'Degache': 'دقاش'},
  'Tunis': {
    'Tunis Centre': 'تونس المدينة',
    'La Marsa': 'المرسى',
    'Le Bardo': 'باردو',
    'El Menzah': 'المنزه',
    'Carthage': 'قرطاج',
    'La Goulette': 'حلق الوادي',
    'El Omrane': 'العمران',
  },
  'Zaghouan': {'Zaghouan': 'زغوان', 'El Fahs': 'الفحص', 'Zriba': 'الزريبة'},
};

/// 1 = Monday ... 7 = Sunday : [French, Arabic]
const Map<int, List<String>> weekDays = {
  1: ['Lun', 'الإثنين'],
  2: ['Mar', 'الثلاثاء'],
  3: ['Mer', 'الأربعاء'],
  4: ['Jeu', 'الخميس'],
  5: ['Ven', 'الجمعة'],
  6: ['Sam', 'السبت'],
  7: ['Dim', 'الأحد'],
};

/// Parts of the day (texts in `strings.dart`: slot_*).
const List<String> daySlots = ['morning', 'afternoon', 'evening'];

String serviceName(String trade, String key, AppLang lang) =>
    servicesByTrade[trade]?[key]?[lang.isArabic ? 1 : 0] ?? key;

String cityName(String governorate, String city, AppLang lang) =>
    lang.isArabic ? (citiesByGovernorate[governorate]?[city] ?? city) : city;

String dayName(int day, AppLang lang) =>
    weekDays[day]?[lang.isArabic ? 1 : 0] ?? '$day';
