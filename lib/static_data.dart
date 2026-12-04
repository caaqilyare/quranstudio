import 'package:flutter/material.dart';
import 'models.dart';

/// Reciters supported by the Quran.com QDC audio API.
const List<Reciter> reciters = [
  Reciter(1, 'AbdulBaset AbdulSamad (Mujawwad)'),
  Reciter(2, 'AbdulBaset AbdulSamad'),
  Reciter(158, 'Abdullah Ali Jabir'),
  Reciter(3, 'Abdur-Rahman as-Sudais'),
  Reciter(4, 'Abu Bakr al-Shatri'),
  Reciter(19, 'Ahmed ibn Ali al-Ajmy'),
  Reciter(160, 'Bandar Baleela'),
  Reciter(5, 'Hani ar-Rifai'),
  Reciter(161, 'Khalifah Al Tunaiji'),
  Reciter(159, 'Maher al-Muaiqly'),
  Reciter(6, 'Mahmoud Khalil Al-Husary'),
  Reciter(7, 'Mishari Rashid al-`Afasy'),
  Reciter(9, 'Mohamed Siddiq al-Minshawi'),
  Reciter(13, 'Sa\'ad al-Ghamdi'),
  Reciter(10, 'Sa\'ud ash-Shuraim'),
  Reciter(12, 'Mahmoud Khalil Al-Husary (Muallim)'),
  Reciter(173, 'Mishari Rashid al-`Afasy'),
  Reciter(168, 'Mohamed Siddiq al-Minshawi (Kids repeat)'),
  Reciter(174, 'Yasser Ad Dussary'),
];

/// Curated verse translations from api.quran.com/api/v4/resources/translations
/// plus the Somali QuranEnc translation.
const List<TranslationOption> translations = [
  TranslationOption(
    9001,
    'so',
    'Somali',
    'Abdullah Hasan Yaqoub',
    source: TranslationSource.quranEnc,
    externalKey: 'somali_yacob',
  ),
  TranslationOption(46, 'so', 'Somali', 'Mahmud Muhammad Abduh'),
  TranslationOption(234, 'ur', 'Urdu', 'Fatah Muhammad Jalandhari'),
  TranslationOption(54, 'ur', 'Urdu', 'Maulana Muhammad Junagarhi'),
  TranslationOption(97, 'ur', 'Urdu', 'Tafheem e Qur\'an - Syed Abu Ali Maududi'),
  TranslationOption(158, 'ur', 'Urdu', 'Bayan-ul-Quran'),
  TranslationOption(151, 'ur', 'Urdu', 'Shaykh al-Hind Mahmud al-Hasan (Tafsir E Usmani)'),
  TranslationOption(156, 'ur', 'Urdu', 'Fe Zilal al-Qur\'an'),
  TranslationOption(819, 'ur', 'Urdu', 'Maulana Wahiduddin Khan'),
  TranslationOption(831, 'ur', 'Urdu', 'Abul Ala Maududi (Roman Urdu)'),
  TranslationOption(20, 'en', 'English', 'Saheeh International'),
  TranslationOption(22, 'en', 'English', 'A. Yusuf Ali'),
  TranslationOption(19, 'en', 'English', 'M. Pickthall'),
  TranslationOption(85, 'en', 'English', 'M.A.S. Abdel Haleem'),
  TranslationOption(84, 'en', 'English', 'T. Usmani'),
  TranslationOption(95, 'en', 'English', 'A. Maududi (Tafhim commentary)'),
  TranslationOption(149, 'en', 'English', 'Fadel Soliman, Bridges\' translation'),
  TranslationOption(203, 'en', 'English', 'Al-Hilali & Khan'),
  TranslationOption(122, 'hi', 'Hindi', 'Maulana Azizul Haque al-Umari'),
  TranslationOption(161, 'bn', 'Bengali', 'Taisirul Quran'),
  TranslationOption(163, 'bn', 'Bengali', 'Sheikh Mujibur Rahman'),
  TranslationOption(162, 'bn', 'Bengali', 'Rawai Al-bayan'),
  TranslationOption(213, 'bn', 'Bengali', 'Dr. Abu Bakr Muhammad Zakaria'),
  TranslationOption(77, 'tr', 'Turkish', 'Turkish Translation (Diyanet)'),
  TranslationOption(52, 'tr', 'Turkish', 'Elmalili Hamdi Yazir'),
  TranslationOption(124, 'tr', 'Turkish', 'Muslim Shahin'),
  TranslationOption(112, 'tr', 'Turkish', 'Shaban Britch'),
  TranslationOption(33, 'id', 'Indonesian', 'Indonesian Islamic Affairs Ministry'),
  TranslationOption(134, 'id', 'Indonesian', 'King Fahad Quran Complex'),
  TranslationOption(141, 'id', 'Indonesian', 'The Sabiq Company'),
  TranslationOption(31, 'fr', 'French', 'Muhammad Hamidullah'),
  TranslationOption(779, 'fr', 'French', 'Rashid Maash'),
  TranslationOption(136, 'fr', 'French', 'Montada Islamic Foundation'),
  TranslationOption(83, 'es', 'Spanish', 'Sheikh Isa Garcia'),
  TranslationOption(140, 'es', 'Spanish', 'Montada Islamic Foundation'),
  TranslationOption(199, 'es', 'Spanish', 'Noor International Center'),
  TranslationOption(45, 'ru', 'Russian', 'Russian Translation (Elmir Kuliev)'),
  TranslationOption(79, 'ru', 'Russian', 'Abu Adel'),
  TranslationOption(27, 'de', 'German', 'Frank Bubenheim and Nadeem'),
  TranslationOption(208, 'de', 'German', 'Abu Reda Muhammad ibn Ahmad'),
  TranslationOption(153, 'it', 'Italian', 'Hamza Roberto Piccardo'),
  TranslationOption(209, 'it', 'Italian', 'Othman al-Sharif'),
  TranslationOption(135, 'fa', 'Persian', 'IslamHouse.com'),
  TranslationOption(29, 'fa', 'Persian', 'Hussein Taji Kal Dari'),
  TranslationOption(43, 'pt', 'Portuguese', 'Portuguese Translation (Samir)'),
  TranslationOption(103, 'pt', 'Portuguese', 'Helmi Nasr'),
  TranslationOption(39, 'ms', 'Malay', 'Abdullah Muhammad Basmeih'),
  TranslationOption(50, 'ta', 'Tamil', 'Jan Trust Foundation'),
  TranslationOption(133, 'ta', 'Tamil', 'Abdul Hameed Baqavi'),
  TranslationOption(229, 'ta', 'Tamil', 'Sheikh Omar Sharif bin Abdul Salam'),
  TranslationOption(238, 'sd', 'Sindhi', 'Taj Mehmood Amroti'),
  TranslationOption(118, 'ps', 'Pashto', 'Zakaria Abulsalam'),
  TranslationOption(101, 'uz', 'Uzbek', 'Alauddin Mansour'),
  TranslationOption(127, 'uz', 'Uzbek', 'Muhammad Sodik Muhammad Yusuf'),
  TranslationOption(56, 'zh', 'Chinese', 'Chinese Translation (Simplified) - Ma Jain'),
  TranslationOption(109, 'zh', 'Chinese', 'Muhammad Makin'),
  TranslationOption(235, 'nl', 'Dutch', 'Malak Faris Abdalsalaam'),
  TranslationOption(144, 'nl', 'Dutch', 'Sofian S. Siregar'),
  TranslationOption(49, 'sw', 'Swahili', 'Ali Muhsin Al-Barwani'),
  TranslationOption(231, 'sw', 'Swahili', 'Dr. Abdullah Muhammad Abu Bakr and Sheikh Nasir Khamis'),
];

List<TranslationOption> translationsFor(String code) =>
    translations.where((t) => t.languageCode == code).toList();

List<({String code, String name})> get translationLanguages {
  final seen = <String>{};
  final out = <({String code, String name})>[];
  for (final t in translations) {
    if (seen.add(t.languageCode)) {
      out.add((code: t.languageCode, name: t.languageName));
    }
  }
  return out;
}

TranslationOption translationById(int id) => translations.firstWhere(
      (t) => t.id == id,
      orElse: () => translations.first,
    );

/// The best Quran.com translation for a language. Used to fill gaps when an
/// external provider (QuranEnc) has a missing or untranslated ayah.
int quranComTranslationIdFor(String code) {
  for (final t in translations) {
    if (t.languageCode == code && t.source == TranslationSource.quranCom) {
      return t.id;
    }
  }
  return 20;
}

const List<ThemePreset> themePresets = [
  ThemePreset(
    name: 'Emerald',
    background: Color(0xFF0B1D17),
    backgroundAlt: Color(0xFF12352A),
    text: Color(0xFFFFFFFF),
    highlight: Color(0xFFFACC15),
    accent: Color(0xFFE6C87A),
    translation: Color(0xFFE5E7EB),
    verseNumber: Color(0xFFE6C87A),
  ),
  ThemePreset(
    name: 'Midnight',
    background: Color(0xFF070B18),
    backgroundAlt: Color(0xFF101D3A),
    text: Color(0xFFF8FAFC),
    highlight: Color(0xFF7DD3FC),
    accent: Color(0xFFC7A86B),
    translation: Color(0xFFCBD5E1),
    verseNumber: Color(0xFFC7A86B),
  ),
  ThemePreset(
    name: 'Desert',
    background: Color(0xFF1A0F0A),
    backgroundAlt: Color(0xFF3A1D12),
    text: Color(0xFFFFF7ED),
    highlight: Color(0xFFFDBA74),
    accent: Color(0xFFE7B778),
    translation: Color(0xFFFDE68A),
    verseNumber: Color(0xFFE7B778),
  ),
  ThemePreset(
    name: 'Rose',
    background: Color(0xFF12060C),
    backgroundAlt: Color(0xFF2A0D1A),
    text: Color(0xFFFFF1F2),
    highlight: Color(0xFFF9A8D4),
    accent: Color(0xFFE8B4B8),
    translation: Color(0xFFFBCFE8),
    verseNumber: Color(0xFFE8B4B8),
  ),
  ThemePreset(
    name: 'Black Gold',
    background: Color(0xFF09090B),
    backgroundAlt: Color(0xFF1A160C),
    text: Color(0xFFFFFFFF),
    highlight: Color(0xFFE6C87A),
    accent: Color(0xFFE6C87A),
    translation: Color(0xFFE4E4E7),
    verseNumber: Color(0xFFE6C87A),
  ),
  ThemePreset(
    name: 'Sapphire',
    background: Color(0xFF050B1F),
    backgroundAlt: Color(0xFF0C2452),
    text: Color(0xFFF8FAFC),
    highlight: Color(0xFF67E8F9),
    accent: Color(0xFF93C5FD),
    translation: Color(0xFFCBD5E1),
    verseNumber: Color(0xFF93C5FD),
  ),
  ThemePreset(
    name: 'Aurora',
    background: Color(0xFF07120F),
    backgroundAlt: Color(0xFF123B34),
    text: Color(0xFFF0FDFA),
    highlight: Color(0xFF5EEAD4),
    accent: Color(0xFF99F6E4),
    translation: Color(0xFFCCFBF1),
    verseNumber: Color(0xFF99F6E4),
  ),
  ThemePreset(
    name: 'Royal',
    background: Color(0xFF0B0618),
    backgroundAlt: Color(0xFF2A1055),
    text: Color(0xFFFAF5FF),
    highlight: Color(0xFFD8B4FE),
    accent: Color(0xFFC4B5FD),
    translation: Color(0xFFE9D5FF),
    verseNumber: Color(0xFFC4B5FD),
  ),
];

const List<GradientPreset> gradientPresets = [
  GradientPreset('Emerald', Color(0xFF0B1D17), Color(0xFF12352A)),
  GradientPreset('Midnight', Color(0xFF070B18), Color(0xFF101D3A)),
  GradientPreset('Desert', Color(0xFF1A0F0A), Color(0xFF3A1D12)),
  GradientPreset('Rose', Color(0xFF12060C), Color(0xFF2A0D1A)),
  GradientPreset('Black Gold', Color(0xFF09090B), Color(0xFF1A160C)),
  GradientPreset('Teal', Color(0xFF042F2E), Color(0xFF134E4A)),
  GradientPreset('Indigo', Color(0xFF1E1B4B), Color(0xFF312E81)),
  GradientPreset('Charcoal', Color(0xFF111113), Color(0xFF2A2A30)),
  GradientPreset('Sapphire', Color(0xFF050B1F), Color(0xFF0C2452)),
  GradientPreset('Aurora', Color(0xFF07120F), Color(0xFF123B34)),
  GradientPreset('Royal', Color(0xFF0B0618), Color(0xFF2A1055)),
  GradientPreset('Sunset', Color(0xFF1A0A12), Color(0xFF4A1D2A)),
  GradientPreset('Mint', Color(0xFF041A16), Color(0xFF0F3D33)),
];

/// One-tap Quran text looks, including the glow strength.
const List<QuranStylePreset> quranStylePresets = [
  QuranStylePreset(
    'Golden',
    Color(0xFFF6E3B0),
    Color(0xFFE6C87A),
    Color(0xFFE6C87A),
    0.6,
  ),
  QuranStylePreset(
    'Ivory',
    Color(0xFFF8FAFC),
    Color(0xFFFACC15),
    Color(0xFFE6C87A),
    0.35,
  ),
  QuranStylePreset(
    'Neon',
    Color(0xFF67E8F9),
    Color(0xFFF472B6),
    Color(0xFF22D3EE),
    0.95,
  ),
  QuranStylePreset(
    'Royal',
    Color(0xFFE9D5FF),
    Color(0xFFD8B4FE),
    Color(0xFFC4B5FD),
    0.7,
  ),
  QuranStylePreset(
    'Emerald',
    Color(0xFFA7F3D0),
    Color(0xFF5EEAD4),
    Color(0xFF99F6E4),
    0.6,
  ),
  QuranStylePreset(
    'Minimal',
    Color(0xFFFFFFFF),
    Color(0xFFFFFFFF),
    Color(0xFFA1A1AA),
    0.1,
  ),
];

const List<Color> swatchColors = [
  Color(0xFFFFFFFF), Color(0xFFF4F4F5), Color(0xFFA1A1AA), Color(0xFF52525B),
  Color(0xFF000000), Color(0xFFE6C87A), Color(0xFFFACC15), Color(0xFFF59E0B),
  Color(0xFFFB923C), Color(0xFFF87171), Color(0xFFEF4444), Color(0xFFE11D48),
  Color(0xFFF9A8D4), Color(0xFFC084FC), Color(0xFF818CF8), Color(0xFF60A5FA),
  Color(0xFF38BDF8), Color(0xFF2DD4BF), Color(0xFF34D399), Color(0xFF4ADE80),
  Color(0xFFA3E635), Color(0xFFE5E7EB), Color(0xFFD4AF37), Color(0xFF7DD3FC),
];
