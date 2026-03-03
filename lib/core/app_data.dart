import 'app_types.dart';

const List<CityPreset> cityPresets = <CityPreset>[
  CityPreset(
    id: 'makkah',
    city: 'Makkah',
    region: 'Saudi Arabia',
    latitude: 21.3891,
    longitude: 39.8579,
    timeZoneId: 'Asia/Riyadh',
  ),
  CityPreset(
    id: 'madinah',
    city: 'Madinah',
    region: 'Saudi Arabia',
    latitude: 24.5247,
    longitude: 39.5692,
    timeZoneId: 'Asia/Riyadh',
  ),
  CityPreset(
    id: 'new_york',
    city: 'New York',
    region: 'United States',
    latitude: 40.7128,
    longitude: -74.0060,
    timeZoneId: 'America/New_York',
  ),
  CityPreset(
    id: 'chicago',
    city: 'Chicago',
    region: 'United States',
    latitude: 41.8781,
    longitude: -87.6298,
    timeZoneId: 'America/Chicago',
  ),
  CityPreset(
    id: 'istanbul',
    city: 'Istanbul',
    region: 'Turkey',
    latitude: 41.0082,
    longitude: 28.9784,
    timeZoneId: 'Europe/Istanbul',
  ),
  CityPreset(
    id: 'cairo',
    city: 'Cairo',
    region: 'Egypt',
    latitude: 30.0444,
    longitude: 31.2357,
    timeZoneId: 'Africa/Cairo',
  ),
  CityPreset(
    id: 'dubai',
    city: 'Dubai',
    region: 'United Arab Emirates',
    latitude: 25.2048,
    longitude: 55.2708,
    timeZoneId: 'Asia/Dubai',
  ),
  CityPreset(
    id: 'singapore',
    city: 'Singapore',
    region: 'Singapore',
    latitude: 1.3521,
    longitude: 103.8198,
    timeZoneId: 'Asia/Singapore',
  ),
  CityPreset(
    id: 'kuala_lumpur',
    city: 'Kuala Lumpur',
    region: 'Malaysia',
    latitude: 3.1390,
    longitude: 101.6869,
    timeZoneId: 'Asia/Kuala_Lumpur',
  ),
  CityPreset(
    id: 'karachi',
    city: 'Karachi',
    region: 'Pakistan',
    latitude: 24.8607,
    longitude: 67.0011,
    timeZoneId: 'Asia/Karachi',
  ),
  CityPreset(
    id: 'jakarta',
    city: 'Jakarta',
    region: 'Indonesia',
    latitude: -6.2088,
    longitude: 106.8456,
    timeZoneId: 'Asia/Jakarta',
  ),
  CityPreset(
    id: 'london',
    city: 'London',
    region: 'United Kingdom',
    latitude: 51.5072,
    longitude: -0.1276,
    timeZoneId: 'Europe/London',
  ),
];

const List<DhikrEntry> adhkarEntries = <DhikrEntry>[
  DhikrEntry(
    category: DhikrCategory.morning,
    title: 'Morning protection',
    arabic: 'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ',
    transliteration:
        'Allahumma bika asbahna wa bika amsayna wa bika nahya wa bika namootu wa ilaykan-nushoor.',
    translation:
        'O Allah, by You we enter the morning, by You we enter the evening, by You we live and die, and to You is the resurrection.',
    reference: 'Abu Dawud 5068',
    repetitions: 1,
  ),
  DhikrEntry(
    category: DhikrCategory.morning,
    title: 'Sayyid al-Istighfar',
    arabic:
        'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلٰهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ',
    transliteration:
        'Allahumma anta rabbi la ilaha illa anta khalaqtani wa ana abduka wa ana ala ahdika wa wadika mastata\'tu.',
    translation:
        'O Allah, You are my Lord. None has the right to be worshipped except You. You created me and I am Your servant.',
    reference: 'Bukhari 6306',
    repetitions: 1,
  ),
  DhikrEntry(
    category: DhikrCategory.morning,
    title: 'Perfect words of Allah',
    arabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
    transliteration: 'A\'oodhu bikalimat-illahit-tammati min sharri ma khalaq.',
    translation: 'I seek refuge in the perfect words of Allah from the evil of what He created.',
    reference: 'Muslim 2708',
    repetitions: 3,
  ),
  DhikrEntry(
    category: DhikrCategory.evening,
    title: 'Evening arrival',
    arabic: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ',
    transliteration: 'Amsayna wa amsal-mulku lillah wal-hamdu lillah.',
    translation: 'We have entered the evening and the dominion belongs to Allah, and all praise belongs to Allah.',
    reference: 'Muslim 2723',
    repetitions: 1,
  ),
  DhikrEntry(
    category: DhikrCategory.evening,
    title: 'Three Quls',
    arabic: 'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
    transliteration:
        'Qul Huwa Allahu Ahad. Qul A\'oodhu bi Rabbil-Falaq. Qul A\'oodhu bi Rabbin-Nas.',
    translation: 'Recite Surah al-Ikhlas, al-Falaq, and an-Nas in the evening.',
    reference: 'Abu Dawud 5082',
    repetitions: 3,
  ),
  DhikrEntry(
    category: DhikrCategory.evening,
    title: 'Contentment with Allah',
    arabic: 'رَضِيتُ بِاللَّهِ رَبًّا وَبِالْإِسْلَامِ دِينًا وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا',
    transliteration:
        'Radiytu billahi rabban wa bil-Islami deenan wa bi Muhammadin sallallahu alayhi wasallama nabiyyan.',
    translation:
        'I am pleased with Allah as Lord, with Islam as religion, and with Muhammad as Prophet.',
    reference: 'Tirmidhi 3389',
    repetitions: 3,
  ),
  DhikrEntry(
    category: DhikrCategory.travel,
    title: 'Travel supplication',
    arabic:
        'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَىٰ رَبِّنَا لَمُنْقَلِبُونَ',
    transliteration:
        'Subhan-alladhi sakhkhara lana hadha wa ma kunna lahu muqrineen wa inna ila rabbina lamunqaliboon.',
    translation:
        'Glory to Him who subjected this for us, and we could never have accomplished it by ourselves, and surely to our Lord we will return.',
    reference: 'Muslim 1342',
    repetitions: 1,
  ),
  DhikrEntry(
    category: DhikrCategory.travel,
    title: 'Protection on journeys',
    arabic:
        'اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَىٰ وَمِنَ الْعَمَلِ مَا تَرْضَىٰ',
    transliteration:
        'Allahumma inna nas\'aluka fi safarina hadhal-birra wat-taqwa wa minal-amali ma tarda.',
    translation:
        'O Allah, we ask You during this journey of ours for righteousness, piety, and deeds that please You.',
    reference: 'Muslim 1342',
    repetitions: 1,
  ),
  DhikrEntry(
    category: DhikrCategory.sleep,
    title: 'Ayat al-Kursi',
    arabic:
        'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ',
    transliteration:
        'Allahu la ilaha illa Huwa al-Hayyul-Qayyoom, la ta\'khudhuhu sinatun wa la nawm...',
    translation:
        'Allah, there is no deity except Him, the Ever-Living, the Sustainer of existence. Neither drowsiness overtakes Him nor sleep.',
    reference: 'Bukhari 2311',
    repetitions: 1,
  ),
  DhikrEntry(
    category: DhikrCategory.sleep,
    title: 'Sleeping on tawhid',
    arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
    transliteration: 'Bismika Allahumma amootu wa ahya.',
    translation: 'In Your name, O Allah, I die and I live.',
    reference: 'Bukhari 6324',
    repetitions: 1,
  ),
  DhikrEntry(
    category: DhikrCategory.sleep,
    title: 'Last two verses of al-Baqarah',
    arabic: 'آمَنَ الرَّسُولُ بِمَا أُنْزِلَ إِلَيْهِ مِنْ رَبِّهِ...',
    transliteration: 'Amanar-rasoolu bima unzila ilayhi min rabbihi...',
    translation: 'Recite the last two verses of Surah al-Baqarah before sleep.',
    reference: 'Bukhari 5009',
    repetitions: 1,
  ),
];
