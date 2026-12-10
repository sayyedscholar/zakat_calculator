/// Authentic Qur'anic verses and hadith about zakat, charity and wealth.
///
/// Every entry carries its reference. Qur'an references use surah:ayah and
/// hadith references use the standard collection + number so readers can verify
/// them in their own language.
enum QuoteKind { quran, hadith }

class IslamicQuote {
  final QuoteKind kind;

  /// Original Arabic text (kept verbatim for the Qur'an and the hadith wording).
  final String arabic;

  /// Translation keyed by language code: en, ur, hi.
  final Map<String, String> translation;

  /// Reference keyed by language code: en, ur, ar, hi.
  final Map<String, String> reference;

  const IslamicQuote({
    required this.kind,
    required this.arabic,
    required this.translation,
    required this.reference,
  });

  String translationFor(String languageCode) =>
      translation[languageCode] ?? translation['en']!;

  String referenceFor(String languageCode) =>
      reference[languageCode] ?? reference['en']!;
}

const List<IslamicQuote> islamicQuotes = [
  // ─── Qur'an ────────────────────────────────────────────────────────────────
  IslamicQuote(
    kind: QuoteKind.quran,
    arabic:
        'وَأَقِيمُوا الصَّلَاةَ وَآتُوا الزَّكَاةَ وَارْكَعُوا مَعَ الرَّاكِعِينَ',
    translation: {
      'en':
          'And establish prayer and give zakah and bow with those who bow [in worship and obedience].',
      'ur':
          'اور نماز قائم کرو، زکوٰۃ ادا کرو اور رکوع کرنے والوں کے ساتھ رکوع کرو۔',
      'hi':
          'और नमाज़ क़ायम करो, ज़कात दो और रुकू करने वालों के साथ रुकू करो।',
    },
    reference: {
      'en': "Qur'an 2:43",
      'ur': 'القرآن 2:43',
      'ar': 'سورة البقرة، الآية 43',
      'hi': 'क़ुरआन 2:43',
    },
  ),
  IslamicQuote(
    kind: QuoteKind.quran,
    arabic:
        'إِنَّمَا الصَّدَقَاتُ لِلْفُقَرَاءِ وَالْمَسَاكِينِ وَالْعَامِلِينَ عَلَيْهَا وَالْمُؤَلَّفَةِ قُلُوبُهُمْ وَفِي الرِّقَابِ وَالْغَارِمِينَ وَفِي سَبِيلِ اللَّهِ وَابْنِ السَّبِيلِ ۖ فَرِيضَةً مِّنَ اللَّهِ ۗ وَاللَّهُ عَلِيمٌ حَكِيمٌ',
    translation: {
      'en':
          'Zakah expenditures are only for the poor and for the needy, for those employed to collect it, for bringing hearts together, for freeing captives, for those in debt, for the cause of Allah, and for the stranded traveller — an obligation from Allah. And Allah is Knowing and Wise.',
      'ur':
          'زکوٰۃ تو صرف فقراء، مساکین، اس کے عاملین، جن کے دل مانوس کیے جائیں، غلاموں کی آزادی، مقروضوں، اللہ کی راہ میں اور مسافروں کے لیے ہے۔ یہ اللہ کی طرف سے فریضہ ہے، اور اللہ علیم و حکیم ہے۔',
      'hi':
          'ज़कात तो केवल फ़क़ीरों, मिस्कीनों, उसके कर्मचारियों, दिलों को जोड़ने, दासों को आज़ाद करने, क़र्ज़दारों, अल्लाह के रास्ते में और मुसाफ़िरों के लिए है। यह अल्लाह की ओर से फ़र्ज़ है, और अल्लाह जानने वाला हिकमत वाला है।',
    },
    reference: {
      'en': "Qur'an 9:60",
      'ur': 'القرآن 9:60',
      'ar': 'سورة التوبة، الآية 60',
      'hi': 'क़ुरआन 9:60',
    },
  ),
  IslamicQuote(
    kind: QuoteKind.quran,
    arabic:
        'مَّثَلُ الَّذِينَ يُنفِقُونَ أَمْوَالَهُمْ فِي سَبِيلِ اللَّهِ كَمَثَلِ حَبَّةٍ أَنبَتَتْ سَبْعَ سَنَابِلَ فِي كُلِّ سُنبُلَةٍ مِّائَةُ حَبَّةٍ ۗ وَاللَّهُ يُضَاعِفُ لِمَن يَشَاءُ ۗ وَاللَّهُ وَاسِعٌ عَلِيمٌ',
    translation: {
      'en':
          'The example of those who spend their wealth in the way of Allah is like a seed which grows seven spikes; in each spike is a hundred grains. And Allah multiplies His reward for whom He wills. And Allah is all-Encompassing and Knowing.',
      'ur':
          'جو لوگ اللہ کی راہ میں اپنا مال خرچ کرتے ہیں ان کی مثال اس بیج کی طرح ہے جو سات بالیاں اگائے اور ہر بالی میں سو دانے ہوں۔ اللہ جسے چاہے کئی گنا بڑھا دے، اور اللہ وسعت والا علم والا ہے۔',
      'hi':
          'जो लोग अल्लाह के रास्ते में अपना माल ख़र्च करते हैं, उनकी मिसाल उस बीज जैसी है जो सात बालियाँ उगाए और हर बाली में सौ दाने हों। अल्लाह जिसे चाहे कई गुना बढ़ा दे, और अल्लाह बड़ी वसीयत और इल्म वाला है।',
    },
    reference: {
      'en': "Qur'an 2:261",
      'ur': 'القرآن 2:261',
      'ar': 'سورة البقرة، الآية 261',
      'hi': 'क़ुरआन 2:261',
    },
  ),
  IslamicQuote(
    kind: QuoteKind.quran,
    arabic:
        'خُذْ مِنْ أَمْوَالِهِمْ صَدَقَةً تُطَهِّرُهُمْ وَتُزَكِّيهِم بِهَا وَصَلِّ عَلَيْهِمْ ۖ إِنَّ صَلَاتَكَ سَكَنٌ لَّهُمْ ۗ وَاللَّهُ سَمِيعٌ عَلِيمٌ',
    translation: {
      'en':
          'Take from their wealth a charity by which you purify them and cause them to increase, and invoke Allah\u2019s blessings upon them. Indeed, your invocations are reassurance for them. And Allah is Hearing and Knowing.',
      'ur':
          'ان کے مالوں میں سے زکوٰۃ لو جو انہیں پاک کر دے اور ان کا تزکیہ کرے، اور ان کے لیے دعا کرو، بے شک تمہاری دعا ان کے لیے سکون ہے، اور اللہ سننے والا جاننے والا ہے۔',
      'hi':
          'उनके मालों में से ज़कात लो जो उन्हें पाक करे और उनका तज़किया करे, और उनके लिए दुआ करो, बेशक तुम्हारी दुआ उनके लिए सुकून है, और अल्लाह सुनने वाला जानने वाला है।',
    },
    reference: {
      'en': "Qur'an 9:103",
      'ur': 'القرآن 9:103',
      'ar': 'سورة التوبة، الآية 103',
      'hi': 'क़ुरआन 9:103',
    },
  ),
  IslamicQuote(
    kind: QuoteKind.quran,
    arabic: 'وَفِي أَمْوَالِهِمْ حَقٌّ لِّلسَّائِلِ وَالْمَحْرُومِ',
    translation: {
      'en':
          'And in their wealth there was a right for the beggar and the deprived.',
      'ur': 'اور ان کے مالوں میں سائل اور محروم کا حق تھا۔',
      'hi': 'और उनके मालों में माँगने वाले और वंचित का हक़ था।',
    },
    reference: {
      'en': "Qur'an 51:19",
      'ur': 'القرآن 51:19',
      'ar': 'سورة الذاريات، الآية 19',
      'hi': 'क़ुरआन 51:19',
    },
  ),
  IslamicQuote(
    kind: QuoteKind.quran,
    arabic:
        'وَأَقِيمُوا الصَّلَاةَ وَآتُوا الزَّكَاةَ ۚ وَمَا تُقَدِّمُوا لِأَنفُسِكُم مِّنْ خَيْرٍ تَجِدُوهُ عِندَ اللَّهِ ۗ إِنَّ اللَّهَ بِمَا تَعْمَلُونَ بَصِيرٌ',
    translation: {
      'en':
          'And establish prayer and give zakah, and whatever good you put forward for yourselves — indeed, you will find it with Allah. Indeed, Allah is Seeing of what you do.',
      'ur':
          'اور نماز قائم کرو اور زکوٰۃ ادا کرو، اور جو بھلائی تم اپنے لیے آگے بھیجو گے اسے اللہ کے پاس پا لو گے، بے شک اللہ تمہارے اعمال دیکھنے والا ہے۔',
      'hi':
          'और नमाज़ क़ायम करो और ज़कात दो, और जो भलाई तुम अपने लिए आगे भेजोगे उसे अल्लाह के पास पा लोगे, बेशक अल्लाह तुम्हारे कर्मों को देखने वाला है।',
    },
    reference: {
      'en': "Qur'an 2:110",
      'ur': 'القرآن 2:110',
      'ar': 'سورة البقرة، الآية 110',
      'hi': 'क़ुरआन 2:110',
    },
  ),
  IslamicQuote(
    kind: QuoteKind.quran,
    arabic:
        'الَّذِينَ يُنفِقُونَ أَمْوَالَهُم بِاللَّيْلِ وَالنَّهَارِ سِرًّا وَعَلَانِيَةً فَلَهُمْ أَجْرُهُمْ عِندَ رَبِّهِمْ وَلَا خَوْفٌ عَلَيْهِمْ وَلَا هُمْ يَحْزَنُونَ',
    translation: {
      'en':
          'Those who spend their wealth by night and day, privately and publicly — their reward is with their Lord, and there will be no fear upon them, nor will they grieve.',
      'ur':
          'جو لوگ رات اور دن، چھپ کر اور کھلے اپنا مال خرچ کرتے ہیں، ان کا اجر ان کے رب کے پاس ہے، نہ ان پر کوئی خوف ہوگا اور نہ وہ غمگین ہوں گے۔',
      'hi':
          'जो लोग रात और दिन, छिपकर और खुले तौर पर अपना माल ख़र्च करते हैं, उनका अज्र उनके रब के पास है, न उन पर कोई ख़ौफ़ होगा और न वे ग़मगीन होंगे।',
    },
    reference: {
      'en': "Qur'an 2:274",
      'ur': 'القرآن 2:274',
      'ar': 'سورة البقرة، الآية 274',
      'hi': 'क़ुरआन 2:274',
    },
  ),

  // ─── Hadith ────────────────────────────────────────────────────────────────
  IslamicQuote(
    kind: QuoteKind.hadith,
    arabic:
        'بُنِيَ الْإِسْلَامُ عَلَى خَمْسٍ: شَهَادَةِ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَأَنَّ مُحَمَّدًا رَسُولُ اللَّهِ، وَإِقَامِ الصَّلَاةِ، وَإِيتَاءِ الزَّكَاةِ، وَالْحَجِّ، وَصَوْمِ رَمَضَانَ',
    translation: {
      'en':
          'Islam is built upon five: the testimony that there is no god but Allah and that Muhammad is the Messenger of Allah, establishing prayer, paying zakah, performing Hajj, and fasting Ramadan.',
      'ur':
          'اسلام پانچ ستونوں پر قائم ہے: اللہ کے سوا کوئی معبود نہیں اور محمد ﷺ اللہ کے رسول ہیں کی گواہی، نماز قائم کرنا، زکوٰۃ ادا کرنا، حج کرنا اور رمضان کے روزے رکھنا۔',
      'hi':
          'इस्लाम पाँच चीज़ों पर क़ायम है: यह गवाही कि अल्लाह के सिवा कोई इबादत के लायक़ नहीं और मुहम्मद ﷺ अल्लाह के रसूल हैं, नमाज़ क़ायम करना, ज़कात देना, हज करना और रमज़ान के रोज़े रखना।',
    },
    reference: {
      'en': 'Sahih al-Bukhari 8; Sahih Muslim 16',
      'ur': 'صحیح بخاری 8؛ صحیح مسلم 16',
      'ar': 'صحيح البخاري 8؛ صحيح مسلم 16',
      'hi': 'सहीह अल-बुख़ारी 8; सहीह मुस्लिम 16',
    },
  ),
  IslamicQuote(
    kind: QuoteKind.hadith,
    arabic: 'اتَّقُوا النَّارَ وَلَوْ بِشِقِّ تَمْرَةٍ',
    translation: {
      'en':
          'Protect yourselves from the Fire, even with half a date (given in charity).',
      'ur': 'آگ سے بچو اگرچہ کھجور کے آدھے دانے کے ذریعے ہو۔',
      'hi': 'आग से बचो, अगरचे खजूर के आधे दाने के ज़रिए ही हो।',
    },
    reference: {
      'en': 'Sahih al-Bukhari 1413; Sahih Muslim 1016',
      'ur': 'صحیح بخاری 1413؛ صحیح مسلم 1016',
      'ar': 'صحيح البخاري 1413؛ صحيح مسلم 1016',
      'hi': 'सहीह अल-बुख़ारी 1413; सहीह मुस्लिम 1016',
    },
  ),
  IslamicQuote(
    kind: QuoteKind.hadith,
    arabic: 'مَا نَقَصَتْ صَدَقَةٌ مِنْ مَالٍ',
    translation: {
      'en': 'Charity does not decrease wealth.',
      'ur': 'صدقہ مال کو کم نہیں کرتا۔',
      'hi': 'सदक़ा माल को कम नहीं करता।',
    },
    reference: {
      'en': 'Sahih Muslim 2588',
      'ur': 'صحیح مسلم 2588',
      'ar': 'صحيح مسلم 2588',
      'hi': 'सहीह मुस्लिम 2588',
    },
  ),
  IslamicQuote(
    kind: QuoteKind.hadith,
    arabic:
        'لَا يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ',
    translation: {
      'en':
          'None of you truly believes until he loves for his brother what he loves for himself.',
      'ur':
          'تم میں سے کوئی اس وقت تک کامل مومن نہیں ہو سکتا جب تک اپنے بھائی کے لیے وہی نہ چاہے جو اپنے لیے چاہتا ہے۔',
      'hi':
          'तुम में से कोई तब तक पूरा मोमिन नहीं हो सकता जब तक अपने भाई के लिए वही न चाहे जो अपने लिए चाहता है।',
    },
    reference: {
      'en': 'Sahih al-Bukhari 13; Sahih Muslim 45',
      'ur': 'صحیح بخاری 13؛ صحیح مسلم 45',
      'ar': 'صحيح البخاري 13؛ صحيح مسلم 45',
      'hi': 'सहीह अल-बुख़ारी 13; सहीह मुस्लिम 45',
    },
  ),
  IslamicQuote(
    kind: QuoteKind.hadith,
    arabic:
        'مَنْ نَفَّسَ عَنْ مُؤْمِنٍ كُرْبَةً مِنْ كُرَبِ الدُّنْيَا نَفَّسَ اللَّهُ عَنْهُ كُرْبَةً مِنْ كُرَبِ يَوْمِ الْقِيَامَةِ',
    translation: {
      'en':
          'Whoever relieves a believer\u2019s distress in this world, Allah will relieve his distress on the Day of Resurrection.',
      'ur':
          'جو کسی مومن کی دنیا کی پریشانی دور کرے، اللہ قیامت کے دن اس کی پریشانی دور فرمائے گا۔',
      'hi':
          'जो किसी मोमिन की दुनिया की तकलीफ़ दूर करे, अल्लाह क़ियामत के दिन उसकी तकलीफ़ दूर करेगा।',
    },
    reference: {
      'en': 'Sahih Muslim 2699',
      'ur': 'صحیح مسلم 2699',
      'ar': 'صحيح مسلم 2699',
      'hi': 'सहीह मुस्लिम 2699',
    },
  ),
];
