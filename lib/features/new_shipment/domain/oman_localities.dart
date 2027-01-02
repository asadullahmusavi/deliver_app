/// Attribution bundled in Flutter's license registry alongside the app fonts.
const String omanLocalitiesAttribution = '''
Oman localities

Place names, alternate spellings and approximate centres from GeoNames,
Oman extract of 31 December 2026. Licensed under CC BY 4.0.
https://www.geonames.org/
https://download.geonames.org/export/dump/OM.zip
https://download.geonames.org/export/dump/alternatenames/OM.zip
https://creativecommons.org/licenses/by/4.0/

Wilayat boundaries from the Ministry of Interior, Sultanate of Oman,
published by the National Centre for Statistics and Information (NCSI),
via geoBoundaries (2022, OMN-ADM2-50036033). Oman Open Data License.
https://www.geoboundaries.org/api/current/gbOpen/OMN/ADM2/
https://www.ncsi.gov.om/assets/docs/gov_license.pdf

Online area search includes Muscat Municipality housing areas, numbered
phases derived from plot groups, named roads and landmarks. The selected
names and approximate points have been matched to the Oman directory.
https://www.mm.gov.om/opendata.aspx
https://www.mm.gov.om/PDF/OpenDataLicense.pdf
https://geoportal.mm.gov.om/server/rest/services/MM/EnglishWebsite_mmm12c/MapServer

Additional places and roads © OpenStreetMap contributors (ODbL), January 2027.
https://www.openstreetmap.org/copyright

Changes include selecting populated places and industrial areas, assigning
each point to a wilayat, filtering duplicates, standardising place names
and adding translations and spelling variants. Coordinates are approximate.
''';

// Governorate key | wilayat EN | AR | locality EN | AR | lat | lon | aliases
const String omanLocalities = r'''
pickup_muscat|Muscat|مسقط|Old Muscat|مسقط القديمة|23.61468|58.59381|
pickup_muscat|Muscat|مسقط|Hillat as Suq|حلة السوق|23.62205|58.57221|
pickup_muscat|Muscat|مسقط|Ar Rawiyah|الراوية|23.60963|58.58365|
pickup_muscat|Muscat|مسقط|Waljat|ولجات|23.6148|58.59548|
pickup_muscat|Muscat|مسقط|Hillat an Niam|حلة النعم|23.60524|58.59705|
pickup_muscat|Muscat|مسقط|Hillat ar Rufayah|حلة الرفيعة|23.59532|58.5967|
pickup_muscat|Muscat|مسقط|Hillat an Nadi|حلة النادي|23.59168|58.59062|
pickup_muscat|Muscat|مسقط|Hillat as Sanadiq|حلة الصنادق|23.58901|58.59832|
pickup_muscat|Muscat|مسقط|Bandar ar Rawdah|بندر الروضة|23.58208|58.60568|
pickup_muscat|Muscat|مسقط|Tawiyan||23.60417|58.59694|
pickup_muscat|Muscat|مسقط|Yiti|يتي|23.53342|58.66669|
pickup_muscat|Muscat|مسقط|Tuwyan Yiti|طويان يتي|23.50715|58.66605|
pickup_muscat|Muscat|مسقط|Sidab|سداب|23.60181|58.59774|Sedab
pickup_muscat|Muscat|مسقط|Riyam|ريام|23.61972|58.57889|
pickup_muscat|Muscat|مسقط|Qantab|قنتب|23.56027|58.62765|
pickup_muscat|Muscat|مسقط|Al Khiran|الخيران|23.50085|58.73422|
pickup_muscat|Muscat|مسقط|Al Jissah|الجصة|23.54959|58.63915|Bandar Jissah;Jissah;Al Jissa;Bandar al Jissa
pickup_muscat|Muscat|مسقط|As Sifah|السيفة|23.43046|58.77904|Sifa
pickup_muscat|Muscat|مسقط|Al Bustan|البستان|23.57282|58.60982|
pickup_muscat|Muscat|مسقط|Haramil|حرامل|23.59372|58.60181|
pickup_muscat|Muscat|مسقط|Kalbuh|كلبوه|23.61894|58.58647|
pickup_muscat|Muscat|مسقط|Yankit|ينكت|23.51313|58.70097|Yenkit
pickup_muscat|Muscat|مسقط|Mayabin|ميابين|23.61071|58.58751|
pickup_muscat|Muscat|مسقط|Musayh|مسيح|23.5859|58.60332|
pickup_muscat|Muscat|مسقط|Al Majhab|المجحب|23.5458|58.64817|
pickup_muscat|Muscat|مسقط|Hanshaft|حنشفت|23.53497|58.67834|
pickup_muscat|Muscat|مسقط|Az Zahir|الظاهر|23.50545|58.66405|
pickup_muscat|Muscat|مسقط|Hillat al Awamir|حلة العوامر|23.50537|58.65533|
pickup_muscat|Muscat|مسقط|Wadi ar Rahbah|وادي الرحبة|23.51097|58.69877|
pickup_muscat|Muscat|مسقط|Khabb al Jamal|خب الجمل|23.51634|58.71516|Khab al Jamal
pickup_muscat|Muscat|مسقط|Ash Shaydhani|الشيذاني|23.39406|58.70746|
pickup_muscat|Muscat|مسقط|Al Masayil|المسايل|23.40284|58.69721|
pickup_muscat|Muscat|مسقط|Ash Shuqayri al Ghaf|الشقيري الغاف|23.43066|58.65216|
pickup_muscat|Muscat|مسقط|Al Khatiyah|الختية|23.4321|58.68667|
pickup_muscat|Muscat|مسقط|Al Habasah|الحباسة|23.45735|58.68286|
pickup_muscat|Muscat|مسقط|As Sayh|السيح|23.4652|58.67022|
pickup_muscat|Muscat|مسقط|Sayh al Marakh|سيح المرخ|23.47938|58.67124|
pickup_muscat|Muscat|مسقط|Hawwar|حور|23.47526|58.65698|
pickup_muscat|Muscat|مسقط|Al Widiyah|الودية|23.48371|58.66801|Al Widyah
pickup_muscat|Muscat|مسقط|Al Multaqa|الملتقى|23.48615|58.66626|
pickup_muscat|Muscat|مسقط|Sifat ash Shaykh|سيفة الشيخ|23.48408|58.76508|
pickup_muscat|Muscat|مسقط|Wadi az Zikt|وادي الزكت|23.42941|58.7502|
pickup_muscat|Muscat|مسقط|Hillat az Zahir|حلة الظاهر|23.43653|58.77235|
pickup_muscat|Muscat|مسقط|Hillat ar Raddah|حلة الردة|23.44001|58.78108|
pickup_muscat|Muscat|مسقط|Hillat ad Dakkah|حلة الدكة|23.43586|58.78136|
pickup_muscat|Muscat|مسقط|Hillat al Kaws|حلة الكوس|23.43184|58.78171|
pickup_muscat|Muscat|مسقط|Al Bakkar|البكار|23.43251|58.77774|
pickup_muscat|Muscat|مسقط|Hillat Rahab|حلة رحب|23.42608|58.78141|
pickup_muscat|Muscat|مسقط|As Samiyah|الصمية|23.4097|58.77754|
pickup_muscat|Muscat|مسقط|Kayba|كيبا|23.39237|58.77746|
pickup_muscat|Muscat|مسقط|Halhal|حلحل|23.39231|58.78702|
pickup_muscat|Muscat|مسقط|Al Maqtubah|المقطوبة|23.38863|58.80145|
pickup_muscat|Muscat|مسقط|Bahs|بحص|23.36959|58.82595|
pickup_muscat|Muscat|مسقط|Ash Sharqiyah|الشرقية|23.37235|58.82352|
pickup_muscat|Muscat|مسقط|Siyu|صيو|23.37642|58.81577|
pickup_muscat|Muscat|مسقط|Hulw||23.47208|58.67433|
pickup_muscat|Muscat|مسقط|Dhiqdah||23.39222|58.75278|
pickup_muscat|Muscat|مسقط|Takia||23.61087|58.59425|
pickup_muscat|Muttrah|مطرح|Muttrah|مطرح|23.61775|58.55717|Mutrah;Matrah;Al Matrah;Matruh
pickup_muscat|Muttrah|مطرح|Al Wattayah|الوطية|23.60382|58.51358|Al Wutayyah;Al Wattaya
pickup_muscat|Muttrah|مطرح|Al Qurm|القرم|23.62495|58.49044|Al Qurum;Qurum;Qurm;Al Quram
pickup_muscat|Muttrah|مطرح|Darsait|دارسيت|23.61136|58.53792|Darsayt
pickup_muscat|Muttrah|مطرح|Bait Al Falaj|بيت الفلج|23.6062|58.54071|Bayt al Falaj;Bait el Falaj
pickup_muscat|Muttrah|مطرح|Wadi Al Kabir|الوادي الكبير|23.57517|58.57067|Al Wadi al Kabir;Wadi Al Kabeer;Wadi Kabir;منطقة الوادي الكبير الصناعية
pickup_muscat|Muttrah|مطرح|Rabiyat Al Qurum|رابية القرم|23.60748|58.49452|Rabiyat al Qurm
pickup_muscat|Muttrah|مطرح|Al Qurum Commercial Area|منطقة القرم التجارية|23.61317|58.49616|Mintaqat al Qurm at Tijariyah;Al Qurm Commercial Area
pickup_muscat|Muttrah|مطرح|Al Qurum Heights|مرتفعات القرم|23.62895|58.49414|Murtafaat al Qurm;Al Qurm Heights
pickup_muscat|Muttrah|مطرح|Darsait Al Sahil|حلة دارسيت الساحل|23.62826|58.54048|Hillat Darsayt as Sahil
pickup_muscat|Muttrah|مطرح|Darsait Al Tuyan|دارسيت الطويان|23.61642|58.53909|Darsayt at Tuwyan
pickup_muscat|Muttrah|مطرح|Muttrah Al Kubra|مطرح الكبرى|23.61712|58.54726|Matrah al Kubra
pickup_muscat|Muttrah|مطرح|Ruwi Heights|مرتفعات روي|23.59789|58.5368|Murtafaat Ruwi
pickup_muscat|Muttrah|مطرح|Wadi Adai|وادي عدي|23.58433|58.51726|Wadi Aday
pickup_muscat|Muttrah|مطرح|Wadi Al Kabir Industrial Area|صناعية الوادي الكبير|23.58953|58.57026|Sinaiyat al Wadi al Kabir
pickup_muscat|Muttrah|مطرح|West Ruwi|روي الغربية|23.59935|58.53471|Ruwi Gharbi;Ruwi West
pickup_muscat|Muttrah|مطرح|Mutayrah|مطيرح|23.61954|58.56798|
pickup_muscat|Muttrah|مطرح|Hillat ad Dakkah|حلة الدكة|23.61786|58.56497|Dikkah
pickup_muscat|Muttrah|مطرح|Al Hamriyah|الحمرية|23.57873|58.5462|
pickup_muscat|Muttrah|مطرح|Mina al Fahl|ميناء الفحل|23.62508|58.51779|
pickup_muscat|Muttrah|مطرح|Hayy al Mina|حي الميناء|23.6234|58.55152|
pickup_muscat|Muttrah|مطرح|Hillat al Washal|حلة الوشل|23.60625|58.55108|
pickup_muscat|Muttrah|مطرح|Hillat ash Shujayiyah|حلة الشجيعية|23.61149|58.54913|
pickup_muscat|Muttrah|مطرح|Hillat Jidan|حلة جيدان|23.61519|58.54797|
pickup_muscat|Muttrah|مطرح|Hayy an Nur|حي النور|23.60045|58.53548|
pickup_muscat|Muttrah|مطرح|Hayy Suq al Mal|حي سوق المال|23.59961|58.548|
pickup_muscat|Muttrah|مطرح|Hillat Matar Bayt al Falaj|حلة مطار بيت الفلج|23.58841|58.5564|
pickup_muscat|Muttrah|مطرح|Hillat al Ilayah|حلة العلاية|23.58723|58.54614|
pickup_muscat|Muttrah|مطرح|Al Waljah|الولجة|23.58063|58.54484|
pickup_muscat|Muttrah|مطرح|Al Hillah al Ulwiyah|الحلة العلوية|23.57667|58.5468|
pickup_muscat|Muttrah|مطرح|Hillat al Qalah|حلة القلعة|23.58153|58.54271|
pickup_muscat|Muttrah|مطرح|Hillat al Jazirah|حلة الجزيرة|23.58588|58.53591|
pickup_muscat|Muttrah|مطرح|Hillat al Fath|حلة الفتح|23.59044|58.53265|
pickup_muscat|Muttrah|مطرح|Hillat al Qurayn|حلة القرين|23.59524|58.54297|
pickup_muscat|Muttrah|مطرح|Hillat as Sadd|حلة السد|23.59543|58.52257|
pickup_muscat|Muttrah|مطرح|Hillat as Sur|حلة السور|23.6197|58.56369|
pickup_muscat|Muttrah|مطرح|Hillat al Arin|حلة العرين|23.61449|58.56412|
pickup_muscat|Muttrah|مطرح|Hillat al Jabal|حلة الجبل|23.61203|58.56373|
pickup_muscat|Muttrah|مطرح|Hillat az Zabadiyah|حلة الزبادية|23.61069|58.56427|
pickup_muscat|Muttrah|مطرح|Sayh al Malih||23.62743|58.52054|Saih-el-Malih;Saih al Maleh;Saih al-Malih
pickup_muscat|Muttrah|مطرح|Suraj||23.62207|58.55073|
pickup_muscat|Muttrah|مطرح|Ash Shutayfi||23.62852|58.54138|
pickup_muscat|Muttrah|مطرح|Jibroo||23.62424|58.5552|
pickup_muscat|Muttrah|مطرح|Aynt|عينت|23.63122|58.5493|
pickup_muscat|Muttrah|مطرح|Hillat az Zahiyah|حلة الزاهية|23.62272|58.53855|
pickup_muscat|Muttrah|مطرح|Hillat al Mamurah|حلة المعمورة|23.58516|58.52056|
pickup_muscat|Al Amerat|العامرات|Madinat Al Nahda|مدينة النهضة|23.43384|58.44663|Madinat An Nahdah;Madinat Al Nahdah;Madinat An Nahda
pickup_muscat|Al Amerat|العامرات|Tunis|تونس|23.37548|58.51584|
pickup_muscat|Al Amerat|العامرات|Sayh az Zabi|سيح الظبي|23.47408|58.49217|
pickup_muscat|Al Amerat|العامرات|Gharb al Mahaj|غرب المحج|23.49678|58.49062|Al Mahaj West
pickup_muscat|Al Amerat|العامرات|Wadi Hatat|وادي حطاط|23.49107|58.50229|
pickup_muscat|Al Amerat|العامرات|Gharb Sayh az Zaby|غرب سيح الظبي|23.48804|58.47893|Sayh adh Dhabi West
pickup_muscat|Al Amerat|العامرات|Sharq Sayh az Zaby|شرق سيح الظبي|23.47389|58.49286|
pickup_muscat|Al Amerat|العامرات|Al Birayn|اليرين|23.47037|58.48344|
pickup_muscat|Al Amerat|العامرات|Al Mazra al Alawi|وادي الميح|23.43213|58.55294|المزرع العلوي
pickup_muscat|Al Amerat|العامرات|As Saadi|السعادي|23.31219|58.56507|
pickup_muscat|Al Amerat|العامرات|Ar Rija|الرجع|23.45973|58.58525|Rija;Ar Raji
pickup_muscat|Al Amerat|العامرات|Al Mazra al Hadri|المزرع الحدري|23.43487|58.56316|
pickup_muscat|Al Amerat|العامرات|Al Manzariyah|المنظرية|23.34395|58.55229|Al Mandhriyah
pickup_muscat|Al Amerat|العامرات|Jahlut|جحلوت|23.3274|58.59775|
pickup_muscat|Al Amerat|العامرات|Al Hajir|الحاجر|23.38131|58.5174|
pickup_muscat|Al Amerat|العامرات|Al Khufayji|الخفيجي|23.39843|58.52308|
pickup_muscat|Al Amerat|العامرات|Al Bajriyah|البجرية|23.53725|58.49946|
pickup_muscat|Al Amerat|العامرات|Al Mahyul|المحيول|23.35823|58.53491|
pickup_muscat|Al Amerat|العامرات|Fuad|فؤاد|23.34242|58.58267|
pickup_muscat|Al Amerat|العامرات|Muhaydith|محيدث|23.332|58.58079|
pickup_muscat|Al Amerat|العامرات|Lamdam|لمدام|23.30207|58.59839|Madam
pickup_muscat|Al Amerat|العامرات|Ash Shukayli|الشكيلي|23.2951|58.6169|
pickup_muscat|Al Amerat|العامرات|Samakt|سمكت|23.29772|58.53017|
pickup_muscat|Al Amerat|العامرات|Bai|بعي|23.26257|58.59219|Bal
pickup_muscat|Al Amerat|العامرات|Dim|ديم|23.26339|58.62695|
pickup_muscat|Al Amerat|العامرات|Salfi|صلفي|23.2475|58.55031|
pickup_muscat|Al Amerat|العامرات|Kabkab|كبكب|23.23242|58.57009|Keb Keb
pickup_muscat|Al Amerat|العامرات|Thab|ثب|23.20477|58.59031|Theb
pickup_muscat|Al Amerat|العامرات|Qayd|قيد|23.1918|58.60798|
pickup_muscat|Al Amerat|العامرات|As Sarrayn|السرين|23.28885|58.61141|
pickup_muscat|Al Amerat|العامرات|Taan|تعن|23.36314|58.62649|Tan;Tiin
pickup_muscat|Al Amerat|العامرات|Al Hushayyah|الحشية|23.32597|58.61568|
pickup_muscat|Al Amerat|العامرات|Ash Shabiyah|الشعبية|23.35328|58.54995|
pickup_muscat|Al Amerat|العامرات|Al Markaz|المركز|23.36355|58.53481|
pickup_muscat|Al Amerat|العامرات|Ar Ruju|الرجوع|23.37052|58.52537|
pickup_muscat|Al Amerat|العامرات|Al Himzi|الحمضي|23.36637|58.51739|الحمظي
pickup_muscat|Al Amerat|العامرات|At Tuyan|الطويان|23.37707|58.51745|
pickup_muscat|Al Amerat|العامرات|Al Multaqa|الملتقى|23.38344|58.51185|
pickup_muscat|Al Amerat|العامرات|Sayh at Tamam|سيح التمام|23.40168|58.51666|
pickup_muscat|Al Amerat|العامرات|Al Atkiyah|العتكية|23.41307|58.5128|
pickup_muscat|Al Amerat|العامرات|Al Mahajj|شرق المحج|23.49695|58.50725|المحج
pickup_muscat|Al Amerat|العامرات|Al Jufaynah|الجفينة|23.45783|58.48882|Al Jifaynah
pickup_muscat|Al Amerat|العامرات|Mikab|مكب|23.51906|58.43863|
pickup_muscat|Al Amerat|العامرات|Ad Diqal|الدقل|23.51418|58.44801|Ad Daqal
pickup_muscat|Al Amerat|العامرات|Al Ghunayniyat|الغنينيات|23.52186|58.49077|
pickup_muscat|Al Amerat|العامرات|Al Khayliyah|الخيلية|23.5377|58.46461|
pickup_muscat|Al Amerat|العامرات|Al Khars|الخرس|23.2506|58.49745|
pickup_muscat|Al Amerat|العامرات|Haqam|حقم|23.38433|58.3484|
pickup_muscat|Al Amerat|العامرات|Al Humyaniyah|الحميانية|23.36157|58.35462|
pickup_muscat|Al Amerat|العامرات|Jarabib|جرابب|23.2867|58.36874|
pickup_muscat|Al Amerat|العامرات|Qabrut|قبروت|23.28938|58.39462|
pickup_muscat|Al Amerat|العامرات|Muqayhafah|مقيحفة|23.25999|58.47519|
pickup_muscat|Al Amerat|العامرات|Dabakt|ضبكت|23.29009|58.48613|
pickup_muscat|Al Amerat|العامرات|Sall|سل|23.33721|58.44652|Sal
pickup_muscat|Al Amerat|العامرات|Al Majami|المجامع|23.3456|58.38901|
pickup_muscat|Al Amerat|العامرات|Al Fajjayn|الفجين|23.35463|58.45995|
pickup_muscat|Al Amerat|العامرات|As Sukhkham|الصخام|23.3615|58.48701|
pickup_muscat|Al Amerat|العامرات|As Sudayrat|السديرات|23.36817|58.48913|
pickup_muscat|Al Amerat|العامرات|Al Ilayah|العلاية|23.39522|58.49266|
pickup_muscat|Al Amerat|العامرات|Qifil|قفل|23.34536|58.36629|
pickup_muscat|Al Amerat|العامرات|Bayyit|بيت|23.41463|58.39881|Biyyit
pickup_muscat|Al Amerat|العامرات|Adan|عدن|23.48319|58.42829|Idan
pickup_muscat|Al Amerat|العامرات|Hillat as Sidrah|حلة السدرة|23.57758|58.52782|
pickup_muscat|Al Amerat|العامرات|Al Wulayjah|الوليجة|23.54219|58.505|Al Wilayjah
pickup_muscat|Al Amerat|العامرات|Al Qurayhah|القريحة|23.53899|58.5105|
pickup_muscat|Al Amerat|العامرات|Al Kawr|الكور|23.46089|58.60101|
pickup_muscat|Al Amerat|العامرات|Al Marazih|المرازح|23.4905|58.6133|
pickup_muscat|Al Amerat|العامرات|Al Habwah|الهبوة|23.42672|58.5406|
pickup_muscat|Al Amerat|العامرات|Madrah|مدرة|23.44281|58.52152|
pickup_muscat|Al Amerat|العامرات|Al Wasit|الواسط|23.43587|58.51757|
pickup_muscat|Al Amerat|العامرات|Al Khadra|الخضراء|23.38979|58.52342|
pickup_muscat|Al Amerat|العامرات|An Najd|النجد|23.3923|58.51772|
pickup_muscat|Al Amerat|العامرات|Al Gharraq|الغراق|23.38997|58.51414|
pickup_muscat|Al Amerat|العامرات|Al Jamud|الجامود|23.38646|58.51632|
pickup_muscat|Al Amerat|العامرات|Al Huwayd|الحويض|23.37366|58.50741|
pickup_muscat|Al Amerat|العامرات|Kid|كيد|23.36305|58.50619|Kayd
pickup_muscat|Al Amerat|العامرات|Jarabib|جرابب|23.34602|58.53264|
pickup_muscat|Al Amerat|العامرات|Al Bahrah|البحرة|23.35313|58.54825|
pickup_muscat|Al Amerat|العامرات|At Tubaybah|التبيبة|23.35341|58.55164|At Tibaybah
pickup_muscat|Al Amerat|العامرات|Wadi al Ghuwayl|وادي الغويل|23.31735|58.5317|
pickup_muscat|Al Amerat|العامرات|Rukayb|ركيب|23.29326|58.52688|
pickup_muscat|Al Amerat|العامرات|Al Ghubrah|الغبرة|23.30242|58.56815|
pickup_muscat|Al Amerat|العامرات|At Tarah|الطراة|23.26353|58.56619|
pickup_muscat|Al Amerat|العامرات|Al Khatm|الخطم|23.27363|58.59047|
pickup_muscat|Al Amerat|العامرات|Ash Shuwayi|الشويعي|23.27745|58.62367|
pickup_muscat|Al Amerat|العامرات|Al Khawrat|الخورات|23.28416|58.61614|
pickup_muscat|Al Amerat|العامرات|Al Thuraymidi|الثريمدي|23.28887|58.60748|
pickup_muscat|Al Amerat|العامرات|Al Ghamghami|الغمغمي|23.30518|58.60735|
pickup_muscat|Al Amerat|العامرات|Aqawi|عقوي|23.34797|58.6289|
pickup_muscat|Al Amerat|العامرات|As Sudiyin|السوديين|23.235|58.49878|As Sudiyyin
pickup_muscat|Al Amerat|العامرات|Al Qahmah|القحمة|23.22279|58.62328|
pickup_muscat|Al Amerat|العامرات|Al Mitayrih|المطيريح|23.23167|58.63646|
pickup_muscat|Al Amerat|العامرات|Sinaysil|سنيسل|23.23981|58.5369|
pickup_muscat|Al Amerat|العامرات|Ad Dabkah|الضبكة|23.23624|58.58781|
pickup_muscat|Al Amerat|العامرات|Al Alawi|العلوي|23.38982|58.52101|
pickup_muscat|Al Amerat|العامرات|Zahr Sidrah||23.25|58.58333|
pickup_muscat|Al Amerat|العامرات|Sarin||23.24491|58.53036|
pickup_muscat|Al Amerat|العامرات|Mazraat Qayd||23.19229|58.60786|
pickup_muscat|Bawshar|بوشر|North Azaiba|العذيبة الشمالية|23.60126|58.36386|Al Udhaybah ash Shamaliyah;Azaiba North;Al Azaiba;Al Athaiba;Al Aziba;Azaiba;Udhaybah
pickup_muscat|Bawshar|بوشر|Al Ghubra|الغبرة|23.58912|58.39645|Ghubrah;Al Ghubrah;Ghukra
pickup_muscat|Bawshar|بوشر|Ghala|غلا|23.5327|58.38015|غلاء;Ghallah
pickup_muscat|Bawshar|بوشر|Madinat Sultan Qaboos|مدينة السلطان قابوس|23.59878|58.45486|Madinat as Sultan Qabus;Madinat Al Sultan Qaboos;MSQ;Madinat as Sultan Qaboos
pickup_muscat|Bawshar|بوشر|Al Khuwair North|الخوير الشمالية|23.60136|58.43111|Al Khuwayr ash Shamaliyah;North Al Khuwair;Al Khwair North
pickup_muscat|Bawshar|بوشر|Al Khuwair South|الخوير الجنوبية|23.58787|58.43171|Al Khuwayr al Janubiyah;South Al Khuwair;Al Khwair South
pickup_muscat|Bawshar|بوشر|Ghala Industrial Area|غلا الصناعية|23.57292|58.35804|Mintaqat Ghala as Sinaiyah;منطقة غلا الصناعية;Ghala Industrial
pickup_muscat|Bawshar|بوشر|South Azaiba|العذيبة الجنوبية|23.57147|58.34362|Al Udhaybah al Janubiyah;Azaiba South;Al Azaiba;Al Athaiba;Al Aziba
pickup_muscat|Bawshar|بوشر|Al Ghubra South|الغبرة الجنوبية|23.5762|58.37494|Al Ghubrah al Janubiyah;South Al Ghubra
pickup_muscat|Bawshar|بوشر|Bawshar Heights|مرتفعات بوشر|23.55728|58.38167|Murtafaat Bawshar;Bousher Heights
pickup_muscat|Bawshar|بوشر|Hay Al Sarooj|حي الصاروج|23.6115|58.45692|Hayy as Saruj;Sarooj;Saruj;Saruz
pickup_muscat|Bawshar|بوشر|Al Fath|الفتح|23.55994|58.41449|
pickup_muscat|Bawshar|بوشر|Hayy as Safarat|حي السفارات|23.60557|58.43095|Diplomatic Quarter
pickup_muscat|Bawshar|بوشر|Hayy al Wizarat|حي الوزارات|23.5989|58.43217|Al Wazarat Quarter
pickup_muscat|Bawshar|بوشر|Sayh Ramdah|سيح رمدة|23.53337|58.38349|
pickup_muscat|Bawshar|بوشر|Hayy al Bayda|حي البيضاء|23.56666|58.42413|
pickup_muscat|Bawshar|بوشر|Sunub|صنب|23.48708|58.34764|
pickup_muscat|Bawshar|بوشر|Sad|صاد|23.54611|58.40769|
pickup_muscat|Bawshar|بوشر|Al Misfah al Gharbiyah|المسفاة الغربية|23.46912|58.26641|
pickup_muscat|Bawshar|بوشر|Al Misfah ash Sharqiyah|المسفاة الشرقية|23.47695|58.2821|
pickup_muscat|Bawshar|بوشر|Al Ansab|الأنصب|23.538|58.35449|
pickup_muscat|Bawshar|بوشر|Al Jifar|الجفار|23.52768|58.33264|
pickup_muscat|Bawshar|بوشر|Jal|جال|23.55175|58.40755|
pickup_muscat|Bawshar|بوشر|Al Hammam|الحمام|23.48005|58.32814|
pickup_muscat|Bawshar|بوشر|Habil|حابل|23.46372|58.29856|
pickup_muscat|Bawshar|بوشر|Falaj Ash Sham|فلج الشام|23.50711|58.3446|
pickup_muscat|Bawshar|بوشر|Aflaj|أفلج|23.53953|58.40138|Falaj
pickup_muscat|Bawshar|بوشر|Bawshar Bani Umran|بوشر بني عمران|23.5344|58.39633|
pickup_muscat|Bawshar|بوشر|Al Awabi|العوابي|23.4887|58.28527|
pickup_muscat|Bawshar|بوشر|Al Aqbiyah|العقبية|23.46288|58.30237|
pickup_muscat|Bawshar|بوشر|Az Zahir|الظاهر|23.53996|58.40141|Adh Dhahir
pickup_muscat|Bawshar|بوشر|Wadi Qashshah|وادي قشة|23.46148|58.26479|
pickup_muscat|Bawshar|بوشر|Wadi Surur|وادي سرور|23.46612|58.26105|
pickup_muscat|Bawshar|بوشر|As Suwaydifi|السويدفي|23.47478|58.30603|
pickup_muscat|Bawshar|بوشر|Mazra Ghulaylah||23.45631|58.29704|
pickup_muscat|Bawshar|بوشر|Al Hajir||23.51667|58.35|Hajar
pickup_muscat|Seeb|السيب|Al Hail South|الحيل الجنوبية|23.63171|58.22047|Al Hayl al Janubiyah;South Al Hail;Al Hail Al Janubiyah
pickup_muscat|Seeb|السيب|Al Hail North|الحيل الشمالية|23.64933|58.22373|Al Hayl ash Shamaliyah;North Al Hail;Al Hail Ash Shamaliyah
pickup_muscat|Seeb|السيب|Al Mawaleh North|الموالح الشمالية|23.62889|58.24198|Al Mawalih ash Shamaliyah;North Al Mawaleh;Al Mawalih North;North Al Mawalih;Al Mawlih ash Shamaliyah
pickup_muscat|Seeb|السيب|Hail Al Umair|حيل آل عمير|23.63249|58.22808|Hayl Al Umayr;Hail Al Amair
pickup_muscat|Seeb|السيب|Rusayl|الرسيل|23.5429|58.19125|Ar Rusayl;Rasail;Rusail
pickup_muscat|Seeb|السيب|Al Mawaleh South|الموالح الجنوبية|23.60496|58.22882|Al Mawalih al Janubiyah;South Al Mawaleh;Al Mawalih South;South Al Mawalih
pickup_muscat|Seeb|السيب|Al Maabilah North|المعبيلة الشمالية|23.67773|58.13552|Al Mubaylah ash Shamaliyah;Al Mabela North;Al Maabela North;Al Maabilah;North Maabilah;Al Mabellah;Mabellah North;Al Mabilah;Al Mabeela;Al Maballa
pickup_muscat|Seeb|السيب|Al Khoud|الخوض|23.62804|58.19841|Al Khawd;Al Khoudh;Al Khouḍ;Al Koudh;Al Koude;Khaud;Khodh
pickup_muscat|Seeb|السيب|Al Maabilah South|المعبيلة الجنوبية|23.66396|58.11098|Al Mubaylah al Janubiyah;Al Mabela South;Al Maabela South;Al Maabilah;South Maabilah;Al Mabellah;Mabellah South;Al Mabilah;Al Mabeela
pickup_muscat|Seeb|السيب|Old Al Khoud|الخوض القديمة|23.56775|58.12848|Al Khawd al Qadimah;Al Khoud Al Qadimah;Al Khoudh Old
pickup_muscat|Seeb|السيب|Al Khoud|الخوض|23.56444|58.11622|Al Khawd;Al Khoudh
pickup_muscat|Seeb|السيب|Rusayl Industrial Area|منطقة الرسيل الصناعية|23.55503|58.21079|Mintaqat ar Rusayl as Sinaiyah;Rusail Industrial Area;Ar Rusayl Industrial Area
pickup_muscat|Seeb|السيب|Rusayl Heights|مرتفعات الرسيل|23.53177|58.1793|Murtafaat ar Rusayl;Rusail Heights
pickup_muscat|Seeb|السيب|Hayy al Murtafaah|المرتفعة|23.57308|58.25434|حي المرتفعة;Al Murtafiah;Muaskar al Murtafaa;Muaskar al Murtafiah
pickup_muscat|Seeb|السيب|Al Manumah|المنومة|23.69971|58.07317|
pickup_muscat|Seeb|السيب|Hayy al Matar|مرتفعات المطار|23.58113|58.27715|حي المطار;Murtafaat al Matar
pickup_muscat|Seeb|السيب|Hayy ash Shadi|الشرادي|23.6682|58.17815|حي الشادي
pickup_muscat|Seeb|السيب|Wadi al Luwami|وادي اللوامي|23.66238|58.21308|Wadi al Lawami
pickup_muscat|Seeb|السيب|Hillat an Nasr|حلة النصر|23.65961|58.14976|
pickup_muscat|Seeb|السيب|Hayy al Irfan|حي العرفان|23.57691|58.30219|
pickup_muscat|Seeb|السيب|Mintaqat al Jamiah|منطقة الجامعة|23.58998|58.17|
pickup_muscat|Seeb|السيب|Ar Rumays|الرميس|23.70155|58.08965|
pickup_muscat|Seeb|السيب|Mintaqat al Matar|منطقة المطار|23.6031|58.28764|
pickup_muscat|Seeb|السيب|Al Murayrat|المريرات|23.48284|58.20132|
pickup_muscat|Seeb|السيب|Al Ghashibah|الغشيبة|23.68645|58.11272|Ghursheba;Al Ghushaybah
pickup_muscat|Seeb|السيب|Al Jafnayn|الجفنين|23.5262|58.19098|Al Jifnayn
pickup_muscat|Seeb|السيب|Sur Al Hadid|سور آل حديد|23.69034|58.15657|
pickup_muscat|Seeb|السيب|Wadi al Bahais|وادي البحائص|23.68257|58.18111|
pickup_muscat|Seeb|السيب|Al Hammarah|الحمارة|23.53547|58.17149|
pickup_muscat|Seeb|السيب|Al Wusta|الوسطى|23.5842|58.29699|
pickup_muscat|Seeb|السيب|Al Khars|الخرس|23.49425|58.19164|
pickup_muscat|Qurayyat|قريات|Al Hajir|الحاجر|23.26541|58.90458|
pickup_muscat|Qurayyat|قريات|Al Murrah|المرة|23.26908|58.92323|Murrah
pickup_muscat|Qurayyat|قريات|Hayy az Zahir|حي الظاهر|23.21007|58.90317|
pickup_muscat|Qurayyat|قريات|Al Milah|المعلاة|23.25815|58.90379|
pickup_muscat|Qurayyat|قريات|Az Zaqqaq|الزقاق|23.25755|58.9142|
pickup_muscat|Qurayyat|قريات|Al Wusta|الوسطى|23.25909|58.92265|
pickup_muscat|Qurayyat|قريات|Shamal as Sahil|شمال الساحل|23.26224|58.92308|
pickup_muscat|Qurayyat|قريات|Al Qallaf|القلاف|23.26701|58.92362|
pickup_muscat|Qurayyat|قريات|Lijzirah|لجزيرة|23.27107|58.92282|Lijzayrah
pickup_muscat|Qurayyat|قريات|Al Masilah|المسيلة|23.26671|58.91084|
pickup_muscat|Qurayyat|قريات|As Suq|السوق|23.25916|58.91098|As Sawq
pickup_muscat|Qurayyat|قريات|Hillat al Jabal|حلة الجبل|23.16819|58.92237|
pickup_muscat|Qurayyat|قريات|Hillat al Harah|حلة الحارة|23.20422|58.68595|
pickup_muscat|Qurayyat|قريات|Hillat al Hisn|حلة الحصن|23.20489|58.68489|
pickup_muscat|Qurayyat|قريات|Hillat al Muhtariqah|حلة المحترقة|23.20888|58.68677|
pickup_muscat|Qurayyat|قريات|Hillat al Makhraj|حلة المخرج|23.20639|58.68175|
pickup_muscat|Qurayyat|قريات|Hillat al Maaqad|حلة المعقد|23.1991|58.68791|
pickup_muscat|Qurayyat|قريات|Hillat Sayh as Subayyah|حلة سيح الصبية|23.20787|58.68071|
pickup_muscat|Qurayyat|قريات|Hillat Shayhah|حلة شيحة|23.20485|58.68636|
pickup_muscat|Qurayyat|قريات|Wadi Siya|وادي صياء|23.2064|58.6869|
pickup_muscat|Qurayyat|قريات|Siya|صياء|23.21114|58.68329|
pickup_muscat|Qurayyat|قريات|As Sawaqim|السواقم|23.25913|58.77795|
pickup_muscat|Qurayyat|قريات|Ar Ramlah|الرملة|23.24089|58.91283|Ramlah
pickup_muscat|Qurayyat|قريات|As Sumayr al Alwiyah|السمير|23.24507|58.76143|السمير العلوية;Mazra Sumayr;As Sumayr
pickup_muscat|Qurayyat|قريات|Hayl al Ghaf|حيل الغاف|23.1719|58.92366|
pickup_muscat|Qurayyat|قريات|Al Haymah|الحيمة|23.37212|58.6789|
pickup_muscat|Qurayyat|قريات|Al Fayyad|الفياض|23.30858|58.72839|
pickup_muscat|Qurayyat|قريات|Fins|فنس|22.92529|59.20906|
pickup_muscat|Qurayyat|قريات|Dibab|ضباب|23.07836|59.05406|Thibab;Dhibab;Dhibad
pickup_muscat|Qurayyat|قريات|Daghmar|دغمر|23.18206|58.98527|
pickup_muscat|Qurayyat|قريات|Bamah|بمة|22.99|59.13827|Bimma;Bimah;Bimmah
pickup_muscat|Qurayyat|قريات|Arqi|عرقي|23.23399|58.70825|
pickup_muscat|Qurayyat|قريات|Al Misfah|المسفاة|23.15101|58.83575|
pickup_muscat|Qurayyat|قريات|Al Habubiyah|الهبوبية|23.27075|58.74671|
pickup_muscat|Qurayyat|قريات|Abayah|عباية|23.17013|58.81588|
pickup_muscat|Qurayyat|قريات|Hayfaz|حيفظ|23.31694|58.74455|Hayfadh
pickup_muscat|Qurayyat|قريات|Al Makhadah|المخاضة|23.25195|58.7868|
pickup_muscat|Qurayyat|قريات|Maawal|معول|23.2352|58.72229|Mawal
pickup_muscat|Qurayyat|قريات|Al Qabil|القابل|23.23106|58.66552|
pickup_muscat|Qurayyat|قريات|Ash Shihbari|الشهباري|23.22641|58.89774|
pickup_muscat|Qurayyat|قريات|Al Kirayb|الكريب|23.22228|58.90814|
pickup_muscat|Qurayyat|قريات|Al Fali|الفالع|23.20768|58.96528|Al Fala
pickup_muscat|Qurayyat|قريات|Al Luwayz|اللويز|23.21084|58.97729|Al Liwayz
pickup_muscat|Qurayyat|قريات|Minayzif|منيزف|23.20413|58.95293|Munayzif
pickup_muscat|Qurayyat|قريات|Sallan|صلان|23.19409|58.98142|
pickup_muscat|Qurayyat|قريات|Al Bilad|البلاد|23.18806|58.98257|
pickup_muscat|Qurayyat|قريات|Al Janah|الجناة|23.18854|58.98653|Jinnah
pickup_muscat|Qurayyat|قريات|Al Hajir|الحاجر|23.17681|58.98733|الحاجر دغمر
pickup_muscat|Qurayyat|قريات|Mihya|محياء|23.15981|58.8551|Muhya
pickup_muscat|Qurayyat|قريات|Al Lasmu|اللصمو|23.11695|58.85481|
pickup_muscat|Qurayyat|قريات|Al Mazari|المزارع|23.09228|58.86225|
pickup_muscat|Qurayyat|قريات|Al Hisn|الحصن|23.0819|58.86871|
pickup_muscat|Qurayyat|قريات|Al Qaryah|القرية|23.07504|58.86675|Qaryah
pickup_muscat|Qurayyat|قريات|Minsift|منسفت|23.07324|58.8709|Mansaft
pickup_muscat|Qurayyat|قريات|Al Far|الفرع|23.07075|58.98918|Fara;Al Fara
pickup_muscat|Qurayyat|قريات|Mathqab|مثقب|23.07134|58.99151|Mithqub
pickup_muscat|Qurayyat|قريات|Al Ya|الياء|23.07333|58.88755|
pickup_muscat|Qurayyat|قريات|Silayfi|صليفي|23.05308|58.98197|Silay
pickup_muscat|Qurayyat|قريات|Fayq as Sadiyin|فيق السعديين|23.04875|58.92818|Fayq as Sadiyyin
pickup_muscat|Qurayyat|قريات|Qalaat|قلعات|23.03757|58.93328|Qalat
pickup_muscat|Qurayyat|قريات|Fayq al Lizamiyin|فيق اللزاميين|23.04419|58.94058|
pickup_muscat|Qurayyat|قريات|Wadi al Arbiyin|وادي العربيين|23.04711|58.9777|
pickup_muscat|Qurayyat|قريات|As Siwayh|السويح|23.03247|58.99183|
pickup_muscat|Qurayyat|قريات|Umq ar Rabakh|عمق الرباخ|22.89682|59.08643|Umq
pickup_muscat|Qurayyat|قريات|Manqas|منقص|22.9292|59.10425|Munqas
pickup_muscat|Qurayyat|قريات|Huraymah|حريمة|22.90419|59.18791|
pickup_muscat|Qurayyat|قريات|Taab|تعب|22.89652|59.15208|
pickup_muscat|Qurayyat|قريات|Salmah|سلماه|22.87256|59.1163|
pickup_muscat|Qurayyat|قريات|Qitar|قطار|23.02478|59.07284|
pickup_muscat|Qurayyat|قريات|Fayq|فيق|23.04945|58.94641|
pickup_muscat|Qurayyat|قريات|Al Fulayj|الفليج|23.22086|58.7986|Al Filayj
pickup_muscat|Qurayyat|قريات|Wadi al Ayn|وادي العين|23.23785|58.78882|
pickup_muscat|Qurayyat|قريات|At Turayf|الطريف|23.28738|58.74282|
pickup_muscat|Qurayyat|قريات|Falaj at Turayf|فلج الطريف|23.28228|58.7399|
pickup_muscat|Qurayyat|قريات|Al Jurayfat|الجريفات|23.32691|58.70928|
pickup_muscat|Qurayyat|قريات|Ad Dabani|الضبعاني|23.31291|58.71742|
pickup_muscat|Qurayyat|قريات|Al Afiyah|العافية|23.35052|58.72129|
pickup_muscat|Qurayyat|قريات|As Silil|السليل|23.36149|58.68187|
pickup_muscat|Qurayyat|قريات|Ar Rahbah|الرحبة|23.27376|58.66372|
pickup_muscat|Qurayyat|قريات|Al Hamamiyat|الحماميات|23.26617|58.69228|
pickup_muscat|Qurayyat|قريات|Ar Ruqq|الرق|23.30041|58.72565|Ar Ruq
pickup_muscat|Qurayyat|قريات|Al Waljah|الولجة|23.31924|58.73635|
pickup_muscat|Qurayyat|قريات|Hillat Alwa|حلة علوى|23.32408|58.74482|
pickup_muscat|Qurayyat|قريات|Al Mukhayyam|المخيم|23.32708|58.74171|Al Mikhayyam
pickup_muscat|Qurayyat|قريات|Hillat an Nuhayr|حلة النحير|23.32592|58.73943|
pickup_muscat|Qurayyat|قريات|Ar Ras|الرأس|23.33314|58.73357|
pickup_muscat|Qurayyat|قريات|Al Atab|العتب|23.35502|58.69813|
pickup_muscat|Qurayyat|قريات|Tabah|طابة|23.29433|58.67156|
pickup_muscat|Qurayyat|قريات|Al Juwayniz|الجوينيز|23.25478|58.69689|
pickup_muscat|Qurayyat|قريات|Ad Dumaythah|الدميثة|23.27692|58.75165|Ad Dimaythah
pickup_muscat|Qurayyat|قريات|Al Jarf|الجرف|23.2742|58.80137|
pickup_muscat|Qurayyat|قريات|Hillat Likhdayd|حلة لخديد|23.26887|58.75349|
pickup_muscat|Qurayyat|قريات|Al Batha|البطحاء|23.25604|58.8606|
pickup_muscat|Qurayyat|قريات|Al Uqaybah|العقيبة|23.2565|58.89371|Al Iqaybah
pickup_muscat|Qurayyat|قريات|As Sulhah|الصلحة|23.27322|58.88727|
pickup_muscat|Qurayyat|قريات|As Sukkariyah|السكرية|23.27737|58.90952|As Sakriyyah
pickup_muscat|Qurayyat|قريات|Al Hisn|الحصن|23.2628|58.91671|
pickup_muscat|Qurayyat|قريات|Sawqah|سوقة|22.97776|58.95257|
pickup_muscat|Qurayyat|قريات|Wasal|وسال|22.88985|59.00441|
pickup_muscat|Qurayyat|قريات|Al Marfas|المرفس|22.90212|59.16384|
pickup_muscat|Qurayyat|قريات|As Sayh|السيح|23.17024|58.91233|
pickup_muscat|Qurayyat|قريات|Ash Shahbari al Gharbiyah|الشهباري الغربية|23.23784|58.89324|
pickup_muscat|Qurayyat|قريات|Az Zahur|الظاهر|23.0793|58.87175|
pickup_muscat|Qurayyat|قريات|Al Aqbah|العقبة|23.21894|58.70646|
pickup_muscat|Qurayyat|قريات|Al Ghubayrah|الغبيرة|23.0915|58.86481|Al Ghibayrah
pickup_muscat|Qurayyat|قريات|Al Fali al Janubiyah|الفالع الجنوبية|23.20198|58.96173|
pickup_muscat|Qurayyat|قريات|Al Fajj|الفج|23.22554|58.69283|Al Faj
pickup_muscat|Qurayyat|قريات|Al Qitayf|القطيف|23.17371|58.92513|
pickup_muscat|Qurayyat|قريات|Al Mitqabalat|المتقابلات|23.20243|58.72717|
pickup_muscat|Qurayyat|قريات|Al Maghrah|المغرة|23.07333|59.0143|
pickup_muscat|Qurayyat|قريات|Al Muwayghut|المويغط|23.2146|58.8704|
pickup_muscat|Qurayyat|قريات|Hillat ar Rufsah|حلة الرفصة|23.21134|58.69979|
pickup_muscat|Qurayyat|قريات|Hayl at Tuwaynah|حيل الطوينة|23.20285|58.66708|
pickup_muscat|Qurayyat|قريات|Al Batha|البطحاء|23.04618|58.97546|
pickup_muscat|Qurayyat|قريات|Al Buwayrid|البويرد|23.23831|58.70734|
pickup_muscat|Qurayyat|قريات|Al Harf|الحرف|23.19851|58.68384|
pickup_muscat|Qurayyat|قريات|Hayl al Qawasim|حيل القواسم|23.04483|58.98236|
pickup_muscat|Qurayyat|قريات|Sayh az Zahur|سيح الظاهر|23.20575|58.68071|
pickup_muscat|Qurayyat|قريات|Sayh al Mitnah|سيح المتنة|23.21266|58.68218|
pickup_muscat|Qurayyat|قريات|Ifa|عفاء|23.24106|58.89218|
pickup_muscat|Qurayyat|قريات|Ayn al Fajj|عين الفج|23.15901|58.84726|Ayn al Faj
pickup_muscat|Qurayyat|قريات|Maaqad|معقد|23.0482|58.971|Maqad
pickup_muscat|Qurayyat|قريات|Malhas|ملحس|23.04921|58.94889|
pickup_muscat|Qurayyat|قريات|Wadi ar Rihab|وادي الرحاب|23.19146|58.74093|
pickup_muscat|Qurayyat|قريات|Mazraat al Hatih||23.27626|58.75165|
pickup_muscat|Qurayyat|قريات|Munayzif||23.25833|58.72028|
pickup_muscat|Qurayyat|قريات|Aynayn||23.26071|58.88898|
pickup_muscat|Qurayyat|قريات|Al Muwalah||23.24827|58.91998|
pickup_muscat|Qurayyat|قريات|Mukhaysirah||23.24143|58.91315|
pickup_muscat|Qurayyat|قريات|Al Mahadin||23.20167|58.98611|
pickup_muscat|Qurayyat|قريات|Asayh||23.08854|58.85409|
pickup_muscat|Qurayyat|قريات|Al Jazir||23.08685|58.86458|
pickup_muscat|Qurayyat|قريات|Shijah||23.00667|59.00972|
pickup_muscat|Qurayyat|قريات|Bimmah||22.99222|59.13833|
pickup_dhofar|Salalah|صلالة|West Salalah|صلالة الغربية|17.01188|54.08565|Salalah Al Gharbiyah;الغربية
pickup_dhofar|Salalah|صلالة|New Salalah|صلالة الجديدة|17.01705|54.08052|الصلالة الجديدة
pickup_dhofar|Salalah|صلالة|North Awqad|عوقد الشمالية|17.01173|54.01412|Awqad ash Shamaliyah
pickup_dhofar|Salalah|صلالة|South Awqad|عوقد الجنوبية|16.99854|54.03715|Awqad al Janubiyah
pickup_dhofar|Salalah|صلالة|Central Salalah|صلالة الوسطى|17.01488|54.09603|Salalah al Wusta;Middle Salalah
pickup_dhofar|Salalah|صلالة|Awqad|عوقد|17.00239|54.05475|
pickup_dhofar|Salalah|صلالة|Central Awqad|عوقد الوسطى|17.00221|54.04129|Middle Awqad
pickup_dhofar|Salalah|صلالة|East Salalah|صلالة الشرقية|17.01171|54.09908|Salalah ash Sharqiyah
pickup_dhofar|Salalah|صلالة|West Awqad|عوقد الغربية|17.00437|54.02769|
pickup_dhofar|Salalah|صلالة|Anjarti|أنجرتي|17.09486|54.19611|
pickup_dhofar|Salalah|صلالة|Al Wadi|الوادي|17.01082|54.07033|
pickup_dhofar|Salalah|صلالة|Ar Ribat|الرباط|17.02117|54.12748|Ar Rubat;Ar Rebat
pickup_dhofar|Salalah|صلالة|Madinat as Saadah al Janubiyah|مدينة السعادة الجنوبية|17.0581|54.15597|South Madinat as Sadah;Janub Madinat as Saadah
pickup_dhofar|Salalah|صلالة|Ash Shati|الشاطي|16.99795|54.07934|حي الشاطي;Hayy ash Shati;Ash Shatte
pickup_dhofar|Salalah|صلالة|Ad Dahariz al Janubiyah|الدهاريز الجنوبية|17.01071|54.16045|Janub ad Dahariz
pickup_dhofar|Salalah|صلالة|Jarziz|جرزيز|17.04123|54.13759|
pickup_dhofar|Salalah|صلالة|Al Qantarah|القنطرة|17.0056|54.06254|Al Qantrah
pickup_dhofar|Salalah|صلالة|Jamah|جمح|17.21299|54.10437|
pickup_dhofar|Salalah|صلالة|Markaz al Madinah|مركز المدينة|17.01565|54.09289|
pickup_dhofar|Salalah|صلالة|Awqad al Janubiyah|عوقد الجنوبية|16.99429|54.05117|
pickup_dhofar|Salalah|صلالة|Al Hasilah||17.01399|54.11822|
pickup_dhofar|Salalah|صلالة|Shamal ad Dahariz||17.03092|54.15905|
pickup_dhofar|Salalah|صلالة|Shamal Madinat as Saadah||17.08224|54.15613|Madinat as Sadah
pickup_dhofar|Salalah|صلالة|As Salam||17.00871|54.0813|
pickup_dhofar|Salalah|صلالة|Ulub||17.08833|54.06|Alob
pickup_dhofar|Salalah|صلالة|Shihayt|شيهيتي|17.04268|54.00822|شيهيت;Sehaff;Shehait;Sehab
pickup_dhofar|Salalah|صلالة|Raysut|ريسوت|16.95022|53.96737|
pickup_dhofar|Salalah|صلالة|Qaftawt|قفطوت|17.09144|53.89281|Khaftawt
pickup_dhofar|Salalah|صلالة|Al Mughsayl|مغسيل|16.88406|53.79095|المغسيل;Maghsail;Mughsayl
pickup_dhofar|Salalah|صلالة|Hezaar|حيصا|17.1325|53.97366|
pickup_dhofar|Salalah|صلالة|Ghadu|نيابة غدو|17.12642|53.99679|غدو;Hayut
pickup_dhofar|Salalah|صلالة|Kazmim|كزميم|17.19178|53.99766|Bisafteer
pickup_dhofar|Salalah|صلالة|Awqad|عوقد|17.01731|54.02903|Okkad;Aqad;Akkad;Auqad
pickup_dhofar|Salalah|صلالة|Ashanhayb|أشنهيب|17.24534|54.26898|Ashinhaib;Ashinhayb
pickup_dhofar|Salalah|صلالة|Aybut|عيبوت|17.39614|53.29771|
pickup_dhofar|Salalah|صلالة|Kizit|كيزيت|17.08254|54.05426|كيزت
pickup_dhofar|Salalah|صلالة|Shirat|شيرات|17.15645|54.02744|Shiraat
pickup_dhofar|Salalah|صلالة|Hayzar|حيزار|17.15612|54.05388|Hazaar
pickup_dhofar|Salalah|صلالة|Raythawt|ريثوت|17.19615|54.18393|Bait Rathawt;Raythut
pickup_dhofar|Salalah|صلالة|Ashanqur|أشنقور|17.18944|54.1588|Ashinkhorr
pickup_dhofar|Salalah|صلالة|Qafqayfut|قفقيفوت|17.19586|54.13444|Easmome;Qafqayfawt
pickup_dhofar|Salalah|صلالة|Shubub|شبوب|17.16951|53.99512|Shibob
pickup_dhofar|Salalah|صلالة|Az Zawiyah|الزاوية|17.01689|54.10607|
pickup_dhofar|Salalah|صلالة|Al Qawf|القوف|17.02255|54.11559|
pickup_dhofar|Salalah|صلالة|Najur Jarziz|نجور جرزيز|17.08451|54.10301|Nagur Jarziz;Ayn Jarziz
pickup_dhofar|Salalah|صلالة|Ina|إيناء|17.07026|54.09436|Eina
pickup_dhofar|Salalah|صلالة|Qardayt|قرضيت|16.92405|53.7334|Qardhait
pickup_dhofar|Salalah|صلالة|Misbakh|مسبخ|16.92976|53.92835|مسباخ;Musbakh
pickup_dhofar|Salalah|صلالة|Raydah|ريده|17.05753|53.82227|
pickup_dhofar|Salalah|صلالة|Nakwith|نكويث|17.26535|54.27784|
pickup_dhofar|Salalah|صلالة|Nusah|نصح|17.25535|54.28991|
pickup_dhofar|Salalah|صلالة|Sahalnawt al Janubiyah|صحلنوت الجنوبية|17.05601|54.18191|South Sahnawt
pickup_dhofar|Salalah|صلالة|Sahalnawt ash Shamaliyah|صحلنوت الشمالية|17.08726|54.18534|North Sahnawt
pickup_dhofar|Salalah|صلالة|Ad Duqm|الدقم|17.00665|54.12596|
pickup_dhofar|Salalah|صلالة|Aqabat Asir|عقبة أسير|17.12506|54.09478|Aqbat Asir
pickup_dhofar|Salalah|صلالة|Afardakhawt|أفرضخوت|17.1152|54.11564|Afardhkut
pickup_dhofar|Salalah|صلالة|Halut|حالوت|17.1278|54.07651|Halawt
pickup_dhofar|Salalah|صلالة|Fasha|فشع|17.15627|54.12266|Fsha
pickup_dhofar|Salalah|صلالة|Hajul|حاجول|17.10713|54.23519|Khijool
pickup_dhofar|Salalah|صلالة|Dahaq Ajzayz|دهق أجزيز|17.13893|54.17516|Ajzeez;Dahaq
pickup_dhofar|Salalah|صلالة|Hakab|حاكاب|17.25569|54.06516|
pickup_dhofar|Salalah|صلالة|Rasum|رصم|17.25843|54.07451|
pickup_dhofar|Salalah|صلالة|Qayrun Hayriti|قيرون حيريتي|17.25142|54.08518|
pickup_dhofar|Salalah|صلالة|Dhaghrub|ذغروب|17.25674|54.09269|
pickup_dhofar|Salalah|صلالة|Dhithib|ذيثيب|17.25628|54.12025|
pickup_dhofar|Salalah|صلالة|Qasbari|قصبري|17.26196|54.12748|
pickup_dhofar|Salalah|صلالة|Marban|مربان|17.25065|54.12732|Mirban
pickup_dhofar|Salalah|صلالة|Arshiti|أرشيتي|17.25305|54.14995|
pickup_dhofar|Salalah|صلالة|Anhaylam|أنهيلام|17.26606|54.1058|
pickup_dhofar|Salalah|صلالة|Anshaf|أنشاف|17.27083|54.11407|
pickup_dhofar|Salalah|صلالة|Sharbitat|شربتات|17.27589|54.12479|
pickup_dhofar|Salalah|صلالة|Afaywar|أفعيور|17.16154|54.2425|Afaayor
pickup_dhofar|Salalah|صلالة|Ambrut|أمبروت|17.16793|54.26322|
pickup_dhofar|Salalah|صلالة|Zayk|زيك|17.27242|54.14464|
pickup_dhofar|Salalah|صلالة|Zurf|زرف|17.26749|54.10166|
pickup_dhofar|Salalah|صلالة|Ayn|عين|17.231|54.14479|
pickup_dhofar|Salalah|صلالة|Ishtu|إشتو|17.22495|54.15804|Ishto
pickup_dhofar|Salalah|صلالة|Ji|جي|17.22984|54.17305|Jay
pickup_dhofar|Salalah|صلالة|Udayiti|أضيئيتي|17.24534|54.1856|Adhyiti
pickup_dhofar|Salalah|صلالة|Haff|حف|17.24725|54.21511|Hef
pickup_dhofar|Salalah|صلالة|Darinawt|ضرينوت|17.24014|54.22067|Dharnout
pickup_dhofar|Salalah|صلالة|Hayf|حيف|17.25|54.21852|
pickup_dhofar|Salalah|صلالة|Airiti||17.25566|54.20473|
pickup_dhofar|Salalah|صلالة|Ajzinti|أجزينتي|17.26263|54.18833|
pickup_dhofar|Salalah|صلالة|Adfirut|أدفيروت|17.26845|54.18722|Adfirawt
pickup_dhofar|Salalah|صلالة|Astah|أسطاح|17.28247|54.20904|
pickup_dhofar|Salalah|صلالة|Thaqbat|ثقبات|17.29182|54.21939|
pickup_dhofar|Salalah|صلالة|Shahab|شاهاب|17.28703|54.17432|
pickup_dhofar|Salalah|صلالة|Asum|أعسوم|17.2747|54.16952|
pickup_dhofar|Salalah|صلالة|Sahalnawt|صحلنوت|17.26863|54.17256|
pickup_dhofar|Salalah|صلالة|Atsud|أتسود|17.26354|54.16391|
pickup_dhofar|Salalah|صلالة|Shib Harut|شعب حاروت|17.24267|54.17378|Shabharot
pickup_dhofar|Salalah|صلالة|Khanta|خنطا|17.21266|54.15204|
pickup_dhofar|Salalah|صلالة|Qayran|قيران|17.21016|54.19065|Qiran
pickup_dhofar|Salalah|صلالة|Qahuf|قهوف|17.20416|54.14479|Qahof
pickup_dhofar|Salalah|صلالة|Ahyuf|أحيوف|17.19395|54.15906|Ahyoof
pickup_dhofar|Salalah|صلالة|Shir|شير|17.18595|54.17394|Sher
pickup_dhofar|Salalah|صلالة|Akrut|عكروت|17.18283|54.15976|Akroot
pickup_dhofar|Salalah|صلالة|Ajdir|أجدير|17.06262|53.89973|
pickup_dhofar|Salalah|صلالة|Irhat|إرحات|17.2156|54.22783|Arahat
pickup_dhofar|Salalah|صلالة|Andib|أنديب|17.21326|54.24211|Andaib
pickup_dhofar|Salalah|صلالة|Ghudayt|غديت|17.214|54.26153|Ghadit
pickup_dhofar|Salalah|صلالة|Kharis|خارس|17.22191|54.26369|
pickup_dhofar|Salalah|صلالة|Arqaf|أرقف|17.22861|54.26881|Arquf
pickup_dhofar|Salalah|صلالة|Akhdiyar|اخضيار|17.23011|54.27524|
pickup_dhofar|Salalah|صلالة|Aasayrut|أعصيروت|17.20547|54.26608|
pickup_dhofar|Salalah|صلالة|Arshalum|أرشلوم|17.19678|54.26256|
pickup_dhofar|Salalah|صلالة|Fisha|فشع|17.19388|54.25591|
pickup_dhofar|Salalah|صلالة|Raghab|رغب|17.20737|54.12916|Raghb
pickup_dhofar|Salalah|صلالة|Anqisat|أنقيصات|17.19508|54.13067|Anqasat
pickup_dhofar|Salalah|صلالة|Jawjab|جوجب|17.21281|54.11372|Joujab
pickup_dhofar|Salalah|صلالة|Wadi Nahiz|وادي نحيز|17.18897|54.09079|
pickup_dhofar|Salalah|صلالة|Hafaf|حفاف|17.19694|54.10905|
pickup_dhofar|Salalah|صلالة|Jahnin|جحنين|17.1636|54.05281|Jahneen
pickup_dhofar|Salalah|صلالة|Qaysta|قيصتا|17.21363|54.06714|Qaisata
pickup_dhofar|Salalah|صلالة|Arzum|أرزوم|17.22641|54.04308|
pickup_dhofar|Salalah|صلالة|Jarthanut|جرثنوت|17.20962|54.02793|Jarthanaut
pickup_dhofar|Salalah|صلالة|Ayn Dayt Aharat|عين ضيت أحارات|17.20396|54.05678|ضيت أحارات;Dhait Aharat
pickup_dhofar|Salalah|صلالة|Kizawt|كيزوت|17.04777|54.02224|Kizoot
pickup_dhofar|Salalah|صلالة|Aqabat Shanut|عقبة شعنوت|17.06159|54.04011|Aqbat Shaanawt
pickup_dhofar|Salalah|صلالة|Hajfinut|حجفينوت|17.24084|54.04928|Hajfinot
pickup_dhofar|Salalah|صلالة|Ala|علا|17.23912|54.06091|
pickup_dhofar|Salalah|صلالة|Arsaut|أرسعوت|17.24012|54.05523|
pickup_dhofar|Salalah|صلالة|Asum||17.26379|54.22057|
pickup_dhofar|Salalah|صلالة|Shahab|شهب|17.26056|54.22719|
pickup_dhofar|Salalah|صلالة|Nirin|نيرين|17.27077|54.23981|
pickup_dhofar|Salalah|صلالة|Asaar|اصاعار|17.23777|54.25799|
pickup_dhofar|Salalah|صلالة|Asharbith|اشربيث|17.23358|54.25721|
pickup_dhofar|Salalah|صلالة|Adibidut|أضبيدوت|17.24127|54.28376|
pickup_dhofar|Salalah|صلالة|Irhan Ufayraq|إرهن أفيراق|17.2525|54.19029|
pickup_dhofar|Salalah|صلالة|Hiyam|حيام|17.10506|54.16294|Hayam
pickup_dhofar|Salalah|صلالة|Ashtaqal|أشتقل|17.13159|54.04196|Ishtaqal
pickup_dhofar|Salalah|صلالة|Hujayf|حجيف|17.232|54.03062|Hajeef
pickup_dhofar|Salalah|صلالة|Amnim|عمنيم|17.23365|54.04626|Amneem
pickup_dhofar|Salalah|صلالة|Titam|طيطام|17.1231|53.93746|
pickup_dhofar|Salalah|صلالة|Khayrir|خيرير|17.11866|53.9423|
pickup_dhofar|Salalah|صلالة|Kharis|خارس|17.12302|53.95984|
pickup_dhofar|Salalah|صلالة|Al Manarah|المنارة|17.14638|53.97188|
pickup_dhofar|Salalah|صلالة|Saarun|صعرون|17.12136|53.98272|
pickup_dhofar|Salalah|صلالة|Anjar|أنجار|17.10055|53.95457|
pickup_dhofar|Salalah|صلالة|Idhawb|إذوب|17.10221|53.97474|
pickup_dhofar|Salalah|صلالة|Arhanut|أرهنوت|17.09282|53.98031|
pickup_dhofar|Salalah|صلالة|Dayrzan|ديرزان|17.01187|53.9743|
pickup_dhofar|Salalah|صلالة|Mashnut|مشنوت|17.11378|53.92682|
pickup_dhofar|Salalah|صلالة|Arawqam|عروقم|17.05048|53.85998|
pickup_dhofar|Salalah|صلالة|Arikab|أريكاب|17.04751|53.88184|
pickup_dhofar|Salalah|صلالة|Shidad|شيداد|17.04434|53.90639|
pickup_dhofar|Salalah|صلالة|Want|وانت|17.02873|53.73044|Wint
pickup_dhofar|Salalah|صلالة|Hayf|حيف|17.07383|53.9067|
pickup_dhofar|Salalah|صلالة|Dahaq Thari|دهق ثري|17.10922|53.93267|
pickup_dhofar|Salalah|صلالة|Arhan Sarit|أرهان صارت|17.09686|53.90662|
pickup_dhofar|Salalah|صلالة|Wadi Qim|وادي قيم|17.20291|53.63163|
pickup_dhofar|Salalah|صلالة|Aybut Ithnan||17.2891|53.33388|
pickup_dhofar|Salalah|صلالة|Ajdir Ayyub|أجدير أيوب|17.10649|53.99397|
pickup_dhofar|Salalah|صلالة|Jinawt|جنوت|17.11775|54.00289|
pickup_dhofar|Salalah|صلالة|Rashmum|رشموم|17.11789|53.97911|
pickup_dhofar|Salalah|صلالة|Aws|عوس|17.12112|53.95337|
pickup_dhofar|Salalah|صلالة|Salut Awdat|سلوت أودات|17.07148|54.07072|
pickup_dhofar|Salalah|صلالة|Ad Dahariz ash Shamaliyah|الدهاريز الشمالية|17.02908|54.15758|
pickup_dhofar|Salalah|صلالة|Arm|عرم|17.16356|54.24558|
pickup_dhofar|Salalah|صلالة|Kahnun|كهنون|17.17667|54.01528|
pickup_dhofar|Salalah|صلالة|Kizit Jaal|كيزيت جعال|17.06851|54.04787|
pickup_dhofar|Salalah|صلالة|As Saadah ash Shamaliyah|السعادة الشمالية|17.07528|54.15459|
pickup_dhofar|Salalah|صلالة|Manfaat|منفعت|17.23637|54.08491|
pickup_dhofar|Salalah|صلالة|Ghayd|غيض|17.00239|53.84493|
pickup_dhofar|Salalah|صلالة|Mudam|مودام|16.90649|53.81456|
pickup_dhofar|Salalah|صلالة|At Zarbij|آت زربيج|17.12527|54.03753|
pickup_dhofar|Salalah|صلالة|Adi|أدي|17.16118|54.04071|
pickup_dhofar|Salalah|صلالة|Adhyanti|أذينتي|17.11329|54.04453|
pickup_dhofar|Salalah|صلالة|Ardaf|أردف|17.16927|54.24967|
pickup_dhofar|Salalah|صلالة|Arqab|أرقب|17.22174|54.0256|
pickup_dhofar|Salalah|صلالة|Arkabit|أركبيت|17.18784|54.11584|
pickup_dhofar|Salalah|صلالة|Azanjut|أزنجوت|17.12997|54.00388|
pickup_dhofar|Salalah|صلالة|Aarshiniti|أعرشينيتي|17.22361|54.21185|
pickup_dhofar|Salalah|صلالة|Aarnawt|أعرنوت|17.14509|54.07546|
pickup_dhofar|Salalah|صلالة|Uayrit|أعيريت|17.25324|54.21263|
pickup_dhofar|Salalah|صلالة|Qatnit|قطنيت|17.2354|54.23266|
pickup_dhofar|Salalah|صلالة|Aqsayrat|أقصيرت|17.13497|54.09027|
pickup_dhofar|Salalah|صلالة|Aka|أكع|17.14475|54.16786|
pickup_dhofar|Salalah|صلالة|Ahman|أحمان|17.10915|53.93985|
pickup_dhofar|Salalah|صلالة|Asayrat|أعصيرات|17.11491|53.94652|
pickup_dhofar|Salalah|صلالة|Afjawh|أفجوح|17.11827|53.96154|
pickup_dhofar|Salalah|صلالة|Ankharin|أنخرين|17.16156|54.16695|
pickup_dhofar|Salalah|صلالة|Anghasiti|أنغصيتي|17.13957|54.06932|
pickup_dhofar|Salalah|صلالة|Ijdayr|إجدير|17.23111|54.21218|
pickup_dhofar|Salalah|صلالة|Al Balid|البليد|17.01048|54.13441|
pickup_dhofar|Salalah|صلالة|Al Hisn|الحصن|16.99941|54.0913|
pickup_dhofar|Salalah|صلالة|Arjaft|أرجفت|17.17102|54.26779|
pickup_dhofar|Salalah|صلالة|Adinaw Hiyawr|أضينو حيور|17.18371|54.26973|
pickup_dhofar|Salalah|صلالة|Aftalqut|أفتلقوت|16.91637|53.8474|
pickup_dhofar|Salalah|صلالة|Jinut al Hajij|جينوت الحجيج|16.90994|53.85715|
pickup_dhofar|Salalah|صلالة|Handut|حنضوت|16.91757|53.88691|
pickup_dhofar|Salalah|صلالة|Ankasmilut|أنكسميلوت|16.93611|53.93552|
pickup_dhofar|Salalah|صلالة|Astun|أستون|16.943|53.94985|
pickup_dhofar|Salalah|صلالة|Hakab|حاكاب|16.92139|53.94311|
pickup_dhofar|Salalah|صلالة|Ishat|إشات|16.9939|53.99566|
pickup_dhofar|Salalah|صلالة|Ahlish|أهليش|16.99999|53.89319|
pickup_dhofar|Salalah|صلالة|Baydah|بيضة|16.99098|53.85022|
pickup_dhofar|Salalah|صلالة|Jut Anghayrat|جوت انغيرات|17.04117|53.83205|
pickup_dhofar|Salalah|صلالة|Hakab Juz|حكب جوز|17.04262|53.8327|
pickup_dhofar|Salalah|صلالة|Hakab Qifaz Aruqam|حكب قيفاز عروقم|17.07526|53.85757|
pickup_dhofar|Salalah|صلالة|Qafuz Arqam|قفوز عرقم|17.07153|53.85832|
pickup_dhofar|Salalah|صلالة|Arkab|أركب|17.0427|53.86513|
pickup_dhofar|Salalah|صلالة|Nar|نار|17.00361|53.87791|
pickup_dhofar|Salalah|صلالة|Talat Watiyah|تلعت وطية|17.23634|53.91818|
pickup_dhofar|Salalah|صلالة|Dhi Saghan|ذي سغان|17.09745|53.87507|
pickup_dhofar|Salalah|صلالة|Arsaqar|أرصقر|17.0959|53.88517|
pickup_dhofar|Salalah|صلالة|Arjaft|ارجفت|17.08097|53.90363|
pickup_dhofar|Salalah|صلالة|Ahqum|أحقوم|17.06955|53.89362|
pickup_dhofar|Salalah|صلالة|Ashishta Harut|أشيشتا حاروت|17.07386|53.90901|
pickup_dhofar|Salalah|صلالة|Hakab Adwi|حكب أضوي|17.06697|53.89256|
pickup_dhofar|Salalah|صلالة|Asulhawt|أسولحوت|17.06614|53.89845|
pickup_dhofar|Salalah|صلالة|Ahyuf|أحيوف|17.07005|53.92027|
pickup_dhofar|Salalah|صلالة|Qazyut - Akhtar||17.05846|53.89509|
pickup_dhofar|Salalah|صلالة|Har Ashirat|حار أشيرات|17.06548|53.93468|
pickup_dhofar|Salalah|صلالة|Asrawb|أصروب|17.05796|53.93728|
pickup_dhofar|Salalah|صلالة|Ghusur|غصور|17.03543|53.90612|
pickup_dhofar|Salalah|صلالة|Kizut|كيزوت|17.01323|53.90693|
pickup_dhofar|Salalah|صلالة|Ardit Akali|أرديت أكالي|17.05891|53.82567|
pickup_dhofar|Salalah|صلالة|Adawnab|عدونب|16.9631|53.86422|
pickup_dhofar|Salalah|صلالة|Ad Dahariz|الدهاريز|17.02875|54.16789|
pickup_dhofar|Salalah|صلالة|Afsalti|أفسلتي|17.17985|54.2623|
pickup_dhofar|Salalah|صلالة|Aqayta|أقيطاع|17.17786|54.25466|
pickup_dhofar|Salalah|صلالة|Janin|جنين|17.17241|54.29074|
pickup_dhofar|Salalah|صلالة|Hayjaf|حيجاف|17.17338|54.259|
pickup_dhofar|Salalah|صلالة|Harniti|حارنيتي|17.19487|54.23692|
pickup_dhofar|Salalah|صلالة|Hibi|حبي|17.2287|54.091|
pickup_dhofar|Salalah|صلالة|Hawsal|حوصل|17.14578|54.13218|
pickup_dhofar|Salalah|صلالة|Hayf|حيف|17.19418|54.10019|
pickup_dhofar|Salalah|صلالة|Razat|رزات|17.04058|54.21509|
pickup_dhofar|Salalah|صلالة|Razm|رزم|17.14164|54.07709|
pickup_dhofar|Salalah|صلالة|Hanaq|حنق|16.8791|53.77235|
pickup_dhofar|Salalah|صلالة|Anthaq|عنثق|17.17095|54.26783|
pickup_dhofar|Salalah|صلالة|Hujayr Jar|حجير جار|17.18773|54.25471|
pickup_dhofar|Salalah|صلالة|Ghur Athfan|غور أثفان|17.16527|54.25133|
pickup_dhofar|Salalah|صلالة|Rahnut|رهنوت|17.03785|53.9633|
pickup_dhofar|Salalah|صلالة|Daan Tashqan|دعن تشقان|17.0238|53.98421|
pickup_dhofar|Salalah|صلالة|Asinut|أصينعوت|17.02903|53.99427|
pickup_dhofar|Salalah|صلالة|Fur Adfur|فور ادفور|17.04271|53.99455|
pickup_dhofar|Salalah|صلالة|Arhidhaq|أرحيذاق|17.08063|53.97315|
pickup_dhofar|Salalah|صلالة|Ahshi|أحشي|17.08619|53.9696|
pickup_dhofar|Salalah|صلالة|Ambazijah|أمبازجة|17.09115|53.97188|
pickup_dhofar|Salalah|صلالة|Arkhashfit|أرخشفيت|17.11337|53.9501|
pickup_dhofar|Salalah|صلالة|Shisur|شيسور|17.09006|53.95698|
pickup_dhofar|Salalah|صلالة|Ajanfan|أجنفان|17.08784|53.95698|
pickup_dhofar|Salalah|صلالة|Injawr|إنجور|17.08629|53.95702|
pickup_dhofar|Salalah|صلالة|Al Futun|الفتون|17.08521|53.95612|
pickup_dhofar|Salalah|صلالة|Wadi Ur|وادي عور|17.10399|53.91024|
pickup_dhofar|Salalah|صلالة|Aqal|عقل|17.19086|54.00793|
pickup_dhofar|Salalah|صلالة|Shinawt|شينوت|17.18523|54.00831|
pickup_dhofar|Salalah|صلالة|Haydayt|حيديت|17.18026|54.00954|
pickup_dhofar|Salalah|صلالة|Haljayt|هلجيت|17.16772|54.03939|
pickup_dhofar|Salalah|صلالة|Afjur|أفجور|17.16256|54.04671|
pickup_dhofar|Salalah|صلالة|Har Asrub|حار اصروب|17.15932|54.05691|
pickup_dhofar|Salalah|صلالة|Ghabruq|غبروق|17.16077|54.06899|
pickup_dhofar|Salalah|صلالة|Aarnut|اعرنوت|17.13625|54.06629|
pickup_dhofar|Salalah|صلالة|Irdit Uhaysa|إرديت أحيصا|17.13378|54.05514|
pickup_dhofar|Salalah|صلالة|Jinawf|جنوف|17.03649|54.28615|
pickup_dhofar|Salalah|صلالة|Sha|شاع|17.02094|54.24225|
pickup_dhofar|Salalah|صلالة|Maqbaat|مقبعت|17.22092|54.01471|
pickup_dhofar|Salalah|صلالة|Shakhdub|شخضوب|17.22042|54.02021|
pickup_dhofar|Salalah|صلالة|Asayr|أصعير|17.22169|54.02205|
pickup_dhofar|Salalah|صلالة|Iktab|إكتاب|17.2202|54.02318|
pickup_dhofar|Salalah|صلالة|Dishit|ديشيت|17.11017|53.90488|
pickup_dhofar|Salalah|صلالة|Tahaf|طاهاف|17.11797|53.92986|
pickup_dhofar|Salalah|صلالة|Aakuf|أعكوف|17.12427|53.92667|
pickup_dhofar|Salalah|صلالة|Idbid|إضبيض|17.12324|53.95147|
pickup_dhofar|Salalah|صلالة|Qifur Ashiras|قيفور أشيراص|17.11555|53.95737|
pickup_dhofar|Salalah|صلالة|Kawt Atur|كوت أتور|17.13824|53.96813|
pickup_dhofar|Salalah|صلالة|Arift|عرفت|17.12902|53.97777|
pickup_dhofar|Salalah|صلالة|Aslit|أسليت|17.12503|53.97533|
pickup_dhofar|Salalah|صلالة|Har Askrun|حار أسكرون|17.11743|53.98611|
pickup_dhofar|Salalah|صلالة|Al Bahah|الباحة|17.12065|53.98962|
pickup_dhofar|Salalah|صلالة|Asifaf|أصفاف|17.11471|53.99|
pickup_dhofar|Salalah|صلالة|Ghafqayghat|غفقيغت|17.11161|53.98923|
pickup_dhofar|Salalah|صلالة|Ashalut|أسحلوت|17.11962|53.99066|
pickup_dhofar|Salalah|صلالة|Qafuz|قفوز|17.12266|53.99381|
pickup_dhofar|Salalah|صلالة|Batihiyah|باطحية|17.20208|53.98741|
pickup_dhofar|Salalah|صلالة|Bakhishabah|باخشبة|17.20465|53.99445|
pickup_dhofar|Salalah|صلالة|Arbaz|أرباظ|17.26158|54.09591|
pickup_dhofar|Salalah|صلالة|Kazbarm|كزبرم|17.27601|54.12524|
pickup_dhofar|Salalah|صلالة|Arkinut|أركينوت|17.27995|54.13864|
pickup_dhofar|Salalah|صلالة|Ambari|أمبري|17.26796|54.14912|
pickup_dhofar|Salalah|صلالة|Arit|عريت|17.25068|54.18706|
pickup_dhofar|Salalah|صلالة|Aliyat|ألييات|17.25963|54.19236|
pickup_dhofar|Salalah|صلالة|Sarkhid|صرخيد|17.26222|54.18345|
pickup_dhofar|Salalah|صلالة|Hayrshun|حيرشون|17.2817|54.20344|
pickup_dhofar|Salalah|صلالة|Faut Atsah|فعوت اطساح|17.27736|54.211|
pickup_dhofar|Salalah|صلالة|Aawn|آعون|17.2566|54.21621|
pickup_dhofar|Salalah|صلالة|Ala Tabad|علا طبد|17.2757|54.24712|
pickup_dhofar|Salalah|صلالة|Rajbit|رجبيت|17.26097|54.26129|
pickup_dhofar|Salalah|صلالة|Kamayd|كمعيد|17.27311|54.26978|
pickup_dhofar|Salalah|صلالة|Naqhit|نقحيت|17.26643|54.27396|
pickup_dhofar|Salalah|صلالة|Qadbu|قدبو|17.25428|54.30601|
pickup_dhofar|Salalah|صلالة|Hakab|حاكاب|17.22063|54.25409|
pickup_dhofar|Salalah|صلالة|Adhiniti Ghasbar|أذينيتي غصبار|17.22192|54.25851|
pickup_dhofar|Salalah|صلالة|Harar|حارار|17.22001|54.26199|
pickup_dhofar|Salalah|صلالة|Dahaq Arshat|دهق ارشت|17.13674|54.07129|
pickup_dhofar|Salalah|صلالة|Ghayfghut|غيفغوت|17.14556|54.07349|
pickup_dhofar|Salalah|صلالة|Raythut|ريثوت|17.14138|54.08344|
pickup_dhofar|Salalah|صلالة|Asaari|اصعاري|17.139|54.08846|
pickup_dhofar|Salalah|صلالة|Aqrush|اقروش|17.13546|54.07988|
pickup_dhofar|Salalah|صلالة|Rakab Hallut|ركب حلوت|17.13966|54.07837|
pickup_dhofar|Salalah|صلالة|Mawj|موج|17.13073|54.08158|
pickup_dhofar|Salalah|صلالة|Shirukh|شيروخ|17.12948|54.07623|
pickup_dhofar|Salalah|صلالة|Ghasmir|غسمير|17.12545|54.07993|
pickup_dhofar|Salalah|صلالة|Rasam|رصم|17.13879|54.09758|
pickup_dhofar|Salalah|صلالة|Quhuf|قهوف|17.1358|54.09639|
pickup_dhofar|Salalah|صلالة|Ghurun Ardaniti|غرون اردنيتي|17.13575|54.09072|
pickup_dhofar|Salalah|صلالة|Ghasmir Aznu|غسمير ازنوع|17.13115|54.10409|
pickup_dhofar|Salalah|صلالة|Huyut|هيوت|17.12325|54.13087|
pickup_dhofar|Salalah|صلالة|Khafuj|خفوج|17.1334|54.15392|
pickup_dhofar|Salalah|صلالة|Uayriti|اعيرتي|17.11828|54.14012|
pickup_dhofar|Salalah|صلالة|Injur|إنجور|17.15094|54.12308|
pickup_dhofar|Salalah|صلالة|Qishayt|قيشيت|17.15625|54.12793|
pickup_dhofar|Salalah|صلالة|Admadmah|ادمدمة|17.12337|54.00033|
pickup_dhofar|Salalah|صلالة|Shirun|شيرون|17.12304|54.00082|
pickup_dhofar|Salalah|صلالة|Akut Atur|اكوت اتور|17.12324|54.00559|
pickup_dhofar|Salalah|صلالة|Ajunut|أجونوت|17.12543|54.00422|
pickup_dhofar|Salalah|صلالة|Fadi|فضئ|17.12044|54.00598|
pickup_dhofar|Salalah|صلالة|Azyar|ازيار|17.12949|54.00315|
pickup_dhofar|Salalah|صلالة|Bitur|بيتور|17.11383|54.00536|
pickup_dhofar|Salalah|صلالة|Arhan|ارهن|17.11466|54.00235|
pickup_dhofar|Salalah|صلالة|Arhuth|ارهوث|17.11972|54.00943|
pickup_dhofar|Salalah|صلالة|Athariti|اثعريتي|17.12605|54.0027|
pickup_dhofar|Salalah|صلالة|Har Anhaqal|حار انحاقال|17.12638|53.99954|
pickup_dhofar|Salalah|صلالة|Uqaydirun|اقيضرون|17.13431|54.00514|
pickup_dhofar|Salalah|صلالة|Udayka|اضيكا|17.13704|54.01097|
pickup_dhofar|Salalah|صلالة|Ayshur|ايشور|17.11007|54.00634|
pickup_dhofar|Salalah|صلالة|Fada Ahlish|فضا أهليش|17.01168|53.90024|
pickup_dhofar|Salalah|صلالة|Atah|أطاح|17.01624|53.92548|
pickup_dhofar|Salalah|صلالة|Hiyam|هيام|17.01955|53.93921|
pickup_dhofar|Salalah|صلالة|Anbir|عنبير|17.00652|53.95823|
pickup_dhofar|Salalah|صلالة|Usayrinut|أصيرنوت|17.00302|53.96303|
pickup_dhofar|Salalah|صلالة|Sab Naayim|سبع نعايم|17.02507|53.97435|
pickup_dhofar|Salalah|صلالة|Azal|أزل|17.03044|53.96378|
pickup_dhofar|Salalah|صلالة|Atrit|عطريت|17.02922|53.95693|
pickup_dhofar|Salalah|صلالة|Iyarqat|إيرقات|17.22846|54.26833|
pickup_dhofar|Salalah|صلالة|Har Adhikat|حار اذيكات|17.19253|54.16588|
pickup_dhofar|Salalah|صلالة|Asti|أستي|17.18203|54.15976|
pickup_dhofar|Salalah|صلالة|Bahim|بهيم|17.17986|54.15651|
pickup_dhofar|Salalah|صلالة|Ittin|إتين|17.18462|54.13452|
pickup_dhofar|Salalah|صلالة|Gharinut|غارنوت|17.18715|54.11951|
pickup_dhofar|Salalah|صلالة|Atafaf|اطافاف|17.20854|54.15184|
pickup_dhofar|Salalah|صلالة|Ahfayranti|أحفيرنتي|17.10649|54.23338|
pickup_dhofar|Salalah|صلالة|Aslah|أصلح|17.12283|54.24624|
pickup_dhofar|Salalah|صلالة|Nahrut Arzin|نحروت ارزن|17.10989|54.24522|
pickup_dhofar|Salalah|صلالة|Dar Adwi|دار اضوي|17.21443|54.2498|
pickup_dhofar|Salalah|صلالة|Kharis - Kharis Arsaut||17.22728|54.0258|
pickup_dhofar|Salalah|صلالة|Arjidiran|أرجديران|17.22597|54.03052|
pickup_dhofar|Salalah|صلالة|Arshirit|أرشيريت|17.20305|54.02846|
pickup_dhofar|Salalah|صلالة|Hadah|حداه|17.20082|54.02697|
pickup_dhofar|Salalah|صلالة|Rikab|ريكاب|17.21096|54.03135|
pickup_dhofar|Salalah|صلالة|Hudayt|حديت|17.19457|54.03014|
pickup_dhofar|Salalah|صلالة|Hijfan|حجفان|17.21489|54.01108|
pickup_dhofar|Salalah|صلالة|Fashi|فشي|17.2159|54.003|
pickup_dhofar|Salalah|صلالة|Harum|حاروم|17.22134|54.00471|
pickup_dhofar|Salalah|صلالة|Anhatak|أنحطاك|17.2432|54.0734|
pickup_dhofar|Salalah|صلالة|Hajlin|حجلين|17.23585|54.08448|
pickup_dhofar|Salalah|صلالة|Majhi|مجحي|17.17736|54.0781|
pickup_dhofar|Salalah|صلالة|Aghanjut|أغانجوت|17.17731|54.08281|
pickup_dhofar|Salalah|صلالة|Zafniyah|ظفنية|17.17436|54.09292|
pickup_dhofar|Salalah|صلالة|Shazaf|شظف|17.17291|54.09138|
pickup_dhofar|Salalah|صلالة|Jawt Aghal|جوت أغل|17.17224|54.09618|
pickup_dhofar|Salalah|صلالة|Hukayta|حكيتا|17.04608|53.83835|
pickup_dhofar|Salalah|صلالة|Daan Afrar|دعن عفرار|17.16544|53.93593|
pickup_dhofar|Salalah|صلالة|Adaksmim|أدكسميم|17.29308|54.25637|
pickup_dhofar|Salalah|صلالة|Barhakili|برحكيلي|17.26005|54.27612|
pickup_dhofar|Salalah|صلالة|Bitawr|بيتور|17.24299|54.09551|
pickup_dhofar|Salalah|صلالة|Hadlil|حدليل|17.22715|54.16259|
pickup_dhofar|Salalah|صلالة|Hiyam|هيام|17.21591|54.01009|
pickup_dhofar|Salalah|صلالة|Khashmir|خشمير|17.21479|54.02574|
pickup_dhofar|Salalah|صلالة|Ambrut Aqnini|أمبروت أقنيني|17.28491|54.1641|
pickup_dhofar|Salalah|صلالة|Hayriti|حيريتي|17.09716|54.06733|
pickup_dhofar|Salalah|صلالة|Mishat|مشات|17.10249|54.08733|
pickup_dhofar|Salalah|صلالة|Aqdariti|اقدريتي|17.08855|54.06864|
pickup_dhofar|Salalah|صلالة|Fajuri|فجوري|17.0861|54.05862|
pickup_dhofar|Salalah|صلالة|Asitat|اسيتات|17.09141|54.07723|
pickup_dhofar|Salalah|صلالة|Aktharnut|اكثرنوت|17.07825|54.06577|
pickup_dhofar|Salalah|صلالة|Akhnatut|اخنتوت|17.07928|54.07659|
pickup_dhofar|Salalah|صلالة|Ah Aazlan|اح اعزلان|17.07659|54.05393|
pickup_dhofar|Salalah|صلالة|Asharbat|أشربات|17.07373|54.04371|
pickup_dhofar|Salalah|صلالة|Falqan|فلقان|17.07066|54.06003|
pickup_dhofar|Salalah|صلالة|Ghawf|غوف|17.06565|54.043|
pickup_dhofar|Salalah|صلالة|Shah Aawn|شاه أعون|17.06115|54.04138|
pickup_dhofar|Salalah|صلالة|Shahrun|شحرون|17.06063|54.02755|
pickup_dhofar|Salalah|صلالة|Arqahun|ارقحون|17.06215|54.02418|
pickup_dhofar|Salalah|صلالة|Nawjar Aqid|نوجر عقيد|17.0861|54.08725|
pickup_dhofar|Salalah|صلالة|Ghidar|غيدار|17.08478|54.09823|
pickup_dhofar|Salalah|صلالة|Al Marakh|المرخ|17.09073|54.09217|
pickup_dhofar|Salalah|صلالة|Awb|اوب|17.10032|54.09671|
pickup_dhofar|Salalah|صلالة|Dhashu|ذشوع|17.09824|54.09352|
pickup_dhofar|Salalah|صلالة|Shaqfinut|شقفينوت|17.10582|54.11081|
pickup_dhofar|Salalah|صلالة|Sifath|سفاث|17.09173|54.14609|
pickup_dhofar|Salalah|صلالة|Arkarfaf|اركرفاف|17.11152|54.12559|
pickup_dhofar|Salalah|صلالة|Kawzu|كوزوع|17.07769|54.12211|
pickup_dhofar|Salalah|صلالة|Qartilat|قرطيلات|17.05383|54.08366|
pickup_dhofar|Salalah|صلالة|Dilta|دلتا|17.05541|54.06533|
pickup_dhofar|Salalah|صلالة|Ghusur|غصور|17.08729|54.00251|
pickup_dhofar|Salalah|صلالة|Kizit Atah|كزيت أطح|17.16052|54.08818|
pickup_dhofar|Salalah|صلالة|Dar Ashar|داراصحار|17.23776|54.17185|
pickup_dhofar|Salalah|صلالة|Jut Akhdariti|جوت اخدريتي|17.24503|54.18782|
pickup_dhofar|Salalah|صلالة|Uqayta|أقيطاع|17.24576|54.23699|
pickup_dhofar|Salalah|صلالة|Asamin|أعصمين|17.24492|54.24227|
pickup_dhofar|Salalah|صلالة|Aryan|أريان|17.2079|54.1923|
pickup_dhofar|Salalah|صلالة|Hayth|حيث|17.17397|54.19977|
pickup_dhofar|Salalah|صلالة|Ajya|أجياع|17.17315|54.22377|
pickup_dhofar|Salalah|صلالة|Qut|قوت|17.16072|54.22085|
pickup_dhofar|Salalah|صلالة|Qadam|قدم|17.1665|54.23515|
pickup_dhofar|Salalah|صلالة|Madhbawram|مذبورم|17.22857|54.22182|
pickup_dhofar|Salalah|صلالة|Fawsut|فوسوت|17.22454|54.20645|
pickup_dhofar|Salalah|صلالة|Aridaf|اريداف|17.22632|54.21614|
pickup_dhofar|Salalah|صلالة|Aktitah|اكتيتة|17.22701|54.23624|
pickup_dhofar|Salalah|صلالة|Habshayt|حبشيت|17.22711|54.22939|
pickup_dhofar|Salalah|صلالة|Jarthanut|جرثنوت|17.23061|54.2346|
pickup_dhofar|Salalah|صلالة|Aziraf|أزيراف|17.21301|54.23807|
pickup_dhofar|Salalah|صلالة|Arishiti|آرشيتي|17.21605|54.22704|
pickup_dhofar|Salalah|صلالة|Dhayhadhi|ذيحذي|17.20554|54.24423|
pickup_dhofar|Salalah|صلالة|Arijahlil|آرجحليل|17.19826|54.23229|
pickup_dhofar|Salalah|صلالة|Kizit|كزيت|17.19096|54.24159|
pickup_dhofar|Salalah|صلالة|Awtak|عوتك|17.1816|54.23618|
pickup_dhofar|Salalah|صلالة|Ghathu Hubut|غاثو حبوت|17.18156|54.23537|
pickup_dhofar|Salalah|صلالة|Athiqad|أثيقاد|17.17634|54.248|
pickup_dhofar|Salalah|صلالة|Ajditi|اجديتي|17.15|54.21845|
pickup_dhofar|Salalah|صلالة|Agharnut|أغارنوت|17.14545|54.2076|
pickup_dhofar|Salalah|صلالة|Asarit|اعصارت|17.1392|54.21047|
pickup_dhofar|Salalah|صلالة|Ajditi|اجديتي|17.13619|54.22501|
pickup_dhofar|Salalah|صلالة|Aqu|أقوع|17.12085|54.22897|
pickup_dhofar|Salalah|صلالة|Fida Anyad|فضاء أنياض|17.12145|54.22363|أنياض
pickup_dhofar|Salalah|صلالة|Hif Asab|حف أسب|17.12154|54.21867|
pickup_dhofar|Salalah|صلالة|Arjili|أرجيلي|17.11728|54.21523|
pickup_dhofar|Salalah|صلالة|Ashut|أسحوت|17.12199|54.20748|
pickup_dhofar|Salalah|صلالة|Haribur|حاربور|17.11732|54.20614|
pickup_dhofar|Salalah|صلالة|Safagh|صفغ|17.12197|54.19201|
pickup_dhofar|Salalah|صلالة|Ufaydad|أفيضاض|17.10817|54.17773|
pickup_dhofar|Salalah|صلالة|Ashhatit|أشحطيت|17.1334|54.19759|
pickup_dhofar|Salalah|صلالة|Ashtirar|أشطيرار|17.13498|54.18931|
pickup_dhofar|Salalah|صلالة|Anirinti|أنيرنتي|17.13191|54.18208|
pickup_dhofar|Salalah|صلالة|Tuwat|طوات|17.13005|54.18014|
pickup_dhofar|Salalah|صلالة|Aarnut|أعرنوت|17.12938|54.16654|
pickup_dhofar|Salalah|صلالة|Arkifaf|أركيفاف|17.13087|54.15922|
pickup_dhofar|Salalah|صلالة|Qidan|قيدان|17.23968|54.05294|
pickup_dhofar|Salalah|صلالة|Arishta|ارشتا|17.24116|54.0896|
pickup_dhofar|Salalah|صلالة|Yasmin|ياسمين|17.19975|54.10158|
pickup_dhofar|Salalah|صلالة|Rad|رعد|17.18571|54.0805|Raad
pickup_dhofar|Salalah|صلالة|Shilal|شيلال|17.2038|54.12335|
pickup_dhofar|Salalah|صلالة|Aghar|أغار|17.20777|54.13896|
pickup_dhofar|Salalah|صلالة|Duhayq|دهيق|17.20046|54.13902|Dahayq
pickup_dhofar|Salalah|صلالة|Dhisfad|ذيسفاد|17.19792|54.12717|
pickup_dhofar|Salalah|صلالة|Hujayr Jar|حجير جار|17.21503|54.13724|
pickup_dhofar|Salalah|صلالة|Haramibah|حارامبة|17.12281|54.02998|
pickup_dhofar|Salalah|صلالة|Khidyar|خضيار|17.1078|54.03539|
pickup_dhofar|Salalah|صلالة|Firan|فيران|17.11293|54.04165|
pickup_dhofar|Salalah|صلالة|Kanziz|كنزير|17.11551|54.02347|
pickup_dhofar|Salalah|صلالة|Hurat|حورات|17.10983|54.03296|
pickup_dhofar|Salalah|صلالة|Sidat|سيدات|17.10957|54.05595|
pickup_dhofar|Salalah|صلالة|Rahal Itin|رحل اتين|17.10679|54.06466|
pickup_dhofar|Salalah|صلالة|Kabkab|كبكب|17.09183|54.06508|
pickup_dhofar|Salalah|صلالة|Arkut|أركوت|17.18001|54.10016|
pickup_dhofar|Salalah|صلالة|Shirukh|شيروخ|17.09624|54.07989|
pickup_dhofar|Salalah|صلالة|Razat|رزات|17.12766|54.23136|
pickup_dhofar|Salalah|صلالة|Hayf|حيف|17.19607|54.15309|
pickup_dhofar|Salalah|صلالة|Yahi Risakh||17.48333|54.55|Yahi Rizakh
pickup_dhofar|Salalah|صلالة|Urzuq||17.01667|53.68333|
pickup_dhofar|Salalah|صلالة|Thissor||17.13083|54.10167|
pickup_dhofar|Salalah|صلالة|Teetaan||17.20349|53.99161|
pickup_dhofar|Salalah|صلالة|Sudh||17.05168|54.15917|
pickup_dhofar|Salalah|صلالة|Siserun||17.13222|54.005|Siseroon
pickup_dhofar|Salalah|صلالة|Sikun Shikfainot||17.13306|54.15889|Sikun Shikfaino
pickup_dhofar|Salalah|صلالة|Sehab||17.04472|53.97278|Sehaf
pickup_dhofar|Salalah|صلالة|Sahalnawt||17.13619|54.18361|
pickup_dhofar|Salalah|صلالة|Rudha||17.13194|54.02167|
pickup_dhofar|Salalah|صلالة|Rism||17.13611|54.09194|
pickup_dhofar|Salalah|صلالة|Rism||17.13333|54.11667|Rasm
pickup_dhofar|Salalah|صلالة|Rahn||17.13333|54.1|
pickup_dhofar|Salalah|صلالة|Nahur||17.13833|54.08556|Nahoor
pickup_dhofar|Salalah|صلالة|Nahiz||17.13333|54.01667|
pickup_dhofar|Salalah|صلالة|Madinat al Haqq||17.18333|54.25|
pickup_dhofar|Salalah|صلالة|Lub||17.06928|54.04713|Al Lawb
pickup_dhofar|Salalah|صلالة|Kusat||17.23528|54.04833|Kusaat
pickup_dhofar|Salalah|صلالة|Kitheort||17.11806|53.98111|
pickup_dhofar|Salalah|صلالة|Khidr Marghuth||17.09139|54.12361|Khudr Margot
pickup_dhofar|Salalah|صلالة|Khaftawt||16.98333|54.01667|
pickup_dhofar|Salalah|صلالة|Junawl||17.12041|54.00871|Junawt;Jnoot
pickup_dhofar|Salalah|صلالة|Jahaneen||17.23333|53.96667|
pickup_dhofar|Salalah|صلالة|Ithaff||17.05|53.98333|
pickup_dhofar|Salalah|صلالة|Huqayf||17.23333|54|Hugaif
pickup_dhofar|Salalah|صلالة|Habkayt||17.11361|54.02722|Habkeit
pickup_dhofar|Salalah|صلالة|Habdoomer||17.21667|54.03333|
pickup_dhofar|Salalah|صلالة|Glaet||17.14056|54.08278|
pickup_dhofar|Salalah|صلالة|Ghoff||17.11806|54.00972|
pickup_dhofar|Salalah|صلالة|Gharnut||17.1475|54.19528|Garnoot
pickup_dhofar|Salalah|صلالة|Gharnawt||17.14278|54.13306|Ghrnout;Ghrnowt
pickup_dhofar|Salalah|صلالة|Ghar Milah||17.15167|54.19944|
pickup_dhofar|Salalah|صلالة|Geamawt||17.11889|54.01556|
pickup_dhofar|Salalah|صلالة|Firam||17.2205|54.04787|
pickup_dhofar|Salalah|صلالة|Erikob||17.23333|54.03333|
pickup_dhofar|Salalah|صلالة|Eerdeent||17.13222|53.99472|
pickup_dhofar|Salalah|صلالة|Dubah||17.15333|54.02194|Dabah
pickup_dhofar|Salalah|صلالة|Dhayd Rasm||17.14167|54.04417|Dhaid Rasm
pickup_dhofar|Salalah|صلالة|Dahariz||17.01017|54.16083|Diriz
pickup_dhofar|Salalah|صلالة|Azeyrenawt||17.10389|54.02972|
pickup_dhofar|Salalah|صلالة|Awqad Bayt Marhun||17.0032|54.0408|
pickup_dhofar|Salalah|صلالة|Arzat||17.035|54.20944|
pickup_dhofar|Salalah|صلالة|Arkut||17.14167|54.1625|Erkot
pickup_dhofar|Salalah|صلالة|Araft||17|53.98333|
pickup_dhofar|Salalah|صلالة|Amnot|امنات|17.17361|54.08361|
pickup_dhofar|Salalah|صلالة|Al Ayn||17.08306|54.03167|
pickup_dhofar|Salalah|صلالة|Khorr||17.03904|53.97074|
pickup_dhofar|Salalah|صلالة|Arzat||17.05583|54.22722|
pickup_dhofar|Salalah|صلالة|Allish||17.12361|54.25639|
pickup_dhofar|Salalah|صلالة|Agyaan||17.16917|54.21667|
pickup_dhofar|Salalah|صلالة|Arzayrot||17.16556|54.26278|
pickup_dhofar|Salalah|صلالة|Qandeen||17.17083|54.24611|
pickup_dhofar|Salalah|صلالة|Enhorelah||17.17722|54.13306|
pickup_dhofar|Salalah|صلالة|Alfton||17.13833|54.07722|
pickup_dhofar|Salalah|صلالة|Inkeyzeti||17.14056|54.06694|
pickup_dhofar|Salalah|صلالة|Gilaal||17.14639|54.0575|
pickup_dhofar|Salalah|صلالة|Eshto||17.15222|54.02139|
pickup_dhofar|Salalah|صلالة|Arkam||17.15806|54.04306|
pickup_dhofar|Salalah|صلالة|Shib Nahiz||17.15944|54.08222|
pickup_dhofar|Salalah|صلالة|Kebka||17.18528|54.27181|
pickup_dhofar|Salalah|صلالة|Maart||17.19806|54.21194|
pickup_dhofar|Salalah|صلالة|Werrsaar||17.19926|54.14176|
pickup_dhofar|Salalah|صلالة|Dankor||17.18917|54.13389|
pickup_dhofar|Salalah|صلالة|Inshaf||17.18333|54.10972|
pickup_dhofar|Salalah|صلالة|Khedit||17.19944|54.08861|
pickup_dhofar|Salalah|صلالة|Autuch||17.18056|54.08778|
pickup_dhofar|Salalah|صلالة|Owtar||17.16778|54.08417|
pickup_dhofar|Salalah|صلالة|Ayn Jarziz||17.08346|54.08785|
pickup_dhofar|Salalah|صلالة|Halut||17.05777|54.11809|
pickup_dhofar|Salalah|صلالة|Qairoon Hairitti||17.25132|54.08604|
pickup_dhofar|Salalah|صلالة|Al Qurm as Saghir||16.97167|53.99149|
pickup_dhofar|Salalah|صلالة|Jarbeb||17.13694|54.19311|
pickup_dhofar|Salalah|صلالة|Dahaq||17.13859|54.17667|
pickup_dhofar|Salalah|صلالة|Arshiti||17.23453|54.1487|
pickup_dhofar|Salalah|صلالة|Asyun||17.2569|54.2146|
pickup_dhofar|Salalah|صلالة|Alinat||17.25748|54.20193|
pickup_dhofar|Salalah|صلالة|Dhaysha||17.27511|54.21982|
pickup_dhofar|Salalah|صلالة|Ajayaa||17.19886|54.22787|
pickup_dhofar|Salalah|صلالة|Dhisghan||17.2128|54.11396|
pickup_dhofar|Salalah|صلالة|Qidm||17.19352|54.24016|
pickup_dhofar|Salalah|صلالة|Keyseyt Jalel||17.06949|54.03846|
pickup_dhofar|Salalah|صلالة|Shehait||17.04142|54.00485|
pickup_dhofar|Salalah|صلالة|Imbrat||17.2757|54.25141|
pickup_dhofar|Salalah|صلالة|Tadbur||17.11807|53.95598|
pickup_dhofar|Salalah|صلالة|Aqabat Tadbur||17.0906|53.97183|
pickup_dhofar|Salalah|صلالة|Jarbib Tawq||17.03103|53.993|
pickup_dhofar|Salalah|صلالة|Shizun||17.01164|53.90692|
pickup_dhofar|Salalah|صلالة|Jabal Qaftawt||17.06341|53.89699|
pickup_dhofar|Salalah|صلالة|Thifa||17.05758|53.93724|
pickup_dhofar|Salalah|صلالة|Jiyutis||17.04464|53.83492|
pickup_dhofar|Salalah|صلالة|Islawb||17.06888|53.91791|
pickup_dhofar|Salalah|صلالة|Masqrat||17.1148|53.94655|
pickup_dhofar|Taqah|طاقة|Taqah|طاقة|17.04826|54.39063|Taqa;Taga;Takah;Thaka
pickup_dhofar|Taqah|طاقة|Madinat al Haqq|مدينة الحق|17.17763|54.38622|
pickup_dhofar|Taqah|طاقة|Jibjat|جبجات|17.24763|54.498|Jibjaat
pickup_dhofar|Taqah|طاقة|Faqiti|فقيتي|17.14698|54.42631|
pickup_dhofar|Taqah|طاقة|Aram|عرام|17.09617|54.39604|
pickup_dhofar|Taqah|طاقة|Muqayt|مقيت|17.22906|54.31923|
pickup_dhofar|Taqah|طاقة|Halqut|حلقوت|17.21515|54.51189|
pickup_dhofar|Taqah|طاقة|Dar Shahab|شاهاب|17.24607|54.49027|دارشهب
pickup_dhofar|Taqah|طاقة|Shihayt|شيحيت|17.1172|54.41806|Shahait
pickup_dhofar|Taqah|طاقة|Kinhat|كنحات|17.14295|54.34088|
pickup_dhofar|Taqah|طاقة|Harharut|حارحاروت|17.20128|54.41382|
pickup_dhofar|Taqah|طاقة|Dihan Khanat||17.14116|54.34184|Dahaan Khanaat
pickup_dhofar|Taqah|طاقة|Darbat|دربات|17.09363|54.43356|
pickup_dhofar|Taqah|طاقة|Adkham|أدخام|17.14821|54.35557|Adanham;Adaakham
pickup_dhofar|Taqah|طاقة|Adaayt|أضعيت|17.18879|54.53525|Adheet
pickup_dhofar|Taqah|طاقة|Hakab Bayt Arkab|حكاب بيت أركب|17.12344|54.43402|Haqabat Arokub
pickup_dhofar|Taqah|طاقة|Ajrizi|عجريزي|17.13968|54.38958|Ajreezi
pickup_dhofar|Taqah|طاقة|Arjafinut|أرجفينوت|17.12203|54.40061|Arajfiniti
pickup_dhofar|Taqah|طاقة|Akrut|عكروت|17.12819|54.30741|Akroont;A Krawt
pickup_dhofar|Taqah|طاقة|Sarfayt|صرفيت|17.11916|54.34623|Tharfait
pickup_dhofar|Taqah|طاقة|Aanwathaq|أعنوثق|17.15392|54.38125|Anoothook;Awnawthaq
pickup_dhofar|Taqah|طاقة|Khijin|خيجين|17.16147|54.3282|Khejeen
pickup_dhofar|Taqah|طاقة|Alam|علام|17.15545|54.30408|Allam
pickup_dhofar|Taqah|طاقة|Awkalth|أوكلث|17.13087|54.27739|Anthok;Awkluth;Unkulth
pickup_dhofar|Taqah|طاقة|Thalut|ثعلوت|17.24869|54.32554|Thaloot
pickup_dhofar|Taqah|طاقة|Bathar|بطحار|17.16544|54.4336|Baithakoob
pickup_dhofar|Taqah|طاقة|Antaghaq|أنطاغاق|17.20122|54.42402|Anthakak
pickup_dhofar|Taqah|طاقة|Arzum|أرزوم|17.18955|54.36376|Arzoom;Arzawm
pickup_dhofar|Taqah|طاقة|Antaar||17.17816|54.36574|Antha Arr
pickup_dhofar|Taqah|طاقة|Adhahqum|أذحقوم|17.22957|54.45636|
pickup_dhofar|Taqah|طاقة|Hayriti|حيريتي|17.22335|54.46775|
pickup_dhofar|Taqah|طاقة|Jawt Aynath|جوت أيناث|17.22529|54.47749|
pickup_dhofar|Taqah|طاقة|Afilhawt|أفيلحوت|17.2191|54.45484|
pickup_dhofar|Taqah|طاقة|Fawst ash Sharqiyah|فوست الشرقية|17.2144|54.45232|Fawst
pickup_dhofar|Taqah|طاقة|Shirukh|شيروخ|17.1933|54.47001|
pickup_dhofar|Taqah|طاقة|Sishirun|سيشيرون|17.19203|54.47869|
pickup_dhofar|Taqah|طاقة|Arjafawt|أرجفوت|17.1883|54.46545|Irjufawt
pickup_dhofar|Taqah|طاقة|Adiqaf|أديقاف|17.19702|54.46468|
pickup_dhofar|Taqah|طاقة|Ijhati|إجحتي|17.16732|54.4976|
pickup_dhofar|Taqah|طاقة|Hamtawq|حمطوق|17.17418|54.45194|
pickup_dhofar|Taqah|طاقة|Anqata|أنقطع|17.18254|54.45223|
pickup_dhofar|Taqah|طاقة|Jilawb|جيلوب|17.17618|54.46171|
pickup_dhofar|Taqah|طاقة|Thiyin|ثيين|17.19579|54.44721|Theen
pickup_dhofar|Taqah|طاقة|Tiyakh|طياخ|17.20393|54.43132|Tyakh
pickup_dhofar|Taqah|طاقة|Ashamsir|أشمصير|17.20688|54.40917|
pickup_dhofar|Taqah|طاقة|Hawz|حوز|17.21026|54.41464|
pickup_dhofar|Taqah|طاقة|Ad Ali|أد علي|17.20897|54.40104|
pickup_dhofar|Taqah|طاقة|Ahzin||17.24414|54.29898|
pickup_dhofar|Taqah|طاقة|Akhrim|أخريم|17.24679|54.33112|
pickup_dhofar|Taqah|طاقة|Mankarib|منكريب|17.25691|54.34448|
pickup_dhofar|Taqah|طاقة|Aqdaz|أقضاظ|17.20116|54.39073|
pickup_dhofar|Taqah|طاقة|Ajninti|أجنينتي|17.20165|54.3695|
pickup_dhofar|Taqah|طاقة|Aakarnut|أعكرنوت|17.20293|54.37953|
pickup_dhofar|Taqah|طاقة|Sadah|سدح|17.20156|54.33614|سداح
pickup_dhofar|Taqah|طاقة|Ad Damar|الدمر|17.14847|54.35412|Ad Damr
pickup_dhofar|Taqah|طاقة|Kalin|كلين|17.08969|54.31771|Kileen
pickup_dhofar|Taqah|طاقة|Ayrit|عيريت|17.11579|54.33359|
pickup_dhofar|Taqah|طاقة|Ayn Adam|عين عدم|17.12858|54.32056|Ayn Adim
pickup_dhofar|Taqah|طاقة|Aqirut|أقيروت|17.13546|54.28438|
pickup_dhofar|Taqah|طاقة|Kir|كير|17.11648|54.29383|
pickup_dhofar|Taqah|طاقة|Akhras|أخراس|17.13963|54.34999|
pickup_dhofar|Taqah|طاقة|Afrutam|أفروتم|17.13471|54.3749|
pickup_dhofar|Taqah|طاقة|Arud|أرعود|17.13414|54.37967|
pickup_dhofar|Taqah|طاقة|Azkhar|أزخر|17.13312|54.3817|
pickup_dhofar|Taqah|طاقة|Jarthanut|جرثنوت|17.14805|54.38372|Grthnut
pickup_dhofar|Taqah|طاقة|Shadrir|شضرير|17.14494|54.3875|
pickup_dhofar|Taqah|طاقة|Khabrart|خبرارت|17.22391|54.3078|
pickup_dhofar|Taqah|طاقة|Ankhish|أنخيش|17.20942|54.28354|
pickup_dhofar|Taqah|طاقة|Miwah|ميوة|17.16081|54.44884|
pickup_dhofar|Taqah|طاقة|Akharat|أخارات|17.17246|54.40122|
pickup_dhofar|Taqah|طاقة|Aatayrit|أعطيريت|17.17186|54.41333|
pickup_dhofar|Taqah|طاقة|Ardinti|أردينتي|17.20863|54.59355|
pickup_dhofar|Taqah|طاقة|Jifjif|جفجيف|17.22376|54.56654|
pickup_dhofar|Taqah|طاقة|Kidid|كيديد|17.19549|54.53971|
pickup_dhofar|Taqah|طاقة|Ahyuf|أحيوف|17.13008|54.42535|
pickup_dhofar|Taqah|طاقة|Asarfaat|أصارفأت|17.19874|54.37695|
pickup_dhofar|Taqah|طاقة|Adwi|أضوي|17.17081|54.50041|
pickup_dhofar|Taqah|طاقة|Aaraynut Ayur|أعرينوت أيور|17.16432|54.48807|
pickup_dhofar|Taqah|طاقة|Anjrut|أنجروت|17.18437|54.4621|
pickup_dhofar|Taqah|طاقة|Dit|ضيت|17.18347|54.38991|
pickup_dhofar|Taqah|طاقة|Antaghaq|أنطاغاق|17.17964|54.36476|
pickup_dhofar|Taqah|طاقة|Iriquf|إريقوف|17.18817|54.47829|
pickup_dhofar|Taqah|طاقة|Infirdaq|إنفردق|17.18508|54.46969|
pickup_dhofar|Taqah|طاقة|Al Yat|اليات|17.23748|54.36993|
pickup_dhofar|Taqah|طاقة|Hakab Bayt Hassun|حاكاب بيت حصون|17.11255|54.42196|
pickup_dhofar|Taqah|طاقة|Hayf Aqusi|حيف أقوصي|17.18427|54.4586|
pickup_dhofar|Taqah|طاقة|Silal|صيلال|17.13946|54.45038|
pickup_dhofar|Taqah|طاقة|Sabtar|سبتر|17.11032|54.30368|
pickup_dhofar|Taqah|طاقة|Matabtawi|مطبطوي|17.1693|54.3197|
pickup_dhofar|Taqah|طاقة|Midun|ميدون|17.21984|54.35912|
pickup_dhofar|Taqah|طاقة|Qudayt Harat|قضيت حارات|17.13301|54.28088|
pickup_dhofar|Taqah|طاقة|Nashib|ناشب|17.12882|54.2879|
pickup_dhofar|Taqah|طاقة|Najar Akhraym|نجر أخريم|17.24577|54.301|
pickup_dhofar|Taqah|طاقة|Ashkhadh|أشخاذ|17.22133|54.42209|
pickup_dhofar|Taqah|طاقة|Arshaqam|أرشقم|17.221|54.43532|
pickup_dhofar|Taqah|طاقة|Qafqayfut al Gharbiyah|قفقيفوت الغربية|17.22915|54.44907|
pickup_dhofar|Taqah|طاقة|Qafqayfut ash Sharqiyah|قفقيفوت الشرقية|17.23223|54.45505|
pickup_dhofar|Taqah|طاقة|Hayut|هيوت|17.23221|54.46062|
pickup_dhofar|Taqah|طاقة|Adjiyan|أدجيان|17.23268|54.48262|
pickup_dhofar|Taqah|طاقة|Ajaarnut|أجعارنوت|17.23158|54.48131|
pickup_dhofar|Taqah|طاقة|Dhisghayl|ذيسغيل|17.2298|54.48964|
pickup_dhofar|Taqah|طاقة|Afur|أفعور|17.22221|54.49714|
pickup_dhofar|Taqah|طاقة|Sharut|شروت|17.22234|54.49989|
pickup_dhofar|Taqah|طاقة|Adhijnun|أذيجنون|17.19475|54.46417|
pickup_dhofar|Taqah|طاقة|Asirnut|أصيرنوت|17.19951|54.44383|
pickup_dhofar|Taqah|طاقة|Ashtalal|أشطلال|17.20456|54.40326|
pickup_dhofar|Taqah|طاقة|Arjaft|أرجفت|17.21091|54.39216|
pickup_dhofar|Taqah|طاقة|Adhalnut|أذلنوت|17.20533|54.39015|
pickup_dhofar|Taqah|طاقة|Ghurt|غورت|17.21106|54.35932|
pickup_dhofar|Taqah|طاقة|Maqardat|مقرضت|17.13581|54.30229|
pickup_dhofar|Taqah|طاقة|Arghashbit|أرغشبيت|17.13688|54.31179|
pickup_dhofar|Taqah|طاقة|Astat|أصتات|17.13149|54.42057|
pickup_dhofar|Taqah|طاقة|Arfaq|أرفاق|17.13178|54.42284|
pickup_dhofar|Taqah|طاقة|Sarfayt ash Shihayt|صرفيت الشيحيت|17.13034|54.43176|
pickup_dhofar|Taqah|طاقة|Fawst al Gharbiyah|فوست الغربية|17.21022|54.44708|
pickup_dhofar|Taqah|طاقة|Kabsawna|كبصونا|17.13621|54.45526|
pickup_dhofar|Taqah|طاقة|Tala|طلا|17.10408|54.41171|
pickup_dhofar|Taqah|طاقة|Ashhayt Aydah|أشهيت أيضح|17.11072|54.40816|
pickup_dhofar|Taqah|طاقة|Hakab Bin Qatat|حاكاب بن قعطاط|17.10987|54.41472|
pickup_dhofar|Taqah|طاقة|Adkidak|أدكيداك|17.07836|54.398|
pickup_dhofar|Taqah|طاقة|Aghtid|أغتيض|17.11556|54.33712|
pickup_dhofar|Taqah|طاقة|Ghashnut|غشنوت|17.0859|54.3413|
pickup_dhofar|Taqah|طاقة|Mujul|مجول|17.08469|54.36132|
pickup_dhofar|Taqah|طاقة|Athhaykanut|أثحيكنوت|17.07848|54.28961|
pickup_dhofar|Taqah|طاقة|Adhizti|أذيزتي|17.0953|54.26229|
pickup_dhofar|Taqah|طاقة|Khish|خيش|17.10457|54.25992|
pickup_dhofar|Taqah|طاقة|Anqisat|أنقيصات|17.07544|54.38705|
pickup_dhofar|Taqah|طاقة|Ughayritan|أغيرطان|17.07582|54.40843|
pickup_dhofar|Taqah|طاقة|Dahaq Aditi|دهق أضيتي|17.03507|54.4221|
pickup_dhofar|Taqah|طاقة|Qarbat|قربات|17.21688|54.40724|
pickup_dhofar|Taqah|طاقة|Asirnawt|اسيرنوت|17.16143|54.33987|
pickup_dhofar|Taqah|طاقة|Arhath|أرهاث|17.23129|54.31554|
pickup_dhofar|Taqah|طاقة|Kidid|كيديد|17.22306|54.30378|
pickup_dhofar|Taqah|طاقة|Haqaf|حقف|17.21777|54.30933|
pickup_dhofar|Taqah|طاقة|Za|زاع|17.21951|54.31453|
pickup_dhofar|Taqah|طاقة|Hayjalt|هيجلت|17.23672|54.34392|
pickup_dhofar|Taqah|طاقة|Masayibul|مسايبول|17.2066|54.37285|
pickup_dhofar|Taqah|طاقة|Ahjafit|أحجفيت|17.23666|54.38142|
pickup_dhofar|Taqah|طاقة|Kharis Ala Anhur|خارس أعلى أنحور|17.23977|54.42094|
pickup_dhofar|Taqah|طاقة|Akhfuni|أخفوني|17.24269|54.43947|
pickup_dhofar|Taqah|طاقة|Aqhuf|أقهوف|17.23814|54.4475|
pickup_dhofar|Taqah|طاقة|Adtaf|أضطاف|17.22699|54.50048|
pickup_dhofar|Taqah|طاقة|Khif Akilita|خيف أكيليتاء|17.19333|54.47853|
pickup_dhofar|Taqah|طاقة|Adhatnat|أذعطنت|17.1966|54.45268|
pickup_dhofar|Taqah|طاقة|Jund Arkhum|جند أرخوم|17.18632|54.45529|
pickup_dhofar|Taqah|طاقة|Aqanshaut|أقنشعوت|17.17695|54.46182|
pickup_dhofar|Taqah|طاقة|Afuqa|أفوقا|17.17319|54.48015|
pickup_dhofar|Taqah|طاقة|Ayanjuh|اينجوح|17.1733|54.4735|
pickup_dhofar|Taqah|طاقة|Akhyasham|أخيشام|17.16935|54.46895|
pickup_dhofar|Taqah|طاقة|Shuhayt Aalinti|شهيت أعلينتي|17.16419|54.45544|
pickup_dhofar|Taqah|طاقة|Sira|صراع|17.17196|54.41504|
pickup_dhofar|Taqah|طاقة|Ashidut|أشيدوت|17.11264|54.43824|
pickup_dhofar|Taqah|طاقة|Aruk|أروك|17.11831|54.41523|
pickup_dhofar|Taqah|طاقة|Adhad Dafduf|أذعد دفدوف|17.28919|54.5107|
pickup_dhofar|Taqah|طاقة|Ash Shikha|الشيخا|17.27653|54.49735|الشخأ;Ash Shakha
pickup_dhofar|Taqah|طاقة|Anzilawt|انزيلوت|17.26591|54.46984|
pickup_dhofar|Taqah|طاقة|Ukayla|اكيلا|17.25589|54.4682|
pickup_dhofar|Taqah|طاقة|Afaywar|أفعيور|17.25619|54.47409|
pickup_dhofar|Taqah|طاقة|Akhshanat|أخشنات|17.25397|54.4518|
pickup_dhofar|Taqah|طاقة|Arun|عرون|17.25823|54.38791|
pickup_dhofar|Taqah|طاقة|Dashin|دشين|17.25372|54.36776|
pickup_dhofar|Taqah|طاقة|Adhajna|أذاجنا|17.24629|54.36473|
pickup_dhofar|Taqah|طاقة|Zabaq|ظبق|17.25753|54.34996|
pickup_dhofar|Taqah|طاقة|Fida Uaydidi|فضا أعيضيدي|17.28296|54.43802|
pickup_dhofar|Taqah|طاقة|Ajur Akur|أجور أكور|17.24302|54.51577|
pickup_dhofar|Taqah|طاقة|Ajunat|أجونات|17.23591|54.51151|
pickup_dhofar|Taqah|طاقة|Khatamat|خطمات|17.23238|54.51973|
pickup_dhofar|Taqah|طاقة|Ashanqur|أشنقور|17.23425|54.52544|
pickup_dhofar|Taqah|طاقة|Arjaft Ayad|أرجفت أعياد|17.22834|54.52702|
pickup_dhofar|Taqah|طاقة|Jinawf|جينوف|17.22503|54.53526|
pickup_dhofar|Taqah|طاقة|Anzikab|أنظيكاب|17.22677|54.54151|
pickup_dhofar|Taqah|طاقة|Khikak|خيكاك|17.22181|54.54546|
pickup_dhofar|Taqah|طاقة|Adharam|أذعرم|17.22294|54.55046|
pickup_dhofar|Taqah|طاقة|Mashqirut|مشقيروت|17.22119|54.58178|
pickup_dhofar|Taqah|طاقة|Thaqin|ثقن|17.21831|54.57754|
pickup_dhofar|Taqah|طاقة|Ajiyan|أعجيان|17.18662|54.54672|
pickup_dhofar|Taqah|طاقة|Shahab Bal Tayf|شهب بعل طيف|17.19067|54.54348|
pickup_dhofar|Taqah|طاقة|Arhanut|أرهنوت|17.1868|54.55046|
pickup_dhofar|Taqah|طاقة|Sihal|صهال|17.13649|54.34415|
pickup_dhofar|Taqah|طاقة|Jarthanut|جرثنوت|17.21729|54.44643|
pickup_dhofar|Taqah|طاقة|Sarkhar||17.18361|54.39083|Sarkaan;Sarkhaar
pickup_dhofar|Taqah|طاقة|Sailal||17.13333|54.45|Arkabait
pickup_dhofar|Taqah|طاقة|Qadhait||17.11111|54.45528|Qadheit
pickup_dhofar|Taqah|طاقة|Khasur||17.095|54.385|
pickup_dhofar|Taqah|طاقة|Kartlayt||17.12889|54.45694|
pickup_dhofar|Taqah|طاقة|Indaf||17.08333|54.37694|
pickup_dhofar|Taqah|طاقة|Erqut Daham||17.09139|54.38333|Erqoot Daham
pickup_dhofar|Taqah|طاقة|Dihan||17.15306|54.38083|Dahaan;Erqoot
pickup_dhofar|Taqah|طاقة|Bayt Fiqayt||17.1461|54.42677|Bayt Fiqait;Fqayt;Faiqaitha
pickup_dhofar|Taqah|طاقة|Ash Shawr||17.15|54.31667|Shair
pickup_dhofar|Taqah|طاقة|Dhaliaatat||17.22718|54.60461|
pickup_dhofar|Taqah|طاقة|Nigrit||17.10778|54.26361|
pickup_dhofar|Taqah|طاقة|Saitaw||17.10917|54.42611|
pickup_dhofar|Taqah|طاقة|Irowk||17.11139|54.40722|
pickup_dhofar|Taqah|طاقة|Ahyawf||17.12401|54.43394|
pickup_dhofar|Taqah|طاقة|Raythathey||17.13944|54.39972|
pickup_dhofar|Taqah|طاقة|Adhjoord||17.13667|54.38333|
pickup_dhofar|Taqah|طاقة|Unkulth||17.13194|54.27778|
pickup_dhofar|Taqah|طاقة|Jabal Khasbar||17.10722|54.32167|Jebel Khasbar
pickup_dhofar|Taqah|طاقة|Erqoot Daham||17.15528|54.38167|
pickup_dhofar|Taqah|طاقة|Khadrakoor||17.17861|54.44694|
pickup_dhofar|Taqah|طاقة|Arryop||17.17917|54.41583|
pickup_dhofar|Taqah|طاقة|Dazzah||17.19696|54.31763|
pickup_dhofar|Taqah|طاقة|Arnut||17.16486|54.48736|
pickup_dhofar|Taqah|طاقة|Dahiq||17.1709|54.49212|
pickup_dhofar|Taqah|طاقة|Asarfuat||17.20082|54.36953|
pickup_dhofar|Taqah|طاقة|Afisl||17.12311|54.30362|
pickup_dhofar|Mirbat|مرباط|Mirbat|مرباط|16.99638|54.69063|Merbat
pickup_dhofar|Mirbat|مرباط|Qarzit|قرظيت|17.12228|54.4807|Qarthit;Qarthet;Qrdit
pickup_dhofar|Mirbat|مرباط|Kizit Akhyayf|كزيت أخييف|17.10879|54.49089|Kizetakhayf
pickup_dhofar|Mirbat|مرباط|Ghadiyah|غدية|17.07625|54.46351|Ghaday;Ghudayy;Ghadayah
pickup_dhofar|Mirbat|مرباط|Aydawr|أيدور|17.10237|54.59207|
pickup_dhofar|Mirbat|مرباط|Azraytat|أظريطاط|17.08679|54.57952|
pickup_dhofar|Mirbat|مرباط|Kiral|كيرل|17.0931|54.50942|Kerral
pickup_dhofar|Mirbat|مرباط|Ithi||17.16556|54.54306|
pickup_dhofar|Mirbat|مرباط|Fayraq|فيراق|17.12487|54.54013|
pickup_dhofar|Mirbat|مرباط|Iyasmur|إيسمور|17.13088|54.54075|Smoor
pickup_dhofar|Mirbat|مرباط|Ansham|أنشام|17.12631|54.51067|
pickup_dhofar|Mirbat|مرباط|Aqarhanawt|أقرحنوت|17.11489|54.62627|
pickup_dhofar|Mirbat|مرباط|Arqat|أرقات|17.07587|54.6192|Irqat
pickup_dhofar|Mirbat|مرباط|Qadqud|قدقود|17.06944|54.63143|Qitqawt
pickup_dhofar|Mirbat|مرباط|Firakht|فيراخت|17.08894|54.60427|Firokht
pickup_dhofar|Mirbat|مرباط|Aatayr|أعتير|17.11707|54.56151|
pickup_dhofar|Mirbat|مرباط|Hin|حين|17.0588|54.56245|
pickup_dhofar|Mirbat|مرباط|Sirakh|صيراخ|17.09002|54.62359|Seerakh
pickup_dhofar|Mirbat|مرباط|Jarthanut|جرثنوت|17.16104|54.49681|Jarthinawt
pickup_dhofar|Mirbat|مرباط|Hafif|حفف|17.15451|54.49629|
pickup_dhofar|Mirbat|مرباط|Hakab|حاكاب|17.15048|54.49595|
pickup_dhofar|Mirbat|مرباط|Aqta|أقطع|17.10322|54.47509|Anqayta
pickup_dhofar|Mirbat|مرباط|Shaghar|شاغار|17.09231|54.47136|
pickup_dhofar|Mirbat|مرباط|Hayf|حيف|17.0847|54.49548|
pickup_dhofar|Mirbat|مرباط|Irdit|إرديت|17.10255|54.65261|
pickup_dhofar|Mirbat|مرباط|Arqaf Aqratanim|أرقاف أقرتانم|17.15508|54.54073|
pickup_dhofar|Mirbat|مرباط|Arkibit|أركبيت|17.17415|54.59309|
pickup_dhofar|Mirbat|مرباط|Arkin|أركين|17.13211|54.67515|
pickup_dhofar|Mirbat|مرباط|Ashqal|اشقال|17.05152|54.56606|
pickup_dhofar|Mirbat|مرباط|Ashur|أشور|17.07214|54.58095|
pickup_dhofar|Mirbat|مرباط|Ghadayt Adhhur|غديت أذحور|17.11532|54.54337|
pickup_dhofar|Mirbat|مرباط|Ankhalat|أنخلات|17.11366|54.50863|
pickup_dhofar|Mirbat|مرباط|Aqfaq|أقفق|17.14138|54.53407|
pickup_dhofar|Mirbat|مرباط|Adhbuti|عذبوتي|17.13908|54.7344|
pickup_dhofar|Mirbat|مرباط|Tadhnam|تذنام|17.0725|54.55042|
pickup_dhofar|Mirbat|مرباط|Thurath|ثراث|17.17125|54.62236|
pickup_dhofar|Mirbat|مرباط|Jiram|جرم|17.1759|54.56182|
pickup_dhofar|Mirbat|مرباط|Jazirnawt|جزيرنوت|17.04935|54.52089|
pickup_dhofar|Mirbat|مرباط|Har Armahur|حار أرمحور|17.0777|54.57876|
pickup_dhofar|Mirbat|مرباط|Har Filq|حار فلق|17.07728|54.52175|
pickup_dhofar|Mirbat|مرباط|Halaf|حلف|17.15178|54.51098|
pickup_dhofar|Mirbat|مرباط|Hinu|حينو|16.96468|54.74435|
pickup_dhofar|Mirbat|مرباط|Hayniti|حينيتي|17.07152|54.53979|
pickup_dhofar|Mirbat|مرباط|Khazim|خزم|17.13366|54.6903|
pickup_dhofar|Mirbat|مرباط|Diriyah|درعية|17.12754|54.56676|
pickup_dhofar|Mirbat|مرباط|Dahaq|دهاق|17.15607|54.50999|
pickup_dhofar|Mirbat|مرباط|Dahaq Awtayn|دهق أوطين|17.05792|54.59694|
pickup_dhofar|Mirbat|مرباط|Sirin|سيرين|17.15035|54.52336|
pickup_dhofar|Mirbat|مرباط|Arqafin|أرقفين|17.06696|54.54742|
pickup_dhofar|Mirbat|مرباط|Al Laww|اللو|17.16424|54.52887|
pickup_dhofar|Mirbat|مرباط|Athyawt|أثيوت|17.08013|54.61936|
pickup_dhofar|Mirbat|مرباط|Adhfijar|أذفيجار|17.16745|54.51238|
pickup_dhofar|Mirbat|مرباط|Mikbar|مكبار|17.16085|54.54662|
pickup_dhofar|Mirbat|مرباط|Manhur|منهور|17.18539|54.61856|
pickup_dhofar|Mirbat|مرباط|Shanjahi|شنجحي|17.06934|54.62059|
pickup_dhofar|Mirbat|مرباط|Amnut|عامنوت|17.10962|54.62339|
pickup_dhofar|Mirbat|مرباط|Ajbun|عجبون|17.20258|54.64031|
pickup_dhofar|Mirbat|مرباط|Arin|عرين|17.0922|54.5782|
pickup_dhofar|Mirbat|مرباط|Ghar|غار|17.14122|54.54845|
pickup_dhofar|Mirbat|مرباط|Fanq|فنق|17.10576|54.54543|
pickup_dhofar|Mirbat|مرباط|Qabshayt|قبشيت|17.13102|54.6656|
pickup_dhofar|Mirbat|مرباط|Qashrawb|قشروب|17.04533|54.53972|
pickup_dhofar|Mirbat|مرباط|Qunf|قنف|17.11806|54.61615|
pickup_dhofar|Mirbat|مرباط|Qay|قيء|17.19589|54.60356|
pickup_dhofar|Mirbat|مرباط|Kidram|كيدرم|17.07477|54.61161|
pickup_dhofar|Mirbat|مرباط|Kidmat|كدمت|17.12043|54.50244|
pickup_dhofar|Mirbat|مرباط|Kidunam|كيدونم|17.08455|54.51053|
pickup_dhofar|Mirbat|مرباط|Kidid|كيديد|17.16568|54.56618|
pickup_dhofar|Mirbat|مرباط|Al Khaysah|الخيصة|16.95617|54.73645|
pickup_dhofar|Mirbat|مرباط|Ardit|أرديت|17.16209|54.49899|
pickup_dhofar|Mirbat|مرباط|Ajlaanut|أجلعانوت|17.1054|54.47194|
pickup_dhofar|Mirbat|مرباط|Sahl Ghadiyah|سهل غدية|17.06058|54.44826|
pickup_dhofar|Mirbat|مرباط|Sinur|سينور|17.03517|54.45862|
pickup_dhofar|Mirbat|مرباط|Jinmin|جينمين|17.06057|54.47568|
pickup_dhofar|Mirbat|مرباط|Jinfan|جينفان|17.04035|54.48424|
pickup_dhofar|Mirbat|مرباط|Shidhayt|شيذيت|17.14278|54.76141|
pickup_dhofar|Mirbat|مرباط|Ribdut|ريبدوت|17.04787|54.68054|
pickup_dhofar|Mirbat|مرباط|Dharthal|ذرثال|17.06465|54.61865|
pickup_dhofar|Mirbat|مرباط|Utayqibuq|أطيقبوق|17.07565|54.63041|
pickup_dhofar|Mirbat|مرباط|Arfarjil|أرفرجيل|17.05559|54.60166|
pickup_dhofar|Mirbat|مرباط|Sharaj|شرج|17.05952|54.58639|
pickup_dhofar|Mirbat|مرباط|Akhfaj Ahbadin|أخفج أحبدين|17.06425|54.5778|
pickup_dhofar|Mirbat|مرباط|Jarthanut|جرثنوت|17.0708|54.58015|
pickup_dhofar|Mirbat|مرباط|Manhayrat|منهيرت|17.07986|54.56573|
pickup_dhofar|Mirbat|مرباط|Ayshmasrub|أيشمصروب|17.07143|54.56117|
pickup_dhofar|Mirbat|مرباط|Mahfayr|محفير|17.06379|54.55241|
pickup_dhofar|Mirbat|مرباط|Asairi|أصاعري|17.07772|54.54566|
pickup_dhofar|Mirbat|مرباط|Arhanut|أرهنوت|17.0731|54.54247|
pickup_dhofar|Mirbat|مرباط|Shirukh Ashur|شيروخ أشور|17.0729|54.53157|
pickup_dhofar|Mirbat|مرباط|Ghudayt Ashur|غديت أشور|17.0679|54.52724|
pickup_dhofar|Mirbat|مرباط|Ajzayrniti|أجزيرنيتي|17.05084|54.51592|
pickup_dhofar|Mirbat|مرباط|Jawjab|جوجب|17.15238|54.54671|
pickup_dhofar|Mirbat|مرباط|Shuhu|شوهو|17.14989|54.5368|
pickup_dhofar|Mirbat|مرباط|Arkahal|أركاحال|17.08947|54.56843|
pickup_dhofar|Mirbat|مرباط|Ishayrut|إسحيروت|17.10732|54.57678|
pickup_dhofar|Mirbat|مرباط|Arqaf Aghal|أرقاف أغل|17.09338|54.58678|
pickup_dhofar|Mirbat|مرباط|Adilaf|أديلاف|17.12948|54.56841|
pickup_dhofar|Mirbat|مرباط|Khayf Arhadayd|خيف أرهديد|17.16922|54.62189|
pickup_dhofar|Mirbat|مرباط|Falah|فلح|17.14381|54.62331|
pickup_dhofar|Mirbat|مرباط|Ashhayb|أشهيب|17.12502|54.64901|
pickup_dhofar|Mirbat|مرباط|Dhurayrat|ذريرات|17.12085|54.65446|
pickup_dhofar|Mirbat|مرباط|Zunuti|ظونوتي|17.21868|54.57706|
pickup_dhofar|Mirbat|مرباط|Arinut|أعرينوت|17.19224|54.5697|
pickup_dhofar|Mirbat|مرباط|Qadid Kub|قضيض كوب|17.18661|54.55057|
pickup_dhofar|Mirbat|مرباط|Dar Jut Ashamasrub|دار جوت أشمصروب|17.07649|54.56491|
pickup_dhofar|Mirbat|مرباط|Qidi|قيدي|17.14559|54.60581|
pickup_dhofar|Mirbat|مرباط|Arqaf Aminut|أرقاف عامنوت|17.11501|54.62638|
pickup_dhofar|Mirbat|مرباط|Arjiran|ارجيران|17.11452|54.63188|
pickup_dhofar|Mirbat|مرباط|Afida Akhzam|افيضا اخزم|17.10209|54.65352|
pickup_dhofar|Mirbat|مرباط|Aqrit|عقريت|17.09706|54.63432|
pickup_dhofar|Mirbat|مرباط|Tahbub|تهبوب|17.08935|54.63531|
pickup_dhofar|Mirbat|مرباط|Jurayb|جريب|17.09312|54.64208|
pickup_dhofar|Mirbat|مرباط|Mirurit|ميرورت|17.07297|54.60572|
pickup_dhofar|Mirbat|مرباط|Andaqat|اندقات|17.07632|54.6197|
pickup_dhofar|Mirbat|مرباط|Aninyut|اننيوت|17.07613|54.61823|
pickup_dhofar|Mirbat|مرباط|Dar Khif Asarad|دار خيف أصراد|17.07636|54.61325|
pickup_dhofar|Mirbat|مرباط|Masham|معشم|17.02123|54.67637|
pickup_dhofar|Mirbat|مرباط|Shisrun|شيصرون|17.09517|54.64392|
pickup_dhofar|Mirbat|مرباط|Mashqam|مشقم|17.09808|54.64695|
pickup_dhofar|Mirbat|مرباط|Zafuti|ظافوتي|17.11647|54.70023|
pickup_dhofar|Mirbat|مرباط|Sattar|ستطار|17.1129|54.68366|
pickup_dhofar|Mirbat|مرباط|Hakab|حاكاب|17.10809|54.68379|
pickup_dhofar|Mirbat|مرباط|Shuhayb|شهيب|17.13834|54.64044|
pickup_dhofar|Mirbat|مرباط|Ayrad Ushaykhir|عيراد اشيخر|17.13295|54.65573|
pickup_dhofar|Mirbat|مرباط|Ajut|اجوت|17.18852|54.68119|
pickup_dhofar|Mirbat|مرباط|Adhnahaf|اذناهاف|17.08098|54.60605|
pickup_dhofar|Mirbat|مرباط|Nazab||17.13333|54.51667|
pickup_dhofar|Mirbat|مرباط|Khawr Rawri||17.03333|54.45|Khor Rori
pickup_dhofar|Mirbat|مرباط|Karshayt||17.06042|54.44606|Kartheit
pickup_dhofar|Mirbat|مرباط|Naid||17.08611|54.50861|
pickup_dhofar|Mirbat|مرباط|Khlayhawr||17.14484|54.5394|
pickup_dhofar|Mirbat|مرباط|Aytin||17.05752|54.59784|
pickup_dhofar|Mirbat|مرباط|Erigfien||17.06806|54.54083|
pickup_dhofar|Mirbat|مرباط|Sumhuran||17.04083|54.43139|
pickup_dhofar|Mirbat|مرباط|Kadur||17.09211|54.48514|
pickup_dhofar|Rakhyut|رخيوت|Rakhyut|رخيوت|16.74768|53.42189|قمر;سعدوني;Rakhuit;Rakyut
pickup_dhofar|Rakhyut|رخيوت|Al Hawtah|الحوطة|16.76173|53.48873|صفكوت;Safut;Safqot
pickup_dhofar|Rakhyut|رخيوت|Madhhub|مذهوب|16.78408|53.27292|Madhhawb;Mathhoob
pickup_dhofar|Rakhyut|رخيوت|Ambaruf|أمبروف|16.755|53.33807|Umbarawf
pickup_dhofar|Rakhyut|رخيوت|Jidawr|جيدور|16.77564|53.42645|
pickup_dhofar|Rakhyut|رخيوت|Ufuq|أفق|16.78534|53.42735|
pickup_dhofar|Rakhyut|رخيوت|Arqawf|أرغوف|16.78839|53.47048|أرقوف;Arghawf
pickup_dhofar|Rakhyut|رخيوت|Qayranti Barq|غرنيتي برق|16.81033|53.3779|قيرنتي برق;Gharanaytay Burq
pickup_dhofar|Rakhyut|رخيوت|Sakum|سكوم|16.80155|53.3445|
pickup_dhofar|Rakhyut|رخيوت|Aydam|عيدوم|16.98893|53.35934|عيدم
pickup_dhofar|Rakhyut|رخيوت|Sayfayr|سيفير|16.84158|53.43149|Seefeer
pickup_dhofar|Rakhyut|رخيوت|Assitat|اصتات|16.81158|53.28845|
pickup_dhofar|Rakhyut|رخيوت|Maqdawrawt|مقدوروت|16.7923|53.55684|
pickup_dhofar|Rakhyut|رخيوت|Arfat|عرفيت|16.81148|53.51825|عرفت;Arift
pickup_dhofar|Rakhyut|رخيوت|Sayh Mal Rakhyut|سيح مال رخوت|16.78862|53.37213|
pickup_dhofar|Rakhyut|رخيوت|Sharshatti|شرشتي|16.79206|53.31274|
pickup_dhofar|Rakhyut|رخيوت|Arak|أراك|16.78843|53.33202|
pickup_dhofar|Rakhyut|رخيوت|Hasal|حصل|16.77792|53.33389|
pickup_dhofar|Rakhyut|رخيوت|Aqtidinawt|أقتدينوت|16.77835|53.35303|
pickup_dhofar|Rakhyut|رخيوت|Ayqur|أيقور|16.78036|53.42558|
pickup_dhofar|Rakhyut|رخيوت|Shidad|شيداد|16.78774|53.43519|
pickup_dhofar|Rakhyut|رخيوت|Aryad|أرياض|16.78098|53.47583|
pickup_dhofar|Rakhyut|رخيوت|Rawb|روب|16.77242|53.47172|
pickup_dhofar|Rakhyut|رخيوت|Aqitan|أقيطان|16.76934|53.42284|
pickup_dhofar|Rakhyut|رخيوت|Intakh|إنتاخ|16.76861|53.33663|
pickup_dhofar|Rakhyut|رخيوت|Arjut Ashkharayt|أرجوت أشخريت|16.77815|53.22338|
pickup_dhofar|Rakhyut|رخيوت|Thantiti|ثنتيتي|16.82662|53.43674|عراقي
pickup_dhofar|Rakhyut|رخيوت|Ashqul|أشقول|16.82225|53.4354|
pickup_dhofar|Rakhyut|رخيوت|Ardit|أرديت|16.83359|53.37112|جريت
pickup_dhofar|Rakhyut|رخيوت|Qaratlayf|قراتليف|16.81657|53.3321|
pickup_dhofar|Rakhyut|رخيوت|Tamdahan|تمدهن|16.8123|53.33863|
pickup_dhofar|Rakhyut|رخيوت|Wadi Darq|وادي درق|16.80905|53.36189|
pickup_dhofar|Rakhyut|رخيوت|Barq|برق|16.81409|53.37535|البرق;Al Barq
pickup_dhofar|Rakhyut|رخيوت|Kizit al Wusta|كيزيت الوسطى|16.8183|53.38883|
pickup_dhofar|Rakhyut|رخيوت|Kizit Amqat|قيزيت عمقات|16.81458|53.3938|غانية
pickup_dhofar|Rakhyut|رخيوت|Kizit Asaq|كيزيت أصاق|16.81943|53.40968|جسيس
pickup_dhofar|Rakhyut|رخيوت|Ahamrut|أحمروت|16.82684|53.44839|
pickup_dhofar|Rakhyut|رخيوت|Qarhanti|قرحنتي|16.82013|53.4657|
pickup_dhofar|Rakhyut|رخيوت|Maqawrah|مقورح|16.80937|53.47925|
pickup_dhofar|Rakhyut|رخيوت|Qurun|قرون|16.81771|53.48777|
pickup_dhofar|Rakhyut|رخيوت|Kazmim|كزميم|16.82113|53.49425|
pickup_dhofar|Rakhyut|رخيوت|Dahq Aghdun|دهق أغدون|16.80848|53.49847|
pickup_dhofar|Rakhyut|رخيوت|Arjut|أرجوت|16.78677|53.26939|
pickup_dhofar|Rakhyut|رخيوت|Shabut|شعبوت|16.77324|53.29577|
pickup_dhofar|Rakhyut|رخيوت|Arqaf|أرقاف|16.74326|53.36946|
pickup_dhofar|Rakhyut|رخيوت|Har|حار|16.74343|53.3773|
pickup_dhofar|Rakhyut|رخيوت|Zafrak|زافراك|16.80167|53.43306|
pickup_dhofar|Rakhyut|رخيوت|Jidayrit|جديرت|16.81444|53.31616|هقوب جديت;Jidayrt;Jadeerit;Jadayrat
pickup_dhofar|Rakhyut|رخيوت|Asayb|أصعيب|16.81889|53.52997|
pickup_dhofar|Rakhyut|رخيوت|Sahad|صهد|16.81372|53.50495|
pickup_dhofar|Rakhyut|رخيوت|Atagh|أتغ|16.80454|53.51794|
pickup_dhofar|Rakhyut|رخيوت|Arqit|أرقيت|16.80592|53.52173|
pickup_dhofar|Rakhyut|رخيوت|Hasal|حصل|16.79771|53.50645|
pickup_dhofar|Rakhyut|رخيوت|Kanzuz|كنزوز|16.78452|53.54095|
pickup_dhofar|Rakhyut|رخيوت|Shahab|شاهاب|16.79225|53.55345|
pickup_dhofar|Rakhyut|رخيوت|Shaysar|شيصر|16.79351|53.55886|
pickup_dhofar|Rakhyut|رخيوت|Ajdarut|أجدروت|16.78915|53.56258|Ajdarawt
pickup_dhofar|Rakhyut|رخيوت|Asyun|عصيون|16.80891|53.54559|
pickup_dhofar|Rakhyut|رخيوت|Qayfuz Shaat|قيفوز شعت|16.78714|53.5908|
pickup_dhofar|Rakhyut|رخيوت|Dar Shaat|دار شعت|16.77507|53.59309|
pickup_dhofar|Rakhyut|رخيوت|Ajinad|أجيناد|16.76986|53.59987|
pickup_dhofar|Rakhyut|رخيوت|Marbush||17.03561|53.52965|
pickup_dhofar|Thumrait|ثمريت|Tudhu|تدهو|17.71874|53.06389|Thinqayr
pickup_dhofar|Thumrait|ثمريت|Qafa|قفع|17.8679|53.07398|
pickup_dhofar|Thumrait|ثمريت|Ash Shisr|شصر|18.26312|53.6578|الشصر;Hailat ash Shisur
pickup_dhofar|Thumrait|ثمريت|Haylat ar Rakah|هيلة الراكة|18.30033|53.89695|Haylat ar Rakkah
pickup_dhofar|Thumrait|ثمريت|Halluf|حلوف|17.35084|53.96385|حلوف و مسحيلة
pickup_dhofar|Thumrait|ثمريت|Dawkah|دوكة|18.65434|54.06345|Dawqa;Dauka
pickup_dhofar|Thumrait|ثمريت|Dhanajir|ذناجر|17.81611|54.28417|
pickup_dhofar|Thumrait|ثمريت|Jinan Bin Nawatish|جنان بن وطش|18.04197|53.66471|جنن بن نواطيش
pickup_dhofar|Thumrait|ثمريت|Mudayy|مضي|17.48679|53.34755|Mdha;Madha
pickup_dhofar|Thumrait|ثمريت|Uyun|عيون|17.2579|53.89314|
pickup_dhofar|Thumrait|ثمريت|Rawiyah|روية|17.44608|54.04444|Rawyah
pickup_dhofar|Thumrait|ثمريت|Hakbit|حكبيت|17.39524|54.03034|
pickup_dhofar|Thumrait|ثمريت|Al Mathafah|المطهفة|17.667|53.565|
pickup_dhofar|Thumrait|ثمريت|Hazur|حظور|17.39617|53.16331|
pickup_dhofar|Thumrait|ثمريت|Al Hadhaf|الحذف|18.46439|53.4975|
pickup_dhofar|Thumrait|ثمريت|Al Hashman|الحشمان|18.46116|53.1002|
pickup_dhofar|Thumrait|ثمريت|Al Burj as Sufliyah|البرج السفلية|17.87362|53.44402|
pickup_dhofar|Thumrait|ثمريت|Hayy al Ilam|حي الإعلام|17.63583|53.95502|
pickup_dhofar|Thumrait|ثمريت|Adiiti|أضيئيتي|18.0235|54.16768|
pickup_dhofar|Thumrait|ثمريت|Anzur|أنظور|18.05093|54.55638|
pickup_dhofar|Thumrait|ثمريت|Al Awaya|العوياء|18.0434|53.16604|
pickup_dhofar|Thumrait|ثمريت|Al Huwayjah|الحويجة|17.62879|54.06172|
pickup_dhofar|Thumrait|ثمريت|Thamarad|ثماراد|17.6113|54.05553|
pickup_dhofar|Thumrait|ثمريت|Hanfit ash Shamaliyah|حنفيت الشمالية|17.97438|53.9927|
pickup_dhofar|Thumrait|ثمريت|Khaysh|خيش|17.91747|54.24776|
pickup_dhofar|Thumrait|ثمريت|Jaman||17.58333|53.68333|Jamam
pickup_dhofar|Thumrait|ثمريت|Hanfit||18|53.96667|
pickup_dhofar|Thumrait|ثمريت|Fasad||18.43333|53.13333|
pickup_dhofar|Thumrait|ثمريت|Daquq Maghadhi||17.73333|53.55|
pickup_dhofar|Thumrait|ثمريت|Am Atafa||17.76667|53.53333|
pickup_dhofar|Thumrait|ثمريت|Abu Rumaylah||17.4|53.91667|Abu Rumaila
pickup_dhofar|Thumrait|ثمريت|Aybut-3||17.327|53.31349|
pickup_dhofar|Dhalkut|ضلكوت|Dhalkut|ضلكوت|16.70403|53.24219|Dalkut;ظلكوت;Dhalqut
pickup_dhofar|Dhalkut|ضلكوت|Ardit|أرديت|16.70864|53.26105|Erdit
pickup_dhofar|Dhalkut|ضلكوت|Hakab Arghad|حاكاب أرغض|16.73117|53.28942|
pickup_dhofar|Dhalkut|ضلكوت|Dahaq|دهق|16.73591|53.26589|
pickup_dhofar|Dhalkut|ضلكوت|Khafjit|خفجيت|16.71353|53.25118|
pickup_dhofar|Dhalkut|ضلكوت|Ghar|غار|16.71461|53.26207|
pickup_dhofar|Dhalkut|ضلكوت|Urf|عرف|16.71973|53.26629|خيفان
pickup_dhofar|Dhalkut|ضلكوت|Aghathu|أغاثو|16.72365|53.22834|
pickup_dhofar|Dhalkut|ضلكوت|Hifuf|حفوف|16.71742|53.20853|
pickup_dhofar|Dhalkut|ضلكوت|Jarthanut|جرثانوت|16.71851|53.20453|
pickup_dhofar|Dhalkut|ضلكوت|Hawkab Aqayrah|حوكت أقيراح|16.73072|53.19466|
pickup_dhofar|Dhalkut|ضلكوت|Daan|دعن|16.72869|53.197|
pickup_dhofar|Dhalkut|ضلكوت|Himut|حيموت|16.71935|53.15729|
pickup_dhofar|Dhalkut|ضلكوت|Shazaf|شظف|16.70821|53.22846|
pickup_dhofar|Dhalkut|ضلكوت|Mafad|معفاد|16.70624|53.21599|
pickup_dhofar|Dhalkut|ضلكوت|Shiza|شيزاء|16.70696|53.19873|
pickup_dhofar|Dhalkut|ضلكوت|Shirshatti|شرشتي|16.70535|53.17395|
pickup_dhofar|Dhalkut|ضلكوت|Bar Atiq|بر عتيق|16.69718|53.16891|
pickup_dhofar|Dhalkut|ضلكوت|Jawt Adhar|جوت أذعر|16.69478|53.16647|
pickup_dhofar|Dhalkut|ضلكوت|Rikab|ريكاب|16.69634|53.16443|
pickup_dhofar|Dhalkut|ضلكوت|Ghataq|غاتاق|16.69995|53.16493|
pickup_dhofar|Dhalkut|ضلكوت|Khadrafi|خضرفي|16.69603|53.15934|
pickup_dhofar|Dhalkut|ضلكوت|Aram|أعرام|16.71686|53.17123|
pickup_dhofar|Dhalkut|ضلكوت|Maabart|معبارت|16.70707|53.08413|
pickup_dhofar|Dhalkut|ضلكوت|Kizit|كزيت|16.69937|53.19806|
pickup_dhofar|Dhalkut|ضلكوت|Israwb|إصروب|16.69685|53.15583|
pickup_dhofar|Dhalkut|ضلكوت|Arinut|أرينوت|16.70003|53.14842|
pickup_dhofar|Dhalkut|ضلكوت|Balasad|بالأسعد|16.69756|53.14913|
pickup_dhofar|Dhalkut|ضلكوت|Faruq|فروق|16.6949|53.14492|فروغ
pickup_dhofar|Dhalkut|ضلكوت|Balayt Ajnad|بعليت أجناد|16.69363|53.13616|
pickup_dhofar|Dhalkut|ضلكوت|Arshut|عرشوت|16.69024|53.12524|
pickup_dhofar|Dhalkut|ضلكوت|Sarfayt|صرفيت|16.68883|53.10612|
pickup_dhofar|Dhalkut|ضلكوت|Dim|ديم|16.68587|53.11948|
pickup_dhofar|Dhalkut|ضلكوت|Qansud|قنصود|16.68309|53.1127|
pickup_dhofar|Dhalkut|ضلكوت|Jut Ahariti|جوت أحاريتي|16.68078|53.11533|
pickup_dhofar|Dhalkut|ضلكوت|Mihshart|محشارت|16.6725|53.10193|
pickup_dhofar|Dhalkut|ضلكوت|Tifsha|تفشاع|16.66581|53.10976|
pickup_dhofar|Dhalkut|ضلكوت|Haraw|حرو|16.65395|53.11218|
pickup_dhofar|Dhalkut|ضلكوت|Shisrayt|شيصريت|16.66759|53.10349|
pickup_dhofar|Al Mazyunah|المزيونة|Al Mazyunah|المزيونة|17.83836|52.66042|Al Mazuna;Al Mazyona
pickup_dhofar|Al Mazyunah|المزيونة|Shifya|شفيا|17.32814|52.78685|Shafia
pickup_dhofar|Al Mazyunah|المزيونة|Kubat an Nasr|كوبة النصر|18.11689|52.89832|Kubbat an Nasr
pickup_dhofar|Al Mazyunah|المزيونة|Hayrun|حيرون|17.0477|53.35255|Heiron
pickup_dhofar|Al Mazyunah|المزيونة|Zaynah|زينة|17.85959|52.63276|
pickup_dhofar|Al Mazyunah|المزيونة|Tawsinat|توسنات|17.5408|52.78607|
pickup_dhofar|Al Mazyunah|المزيونة|Mitan|ميتن|18.58856|52.44319|
pickup_dhofar|Al Mazyunah|المزيونة|Andat|أندات|17.37668|52.87863|
pickup_dhofar|Al Mazyunah|المزيونة|Harwib|هرويب|17.07497|52.94744|
pickup_dhofar|Al Mazyunah|المزيونة|Ma Maturah|ماء مطورة|17.03035|53.19169|
pickup_dhofar|Al Mazyunah|المزيونة|Jajwal|ججوال|16.97097|53.23148|
pickup_dhofar|Al Mazyunah|المزيونة|Hayjari||17.34684|52.81482|
pickup_dhofar|Al Mazyunah|المزيونة|Anzawr||17.45361|52.83575|
pickup_dhofar|Muqshin|مقشن|Muqshin|مقشن|19.49805|54.84341|Mughshin;مغشن
pickup_dhofar|Muqshin|مقشن|Marsawdad|مرسودد|19.43058|54.41558|Mursaudid;Marsaudid;Marsawdid
pickup_dhofar|Muqshin|مقشن|Al Hufrah|الحفرة|19.83311|54.52815|
pickup_dhofar|Muqshin|مقشن|Qatbit|قتبيت|19.17509|54.50335|
pickup_dhofar|Muqshin|مقشن|Al Mishash|المشاش|19.65626|54.00162|
pickup_dhofar|Muqshin|مقشن|Al Manadir|المنادر|19.72425|54.60089|
pickup_dhofar|Muqshin|مقشن|Mandar az Zabiyan|مندر الظبيان|19.83385|54.52753|
pickup_dhofar|Muqshin|مقشن|Shijaj|شجاج|19.70722|54.28845|
pickup_dhofar|Muqshin|مقشن|Ghadir Qadhrah||18.96667|54.78333|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|18.10252|55.65333|Shalim wa Juzur al Halaniyat;Shalim;Shaleem;Shelim
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Ash Shuwaymiyah|الشويمية|17.885|55.60529|Shuaymiah
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Sharbthat|شربثات|17.93861|56.27436|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Marmul|مرمول|18.17467|55.21509|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Haylat al Jurnah|هيلة الجرنة|18.46454|55.07928|Haylat al Jamah
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Ar Rawdah|الروضة|18.02949|55.02439|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Jarayt|جعريت|18.11024|55.74352|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Zakhar|زخر|18.10824|55.81559|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Wadi Aynaynah|وادي عينينة|18.10882|56.18866|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Bin Sawla|بن سولع|17.95603|55.17383|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Kabut|كبوت|17.9526|55.17012|Kibawt
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Jinawt|جنوت|17.82842|55.4356|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Fagharah|فغارة|17.91122|55.68998|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Miya|ميا|17.94523|56.11104|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Rajhayt|رجحيت|17.64479|54.20367|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Fatkhayt|فتخيت|17.78022|54.54631|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Tahlan|تهلن|17.51571|55.97657|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Al Halluj|الحلوج|18.58986|55.39597|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Qarat al Milh||18.36667|54.93333|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Muwaffaq||18.35|55.16667|Mawaafag
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Hajlat al Yahi||18.3|55.96667|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Fadhi||17.89864|55.60204|
pickup_dhofar|Shalim Wa Juzur Al Hallaniyat|شليم وجزر الحلانيات|Al Malqamah||18.35|54.7|Al Malqama
pickup_dhofar|Sadah|سدح|Hasik||17.44401|55.27084|
pickup_dhofar|Sadah|سدح|Taakus|تعكس|17.1587|54.79888|
pickup_dhofar|Sadah|سدح|Kharish|خارش|17.15745|54.83566|
pickup_dhofar|Sadah|سدح|Shaat|شعت|17.10408|54.93047|
pickup_dhofar|Sadah|سدح|Sawb|صوب|17.11041|54.91774|
pickup_dhofar|Sadah|سدح|Shilyun|شليون|17.1668|54.97955|
pickup_dhofar|Sadah|سدح|Sirnawt|سيرنوت|17.13689|54.97894|
pickup_dhofar|Sadah|سدح|Mathlam|مثلم|17.11585|54.94082|
pickup_dhofar|Sadah|سدح|Ufayrita|عفيرتا|17.11894|54.92807|
pickup_dhofar|Sadah|سدح|Shib Bayt Said|شعب بيت سعيد|17.11709|54.91376|
pickup_dhofar|Sadah|سدح|Fidkhi|فضخي|17.1051|54.90853|
pickup_dhofar|Sadah|سدح|Lasha|لشا|17.1253|54.88237|
pickup_dhofar|Sadah|سدح|Qayruta|قيروتا|17.0651|54.91527|
pickup_dhofar|Sadah|سدح|Atirut|اطيروت|17.18557|55.04339|
pickup_dhofar|Sadah|سدح|Hat|حات|17.07455|55.09926|
pickup_dhofar|Sadah|سدح|Murayr|مرير|17.11319|55.12571|
pickup_dhofar|Sadah|سدح|Asarfayt|اصرفيت|17.18773|55.02706|
pickup_dhofar|Sadah|سدح|Atah|اطاح|17.17682|55.02314|
pickup_dhofar|Sadah|سدح|Shuhayb|شهيب|17.16081|55.01829|
pickup_dhofar|Sadah|سدح|Adh Dhaghlat|الذغلات|17.17114|55.15107|
pickup_dhofar|Sadah|سدح|Wadi Adhjiyut|وادي أذجيوت|17.19997|55.19359|
pickup_dhofar|Sadah|سدح|Amqat|عمقات|17.18957|55.18697|
pickup_dhofar|Sadah|سدح|Mahall||17.1|55.11667|Mhal
pickup_musandam|Khasab|خصب|Khasab Industrial Area|منطقة خصب الصناعية|26.15311|56.24367|Mintaqat Khasab as Sinaiyah
pickup_musandam|Khasab|خصب|Dib Dibba||26.19778|56.25778|Dibba Dib
pickup_musandam|Khasab|خصب|Lima|ليماء|25.94205|56.42419|Al Ima
pickup_musandam|Khasab|خصب|Ghubbat ar Ras|غبة الراس|26.17057|56.24994|Ghubrat ar Ras
pickup_musandam|Khasab|خصب|Al Buraydah|البريدة|26.19312|56.25542|Al Biraydah
pickup_musandam|Khasab|خصب|Al Wusta|الوسطى|26.18941|56.25182|
pickup_musandam|Khasab|خصب|Hillat Bani Sanad|حلة بني سند|26.19383|56.24381|
pickup_musandam|Khasab|خصب|Sikkat as Suq|سكة السوق|26.18927|56.24292|
pickup_musandam|Khasab|خصب|An Nahdah|النهضة|26.18547|56.2454|
pickup_musandam|Khasab|خصب|Al Hajir|الحاجر|26.1864|56.23918|
pickup_musandam|Khasab|خصب|Ash Sharjah|الشرجة|26.16631|56.25207|
pickup_musandam|Khasab|خصب|Khatm as Safa|خطم الصفا|26.15059|56.24691|
pickup_musandam|Khasab|خصب|Ras Bani al Bur|رأس بني البور|26.14774|56.24614|
pickup_musandam|Khasab|خصب|Sibi|صيبي|26.20804|56.41784|
pickup_musandam|Khasab|خصب|Silayb|سليب|26.36903|56.36326|Salb;Salib
pickup_musandam|Khasab|خصب|Ar Rawdah|الروضة|25.86463|56.28431|
pickup_musandam|Khasab|خصب|Qada|قدى|26.19122|56.22207|Qidah;Qadah
pickup_musandam|Khasab|خصب|Mukhi|موخي|26.20919|56.21872|Makhda;Makhi
pickup_musandam|Khasab|خصب|Midh|مدح|26.24216|56.38189|Madieh;Mida;Maddeh
pickup_musandam|Khasab|خصب|Kumzar|كمزار|26.33716|56.41034|
pickup_musandam|Khasab|خصب|Himsi|حمصي|26.19429|56.28497|Hamsi
pickup_musandam|Khasab|خصب|Ghassah|غصة|26.24038|56.3174|Hassa;Hassah;Hasa
pickup_musandam|Khasab|خصب|Hanna|حنا|26.22893|56.21395|
pickup_musandam|Khasab|خصب|Al Hablayn|الحبلين|26.15208|56.3279|
pickup_musandam|Khasab|خصب|Ghubb Ali|غب علي|26.25206|56.37425|
pickup_musandam|Khasab|خصب|Ghurm|غرم|26.33287|56.36728|Gharam
pickup_musandam|Khasab|خصب|Al Film|الفلم|26.18849|56.41787|Filam;Fiiam;Film
pickup_musandam|Khasab|خصب|Shabus|شابوص|26.16142|56.43718|
pickup_musandam|Khasab|خصب|Shisah|شيصة|26.26184|56.394|Shishah;Shisuh
pickup_musandam|Khasab|خصب|Al Harf|الحرف|26.23181|56.20653|
pickup_musandam|Khasab|خصب|Ad Dabrayn|الدبرين|26.15841|56.20161|Dabarayn
pickup_musandam|Khasab|خصب|Waab Mann|وعب من|26.17832|56.20332|Waa Bin Baraq;Waab Man
pickup_musandam|Khasab|خصب|Al Harrat|الحارات|26.16921|56.20769|
pickup_musandam|Khasab|خصب|Ruwaybah|رويبة|26.13527|56.23978|Arubi
pickup_musandam|Khasab|خصب|Taff ar Rakham|طف الرخم|26.20909|56.21221|Taf al Rakhm
pickup_musandam|Khasab|خصب|Waab Mubarak|وعب مبارك|26.20219|56.21424|Waab Mubarik
pickup_musandam|Khasab|خصب|At Tawi|الطوي|26.17772|56.21843|Tawj
pickup_musandam|Khasab|خصب|As Sahsahah|الصحصحة|26.17377|56.22654|Sahsaha
pickup_musandam|Khasab|خصب|Kibb|كب|26.15228|56.21263|Hibb;Kib
pickup_musandam|Khasab|خصب|Qarat az Zinji|قارة الزنجي|26.13906|56.21577|Qarat az Zingi
pickup_musandam|Khasab|خصب|Aqabat Ruwaybah|عقبة رويبة|26.12802|56.22848|Al Aqabah;Al Uqaybah;Aqbat Ruwaybah
pickup_musandam|Khasab|خصب|Al Matib|المعتب|26.13062|56.23496|Maatib;Al Mitib
pickup_musandam|Khasab|خصب|Rikab ash Shabb|ركاب الشب|26.12951|56.2021|Rekab al Shib;Rikab ash Shibb
pickup_musandam|Khasab|خصب|Al Hadd|الحد|26.11743|56.1864|
pickup_musandam|Khasab|خصب|Bayt al Buwayd|بيت البويض|26.09342|56.18457|Bayt al Buwaydh
pickup_musandam|Khasab|خصب|Al Qashah|القشعة|26.08969|56.18449|Al Qasha
pickup_musandam|Khasab|خصب|Al Habilah|الحبيلة|26.10096|56.2454|Al Habayla
pickup_musandam|Khasab|خصب|Limhas|لمحاس|26.09467|56.22771|Lamehos
pickup_musandam|Khasab|خصب|Bayt ash Shaykh|بيت الشيخ|26.07052|56.20472|
pickup_musandam|Khasab|خصب|Al Buwayt|البويت|26.04722|56.1935|
pickup_musandam|Khasab|خصب|Ar Ruqq al Fawqi|الرق الفوقي|25.99927|56.21377|Al Raq;Ar Raqq
pickup_musandam|Khasab|خصب|Al Qanfar|القنفر|26.01426|56.24482|
pickup_musandam|Khasab|خصب|Hawshak|حوشك|26.00244|56.21568|Al Hawshak
pickup_musandam|Khasab|خصب|Sulayb|صليب|26.03123|56.19785|Silayb
pickup_musandam|Khasab|خصب|Taqah|طاقة|26.04106|56.21192|Taqa
pickup_musandam|Khasab|خصب|Dhanab Khant|ذنب خنت|26.04503|56.23544|Dinab al Khanit;Dhinab Khant
pickup_musandam|Khasab|خصب|Al Mahall|المحل|26.07452|56.25185|
pickup_musandam|Khasab|خصب|At Tabb|التب|26.0343|56.21776|Tab;At Tab
pickup_musandam|Khasab|خصب|Al Juwar|الجوار|26.07321|56.21619|Al Jowar
pickup_musandam|Khasab|خصب|Sall Haymas|سل هيمس|26.07951|56.18118|Al Salhaymis
pickup_musandam|Khasab|خصب|Ar Ralah as Sawda|الرعلة السودا|25.89943|56.23148|
pickup_musandam|Khasab|خصب|Ar Ruqq|الرق|25.99556|56.225|Ash Shawq;Ar Ruq
pickup_musandam|Khasab|خصب|Al Mintarah|المنترة|26.00859|56.27461|Al Mintera
pickup_musandam|Khasab|خصب|Sadwi|سدوي|26.06576|56.25808|Mawrid Sidwi
pickup_musandam|Khasab|خصب|Danab Rakkab|دنب ركاب|26.04922|56.29599|Din ar Rukayb
pickup_musandam|Khasab|خصب|Birkat an Nuss|بركة النص|26.08172|56.26518|Birkat al Nuss
pickup_musandam|Khasab|خصب|Khuzaynuh|خزينوه|26.09493|56.25851|Hayr Khazinaw
pickup_musandam|Khasab|خصب|Al Haqat|الحقت|26.12085|56.26427|Al Haqt
pickup_musandam|Khasab|خصب|Taff al Qarhah|طف القرحة|26.10414|56.29784|Taf al Qarha
pickup_musandam|Khasab|خصب|Ghaban Hamad|غبن حمد|26.08299|56.28877|Ghuban Hemid
pickup_musandam|Khasab|خصب|Ash Shawari|الشوارع|26.14636|56.28056|Al Shuwara
pickup_musandam|Khasab|خصب|Khabbat Rahi|خبة رحي|26.14907|56.27055|Khabr Hay
pickup_musandam|Khasab|خصب|Ad Dayri|الديري|26.15857|56.25341|Al Darai
pickup_musandam|Khasab|خصب|Al Mushayti|المشيتي|26.14857|56.2941|Al Masharta
pickup_musandam|Khasab|خصب|Shalbarak|شلبارك|26.14517|56.28472|Al Mashati Shelbarak
pickup_musandam|Khasab|خصب|Silt Ashba|سلت أشبا|26.16784|56.2874|
pickup_musandam|Khasab|خصب|Abu Qurayn|أبو قرين|26.16853|56.2782|
pickup_musandam|Khasab|خصب|Ash Shafrah|الشفرة|26.17548|56.26544|Shufra;Shufrah
pickup_musandam|Khasab|خصب|Harf Bani Humud|حرف بني حمود|26.18257|56.27029|
pickup_musandam|Khasab|خصب|An Nurah|النورة|26.17778|56.27433|
pickup_musandam|Khasab|خصب|Mabyad|مبيض|26.19047|56.2722|Al Maqayaw
pickup_musandam|Khasab|خصب|Fankha|فنخا|26.20769|56.27567|Fanakhah
pickup_musandam|Khasab|خصب|Al Kifayyah|الكفية|26.03934|56.3424|Lekfayir
pickup_musandam|Khasab|خصب|Waab Sabil|وعب سبيل|26.04486|56.3287|
pickup_musandam|Khasab|خصب|Sima|سيماء|26.06678|56.30762|
pickup_musandam|Khasab|خصب|Ras Salam|رأس سلام|26.03187|56.35089|Ras al Salam
pickup_musandam|Khasab|خصب|Al Fatak|الفتك|26.02766|56.35904|Al Fiduk;Al Fatk
pickup_musandam|Khasab|خصب|As Sayhin|السيحين|26.05613|56.36804|Al Sahayn
pickup_musandam|Khasab|خصب|Al Khalidiyah|الخالدية|26.04024|56.36992|
pickup_musandam|Khasab|خصب|Al Khatmah|الخطمة|26.00643|56.40188|Al Khatamah
pickup_musandam|Khasab|خصب|Dirat al Khatmah|ديرة الخطمة|26.01289|56.40349|Dayrat al Khatamah
pickup_musandam|Khasab|خصب|Qabal|قبل|26.0131|56.39256|Qar Khul Qabal
pickup_musandam|Khasab|خصب|Aymas|أيمس|26.04266|56.3919|Aimus
pickup_musandam|Khasab|خصب|Suwaybah|صويبة|26.02011|56.38427|Suwayah
pickup_musandam|Khasab|خصب|Jiddat al Bahriyah|جدة البحرية|26.08621|56.43672|جدجة البحرية
pickup_musandam|Khasab|خصب|Nibah|نيبة|26.08139|56.41222|
pickup_musandam|Khasab|خصب|Jiddat as Sayfiyah|جدة السيفية|26.09342|56.39892|جدية صفية;Yidiyah Safiyah
pickup_musandam|Khasab|خصب|Al Miyat|الميات|26.08881|56.38493|Mayat
pickup_musandam|Khasab|خصب|Mansal|منصل|26.09398|56.36579|
pickup_musandam|Khasab|خصب|Sal Ala|سل أعلى|26.05019|56.37352|
pickup_musandam|Khasab|خصب|Al Birak|البرك|26.11266|56.33259|
pickup_musandam|Khasab|خصب|Al But|البوت|26.12054|56.33489|
pickup_musandam|Khasab|خصب|Sahab an Nun|سهب النون|26.12732|56.31056|
pickup_musandam|Khasab|خصب|Shawwah|شوة|26.12876|56.31509|Ash Shawah;Al Shawa;Shawah
pickup_musandam|Khasab|خصب|Ar Ruways|الرويس|26.16057|56.32788|Ar Ruwais;Ruways
pickup_musandam|Khasab|خصب|Hiwayniyah|حوينية|26.1803|56.31638|
pickup_musandam|Khasab|خصب|Qanah|قانة|26.18529|56.32795|
pickup_musandam|Khasab|خصب|Maqlab|مقلب|26.18993|56.35299|
pickup_musandam|Khasab|خصب|Shamm|شم|26.21753|56.33982|Sham
pickup_musandam|Khasab|خصب|Ghubb Qadimah|غب قديمة|26.25109|56.34977|Ghub Qidaymah
pickup_musandam|Khasab|خصب|Ghibannah|غبنة|26.24887|56.36613|Ghabina
pickup_musandam|Khasab|خصب|Maqaqah|مقاقة|26.19824|56.3735|
pickup_musandam|Khasab|خصب|Mantaf|منطف|26.20307|56.44112|
pickup_musandam|Khasab|خصب|Al Balad|البلد|26.21777|56.45961|Al Bilad
pickup_musandam|Khasab|خصب|Ash Sharyah|الشرية|26.28461|56.39511|شريات;Sharyah
pickup_musandam|Khasab|خصب|Minasit|ميناست|26.28054|56.35876|
pickup_musandam|Khasab|خصب|Qubbah|قبة|26.31056|56.35762|Qabbah
pickup_musandam|Khasab|خصب|Al Jiwayr|الجوير|26.34361|56.37972|Hal Sumaysim
pickup_musandam|Khasab|خصب|Dusni|دوصني|26.31748|56.50051|
pickup_musandam|Khasab|خصب|Tasah|طاسة|26.29334|56.41965|
pickup_musandam|Khasab|خصب|Tihayt|طحيت|26.31151|56.45029|Dahit
pickup_musandam|Khasab|خصب|Marwani|مرواني|26.31018|56.44116|
pickup_musandam|Khasab|خصب|Sall Kumzar as Saghir|سل كمزار الصغير|26.31654|56.41439|
pickup_musandam|Khasab|خصب|Az Zahrayn|الظهرين|26.10223|56.21137|
pickup_musandam|Khasab|خصب|Dansaf|دنصف|26.03946|56.28182|Dansat
pickup_musandam|Khasab|خصب|Al Butaykhi|البطيخي|26.19442|56.27875|
pickup_musandam|Khasab|خصب|Bidi|بدي|26.27475|56.36903|
pickup_musandam|Khasab|خصب|Shass|شص|25.97792|56.32592|Al Shess
pickup_musandam|Khasab|خصب|Al Khuwayyah|الخوية|25.99558|56.38051|Al Khawiya;Al Khiwayyah
pickup_musandam|Khasab|خصب|Maawi|معاوي|25.97454|56.40218|
pickup_musandam|Khasab|خصب|Aqabat al Kalb|عقبة الكلب|25.99883|56.24768|Aqbat al Kalib
pickup_musandam|Khasab|خصب|Al Khatmah|الخطمة|25.99223|56.22151|
pickup_musandam|Khasab|خصب|Ash Shawq|الشوق|25.98504|56.21601|
pickup_musandam|Khasab|خصب|Dabdah|دابدة|25.98951|56.21631|
pickup_musandam|Khasab|خصب|Dibab|ضباب|25.99253|56.21527|
pickup_musandam|Khasab|خصب|Ar Rakbah|الركبة|25.99562|56.21728|
pickup_musandam|Khasab|خصب|Khilqat|خلقت|25.98134|56.21047|Khilqt
pickup_musandam|Khasab|خصب|Ityaynah|إطيينة|25.95417|56.23199|
pickup_musandam|Khasab|خصب|Jabal Aqabat|جبل عقبات|25.95998|56.22651|
pickup_musandam|Khasab|خصب|Ar Rumt|الرمت|25.95237|56.24428|
pickup_musandam|Khasab|خصب|Al Khushayrat|الخشيرات|25.95235|56.23021|
pickup_musandam|Khasab|خصب|Aqabat al Wahab|عقبة الوهب|25.94712|56.2477|Aqbat al Wahab
pickup_musandam|Khasab|خصب|Banah|بانة|25.9189|56.2482|
pickup_musandam|Khasab|خصب|Al Khartum|الخرطوم|25.90175|56.23945|
pickup_musandam|Khasab|خصب|An Nakhas|النخاس|25.90198|56.23335|
pickup_musandam|Khasab|خصب|Safarid|صفارد|25.92512|56.20454|
pickup_musandam|Khasab|خصب|Al Jannur|الجنور|25.90356|56.20518|
pickup_musandam|Khasab|خصب|Al Maghlili|المغليلي|25.90121|56.21073|
pickup_musandam|Khasab|خصب|Al Khabbah|الخبة|25.88461|56.23039|
pickup_musandam|Khasab|خصب|Al Asam|العصم|25.8866|56.21307|
pickup_musandam|Khasab|خصب|Al Asmat|الأسمط|25.86556|56.23526|
pickup_musandam|Khasab|خصب|As Sahasih|الصحاصح|25.9552|56.20361|
pickup_musandam|Khasab|خصب|Ralat al Yas|رعلة الياس|25.96711|56.20619|
pickup_musandam|Khasab|خصب|Daabdah|دعابدة|25.97856|56.20945|
pickup_musandam|Khasab|خصب|Hadd Ayshah|حد عيشة|25.98185|56.2086|
pickup_musandam|Khasab|خصب|As Sudur|السدور|25.98401|56.20872|
pickup_musandam|Khasab|خصب|Quwwah|قوه|25.98788|56.21043|
pickup_musandam|Khasab|خصب|Ash Sharjah|الشرجة|25.98891|56.20532|
pickup_musandam|Khasab|خصب|As Sayh|السيح|25.99304|56.21189|
pickup_musandam|Khasab|خصب|Al Masadah|المسأدة|25.99742|56.21189|
pickup_musandam|Khasab|خصب|Ar Ras|الراس|25.93041|56.36068|
pickup_musandam|Khasab|خصب|Ghashab al Khanazirah|غشب الخنازرة|25.96726|56.25058|
pickup_musandam|Khasab|خصب|Ralat Bani Murrah|رعلة بني مرة|25.99807|56.28381|
pickup_musandam|Khasab|خصب|Al Jaymah|الجيمة|25.99027|56.25838|
pickup_musandam|Khasab|خصب|Al Busat|البساط|25.98579|56.30627|
pickup_musandam|Khasab|خصب|Al Jalbat|الجلبات|25.9384|56.26865|
pickup_musandam|Khasab|خصب|Dhanab Arkib|ذنب أركيب|25.9275|56.29473|
pickup_musandam|Khasab|خصب|Maqlili|مقليلي|25.92663|56.27517|Maqalayli;Maghlili
pickup_musandam|Khasab|خصب|Sharjat al Hawqayn|شرجة الحوقين|25.87016|56.30348|
pickup_musandam|Khasab|خصب|Samha|سمحاء|25.8651|56.27851|
pickup_musandam|Khasab|خصب|Ar Ruwaydah|الرويضة|25.87138|56.27301|
pickup_musandam|Khasab|خصب|As Suayli|السعيلي|25.87211|56.26694|
pickup_musandam|Khasab|خصب|Ar Rumaylah|الرميلة|25.86893|56.29721|Ar Rimaylah
pickup_musandam|Khasab|خصب|Shabb|شب|25.85923|56.26654|Shab
pickup_musandam|Khasab|خصب|Al Fajj|الفج|25.85399|56.27002|Al Faj
pickup_musandam|Khasab|خصب|An Nasib|الناصب|25.85643|56.28784|
pickup_musandam|Khasab|خصب|Makhnas|مخنس|25.8618|56.29616|
pickup_musandam|Khasab|خصب|As Sutin|السوتين|25.85125|56.29863|
pickup_musandam|Khasab|خصب|Al Munaysib|المنيصب|25.85057|56.29045|
pickup_musandam|Khasab|خصب|Sharqi|شرقي|25.84768|56.29293|
pickup_musandam|Khasab|خصب|Al Hafr|الحفر|25.84376|56.28303|
pickup_musandam|Khasab|خصب|Al Ghazirah|الغزيرة|25.91267|56.35923|
pickup_musandam|Khasab|خصب|Al Hinah|الحينة|25.91925|56.36221|
pickup_musandam|Khasab|خصب|At Takm|التكم|25.92368|56.34022|At Takum
pickup_musandam|Khasab|خصب|Salmat|سلمت|25.93892|56.32427|Salimt
pickup_musandam|Khasab|خصب|Aqabat ad Dukhur|عقبة الدخور|25.93375|56.34883|
pickup_musandam|Khasab|خصب|Natibah|ناطبة|25.9217|56.36161|
pickup_musandam|Khasab|خصب|Al Alamah|العلامة|25.94607|56.34076|Deira Al Alama
pickup_musandam|Khasab|خصب|Al Qarnayn|القرنين|25.95062|56.33061|
pickup_musandam|Khasab|خصب|Ar Rakhis|الرخيص|25.98425|56.36107|
pickup_musandam|Khasab|خصب|Zahirat al Qatmah|ظهيرة القتمة|25.99735|56.40366|
pickup_musandam|Khasab|خصب|Adkayr|أدكير|25.98307|56.39167|
pickup_musandam|Khasab|خصب|Al Uqq|العق|25.96225|56.39936|Al Uq
pickup_musandam|Khasab|خصب|Al Hamruni|الحمروني|25.94831|56.38363|
pickup_musandam|Khasab|خصب|Al Iqab|العقاب|25.94599|56.37564|
pickup_musandam|Khasab|خصب|Al Ghuban|الغبن|25.95165|56.39496|
pickup_musandam|Khasab|خصب|Al Khabbah|الخبة|25.95367|56.41057|
pickup_musandam|Khasab|خصب|As Sar|الصار|25.9523|56.42178|
pickup_musandam|Khasab|خصب|Sumr al Arish|صمر العريش|25.95121|56.40471|
pickup_musandam|Khasab|خصب|As Sabbabah|السبابة|25.94397|56.41249|
pickup_musandam|Khasab|خصب|As Sahwi|الصحوي|25.93183|56.43683|
pickup_musandam|Khasab|خصب|Al Mahraqah|المحرقة|25.93663|56.42952|
pickup_musandam|Khasab|خصب|At Taqah|التقة|25.99652|56.28759|
pickup_musandam|Khasab|خصب|Al Uqaybah|العقيبة|25.93895|56.36385|Al Iqaybah
pickup_musandam|Khasab|خصب|Ad Danah|الدعنة|25.99129|56.3597|
pickup_musandam|Khasab|خصب|Al Jilb|الجلب|25.973|56.37847|Al Jalab
pickup_musandam|Khasab|خصب|Hayut|حيوت|26.21348|56.27839|
pickup_musandam|Khasab|خصب|Al Haraqah|الحراقة|26.19893|56.24454|
pickup_musandam|Khasab|خصب|Harat al Kamazirah|حارة الكمازرة|26.1925|56.25724|
pickup_musandam|Khasab|خصب|As Saybah|السيبة|26.19457|56.25306|
pickup_musandam|Khasab|خصب|Sharqi|شرقي|26.19374|56.23341|
pickup_musandam|Khasab|خصب|Waab Salim|وعب سالم|26.1904|56.22639|
pickup_musandam|Khasab|خصب|Silt as Sahabah|سلت الصحابة|26.17151|56.29198|
pickup_musandam|Khasab|خصب|Silt Ghurab|سلت غراب|26.16741|56.29749|
pickup_musandam|Khasab|خصب|Ghashab Bani Mazyud|غشب بني مزيود|26.16191|56.22869|
pickup_musandam|Khasab|خصب|Ras Khatm as Safa|رأس خطم الصفا|26.15572|56.24131|
pickup_musandam|Khasab|خصب|Wadi Jamt|وادي جمت|26.14465|56.29384|
pickup_musandam|Khasab|خصب|An Naqah|الناقة|26.13208|56.2054|
pickup_musandam|Khasab|خصب|Wab al Laff|وعب اللف|26.13833|56.23573|Wab al Laf
pickup_musandam|Khasab|خصب|As Salyan|السليان|26.12366|56.24921|
pickup_musandam|Khasab|خصب|Al Mansab|المنصب|26.11416|56.24925|
pickup_musandam|Khasab|خصب|Ras Hafif|رأس حفيف|26.08529|56.2567|
pickup_musandam|Khasab|خصب|Khabbat Fatim|خبة فطيم|26.07922|56.2846|
pickup_musandam|Khasab|خصب|Ad Dashsh|الدش|26.06675|56.24568|Ad Dash
pickup_musandam|Khasab|خصب|Ad Dasht|الدشت|26.05407|56.23313|
pickup_musandam|Khasab|خصب|Sawi|صاوي|26.06057|56.29166|
pickup_musandam|Khasab|خصب|Khulayliwah|خليلوة|26.04002|56.2154|Khilaylwah
pickup_musandam|Khasab|خصب|Sharqi|شرقي|26.00384|56.23563|
pickup_musandam|Khasab|خصب|Khabbat Tannah|خبة طنة|26.00144|56.23427|
pickup_musandam|Khasab|خصب|Bani Muhammad Ubayd|بني محمد عبيد|26.18892|56.26387|
pickup_musandam|Khasab|خصب|Al Waayib|الوعايب|26.04701|56.18174|
pickup_musandam|Khasab|خصب|Al Manayib|المنايب|26.0486|56.21971|
pickup_musandam|Khasab|خصب|Qarn al Aghbar|قرن الأغبر|26.05503|56.22304|
pickup_musandam|Khasab|خصب|Al Khamayis|الخمايس|26.0456|56.21745|
pickup_musandam|Khasab|خصب|Quruh Hasan|قروح حسن|26.03939|56.21254|
pickup_musandam|Khasab|خصب|Khant|خنت|26.05099|56.2342|
pickup_musandam|Khasab|خصب|Al Marai|المراعي|26.15595|56.45307|
pickup_musandam|Khasab|خصب|Ash Shawariqah|الشوارقة|26.02108|56.33676|Ash Shawarqah
pickup_musandam|Khasab|خصب|Sall Asfal|سل أسفل|26.08517|56.33363|
pickup_musandam|Khasab|خصب|Ghibannah|غبنة|26.02587|56.31895|
pickup_musandam|Khasab|خصب|Sifat al Bayt|سيفة البيت|26.30809|56.42328|
pickup_musandam|Khasab|خصب|Al Qitayn|القطين|26.05976|56.318|
pickup_musandam|Khasab|خصب|Al Hijaylah|الحجيلة|26.17688|56.42284|
pickup_musandam|Khasab|خصب|Sall Kumzar al Kabir|سل كمزار الكبير|26.33465|56.42869|
pickup_musandam|Khasab|خصب|Al Iqaybah|العقيبة|26.30377|56.41497|
pickup_musandam|Khasab|خصب|Fardah|فرضة|26.3648|56.37515|
pickup_musandam|Khasab|خصب|Al Khuwayr|الخوير|26.35618|56.40396|
pickup_musandam|Khasab|خصب|Minjil|منجل|26.34535|56.43391|
pickup_musandam|Khasab|خصب|Ad Dakhirah|الدخيرة|26.30399|56.3775|
pickup_musandam|Khasab|خصب|Khawyat Abd Allah Bin Hamad|خويت عبد الله بن حمد|26.09128|56.30789|
pickup_musandam|Khasab|خصب|Hajir Nasib|حاجر ناصب|26.07872|56.32284|
pickup_musandam|Khasab|خصب|Wab Ankal|وعب أنكل|26.05234|56.33116|
pickup_musandam|Khasab|خصب|Al Musalla|المصلى|26.01066|56.40205|
pickup_musandam|Khasab|خصب|As Si|السي|25.98641|56.21695|
pickup_musandam|Khasab|خصب|Maqaqah||26.03028|56.20944|
pickup_musandam|Khasab|خصب|Ashub||26.1675|56.23139|
pickup_musandam|Khasab|خصب|Ghatt||26.08167|56.18722|
pickup_musandam|Khasab|خصب|Az Zahrayn||26.09694|56.19528|Ad Dharayn;Al Dharayn
pickup_musandam|Khasab|خصب|Ash Shariyah||26.09389|56.22667|Sharyah
pickup_musandam|Khasab|خصب|Al Qanhah||26.01861|56.22|Al Qanha
pickup_musandam|Khasab|خصب|Algema||26.00587|56.26856|
pickup_musandam|Khasab|خصب|Ali Khamis||26.03278|56.3875|
pickup_musandam|Khasab|خصب|Limhas||26.05194|56.37889|
pickup_musandam|Khasab|خصب|Sayh al Asfal||26.0775|56.34333|
pickup_musandam|Khasab|خصب|Sharyat Ayqal||26.08278|56.34361|
pickup_musandam|Khasab|خصب|Rubat||26.08556|56.33778|
pickup_musandam|Khasab|خصب|Hayr Salam||26.08333|56.33222|
pickup_musandam|Khasab|خصب|Niad||26.09778|56.32944|
pickup_musandam|Khasab|خصب|Al Mabrak||26.14917|56.30583|
pickup_musandam|Khasab|خصب|Al Frian||26.23167|56.41|
pickup_musandam|Khasab|خصب|Laaqaybah||26.30944|56.41778|
pickup_musandam|Khasab|خصب|Sall al Kabir||26.31083|56.41333|
pickup_musandam|Khasab|خصب|Rukab ash Shabb||26.12944|56.22972|
pickup_musandam|Dibba|دبا|Mina Daba|ميناء دبا|25.65056|56.26516|
pickup_musandam|Dibba|دبا|Zaghi|زغي|25.70584|56.27211|Thagi
pickup_musandam|Dibba|دبا|Haffah|حفة|25.75748|56.31879|
pickup_musandam|Dibba|دبا|Wasit|واسط|25.60698|56.2548|
pickup_musandam|Dibba|دبا|Qastiniyah|قسطينية|25.6452|56.26727|
pickup_musandam|Dibba|دبا|Al Hayl|الحيل|25.63656|56.26602|
pickup_musandam|Dibba|دبا|Al Masih|المسيح|25.63591|56.26212|
pickup_musandam|Dibba|دبا|Al Waab|الوعب|25.64572|56.25811|Al Wab
pickup_musandam|Dibba|دبا|Al Buhayri|البحيري|25.63466|56.25572|
pickup_musandam|Dibba|دبا|Wizruh|وزروه|25.62917|56.25721|
pickup_musandam|Dibba|دبا|Al Khawawiyah|الخواوية|25.63141|56.26721|
pickup_musandam|Dibba|دبا|Al Yashsh|اليش|25.62846|56.2614|Al Yash
pickup_musandam|Dibba|دبا|Al Ashkharah|الأشخرة|25.62484|56.26115|
pickup_musandam|Dibba|دبا|Dibba Al-Baya|دبا البيعة|25.63643|56.26597|Bayah;Baia;Baiah
pickup_musandam|Dibba|دبا|Al Aqabah|العقبة|25.93044|56.41736|Aqabah;Al Aqbah
pickup_musandam|Dibba|دبا|Karsha|كرشا|25.66013|56.26727|Karshah;Al Karsha;Al Karshah
pickup_musandam|Dibba|دبا|Siqattah|سقطة|25.61805|56.23925|Siqatta
pickup_musandam|Dibba|دبا|Al Gharabiyah|الغرابية|25.61886|56.25831|
pickup_musandam|Dibba|دبا|Al Wasib|الوسيب|25.8765|56.17399|Al Wisayb
pickup_musandam|Dibba|دبا|Ayni|أيني|25.84607|56.17277|Aini;Al Aini
pickup_musandam|Dibba|دبا|Ad Dirhi|الديرحي|25.64945|56.17641|
pickup_musandam|Dibba|دبا|Kanamt|كنمت|25.66388|56.17125|Kinmat
pickup_musandam|Dibba|دبا|Silhi|سلحي|25.67043|56.17678|
pickup_musandam|Dibba|دبا|As Sahsahah|الصحصحة|25.67997|56.18083|Sahsahan
pickup_musandam|Dibba|دبا|Al Yammah|اليمة|25.70679|56.20673|Yemah;Yimah
pickup_musandam|Dibba|دبا|Sall Malik|سل مالك|25.72463|56.22137|Sal Melik
pickup_musandam|Dibba|دبا|Sabtan|سبطان|25.7944|56.20606|
pickup_musandam|Dibba|دبا|Dalut|دلوت|25.77842|56.16428|Delute
pickup_musandam|Dibba|دبا|Al Wuayb|الوعيب|25.77087|56.22448|Luwayb;Al Wiayb
pickup_musandam|Dibba|دبا|Al Hayr|الحير|25.77715|56.24491|
pickup_musandam|Dibba|دبا|Sayh al Qall|سيح القل|25.79864|56.24069|Sayhakil
pickup_musandam|Dibba|دبا|Aqabat|عقبات|25.81159|56.24144|
pickup_musandam|Dibba|دبا|Al Mabyaq|المبيق|25.80939|56.24829|Mabyak;Mubayq
pickup_musandam|Dibba|دبا|Salhad|سلحد|25.86345|56.21872|
pickup_musandam|Dibba|دبا|Al Yalbah|اليلبة|25.87857|56.19044|Al Yalba
pickup_musandam|Dibba|دبا|Sharmilah|شرميلة|25.67063|56.17635|Dirat Sharmelah;Sharmelah
pickup_musandam|Dibba|دبا|Silad||25.71972|56.20694|
pickup_musandam|Dibba|دبا|Ad Danah|الدانة|25.77013|56.20542|Dana
pickup_musandam|Dibba|دبا|Ash Sharyah al Hulwah|الشرية الحلوة|25.84781|56.36119|Sharyah
pickup_musandam|Dibba|دبا|Al Harf|الحرف|25.77989|56.29728|
pickup_musandam|Dibba|دبا|Hall|حل|25.78683|56.33285|
pickup_musandam|Dibba|دبا|Al Haybah|الحيبة|25.80455|56.29516|
pickup_musandam|Dibba|دبا|Khalakhil|خلاخل|25.74594|56.28869|Khalaghal
pickup_musandam|Dibba|دبا|As Saliyah|السلية|25.77274|56.27831|Salayah
pickup_musandam|Dibba|دبا|Sall Hamdan|سل حمدان|25.7789|56.28524|
pickup_musandam|Dibba|دبا|Wadi al Fahl|وادي الفحل|25.80556|56.31423|
pickup_musandam|Dibba|دبا|Al Khatm|الخطم|25.80807|56.30033|Al Khatam
pickup_musandam|Dibba|دبا|Al Arqub|العرقوب|25.81606|56.3069|Al Arkub
pickup_musandam|Dibba|دبا|Nawah|نوة|25.83488|56.32677|Nawwah
pickup_musandam|Dibba|دبا|Khawr Mala|خور معلى|25.80167|56.3483|
pickup_musandam|Dibba|دبا|Aqabat al Asu|عقبة العاسو|25.79593|56.22391|
pickup_musandam|Dibba|دبا|Sanat|سانات|25.81201|56.3609|
pickup_musandam|Dibba|دبا|Dass|دص|25.90587|56.39017|اد داس;Ad Duss;Al Duss
pickup_musandam|Dibba|دبا|Sall Khawr|سل خور|25.81853|56.3129|Sal Khawr
pickup_musandam|Dibba|دبا|Adas|عدس|25.85707|56.36594|Addas
pickup_musandam|Dibba|دبا|Dini|ديني|25.93584|56.40217|Al Dini
pickup_musandam|Dibba|دبا|Al Ghalil|الغليل|25.88422|56.34303|
pickup_musandam|Dibba|دبا|Al Khatm al Kabir|الخطم الكبير|25.87284|56.33937|
pickup_musandam|Dibba|دبا|Ras al Maqq|رأس المق|25.83885|56.34216|Ras al Aqq;Ras al Maq
pickup_musandam|Dibba|دبا|Al Mahla|المحلى|25.84234|56.32353|
pickup_musandam|Dibba|دبا|Dirah|ديرة|25.87092|56.20658|
pickup_musandam|Dibba|دبا|Al Hilah|الحيلة|25.87207|56.22456|
pickup_musandam|Dibba|دبا|Al Jawf|الجوف|25.85123|56.21007|
pickup_musandam|Dibba|دبا|Al Matan|المعطن|25.84181|56.20712|
pickup_musandam|Dibba|دبا|Wadi al Kawr|وادي الكور|25.83598|56.20403|
pickup_musandam|Dibba|دبا|Hanwah|حنوة|25.82917|56.21126|
pickup_musandam|Dibba|دبا|Al Ashkalah|الأشكلة|25.82438|56.21475|
pickup_musandam|Dibba|دبا|Majjah|مجة|25.83207|56.23731|
pickup_musandam|Dibba|دبا|Al Misaghrayn|المصغرين|25.81325|56.24301|
pickup_musandam|Dibba|دبا|Al Jannur|الجنور|25.79493|56.24053|
pickup_musandam|Dibba|دبا|Al Ghabinah|الغبينة|25.79172|56.21867|
pickup_musandam|Dibba|دبا|Bayn Aynayn|بين عينين|25.79672|56.19698|
pickup_musandam|Dibba|دبا|Hadbayn|حدبين|25.79339|56.19548|
pickup_musandam|Dibba|دبا|Al Hadabah|الحدبة|25.79714|56.18818|
pickup_musandam|Dibba|دبا|Salmat|سلمط|25.79017|56.19495|
pickup_musandam|Dibba|دبا|Ar Rakbah|الركبة|25.7875|56.20871|
pickup_musandam|Dibba|دبا|Waab Abdah|وعب عبدة|25.78|56.21401|
pickup_musandam|Dibba|دبا|Aqabat al Bawh|عقبة البوه|25.77544|56.21058|Aqbat al Bawh
pickup_musandam|Dibba|دبا|Aqabat as Sukhkham|عقبة الصخام|25.77726|56.19161|
pickup_musandam|Dibba|دبا|Al Aryam|الأريام|25.78674|56.23963|
pickup_musandam|Dibba|دبا|Tufayfat|طفيفات|25.7846|56.24088|
pickup_musandam|Dibba|دبا|Hawsar|حوسر|25.76955|56.24895|
pickup_musandam|Dibba|دبا|At Taffah|الطفة|25.76752|56.24242|
pickup_musandam|Dibba|دبا|Salyat al Jannur|سلية الجنور|25.77195|56.19338|
pickup_musandam|Dibba|دبا|Al Maqam|المقام|25.75462|56.2013|
pickup_musandam|Dibba|دبا|Marwa|مروى|25.75244|56.19813|
pickup_musandam|Dibba|دبا|Sall Habs|سل حبس|25.75364|56.17312|
pickup_musandam|Dibba|دبا|Al Qasdah|القصدة|25.76347|56.16871|
pickup_musandam|Dibba|دبا|Ar Ras|الراس|25.77892|56.17762|
pickup_musandam|Dibba|دبا|Ar Raf|الراف|25.78316|56.17689|
pickup_musandam|Dibba|دبا|Khartum al Bih|خرطوم البيح|25.79516|56.17454|
pickup_musandam|Dibba|دبا|Halq Wadi Ayni|حلق وادي عيني|25.81663|56.16322|
pickup_musandam|Dibba|دبا|Hafil|حفل|25.81689|56.18718|
pickup_musandam|Dibba|دبا|Al Jamiah|الجامعة|25.81683|56.15015|
pickup_musandam|Dibba|دبا|Al Mazluq|المزلوق|25.82149|56.14544|
pickup_musandam|Dibba|دبا|Mawrad Bani Zayd|مورد بني زيد|25.87356|56.17865|
pickup_musandam|Dibba|دبا|Zibat|زيبات|25.79415|56.17285|
pickup_musandam|Dibba|دبا|Al Muhayb al Ala|المحيب الأعلى|25.7446|56.26576|
pickup_musandam|Dibba|دبا|Batha al Fayq|بطحاء الفيق|25.71427|56.25167|
pickup_musandam|Dibba|دبا|Zahr al Qar|ظهر القار|25.69825|56.25458|
pickup_musandam|Dibba|دبا|Khabbat Sud|خبة سود|25.69547|56.25641|Khabbt Suwad
pickup_musandam|Dibba|دبا|Khabb ash Shamisi|خب الشامسي|25.6776|56.25059|
pickup_musandam|Dibba|دبا|At Tuwayyah|الطوية|25.67332|56.26454|
pickup_musandam|Dibba|دبا|Harat Bani Shamis|حارة بني شامس|25.6572|56.26759|
pickup_musandam|Dibba|دبا|Sayh al Jahamirah|سيح الجهامرة|25.65386|56.26032|
pickup_musandam|Dibba|دبا|Tawahiyah|تواهية|25.64233|56.26738|
pickup_musandam|Dibba|دبا|Ansur|أنصور|25.61366|56.25175|
pickup_musandam|Dibba|دبا|Sayh ad Dayr|سيح الدير|25.60754|56.26119|
pickup_musandam|Dibba|دبا|Al Muhyab as Sufli|المحيب السفلي|25.73009|56.24374|Al Mahyab
pickup_musandam|Dibba|دبا|Ghashash|غشش|25.71214|56.24993|
pickup_musandam|Dibba|دبا|Al Khandaq|الخندق|25.69524|56.23631|
pickup_musandam|Dibba|دبا|Al Kharf|الخرف|25.68862|56.23567|Al Kharaf
pickup_musandam|Dibba|دبا|Khabbat Hasnawah|خبة حسنوة|25.67328|56.24938|
pickup_musandam|Dibba|دبا|Al Bidi|البدي|25.67309|56.22031|
pickup_musandam|Dibba|دبا|Qurun as Sayd|قرون الصيد|25.65882|56.24686|
pickup_musandam|Dibba|دبا|Jiddat az Zurub|جدة الزروب|25.65171|56.22625|
pickup_musandam|Dibba|دبا|Lijazrah|ليجزرة|25.65411|56.24989|
pickup_musandam|Dibba|دبا|Jiddat al Latab|جدة اللتب|25.65041|56.23414|
pickup_musandam|Dibba|دبا|Qawr al Hatab|قور الحطب|25.64828|56.23604|
pickup_musandam|Dibba|دبا|Sayh al Hawami|سيح الحوامي|25.63887|56.24588|
pickup_musandam|Dibba|دبا|Al Maqta|المقطع|25.63504|56.24456|
pickup_musandam|Dibba|دبا|Al Hajir|الحاجر|25.63391|56.24844|
pickup_musandam|Dibba|دبا|Halq al Wadi|حلق الوادي|25.63286|56.24348|
pickup_musandam|Dibba|دبا|Al Haqimiyah|الحاقمية|25.63038|56.24121|
pickup_musandam|Dibba|دبا|Al Khabbah|الخبة|25.62593|56.2399|
pickup_musandam|Dibba|دبا|Aqabat al Misar|عقبة الميسار|25.65305|56.19408|
pickup_musandam|Dibba|دبا|As Sabban|الصبان|25.65581|56.21842|
pickup_musandam|Dibba|دبا|As Salul|السلول|25.6618|56.19778|
pickup_musandam|Dibba|دبا|Birah|بيره|25.66412|56.19395|
pickup_musandam|Dibba|دبا|Uqb as Sukham|عقب السخام|25.69989|56.19817|
pickup_musandam|Dibba|دبا|As Suhaylat|السهيلات|25.72178|56.22183|As Sihaylat;Sallah
pickup_musandam|Dibba|دبا|Sali|سلي|25.72973|56.20932|
pickup_musandam|Dibba|دبا|Ras al Haman|رأس الحمن|25.82869|56.29691|
pickup_musandam|Dibba|دبا|Al Manyur|المنيور|25.81931|56.26828|
pickup_musandam|Dibba|دبا|Bilayt|بليت|25.82014|56.27452|
pickup_musandam|Dibba|دبا|Ash Shahs|الشحس|25.82456|56.31638|
pickup_musandam|Dibba|دبا|Al Uqqah|العقة|25.81263|56.30801|
pickup_musandam|Dibba|دبا|Al Wuaybayn|الوعيبين|25.80965|56.30929|
pickup_musandam|Dibba|دبا|Az Zahirah|الظاهرة|25.80295|56.29769|
pickup_musandam|Dibba|دبا|Ar Ridam|الرضام|25.78924|56.31107|
pickup_musandam|Dibba|دبا|Idfan|إدفان|25.79336|56.31556|
pickup_musandam|Dibba|دبا|Jannur Bani Suqayr|جنور بني صقير|25.77779|56.26031|
pickup_musandam|Dibba|دبا|Sahbayn|صحبين|25.77102|56.26094|
pickup_musandam|Dibba|دبا|Al Hakil|الحكيل|25.76637|56.26041|
pickup_musandam|Dibba|دبا|Al Khilayw|الخليو|25.7518|56.27703|
pickup_musandam|Dibba|دبا|Ad Diyah|الدية|25.75132|56.2806|
pickup_musandam|Dibba|دبا|Dhanab al Jint|ذنب الجنت|25.75151|56.31048|
pickup_musandam|Dibba|دبا|Mihi|مهي|25.78112|56.32944|
pickup_musandam|Dibba|دبا|Waab Abdah|وعب عبدة|25.79759|56.32593|Wab Abdah
pickup_musandam|Dibba|دبا|Sayyar|سيار|25.80784|56.33677|
pickup_musandam|Dibba|دبا|Sall Minah|سل مينة|25.81222|56.35106|
pickup_musandam|Dibba|دبا|Al Maaqil|المعاقل|25.83275|56.31842|
pickup_musandam|Dibba|دبا|Qarn Bayyadi|قرن بياضي|25.84261|56.31915|
pickup_musandam|Dibba|دبا|Bayn al Iqab|بين العقاب|25.84429|56.31406|
pickup_musandam|Dibba|دبا|Qarn Bayyad Ulwi|قرن بياض علوي|25.83836|56.32926|
pickup_musandam|Dibba|دبا|Qarn Bayyad Sufli|قرن بياض سفلي|25.83941|56.33324|
pickup_musandam|Dibba|دبا|Ash Sharyah al Uqqah|الشرية العقة|25.8304|56.35614|Ash Sharyah al Aqqah
pickup_musandam|Dibba|دبا|Ash Shas|الشاص|25.84798|56.36866|
pickup_musandam|Dibba|دبا|Dhanab Aswad|ذنب أسود|25.86291|56.31658|
pickup_musandam|Dibba|دبا|Khatm al Bayt|خطم البيت|25.87101|56.32843|
pickup_musandam|Dibba|دبا|Al Baridah|الباردة|25.87217|56.34455|
pickup_musandam|Dibba|دبا|Al Watyah|الوطية|25.871|56.36665|
pickup_musandam|Dibba|دبا|Az Zahir|الظاهر|25.88555|56.35592|
pickup_musandam|Dibba|دبا|Al Qarn|القرن|25.90428|56.34182|
pickup_musandam|Dibba|دبا|Hakal|حكل|25.93526|56.39381|
pickup_musandam|Dibba|دبا|Sadwin|سدوين|25.8832|56.39951|
pickup_musandam|Dibba|دبا|Darrah|درة|25.87156|56.37915|
pickup_musandam|Dibba|دبا|Haffah Qadimah|حفة قديمة|25.75189|56.30135|
pickup_musandam|Dibba|دبا|Waab Arhab|وعب أرحب|25.80505|56.32375|
pickup_musandam|Dibba|دبا|Sahsah|صحصح|25.71184|56.17827|
pickup_musandam|Dibba|دبا|Salil||25.65722|56.18778|
pickup_musandam|Dibba|دبا|Khatr||25.66583|56.16639|
pickup_musandam|Dibba|دبا|Subtan||25.84389|56.24861|Sabtan
pickup_musandam|Dibba|دبا|Bayah||25.67444|56.26417|
pickup_musandam|Dibba|دبا|Arthaban||25.78255|56.31606|
pickup_musandam|Dibba|دبا|Lakayym||25.77083|56.26111|
pickup_musandam|Dibba|دبا|Sawt||25.6605|56.24948|
pickup_musandam|Dibba|دبا|Bayt Khawr||25.81139|56.31694|
pickup_musandam|Dibba|دبا|Bahar||25.75591|56.16996|Al Bahar;Al-Bahr
pickup_musandam|Bukha|بخاء|Bukha|بخاء|26.14107|56.15202|Bakhah;Bakha
pickup_musandam|Bukha|بخاء|Tibat|تيبات|26.07663|56.1044|Shibat;Tibba
pickup_musandam|Bukha|بخاء|Ghamda|غمضاء|26.11212|56.12665|Ghumdha;Ghumla;Ghamtha
pickup_musandam|Bukha|بخاء|Fadgha|فضغاء|26.12484|56.13233|Fadghah;Fudhra;Fudgha
pickup_musandam|Bukha|بخاء|Al Jari|الجري|26.21676|56.18495|Jirri;Jivi;Jiri
pickup_musandam|Bukha|بخاء|Al Jadi|الجادي|26.16358|56.17096|Jaal;Jadl;Jadi
pickup_musandam|Bukha|بخاء|Al Hillah al Ulwiyah|الحلة العلوية|26.10261|56.14217|
pickup_musandam|Bukha|بخاء|Al Qusaydat|القصيدات|26.07418|56.16536|
pickup_musandam|Bukha|بخاء|Hill al Gharbiyah|حل الغربية|26.17517|56.17779|Hil
pickup_musandam|Bukha|بخاء|Jiddah|جدة|26.10558|56.15525|Yidah
pickup_musandam|Bukha|بخاء|Fawfalah|فوفلة|26.10544|56.15091|
pickup_musandam|Bukha|بخاء|Sall Istam|سل إصطام|26.09026|56.16817|Sal Istam
pickup_musandam|Bukha|بخاء|Maydal|ميدل|26.09154|56.17032|Maidal
pickup_musandam|Bukha|بخاء|Al Harfiyah|الحرفية|26.13285|56.19199|
pickup_musandam|Bukha|بخاء|Wiab Ali|وعاب علي|26.12882|56.18489|
pickup_musandam|Bukha|بخاء|Ghubayb|غبيب|25.89911|56.18427|
pickup_musandam|Bukha|بخاء|Harf ad Daghafilah|حرف الدغافلة|26.05543|56.17449|
pickup_musandam|Bukha|بخاء|At Taburah|التبورة|26.09159|56.1744|Tabura
pickup_musandam|Bukha|بخاء|Sal|سال|25.93667|56.17222|Sall
pickup_musandam|Bukha|بخاء|Al Farayid|الفرايد|25.93359|56.19782|Khamid
pickup_musandam|Bukha|بخاء|Al Yusifiya|اليوسفية|26.13655|56.18773|
pickup_musandam|Bukha|بخاء|Arqabat|عرقبات|26.11967|56.18215|
pickup_musandam|Bukha|بخاء|Waab al Laff|وعب اللف|26.10263|56.14957|Waab al Lif;Wab al Laf
pickup_musandam|Bukha|بخاء|Al Arqub|العرقوب|26.12668|56.1837|Lawqaybawt
pickup_musandam|Bukha|بخاء|Ar Ramiyah|الرمية|26.12586|56.18681|Ar Ramyah;Ar Rammiyyah
pickup_musandam|Bukha|بخاء|Sall Dawrah|سل دورة|26.05706|56.10466|Sal Dora;Sal Dawrah
pickup_musandam|Bukha|بخاء|Safarid as Si|صفارد السي|25.99901|56.22165|
pickup_musandam|Bukha|بخاء|Ghashsh ar Rukayk|غش الركيك|25.93007|56.20056|Ghash ar Rikayk
pickup_musandam|Bukha|بخاء|Al Madrah|المدرة|25.9267|56.18664|Al Midrah
pickup_musandam|Bukha|بخاء|Al Waab|الوعب|25.93001|56.19287|
pickup_musandam|Bukha|بخاء|Lithyay|لثيي|25.93379|56.17505|
pickup_musandam|Bukha|بخاء|Lijayz|لعجيز|25.93746|56.17839|
pickup_musandam|Bukha|بخاء|Ras al Wahh|رأس الوح|25.98934|56.18747|
pickup_musandam|Bukha|بخاء|Hill ash Sharqiyah|حل الشرقية|26.18569|56.17753|
pickup_musandam|Bukha|بخاء|Ash Sharjah|الشرجة|26.13367|56.15132|
pickup_musandam|Bukha|بخاء|Midal al Fawqiyah|ميدل الفوقية|26.0869|56.16643|
pickup_musandam|Bukha|بخاء|Suwitah|سويتة|26.08383|56.14896|
pickup_musandam|Bukha|بخاء|Jiddat Shuayb|جدة شعيب|26.06557|56.16951|
pickup_musandam|Bukha|بخاء|Al Uqaybat|العقيبات|26.13291|56.18714|
pickup_musandam|Bukha|بخاء|Al Hillah al Hadriyah|الحلة الحدرية|26.1074|56.13236|
pickup_musandam|Bukha|بخاء|Ruhaybah||26.00806|56.20472|
pickup_musandam|Bukha|بخاء|Chashawfi||26.08139|56.16639|
pickup_musandam|Bukha|بخاء|Ar Rumayh||26.12083|56.18306|Al Ramayh
pickup_musandam|Bukha|بخاء|Al Muhram||26.06944|56.15556|
pickup_musandam|Madha|مدحاء|Madha al Jadidah|مدحاء الجديدة|25.28345|56.3328|Madha
pickup_musandam|Madha|مدحاء|As Saruj|الصاروج|25.2661|56.30917|
pickup_musandam|Madha|مدحاء|Sahna|صهنا|25.28608|56.30795|
pickup_musandam|Madha|مدحاء|Hajar Bani Humayd|حجر بني حميد|25.27252|56.24406|Hajar Bani Hamid;Hajar Bani Humaid
pickup_musandam|Madha|مدحاء|Al Ghunah|الغونة|25.26994|56.31425|Ghuna
pickup_musandam|Madha|مدحاء|Al Aridiyah|العارضية|25.2793|56.31645|
pickup_musandam|Madha|مدحاء|Zahir al Qasha|ظاهر القشع|25.27568|56.26042|
pickup_musandam|Madha|مدحاء|Al Hawrah|الحورة|25.30683|56.27442|
pickup_musandam|Madha|مدحاء|Al Qattarah|القطارة|25.30244|56.29675|
pickup_musandam|Madha|مدحاء|Ghallan al Ghizar|غلان الغزار|25.29915|56.2964|
pickup_musandam|Madha|مدحاء|Al Maksar|المكسر|25.26678|56.28978|
pickup_musandam|Madha|مدحاء|Ash Sharyah|الشرية|25.27085|56.31113|
pickup_musandam|Madha|مدحاء|Sad|سعد|25.26414|56.29426|Sid;Saad
pickup_musandam|Madha|مدحاء|Tawi Bint Rashid|طوي بنت راشد|25.26789|56.31609|
pickup_musandam|Madha|مدحاء|Shiab as Sahar|شعاب السحار|25.27326|56.33327|
pickup_musandam|Madha|مدحاء|Hadath|حداث|25.27108|56.32255|
pickup_musandam|Madha|مدحاء|Ad Dayir|الداير|25.27421|56.33368|
pickup_musandam|Madha|مدحاء|Al Anzar|الأنظار|25.27909|56.32669|
pickup_musandam|Madha|مدحاء|Al Hawami|الحوامي|25.27877|56.32323|
pickup_musandam|Madha|مدحاء|Al Harah|الحارة|25.27689|56.32159|
pickup_musandam|Madha|مدحاء|Zahir ash Shurah|ظاهر الشراة|25.27633|56.31704|
pickup_musandam|Madha|مدحاء|Zabyah|ظبية|25.28512|56.31063|
pickup_musandam|Madha|مدحاء|Shar ad Dar|شار الدار|25.29281|56.32971|
pickup_musandam|Madha|مدحاء|Al Jaradiyah|الجرادية|25.3035|56.35009|
pickup_musandam|Madha|مدحاء|Mishayhitan|مشيحطان|25.29671|56.34073|
pickup_musandam|Madha|مدحاء|At Taww|الطو|25.27237|56.24451|At Tawa
pickup_buraimi|Al Buraimi|البريمي|Mazari al Uqdah|مزارع العقدة|24.24111|55.84238|
pickup_buraimi|Al Buraimi|البريمي|Sara al Qadimah|صعراء القديمة|24.25|55.78389|Suwara;As Suara;Saarah;Suarah
pickup_buraimi|Al Buraimi|البريمي|Al Khadra al Jadidah|الخضراء الجديدة|24.26458|55.78992|
pickup_buraimi|Al Buraimi|البريمي|Thuqbat Umm ash Shatrayn|ثقبة أم الشطرين|24.28162|55.80149|
pickup_buraimi|Al Buraimi|البريمي|Umm ash Shatrayn|أم الشطرين|24.27568|55.79815|
pickup_buraimi|Al Buraimi|البريمي|Sayh Al Mazmi|سيح المازمي|24.27294|55.79197|
pickup_buraimi|Al Buraimi|البريمي|Sayh Aadir at Tinah|سيح أعاضير الطينة|24.26843|55.80451|
pickup_buraimi|Al Buraimi|البريمي|Nadd Qarn Jiham|ند قرن جهام|24.26406|55.77882|
pickup_buraimi|Al Buraimi|البريمي|Awd Bin Khanfur|عود بن خنفور|24.25775|55.76259|
pickup_buraimi|Al Buraimi|البريمي|Harat as Sur|حارة السور|24.25702|55.7711|
pickup_buraimi|Al Buraimi|البريمي|Awd al Bunniyah|عود البنية|24.25233|55.76241|Awd al Binayyah
pickup_buraimi|Al Buraimi|البريمي|Al Khadra al Qadimah|الخضراء القديمة|24.25536|55.78457|
pickup_buraimi|Al Buraimi|البريمي|Harat ar Rujaybat|حارة الرجيبات|24.25373|55.77|
pickup_buraimi|Al Buraimi|البريمي|Dar Hamayid|دار حمايد|24.27103|55.81426|
pickup_buraimi|Al Buraimi|البريمي|Sara al Jadidah|صعراء الجديدة|24.25204|55.80771|
pickup_buraimi|Al Buraimi|البريمي|Talan|طلعان|24.23018|55.80242|
pickup_buraimi|Al Buraimi|البريمي|Al Maqatirah|المقاطرة|24.24796|55.75993|
pickup_buraimi|Al Buraimi|البريمي|Hillat as Suq|حلة السوق|24.24067|55.76734|
pickup_buraimi|Al Buraimi|البريمي|Harat ash Shariah|حارة الشريعة|24.24626|55.78524|
pickup_buraimi|Al Buraimi|البريمي|Harat al Qaramitah||24.25583|55.77222|
pickup_buraimi|Al Buraimi|البريمي|Hamasah||24.23861|55.76778|
pickup_buraimi|Al Buraimi|البريمي|As Sarfanah|الصرفانة|24.13117|56.20065|
pickup_buraimi|Al Buraimi|البريمي|Qurayyah|قرية|24.01268|56.25294|Qaryah;Qarayyah
pickup_buraimi|Al Buraimi|البريمي|Midabbah|مضبة|24.08785|56.1169|
pickup_buraimi|Al Buraimi|البريمي|Kitnah|كتنه|24.13411|56.21603|Kitna
pickup_buraimi|Al Buraimi|البريمي|Al Hayl|الحيل|24.19996|56.22418|Hail
pickup_buraimi|Al Buraimi|البريمي|Al Hirim|الحريم|24.03288|56.21642|
pickup_buraimi|Al Buraimi|البريمي|Hafit|حفيت|23.98885|55.83227|
pickup_buraimi|Al Buraimi|البريمي|Al Fayyad|الفياض|24.03517|56.16067|
pickup_buraimi|Al Buraimi|البريمي|Ad Daqiq|الدقيق|24.09353|56.25518|
pickup_buraimi|Al Buraimi|البريمي|Ar Rabi|الرابي|24.20482|56.23308|Rabi
pickup_buraimi|Al Buraimi|البريمي|Wasit|واسط|24.20627|56.26786|
pickup_buraimi|Al Buraimi|البريمي|Wadi Ajran|وادي أجران|24.03403|56.17102|
pickup_buraimi|Al Buraimi|البريمي|Sayh Dar Hamayid|سيح دار حمايد|24.26189|55.81504|
pickup_buraimi|Al Buraimi|البريمي|Al Uqdah|العقدة|24.26771|55.86514|
pickup_buraimi|Al Buraimi|البريمي|Ghushabah|غشابة|24.28517|55.87895|عود مريخ
pickup_buraimi|Al Buraimi|البريمي|Qarn al Khunaysir|قرن الخنيسير|24.26428|55.88177|
pickup_buraimi|Al Buraimi|البريمي|As Sabkhah|الصبخة|23.99316|55.84839|
pickup_buraimi|Al Buraimi|البريمي|Al Ghubrah|الغبرة|23.836|55.94224|
pickup_buraimi|Al Buraimi|البريمي|Al Mufiyah|الموفية|23.80433|55.984|
pickup_buraimi|Al Buraimi|البريمي|Abu Nukhaylah|أبو نخيلة|23.99481|56.01987|
pickup_buraimi|Al Buraimi|البريمي|Ath Thayliyah|الثيلية|23.93353|56.0052|
pickup_buraimi|Al Buraimi|البريمي|Al Murjam|المرجام|23.99284|56.29887|
pickup_buraimi|Al Buraimi|البريمي|Al Ubaylah|العبيلة|23.99322|56.32259|
pickup_buraimi|Al Buraimi|البريمي|Al Mahruqah|المحروقة|23.97854|56.31356|
pickup_buraimi|Al Buraimi|البريمي|Al Ghurayfah|الغريفة|24.2304|55.81341|
pickup_buraimi|Al Buraimi|البريمي|Harat al Marajim|حارة المراجم|24.19946|56.26864|
pickup_buraimi|Al Buraimi|البريمي|Harat as Saadah|حارة السعادة|24.20675|56.26341|
pickup_buraimi|Al Buraimi|البريمي|Jubjubah|جبجبة|24.16263|56.28086|
pickup_buraimi|Al Buraimi|البريمي|Thayb|ثيب|24.08818|56.27486|
pickup_buraimi|Al Buraimi|البريمي|Hayl al Qubayr|حيل القبير|24.06683|56.28803|
pickup_buraimi|Al Buraimi|البريمي|Ash Shabakah|الشبكة|24.04267|56.2997|Ash Shabkah
pickup_buraimi|Al Buraimi|البريمي|As Sikawdi|السكودي|24.01756|56.25613|
pickup_buraimi|Al Buraimi|البريمي|At Talii|الطالعي|24.01666|56.28849|
pickup_buraimi|Al Buraimi|البريمي|Qarn ar Rissah|قرن الرسة|24.01501|56.3036|
pickup_buraimi|Al Buraimi|البريمي|Al Miqshab|المقشاب|24.00819|56.29831|
pickup_buraimi|Al Buraimi|البريمي|An Nashlah|النشلة|24.16861|56.17014|
pickup_buraimi|Al Buraimi|البريمي|As Sudayf|السديف|24.17243|56.22129|
pickup_buraimi|Al Buraimi|البريمي|Umm Jilaym|أم جليم|24.12163|56.23896|Um Jilaym
pickup_buraimi|Al Buraimi|البريمي|Al Jifayr|الجفير|24.0234|56.22806|
pickup_buraimi|Al Buraimi|البريمي|Al Jinaynir|الجنينير|24.01694|56.23931|
pickup_buraimi|Al Buraimi|البريمي|Huwayl ash Shami|حويل الشامي|24.13015|56.24149|الحويل
pickup_buraimi|Al Buraimi|البريمي|Al Fayy|الفي|24.02339|56.05569|Al Fay
pickup_buraimi|Al Buraimi|البريمي|Al Lasil|اللسيل|24.02297|56.08435|
pickup_buraimi|Al Buraimi|البريمي|Al Mialaqah|المعلقة|24.19849|56.20806|Al Milaqah
pickup_buraimi|Al Buraimi|البريمي|An Najad|النجاد|24.04476|56.17527|
pickup_buraimi|Al Buraimi|البريمي|An Niqayfah|النقيفة|24.03851|56.20406|
pickup_buraimi|Al Buraimi|البريمي|Bisharah|بشارة|24.10441|56.2409|
pickup_buraimi|Al Buraimi|البريمي|Sham|شام|24.04378|56.20115|
pickup_buraimi|Al Buraimi|البريمي|Hayl as Sirayhat|حيل السريحات|24.04272|56.19091|
pickup_buraimi|Al Buraimi|البريمي|Ridmah|رضمة|24.01766|56.19939|
pickup_buraimi|Al Buraimi|البريمي|Najd||24.05|56.16667|
pickup_buraimi|Al Buraimi|البريمي|Hisn Mazyad||24|55.98333|
pickup_buraimi|Al Buraimi|البريمي|Hasam||24.03333|56.1|
pickup_buraimi|Al Buraimi|البريمي|Harat al Qadi||24.24917|55.75889|
pickup_buraimi|Al Buraimi|البريمي|Bu Baqarah||23.9743|55.83044|Bu Baqara
pickup_buraimi|Al Buraimi|البريمي|Asjudi||24.01667|56.25|
pickup_buraimi|Al Buraimi|البريمي|Tawi Aqdah||24.25194|55.84806|
pickup_buraimi|Al Buraimi|البريمي|Gharbi Hafit||23.97403|55.84291|
pickup_buraimi|Mahdah|محضة|Sa|صاع|24.13093|56.0436|
pickup_buraimi|Mahdah|محضة|Harat al Matar|حارة المطار|24.40867|55.95986|
pickup_buraimi|Mahdah|محضة|Zab||24.55|55.98333|
pickup_buraimi|Mahdah|محضة|At Tawi|الطوي|24.38389|56.31186|
pickup_buraimi|Mahdah|محضة|As Sumayni|السميني|24.67615|55.91003|Sumayni
pickup_buraimi|Mahdah|محضة|As Sibakh|الصباخ|24.69307|56.16441|Al Khalw
pickup_buraimi|Mahdah|محضة|Ash Shuwaymirah|الشويمرة|24.37114|56.3263|Shuwaymirah;Ash Shiwaymrah
pickup_buraimi|Mahdah|محضة|Ash Shuwayhah|الشويهة|24.6284|56.07713|Shuwayhah
pickup_buraimi|Mahdah|محضة|Safwan|صفوان|24.56037|55.84158|
pickup_buraimi|Mahdah|محضة|Ar Ramthah|الرمثة|24.46545|56.06763|Rimthah
pickup_buraimi|Mahdah|محضة|Rayy|ري|24.65542|56.11735|Ray;Ar Rayy
pickup_buraimi|Mahdah|محضة|Qarn Quwayrah|قرن قويرة|24.42029|56.01598|
pickup_buraimi|Mahdah|محضة|An Nuwayy|النوي|24.49982|55.97068|Nuwai;Nuwa;Nawai-i;Nuway
pickup_buraimi|Mahdah|محضة|Al Mudayrah|المديرة|24.38545|56.04433|Mudayrah;Al Midayrah
pickup_buraimi|Mahdah|محضة|Masah|مصح|24.37233|56.0803|
pickup_buraimi|Mahdah|محضة|Al Malhah|الملحة|24.37475|56.04394|
pickup_buraimi|Mahdah|محضة|Al Khubbayn|الخبين|24.31027|56.13043|Kliatudh;Khotudh;Khatudh;Khafudh
pickup_buraimi|Mahdah|محضة|Kahal|كحل|24.44968|55.90973|Kahil
pickup_buraimi|Mahdah|محضة|Al Hayl|الحيل|24.55062|56.10199|Abud
pickup_buraimi|Mahdah|محضة|Al Hayl|الحيل|24.37609|56.31569|
pickup_buraimi|Mahdah|محضة|Wadi Hamad|وادي حمد|24.10602|56.1159|
pickup_buraimi|Mahdah|محضة|Hadf|حدف|24.79472|56.01111|Hadi
pickup_buraimi|Mahdah|محضة|Ad Daqiqah|الدقيقة|24.43696|56.05958|
pickup_buraimi|Mahdah|محضة|Az Zahir|الظاهر|24.30214|56.12877|Dhahr
pickup_buraimi|Mahdah|محضة|Dahir||24.48333|56.06667|Akbul;Aqbal
pickup_buraimi|Mahdah|محضة|Abu Qalah|أبو قلعة|24.40066|56.03493|Bugla;Buklah;Baqlah;Buqla
pickup_buraimi|Mahdah|محضة|Ash Shija|الشجاء|24.67205|56.0462|
pickup_buraimi|Mahdah|محضة|Sharm|شرم|24.50028|55.99|Sharam;Ash Sharm
pickup_buraimi|Mahdah|محضة|Ar Rufaysah|الرفيصة|24.44592|56.04276|
pickup_buraimi|Mahdah|محضة|Al Afrad|الأفراض|24.36137|56.04899|Lothera
pickup_buraimi|Mahdah|محضة|Al Usaylah|العسيلة|24.38186|56.04263|Al Asaylah
pickup_buraimi|Mahdah|محضة|Al Khadra al Qadimah|الخضراء القديمة|24.48329|56.06474|
pickup_buraimi|Mahdah|محضة|Al Khubayb|الخبيب|24.42375|56.05542|Lokhbeb
pickup_buraimi|Mahdah|محضة|Al Juwayf|الجويف|24.55089|56.10259|Al Juwaif
pickup_buraimi|Mahdah|محضة|Al Fayy|الفي|24.76221|56.1669|Al Fai;Al Fay
pickup_buraimi|Mahdah|محضة|Al Arhamiyah|العرهمية|24.61778|56.02693|Al Ahramiya
pickup_buraimi|Mahdah|محضة|Abul|عبول|24.43216|56.04739|Abal
pickup_buraimi|Mahdah|محضة|As Sanadil|السنادل|24.81251|56.02669|Sinadil
pickup_buraimi|Mahdah|محضة|Abu Badi|أبو بادي|24.83542|55.95934|
pickup_buraimi|Mahdah|محضة|Al Musaydirah|المصيدرة|24.35917|55.99708|
pickup_buraimi|Mahdah|محضة|Az Zurub|الزروب|24.21224|55.97483|
pickup_buraimi|Mahdah|محضة|As Sudiyah|السودية|24.55327|56.15283|
pickup_buraimi|Mahdah|محضة|At Tuwayyah|الطوية|24.75106|56.1803|
pickup_buraimi|Mahdah|محضة|Al Midayli|المديلي|24.62866|56.01198|
pickup_buraimi|Mahdah|محضة|Shaghab|شغب|24.91066|56.02885|
pickup_buraimi|Mahdah|محضة|Al Mayd|الميد|24.75624|56.17978|
pickup_buraimi|Mahdah|محضة|Al Junaynah|الجنينة|24.73437|55.94649|Al Jinaynah
pickup_buraimi|Mahdah|محضة|Tawi Mishashah|طوي مششة|24.6673|55.93467|
pickup_buraimi|Mahdah|محضة|Al Qutayt|القتيت|24.6695|55.92529|Al Qitayt
pickup_buraimi|Mahdah|محضة|Al Ghalayil|الغلايل|24.65636|55.94782|
pickup_buraimi|Mahdah|محضة|Haza az Zabi|هزع الظبي|24.67587|55.84659|
pickup_buraimi|Mahdah|محضة|Al Qayiyah|القيعية|24.64574|55.99034|
pickup_buraimi|Mahdah|محضة|Al Jafarin|الجفارين|24.61213|55.81811|
pickup_buraimi|Mahdah|محضة|Unayq|عنيق|24.58451|55.93862|Inayq
pickup_buraimi|Mahdah|محضة|Al Uwaynah|العوينة|24.56471|55.98573|
pickup_buraimi|Mahdah|محضة|Khashim adh Dhib|خشيم الذيب|24.57837|55.87469|
pickup_buraimi|Mahdah|محضة|Ar Rawdah|الروضة|24.96014|55.8657|
pickup_buraimi|Mahdah|محضة|Al Murayjil|المريجيل|24.94809|55.87068|
pickup_buraimi|Mahdah|محضة|Sayh al Madam|سيح المدام|24.90461|55.81605|
pickup_buraimi|Mahdah|محضة|Al Ushaykhirah|الأشيخرة|24.87255|55.97729|Al Ashaykhrah
pickup_buraimi|Mahdah|محضة|Ar Rawdah|الروضة|24.89846|55.8599|
pickup_buraimi|Mahdah|محضة|Qurun Basitah|قرون باسطة|24.33019|55.84841|
pickup_buraimi|Mahdah|محضة|Al Malawi|الملاوي|24.37897|55.90919|
pickup_buraimi|Mahdah|محضة|Madil|مدل|24.37223|55.91985|Midil
pickup_buraimi|Mahdah|محضة|Ar Rufaysah|الرفيصة|24.34715|55.90055|
pickup_buraimi|Mahdah|محضة|Al Mukhtabiyah|المختبية|24.43255|55.95388|Al Mukhtibyah
pickup_buraimi|Mahdah|محضة|Al Juzayrah|الجزيرة|24.34903|55.95772|Al Jizayyarh
pickup_buraimi|Mahdah|محضة|Al Hajir|الحاجر|24.3912|56.3069|
pickup_buraimi|Mahdah|محضة|Al Mazraiyah|المزرعية|24.38052|56.31027|
pickup_buraimi|Mahdah|محضة|Al Aqrabiyah|العقربية|24.37326|56.3295|
pickup_buraimi|Mahdah|محضة|Hayl Limshak|حيل لمشاك|24.37891|56.32709|
pickup_buraimi|Mahdah|محضة|Al Muhaydith|المحيدث|24.38956|56.30871|
pickup_buraimi|Mahdah|محضة|Az Zahir|الظاهر|24.38848|56.30746|
pickup_buraimi|Mahdah|محضة|Al Buwaydah|البويضة|24.45604|56.05754|
pickup_buraimi|Mahdah|محضة|Al Jazirah|الجزيرة|24.44341|56.00808|
pickup_buraimi|Mahdah|محضة|Haywan|حيوان|24.38456|56.04363|
pickup_buraimi|Mahdah|محضة|Ad Duwayhiyah|الضويحية|24.37903|56.04293|
pickup_buraimi|Mahdah|محضة|Al Muhaysin|المحيسن|24.34055|56.01024|
pickup_buraimi|Mahdah|محضة|Al Harah|الحارة|24.35095|56.05318|
pickup_buraimi|Mahdah|محضة|Al Khadra al Jadidah|الخضراء الجديدة|24.47953|56.06163|
pickup_buraimi|Mahdah|محضة|Al Jazirah|الجزيرة|24.32007|56.15049|
pickup_buraimi|Mahdah|محضة|Al Ilal|العلعال|24.28296|56.12536|
pickup_buraimi|Mahdah|محضة|Al Uqayr|العقير|24.2743|56.1372|Al Iqayr
pickup_buraimi|Mahdah|محضة|Al Huwayl|الحويل|24.28782|56.12087|
pickup_buraimi|Mahdah|محضة|Al Ghayl|الغيل|24.26579|56.14537|
pickup_buraimi|Mahdah|محضة|Sayh at Tabbah|سيح التبة|24.48865|56.07199|
pickup_buraimi|Mahdah|محضة|Al Uqaydah|العقيدة|24.23882|55.96829|Al Iqaydah
pickup_buraimi|Mahdah|محضة|Khatm as Sawad|ختم السواد|24.22284|55.96133|
pickup_buraimi|Mahdah|محضة|Al Muallaqah|المعلقة|24.14673|55.99943|
pickup_buraimi|Mahdah|محضة|Himaydah|حميضة|24.24077|56.09442|
pickup_buraimi|Mahdah|محضة|Al Ibaylah|العبيلة|24.21666|56.16911|
pickup_buraimi|Mahdah|محضة|Az Zahir|الظهير|24.73527|56.17753|
pickup_buraimi|Mahdah|محضة|At Tirayrihah|الطريريحة|24.22827|56.19053|
pickup_buraimi|Mahdah|محضة|Wadi Himaydah|وادي حميضة|24.23825|56.10232|
pickup_buraimi|Mahdah|محضة|Raddat Sa|ردة صاع|24.08413|56.05416|
pickup_buraimi|Mahdah|محضة|Umm al Hasin|أم الحاصن|24.5434|56.11097|
pickup_buraimi|Mahdah|محضة|Al Bun|البون|24.71353|56.16182|
pickup_buraimi|Mahdah|محضة|Al Jaylat|الجيلات|24.1339|56.08908|
pickup_buraimi|Mahdah|محضة|Az Zam|الزام|24.62434|56.20845|
pickup_buraimi|Mahdah|محضة|As Sadrat|السدرات|24.74333|56.17111|
pickup_buraimi|Mahdah|محضة|Ad Dainah|الضعينة|24.6431|56.15431|
pickup_buraimi|Mahdah|محضة|Al Arasim|العراسم|24.5213|56.06642|
pickup_buraimi|Mahdah|محضة|Al Ghidayyir|الغدير|24.22734|56.13853|
pickup_buraimi|Mahdah|محضة|Al Karbi ash Sharqiyah|الكربي الشرقية|24.71947|56.1804|Al-Karbi
pickup_buraimi|Mahdah|محضة|Al Karbi al Gharbiyah|الكربي الغربية|24.72203|56.18354|
pickup_buraimi|Mahdah|محضة|Al Makhshami|المخشمي|24.23981|56.16692|
pickup_buraimi|Mahdah|محضة|Al Mazra|المزرع|24.65352|56.12598|
pickup_buraimi|Mahdah|محضة|Al Muzayra|المزيرع|24.55732|56.12737|Al Mazayra
pickup_buraimi|Mahdah|محضة|Al Widayy|الودي|24.70391|56.18071|Al Widay
pickup_buraimi|Mahdah|محضة|Shik|شيك|24.18004|56.07057|
pickup_buraimi|Mahdah|محضة|Raddat Shu|ردة شوع|24.08323|56.07051|
pickup_buraimi|Mahdah|محضة|Raddat al Arfaj|ردة العرفج|24.13394|56.05824|
pickup_buraimi|Mahdah|محضة|Al Lutayfah|اللطيفة|24.15081|56.01205|
pickup_buraimi|Mahdah|محضة|Al Wadiyayn|الواديين|24.28273|55.96832|
pickup_buraimi|Mahdah|محضة|Al Khatwah|الخطوة|24.31673|56.12588|
pickup_buraimi|Mahdah|محضة|Zuwayhir||24.38333|56.03333|
pickup_buraimi|Mahdah|محضة|Al Karbi||24.75167|56.17889|
pickup_buraimi|Mahdah|محضة|Bani Kab||24.53333|56.08333|Al Hothera
pickup_buraimi|Mahdah|محضة|Al Ubaylah||24.26494|56.16061|Ubaylah;Abailah
pickup_buraimi|Mahdah|محضة|Al Ashqar||24.31564|56.12908|Lishgar
pickup_buraimi|Mahdah|محضة|Zghiu||24.56444|55.98528|
pickup_buraimi|Mahdah|محضة|Tawi Ubayd||24.37139|55.92444|
pickup_buraimi|Mahdah|محضة|Wadiyayn||24.24861|55.95972|
pickup_buraimi|Mahdah|محضة|Malaqat||24.18886|55.97938|
pickup_buraimi|Mahdah|محضة|As Saaf||24.75833|56.17361|
pickup_buraimi|As Sunaynah|السنينة|As Sunaynah|السنينة|23.6065|55.95448|Al Sinainah;Al Sunaynah;Sunainah;Sunaynah
pickup_buraimi|As Sunaynah|السنينة|Ar Rihani|الريحاني|23.62087|55.95415|Rihani
pickup_buraimi|As Sunaynah|السنينة|Al Qabil|القابل|23.94125|55.82079|
pickup_buraimi|As Sunaynah|السنينة|Al Harmuzi|الهرموزي|23.60383|55.92923|Al Harmouzi
pickup_buraimi|As Sunaynah|السنينة|Ayn al Hulwah|عين الحلوة|23.83079|55.7674|
pickup_buraimi|As Sunaynah|السنينة|As Sallahiyah|السلاحية|23.78702|55.88248|
pickup_buraimi|As Sunaynah|السنينة|Al Khabb|الخب|23.91309|55.88174|Al Khab
pickup_buraimi|As Sunaynah|السنينة|Qurayh|قريح|23.81351|55.93271|
pickup_buraimi|As Sunaynah|السنينة|Al Mazari|المزارع|23.7697|55.88951|
pickup_buraimi|As Sunaynah|السنينة|Al Multaqa|الملتقى|23.52497|55.99901|
pickup_buraimi|As Sunaynah|السنينة|Huraymah|هريمة|23.57787|55.95174|Hiraymah
pickup_buraimi|As Sunaynah|السنينة|Al Uwaydah|العويدة|23.58143|55.98798|Al Iwaydah
pickup_buraimi|As Sunaynah|السنينة|Ar Raki|الراكي|23.58959|55.95996|
pickup_buraimi|As Sunaynah|السنينة|Al Buhaysah|البحيصة|23.61917|55.94582|
pickup_buraimi|As Sunaynah|السنينة|Ad Dathur|الدعثور|23.63348|55.96437|
pickup_buraimi|As Sunaynah|السنينة|Al Manazil|المنازل|23.65201|55.95656|
pickup_buraimi|As Sunaynah|السنينة|Falaj al Buzayli|فلج البزيلي|23.52843|56.03072|
pickup_buraimi|As Sunaynah|السنينة|Aswad|أسود|23.50581|56.00433|
pickup_buraimi|As Sunaynah|السنينة|Hulaybah|حليبة|23.51013|56.02177|
pickup_dakhiliyah|Nizwa|نزوى|Tawi an Nisf|طوي النصف|22.91602|57.72511|
pickup_dakhiliyah|Nizwa|نزوى|Ash Shurayjat|الشريجات|22.97379|57.55406|
pickup_dakhiliyah|Nizwa|نزوى|Karsha|كرشاء|22.82697|57.54554|Karshah;Kirshah
pickup_dakhiliyah|Nizwa|نزوى|Al Katibiyah|الكاتبية|22.96144|57.53144|
pickup_dakhiliyah|Nizwa|نزوى|Raddat Albu Said|ردة البوسعيد|22.86084|57.52216|Jill ar Raddah
pickup_dakhiliyah|Nizwa|نزوى|Jahfan|جحفان|22.96128|57.55166|
pickup_dakhiliyah|Nizwa|نزوى|Ghubrat Nizwa|غبرة نزوى|22.96784|57.54688|Ghabrah;Ghabarah
pickup_dakhiliyah|Nizwa|نزوى|Farq|فرق|22.88171|57.53059|Fary;Firq
pickup_dakhiliyah|Nizwa|نزوى|Al Janah|الجناة|22.94232|57.53447|
pickup_dakhiliyah|Nizwa|نزوى|Al Ghafatayn|الغافتين|22.96614|57.53752|
pickup_dakhiliyah|Nizwa|نزوى|Marfa Daris|مرفع دارس|22.97051|57.54148|
pickup_dakhiliyah|Nizwa|نزوى|Wadi Sumayt|وادي سميط|22.99921|57.55501|
pickup_dakhiliyah|Nizwa|نزوى|Al Maddah|المدة|22.95446|57.52452|
pickup_dakhiliyah|Nizwa|نزوى|Ar Ruwayshiyah|الرويشية|22.9479|57.52468|
pickup_dakhiliyah|Nizwa|نزوى|As Saqriyah|الصقرية|22.93841|57.52513|
pickup_dakhiliyah|Nizwa|نزوى|Al Ghantaq|الغنتق|22.93705|57.51186|
pickup_dakhiliyah|Nizwa|نزوى|Harat al Wadi|حارة الوادي|22.93719|57.53646|
pickup_dakhiliyah|Nizwa|نزوى|Saal|سعال|22.93379|57.53526|
pickup_dakhiliyah|Nizwa|نزوى|Al Aqr|العقر|22.92885|57.53991|Al Aqur
pickup_dakhiliyah|Nizwa|نزوى|Hayy al Ayn|حي العين|22.91998|57.5201|
pickup_dakhiliyah|Nizwa|نزوى|Ghaf ash Shaykh|غاف الشيخ|22.90419|57.52528|
pickup_dakhiliyah|Nizwa|نزوى|Al Jall|الجل|22.86963|57.52471|Al Jil
pickup_dakhiliyah|Nizwa|نزوى|Hayl Farq|حيل فرق|22.85764|57.54954|
pickup_dakhiliyah|Nizwa|نزوى|Hayy at Turath al Janubi|حي التراث الجنوبي|22.89037|57.59356|
pickup_dakhiliyah|Nizwa|نزوى|Hayy at Turath ash Shamali|حي التراث الشمالي|22.90785|57.57656|
pickup_dakhiliyah|Nizwa|نزوى|Al Khazinah|الخزينة|22.92994|57.6827|
pickup_dakhiliyah|Nizwa|نزوى|Hillat as Suq|حلة السوق|22.92425|57.6732|
pickup_dakhiliyah|Nizwa|نزوى|Hillat ash Shariah|حلة الشريعة|22.92104|57.66286|
pickup_dakhiliyah|Nizwa|نزوى|Fuluj Sayghah||22.95|57.53333|
pickup_dakhiliyah|Nizwa|نزوى|Al Wasit|الواسط|22.94139|57.59289|
pickup_dakhiliyah|Nizwa|نزوى|Taymisa|طيمساء|22.85572|57.4653|
pickup_dakhiliyah|Nizwa|نزوى|Tawi Sadah|طوي سعدة|22.9521|57.67224|
pickup_dakhiliyah|Nizwa|نزوى|Tanuf|تنوف|23.05113|57.46398|
pickup_dakhiliyah|Nizwa|نزوى|Ar Rawdah|الروضة|23.05917|57.44169|
pickup_dakhiliyah|Nizwa|نزوى|Al Mutamar|المعتمر|22.7727|57.4808|Matamar;Mutamar;Al Mutamur
pickup_dakhiliyah|Nizwa|نزوى|Al Mudaybi|المضيبي|22.7844|57.43913|
pickup_dakhiliyah|Nizwa|نزوى|Al Muaydin|المعيدن|22.99275|57.67347|Muaydin
pickup_dakhiliyah|Nizwa|نزوى|Misfat Ash Shirayqiyin|مسفاة الشريقيين|22.95381|57.65721|
pickup_dakhiliyah|Nizwa|نزوى|Al Muaymir|المعيمير|22.81395|57.53041|
pickup_dakhiliyah|Nizwa|نزوى|Kamah|كمة|23.01618|57.53198|
pickup_dakhiliyah|Nizwa|نزوى|Ghubrat Tanuf|غبرة تنوف|23.05575|57.3965|
pickup_dakhiliyah|Nizwa|نزوى|Al Fathi|الفتحي|22.77686|57.5115|
pickup_dakhiliyah|Nizwa|نزوى|Birkat al Mawz|بركة الموز|22.9173|57.66983|Birkat al Mauz;Birkat di Moz
pickup_dakhiliyah|Nizwa|نزوى|Tawi al Mahduthah|طوي المحدوثة|23.0649|57.37248|
pickup_dakhiliyah|Nizwa|نزوى|Hayy as Sad|حي السعد|23.02186|57.3948|
pickup_dakhiliyah|Nizwa|نزوى|Al Khamri|الخمري|23.01181|57.49428|
pickup_dakhiliyah|Nizwa|نزوى|Qarn al Muallam|قرن المعلم|23.04384|57.49066|Qarn al Maallam
pickup_dakhiliyah|Nizwa|نزوى|Tawi ad Daliah|طوي الضليعة|23.04907|57.47939|
pickup_dakhiliyah|Nizwa|نزوى|As Salal|الصلل|23.05158|57.47122|
pickup_dakhiliyah|Nizwa|نزوى|Az Zahir|الظاهر|23.06678|57.47092|
pickup_dakhiliyah|Nizwa|نزوى|Al Maraghah|المراغة|23.05815|57.44614|
pickup_dakhiliyah|Nizwa|نزوى|Tawi al Ghanimah|طوي الغنيمة|23.05352|57.43588|
pickup_dakhiliyah|Nizwa|نزوى|Tawi al Arus|طوي العروس|23.05014|57.43433|
pickup_dakhiliyah|Nizwa|نزوى|Tawi al Mahakkah|طوي المهكة|23.0457|57.43593|
pickup_dakhiliyah|Nizwa|نزوى|Al Jarwah|الجروة|23.05091|57.43146|
pickup_dakhiliyah|Nizwa|نزوى|Tawi al Lathlah|طوي اللثلة|23.06|57.43338|
pickup_dakhiliyah|Nizwa|نزوى|Tawi al Quwayrah|طوي القويرة|23.06019|57.41969|
pickup_dakhiliyah|Nizwa|نزوى|Tawi Qawqaw|طوي قوقو|23.0592|57.4083|
pickup_dakhiliyah|Nizwa|نزوى|Tawi ar Rudaydah|طوي الرديدة|23.06048|57.39946|
pickup_dakhiliyah|Nizwa|نزوى|Tawi Sayf|طوي سيف|23.04374|57.42296|
pickup_dakhiliyah|Nizwa|نزوى|Tawi al Buwayridah|طوي البويردة|23.05606|57.40594|
pickup_dakhiliyah|Nizwa|نزوى|Tawi al Khati|طوي الخاطي|23.05761|57.38512|
pickup_dakhiliyah|Nizwa|نزوى|Wadi Musalla|وادي مصلى|23.05871|57.38408|
pickup_dakhiliyah|Nizwa|نزوى|Tawi ar Rissah|طوي الرسة|23.06209|57.38339|
pickup_dakhiliyah|Nizwa|نزوى|Tawi al Qarn|طوي القرن|23.06346|57.38554|
pickup_dakhiliyah|Nizwa|نزوى|Tawi al Jazam|طوي الجزم|23.06199|57.38859|
pickup_dakhiliyah|Nizwa|نزوى|As Suwayhiriyah|السويحرية|23.04113|57.50859|
pickup_dakhiliyah|Nizwa|نزوى|Al Mudayfi|المديفي|23.02067|57.52183|
pickup_dakhiliyah|Nizwa|نزوى|Qusaybat al Mudaybi|قصيبة المضيبي|22.77189|57.44507|
pickup_dakhiliyah|Nizwa|نزوى|Khumaylah|خميلة|22.82049|57.40039|Khimaylah
pickup_dakhiliyah|Nizwa|نزوى|Wadi al Maalif|وادي المعالف|22.93959|57.44757|
pickup_dakhiliyah|Nizwa|نزوى|Likhshayshat|لخشيشات|22.88058|57.67909|
pickup_dakhiliyah|Nizwa|نزوى|Luqsays|لقصيص|22.89604|57.68972|
pickup_dakhiliyah|Nizwa|نزوى|Luwaynah|لعوينة|22.92702|57.64941|
pickup_dakhiliyah|Nizwa|نزوى|Al Abyad||23.02097|57.52819|
pickup_dakhiliyah|Bahla|بهلاء|Bahla|بهلاء|22.97886|57.3047|Bahlah
pickup_dakhiliyah|Bahla|بهلاء|Wihi al Murr|ويهي المر|22.95094|57.26701|
pickup_dakhiliyah|Bahla|بهلاء|Jimah|جماح|22.94071|57.27381|
pickup_dakhiliyah|Bahla|بهلاء|Al Janah|الجناه|22.99599|57.14089|
pickup_dakhiliyah|Bahla|بهلاء|Al Jaylah|الجيلة|22.96748|57.29244|
pickup_dakhiliyah|Bahla|بهلاء|Baqlat|بقلات|22.99685|57.30937|
pickup_dakhiliyah|Bahla|بهلاء|Ghubrat Bahla|غبرة بهلاء|22.98995|57.30418|
pickup_dakhiliyah|Bahla|بهلاء|Al Mamurah|المعمورة|22.99732|57.32164|
pickup_dakhiliyah|Bahla|بهلاء|Ilayat Bahla|علاية بهلاء|22.9808|57.29841|
pickup_dakhiliyah|Bahla|بهلاء|Al Khadra|الخضراء|22.97|57.29533|
pickup_dakhiliyah|Bahla|بهلاء|Al Ghaf|الغاف|22.97212|57.29949|
pickup_dakhiliyah|Bahla|بهلاء|Al Farraj|الفراج|22.96752|57.29941|
pickup_dakhiliyah|Bahla|بهلاء|Al Aqr|العقر|22.96373|57.30188|Al Aqur
pickup_dakhiliyah|Bahla|بهلاء|Sufalat Bahla|سفالة بهلاء|22.95679|57.3034|
pickup_dakhiliyah|Bahla|بهلاء|An Nadwah|الندوة|22.96467|57.29626|
pickup_dakhiliyah|Bahla|بهلاء|Jaylat ash Shuyukh|جيلة الشيوخ|22.95924|57.28916|
pickup_dakhiliyah|Bahla|بهلاء|Al Mustaghfar|المستغفر|22.95183|57.283|
pickup_dakhiliyah|Bahla|بهلاء|Al Kharm|الخرم|22.9409|57.28161|Al Khurm
pickup_dakhiliyah|Bahla|بهلاء|Qurtah||22.95|57.28333|
pickup_dakhiliyah|Bahla|بهلاء|Al Hamra||22.96667|57.3|Hamra;Hamrah
pickup_dakhiliyah|Bahla|بهلاء|Al Wadim|الوديم|22.66802|57.34863|
pickup_dakhiliyah|Bahla|بهلاء|Sint|سنت|23.13908|57.08768|
pickup_dakhiliyah|Bahla|بهلاء|Sayfam|سيفم|22.972|57.13271|
pickup_dakhiliyah|Bahla|بهلاء|Al Wadi as Safil|الوادي السافل|23.0585|57.12574|
pickup_dakhiliyah|Bahla|بهلاء|An Natalah|النطالة|22.91186|57.25273|
pickup_dakhiliyah|Bahla|بهلاء|Al Madri|المدري|22.67988|57.26796|
pickup_dakhiliyah|Bahla|بهلاء|Al Mamur|المعمور|22.62682|57.31222|Mamur
pickup_dakhiliyah|Bahla|بهلاء|Mabis|مابص|23.05803|56.99467|Mabas
pickup_dakhiliyah|Bahla|بهلاء|Jabrin|جبرين|22.92349|57.25121|
pickup_dakhiliyah|Bahla|بهلاء|Ghamar|غمر|23.08362|57.28102|Ghumar
pickup_dakhiliyah|Bahla|بهلاء|Al Fulayj|الفليج|22.66366|57.35919|Fulayy;Falai;Fulayj;Al Filayj
pickup_dakhiliyah|Bahla|بهلاء|Fall|فل|22.67682|57.28992|Fil;Fill;Fal
pickup_dakhiliyah|Bahla|بهلاء|Dann|دن|23.07053|56.96095|Dan
pickup_dakhiliyah|Bahla|بهلاء|Bisya|بسياء|22.72785|57.24534|Bisiyai;Bisyah
pickup_dakhiliyah|Bahla|بهلاء|Bilad Sayt|بلاد سيت|23.06511|57.26585|
pickup_dakhiliyah|Bahla|بهلاء|Qana|قنا|23.18513|57.01808|Al Qunnah
pickup_dakhiliyah|Bahla|بهلاء|Al Habbi|الحبي|22.6475|57.33815|
pickup_dakhiliyah|Bahla|بهلاء|Al Ghafat|الغافات|22.9869|57.1479|Ghafat
pickup_dakhiliyah|Bahla|بهلاء|Al Wadi al Ala|الوادي الأعلى|23.07165|57.12781|
pickup_dakhiliyah|Bahla|بهلاء|Manzub|منزوب|23.1706|57.01234|Mazub
pickup_dakhiliyah|Bahla|بهلاء|Sant|صنت|23.10675|57.07045|
pickup_dakhiliyah|Bahla|بهلاء|Nadan|نادان|23.0667|57.03363|
pickup_dakhiliyah|Bahla|بهلاء|Sayh al Maashi|سيح المعاشي|23.04994|56.94519|
pickup_dakhiliyah|Bahla|بهلاء|Al Buwayda|البويضا|23.01204|56.95827|
pickup_dakhiliyah|Bahla|بهلاء|Lirayja|لعريجا|23.05938|56.98244|
pickup_dakhiliyah|Bahla|بهلاء|Al Khumayrah|الخميرة|23.17182|56.98259|
pickup_dakhiliyah|Bahla|بهلاء|Ghumayir|غمير|23.00812|56.997|Ghimayr
pickup_dakhiliyah|Bahla|بهلاء|Kassaw Habsh|كساو هبش|23.17416|57.03379|
pickup_dakhiliyah|Bahla|بهلاء|Al Ghuwayl|الغويل|23.16706|57.05523|
pickup_dakhiliyah|Bahla|بهلاء|Dar al Qalt|دار القلت|23.16288|57.0902|
pickup_dakhiliyah|Bahla|بهلاء|Ar Rahbah|الرحبة|23.169|57.10143|
pickup_dakhiliyah|Bahla|بهلاء|Al Mahaffah|المحفة|23.15237|57.05917|
pickup_dakhiliyah|Bahla|بهلاء|Shidayt|شديت|23.10368|57.05022|
pickup_dakhiliyah|Bahla|بهلاء|Najd|نجد|23.02828|57.0334|
pickup_dakhiliyah|Bahla|بهلاء|Ad Dar|الدار|23.04567|57.09289|
pickup_dakhiliyah|Bahla|بهلاء|Sharjat al Makharim|شرجة المخاريم|23.0067|57.12694|
pickup_dakhiliyah|Bahla|بهلاء|Huwayjir al Qila|حويجر القلع|23.00354|57.13597|
pickup_dakhiliyah|Bahla|بهلاء|At Tuwayyah|الطوية|23.03812|57.1187|
pickup_dakhiliyah|Bahla|بهلاء|An Nahdah|النهضة|23.07558|57.27475|
pickup_dakhiliyah|Bahla|بهلاء|Al Batha|البطحاء|23.03296|57.2679|
pickup_dakhiliyah|Bahla|بهلاء|Kayd|كيد|23.02394|57.29546|
pickup_dakhiliyah|Bahla|بهلاء|Wadi al Hamdat|وادي الحمدات|23.01455|57.31987|
pickup_dakhiliyah|Bahla|بهلاء|Tawi ar Rub|طوي الربع|23.00345|57.35485|
pickup_dakhiliyah|Bahla|بهلاء|Dhuwaybiyah|ذويبية|22.80848|56.98178|Dhuwaybyah
pickup_dakhiliyah|Bahla|بهلاء|Qarn Maran|قرن مران|22.81876|56.97703|
pickup_dakhiliyah|Bahla|بهلاء|Ash Sharfah|الشرفة|22.84227|56.95337|
pickup_dakhiliyah|Bahla|بهلاء|Butwaynah|بطوينة|22.86146|56.9255|
pickup_dakhiliyah|Bahla|بهلاء|Kahaf|كهاف|22.9108|56.94802|
pickup_dakhiliyah|Bahla|بهلاء|Hafr|حفر|22.66671|56.84323|
pickup_dakhiliyah|Bahla|بهلاء|Tabaqah|طباقة|22.62705|56.87575|
pickup_dakhiliyah|Bahla|بهلاء|Masih|مسيح|22.5436|56.85179|
pickup_dakhiliyah|Bahla|بهلاء|Shabkah|شبكة|22.52528|56.94124|
pickup_dakhiliyah|Bahla|بهلاء|Al Asil|العسيل|22.57715|56.93187|Al Usayl
pickup_dakhiliyah|Bahla|بهلاء|Ash Shuwayi|الشويعي|22.60282|56.89639|
pickup_dakhiliyah|Bahla|بهلاء|Bu Thufar|بو ثفار|22.7029|56.90193|
pickup_dakhiliyah|Bahla|بهلاء|Al Urf|العرف|22.4734|56.8115|
pickup_dakhiliyah|Bahla|بهلاء|Abu Tihal|أبو طحال|22.39734|56.81573|
pickup_dakhiliyah|Bahla|بهلاء|Sayh al Arad|سيح العراد|22.40288|56.84969|
pickup_dakhiliyah|Bahla|بهلاء|Uwayfiyah|عويفية|22.28074|56.96164|Uwayfyah
pickup_dakhiliyah|Bahla|بهلاء|Sayh ar Rawl|سيح الرول|22.97318|57.05635|
pickup_dakhiliyah|Bahla|بهلاء|Al Uqayr|العقير|22.97901|57.13599|Al Iqayr
pickup_dakhiliyah|Bahla|بهلاء|Muaylif|معيلف|22.94322|57.12239|
pickup_dakhiliyah|Bahla|بهلاء|Musalla|مصلى|22.95219|57.06128|
pickup_dakhiliyah|Bahla|بهلاء|Al Ghilan|الغيلان|22.91503|57.05649|
pickup_dakhiliyah|Bahla|بهلاء|Muraykh|مريخ|22.89333|57.07523|
pickup_dakhiliyah|Bahla|بهلاء|Abu Himar|أبو حمار|22.87186|57.05185|
pickup_dakhiliyah|Bahla|بهلاء|Al Mahdab|المحضاب|22.79321|57.03866|
pickup_dakhiliyah|Bahla|بهلاء|Nujaydat|نجيدات|22.78937|57.05067|
pickup_dakhiliyah|Bahla|بهلاء|Tawi Jawar|طوي جوار|22.76425|57.0801|
pickup_dakhiliyah|Bahla|بهلاء|Ghalil al Jaad|غليل الجعد|22.75277|57.10579|
pickup_dakhiliyah|Bahla|بهلاء|Sayh al Abyad|سيح الأبيض|22.75707|57.2015|
pickup_dakhiliyah|Bahla|بهلاء|Ash Shurayshirah|الشريشرة|22.75121|57.22521|Ash Shirayshrah
pickup_dakhiliyah|Bahla|بهلاء|Ar Rusays|الرسيس|22.79526|57.1757|Ar Risays
pickup_dakhiliyah|Bahla|بهلاء|Wadi Qurayyat|وادي قريات|22.83312|57.18765|
pickup_dakhiliyah|Bahla|بهلاء|Zuwayyid|زويد|22.84398|57.14882|Ziwayyid
pickup_dakhiliyah|Bahla|بهلاء|Rakkat al Khatiriyah|ركة الخاطرية|22.88881|57.21791|
pickup_dakhiliyah|Bahla|بهلاء|Tawi an Nisf|طوي النصف|22.94898|57.23778|
pickup_dakhiliyah|Bahla|بهلاء|Al Khuwayr|الخوير|22.82255|57.1634|
pickup_dakhiliyah|Bahla|بهلاء|Al Musaybikh|المصيبيخ|22.9887|57.01261|
pickup_dakhiliyah|Bahla|بهلاء|Bu Khaysah|بو خيسة|22.81526|57.00144|
pickup_dakhiliyah|Bahla|بهلاء|Shiya|شيا|22.80007|57.01589|
pickup_dakhiliyah|Bahla|بهلاء|Hayy al Bahais|حي البحائص|22.99804|57.29393|
pickup_dakhiliyah|Bahla|بهلاء|Al Fath|الفتح|22.92271|57.3121|
pickup_dakhiliyah|Bahla|بهلاء|As Sufayha|الصفيحاء|22.88271|57.28354|
pickup_dakhiliyah|Bahla|بهلاء|Susa|سوساء|22.91543|57.36223|
pickup_dakhiliyah|Bahla|بهلاء|Tawi as Sufayha|طوي الصفيحاء|22.85809|57.28245|
pickup_dakhiliyah|Bahla|بهلاء|Tawi an Nujaydat|طوي النجيدات|22.85594|57.29935|
pickup_dakhiliyah|Bahla|بهلاء|Khumaylah|خميلة|22.8517|57.3337|Khimaylah
pickup_dakhiliyah|Bahla|بهلاء|Ad Dannanah|الدنانة|22.8326|57.26512|
pickup_dakhiliyah|Bahla|بهلاء|Al Ghar|الغار|22.80372|57.30631|
pickup_dakhiliyah|Bahla|بهلاء|Ladhar|لعذار|22.80484|57.29127|
pickup_dakhiliyah|Bahla|بهلاء|Al Qali|القلعي|22.79456|57.27787|
pickup_dakhiliyah|Bahla|بهلاء|Az Zabi|الظبي|22.75719|57.25582|
pickup_dakhiliyah|Bahla|بهلاء|Al Ghuzayfat|الغظيفات|22.76078|57.31598|
pickup_dakhiliyah|Bahla|بهلاء|Al Ghushaybah|الغشيبة|22.70625|57.29982|
pickup_dakhiliyah|Bahla|بهلاء|Al Malhah|الملحة|22.64684|57.36823|
pickup_dakhiliyah|Bahla|بهلاء|As Samin|السمن|22.62786|57.34993|
pickup_dakhiliyah|Bahla|بهلاء|Al Qabidiyah|القابضية|22.61349|57.33633|
pickup_dakhiliyah|Bahla|بهلاء|As Suwayh|السويح|22.61931|57.35666|
pickup_dakhiliyah|Bahla|بهلاء|Al Muaymir|المعيمير|22.5767|57.33519|
pickup_dakhiliyah|Bahla|بهلاء|Bukayrah|بكيرة|22.74446|57.09053|Bikayrah
pickup_dakhiliyah|Bahla|بهلاء|Shubat at Tawi|شعبة الطوي|22.705|57.03949|
pickup_dakhiliyah|Bahla|بهلاء|Malab|ملب|22.59404|57.0247|
pickup_dakhiliyah|Bahla|بهلاء|Ras Qulaylah|رأس قليلة|22.55072|57.03466|Ras Qilaylah
pickup_dakhiliyah|Bahla|بهلاء|Qusaybah|قصيبة|22.55958|57.05394|
pickup_dakhiliyah|Bahla|بهلاء|Umm Fatrah|أم فطرة|22.54876|57.10479|
pickup_dakhiliyah|Bahla|بهلاء|Wadhhah|وذحة|22.58378|57.21954|
pickup_dakhiliyah|Bahla|بهلاء|Al Hayshah|الهيشة|22.70063|57.23643|
pickup_dakhiliyah|Bahla|بهلاء|Lakhrur|لخرور|22.7153|57.20944|
pickup_dakhiliyah|Bahla|بهلاء|Sufayyah|صفية|22.72845|57.16616|
pickup_dakhiliyah|Bahla|بهلاء|Al Hafir|الحافر|22.60591|57.39732|
pickup_dakhiliyah|Bahla|بهلاء|Wadi an Nahdah|وادي النهدة|22.49844|57.18568|
pickup_dakhiliyah|Bahla|بهلاء|Sayfam||23.01667|57.16667|Saifam
pickup_dakhiliyah|Bahla|بهلاء|Rafah||23.1|57.05|
pickup_dakhiliyah|Bahla|بهلاء|Nahdah||22.5|57.08333|Nihada
pickup_dakhiliyah|Bahla|بهلاء|Hayl Sulayman||23.15|57|
pickup_dakhiliyah|Bahla|بهلاء|Habus||23.05|56.98361|
pickup_dakhiliyah|Bahla|بهلاء|Ghumrah||23.0009|57.32021|Ghumra
pickup_dakhiliyah|Bahla|بهلاء|Subaykhah||23.13301|57.09069|
pickup_dakhiliyah|Bahla|بهلاء|Saqilah||23.05974|57.00133|
pickup_dakhiliyah|Manah|منح|Manah|منح|22.79203|57.60593|
pickup_dakhiliyah|Manah|منح|Mamad|معمد|22.79251|57.58724|Maamad
pickup_dakhiliyah|Manah|منح|Al Mahyul|المحيول|22.79028|57.66153|
pickup_dakhiliyah|Manah|منح|Al Fiqayn|الفيقين|22.80242|57.60757|
pickup_dakhiliyah|Manah|منح|Harat al Bilad|حارة البلاد|22.7808|57.59664|
pickup_dakhiliyah|Manah|منح|Bab al Hayl|باب الحيل|22.78301|57.59032|
pickup_dakhiliyah|Manah|منح|Al Mara|المعرى|22.77931|57.57968|
pickup_dakhiliyah|Manah|منح|Abu Nukhaylah|أبو نخيلة|22.77277|57.64796|
pickup_dakhiliyah|Manah|منح|Qarn as Suhayli|قرن السهيلي|22.78698|57.6783|
pickup_dakhiliyah|Manah|منح|Al Uqdah|العقدة|22.7964|57.65333|
pickup_dakhiliyah|Manah|منح|Sharjat al Mahyul|شرجة المحيول|22.79218|57.63575|
pickup_dakhiliyah|Manah|منح|As Suhayli ash Shamaliyah|السهيلي الشمالية|22.80009|57.67359|
pickup_dakhiliyah|Manah|منح|Shubat al Mashyah|شعبة المشية|22.80678|57.65127|Shibat al Mashayh
pickup_dakhiliyah|Manah|منح|Izz|عز|22.71812|57.56352|Muqaitla
pickup_dakhiliyah|Manah|منح|As Sufayrawat|الصفيروات|22.85358|57.71285|
pickup_dakhiliyah|Manah|منح|Abu Nukhaylah|أبو نخيلة|22.74099|57.62181|
pickup_dakhiliyah|Manah|منح|Al Hushayyah|الحشية|22.72752|57.55258|
pickup_dakhiliyah|Manah|منح|Al Abyad|الأبيض|22.69254|57.57154|
pickup_dakhiliyah|Manah|منح|Musaydarah|مصيدرة|22.66582|57.54658|
pickup_dakhiliyah|Manah|منح|Mitan ash Shamaliyah|متان الشمالية|22.63868|57.56911|
pickup_dakhiliyah|Manah|منح|Mitan al Janubiyah|متان الجنوبية|22.58664|57.55224|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Harah al Qadimah|الحارة القديمة|23.12615|57.28581|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Hurayjah|الحريجة|23.11449|57.25723|
pickup_dakhiliyah|Al Hamra|الحمراء|As Sahmah|السحمة|23.11634|57.28158|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Mansur|المنسور|23.108|57.28418|
pickup_dakhiliyah|Al Hamra|الحمراء|Hillat at Tuyan|حلة الطويان|23.10417|57.30428|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Arid|العارض|23.09567|57.29718|
pickup_dakhiliyah|Al Hamra|الحمراء|As Subayb|السبيب|23.21648|57.14838|Subayb
pickup_dakhiliyah|Al Hamra|الحمراء|Misfat al Khawatir|مسفاة الخواطر|23.22764|57.13495|
pickup_dakhiliyah|Al Hamra|الحمراء|Misfat al Abriyin|مسفاة العبريين|23.14084|57.31166|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Minthar|المنثار|23.17063|57.15188|
pickup_dakhiliyah|Al Hamra|الحمراء|Hirimt|حرمت|23.1004|57.16223|
pickup_dakhiliyah|Al Hamra|الحمراء|Hayl al Jawari|حيل الجواري|23.15815|57.34724|
pickup_dakhiliyah|Al Hamra|الحمراء|Dhat Khayl|ذات خيل|23.10022|57.29405|
pickup_dakhiliyah|Al Hamra|الحمراء|Aqabat al Hamra|عقبة الحمراء|23.15833|57.33917|
pickup_dakhiliyah|Al Hamra|الحمراء|Qaryat Bani Subh|قرية بني صبح|23.10083|57.30901|Al Qaryah
pickup_dakhiliyah|Al Hamra|الحمراء|Qalat al Masalihah|قلعة المصالحة|23.08392|57.29948|Al Qalah
pickup_dakhiliyah|Al Hamra|الحمراء|Al Ayshi|العيشي|23.04035|57.13512|Al Aysh;Al Ayshah
pickup_dakhiliyah|Al Hamra|الحمراء|Dar as Sawdah|دار السودة|23.24062|57.19546|
pickup_dakhiliyah|Al Hamra|الحمراء|An Nakhur|النخر|23.20111|57.21308|Nakhr;An Nakhar
pickup_dakhiliyah|Al Hamra|الحمراء|Masirah|مصيرة|23.19435|57.21234|
pickup_dakhiliyah|Al Hamra|الحمراء|Daan Daqiqah|دعن دقيقة|23.16032|57.28377|Daan Daqayqah
pickup_dakhiliyah|Al Hamra|الحمراء|Al Quwayti|القويطع|23.15826|57.29814|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Harf|الحرف|23.22311|57.08367|
pickup_dakhiliyah|Al Hamra|الحمراء|Dar Satt|دار صط|23.2407|57.12289|
pickup_dakhiliyah|Al Hamra|الحمراء|Dar Lawah|دار لاوة|23.24645|57.13642|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Ghubayra|الغبيراء|23.03293|57.15573|
pickup_dakhiliyah|Al Hamra|الحمراء|Lifraydah|لفريضة|23.04053|57.14344|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Hawb|الهوب|23.10422|57.17827|
pickup_dakhiliyah|Al Hamra|الحمراء|Dar al Jifr|دار الجفر|23.10577|57.19432|
pickup_dakhiliyah|Al Hamra|الحمراء|Zahrat al Ur|ظهرة العور|23.13568|57.24157|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Jurayfat|الجريفات|23.14528|57.21792|
pickup_dakhiliyah|Al Hamra|الحمراء|Az Zuwayhir|الظويهر|23.14852|57.20687|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Hajir|الحاجر|23.1585|57.204|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Mahduthah|المحدوثة|23.15114|57.19994|
pickup_dakhiliyah|Al Hamra|الحمراء|Ruwaygh as Safil|رويغ السافل|23.1516|57.19337|
pickup_dakhiliyah|Al Hamra|الحمراء|Ruwaygh al Ali|رويغ العالي|23.1521|57.18748|
pickup_dakhiliyah|Al Hamra|الحمراء|Tawi al Jahlah|طوي الجحلة|23.154|57.18191|
pickup_dakhiliyah|Al Hamra|الحمراء|Hayl al Khadra|حيل الخضراء|23.16737|57.2473|
pickup_dakhiliyah|Al Hamra|الحمراء|Hayl ash Shibak|حيل الشباك|23.16872|57.23238|
pickup_dakhiliyah|Al Hamra|الحمراء|Ar Rahbah|الرحبة|23.18316|57.1424|
pickup_dakhiliyah|Al Hamra|الحمراء|As Suwayr|الصوير|23.19213|57.13731|
pickup_dakhiliyah|Al Hamra|الحمراء|Duwayrat al Fil|دويرة الفيل|23.21644|57.20348|
pickup_dakhiliyah|Al Hamra|الحمراء|Duwayrat al Ghayl|دويرة الغيل|23.22969|57.17931|
pickup_dakhiliyah|Al Hamra|الحمراء|As Sudi|السودي|23.09876|57.24088|
pickup_dakhiliyah|Al Hamra|الحمراء|Hayl ash Shass|حيل الشص|23.16277|57.26041|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Madrah|المدرة|23.15877|57.26933|
pickup_dakhiliyah|Al Hamra|الحمراء|Dar al Bayda|دار البيضاء|23.16809|57.3144|
pickup_dakhiliyah|Al Hamra|الحمراء|Dirat as Sidrah|ديرة السدرة|23.16259|57.33559|
pickup_dakhiliyah|Al Hamra|الحمراء|As Sab|الساب|23.14823|57.31551|
pickup_dakhiliyah|Al Hamra|الحمراء|Uqdat al Ghaf|عقدة الغاف|23.12814|57.25254|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Mirkad|المركاض|23.08158|57.32209|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Mukhaybi|المخيبي|23.08284|57.29033|
pickup_dakhiliyah|Al Hamra|الحمراء|Ad Dabaniyah|الضبانية|23.05833|57.30177|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Aqabah at Tawilah|العقبة الطويلة|23.06097|57.32381|
pickup_dakhiliyah|Al Hamra|الحمراء|Dar al Qill|دار القل|23.1108|57.39944|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Hutah|الهوتة|23.1048|57.36528|
pickup_dakhiliyah|Al Hamra|الحمراء|Duwayrat al Luthayb|دويرة اللثيب|23.12695|57.39685|Duwayrat al Lithayb
pickup_dakhiliyah|Al Hamra|الحمراء|Tawi al Aqabah|طوي العقبة|23.12974|57.40414|
pickup_dakhiliyah|Al Hamra|الحمراء|Aqabat al Barizah|عقبة البارزة|23.13095|57.40178|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Farraah|الفراعة|23.13889|57.39485|
pickup_dakhiliyah|Al Hamra|الحمراء|Dar al Bayda|دار البيضاء|23.1414|57.39593|
pickup_dakhiliyah|Al Hamra|الحمراء|Mukhatta as Sarm|مخطى الصرم|23.14515|57.3892|
pickup_dakhiliyah|Al Hamra|الحمراء|Sifni|صفني|23.26017|57.15902|
pickup_dakhiliyah|Al Hamra|الحمراء|Manda|مندع|23.26523|57.13662|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Ghubayrah|الغبيرة|23.25556|57.16119|
pickup_dakhiliyah|Al Hamra|الحمراء|Dar al Uqur|دار العقور|23.25567|57.16845|
pickup_dakhiliyah|Al Hamra|الحمراء|Ghul||23.14507|57.21022|
pickup_dakhiliyah|Al Hamra|الحمراء|Dar al Qalah||23.15139|57.34111|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Mazarah||23.17361|57.31833|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Jahliyah||23.17861|57.31806|
pickup_dakhiliyah|Al Hamra|الحمراء|Ghayl Wadi as Sayatin||23.18214|57.28505|
pickup_dakhiliyah|Al Hamra|الحمراء|Waqif az Zabrah||23.1875|57.31722|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Ahyl||23.21705|57.20195|
pickup_dakhiliyah|Al Hamra|الحمراء|Al Khitaym||23.19354|57.20066|
pickup_dakhiliyah|Al Hamra|الحمراء|Jebel Shams||23.23739|57.26379|
pickup_dakhiliyah|Al Hamra|الحمراء|Misfat al Abryeen||23.11068|57.29113|
pickup_dakhiliyah|Adam|أدم|Al Mashbak|المشبك|22.39322|57.51692|
pickup_dakhiliyah|Adam|أدم|Jilfah|جلفة|21.24467|57.66384|
pickup_dakhiliyah|Adam|أدم|Al Manaif ash Shamaliyah|المنائف الشمالية|22.52223|57.53306|
pickup_dakhiliyah|Adam|أدم|Al Qari al Janubiyah|القري الجنوبية|22.5027|57.59425|
pickup_dakhiliyah|Adam|أدم|Al Bashair|البشائر|22.52646|57.60904|
pickup_dakhiliyah|Adam|أدم|Al Qari ash Shamaliyah|القري الشمالية|22.52892|57.59382|
pickup_dakhiliyah|Adam|أدم|Adabah|عدابة|21.86306|57.13117|
pickup_dakhiliyah|Adam|أدم|Burhan|برهان|21.87426|57.1338|
pickup_dakhiliyah|Adam|أدم|An Nahdah al Janubiyah|النهدة الجنوبية|22.39625|57.13007|
pickup_dakhiliyah|Adam|أدم|As Sadah|الصعدة|22.32819|57.12288|
pickup_dakhiliyah|Adam|أدم|Qutaynah|قطينة|22.30776|57.09822|
pickup_dakhiliyah|Adam|أدم|Al Ghabah|الغابة|22.27894|57.06422|
pickup_dakhiliyah|Adam|أدم|Sayh al Labq|سيح اللبق|22.38649|57.15837|
pickup_dakhiliyah|Adam|أدم|Ras al Jabal|رأس الجبل|22.41055|57.15974|
pickup_dakhiliyah|Adam|أدم|Abu Uwaydat|أبو عويدات|22.41721|57.23442|
pickup_dakhiliyah|Adam|أدم|Al Haylah|الهيلة|22.42563|57.16559|
pickup_dakhiliyah|Adam|أدم|An Nahdah ash Shamaliyah|النهدة الشمالية|22.45834|57.13008|
pickup_dakhiliyah|Adam|أدم|Jifar|جفار|22.31476|57.25013|
pickup_dakhiliyah|Adam|أدم|Al Ghubaytah ash Shamaliyah|الغبيطة الشمالية|22.49383|57.3254|
pickup_dakhiliyah|Adam|أدم|Al Ghubaytah al Janubiyah|الغبيطة الجنوبية|22.46191|57.31789|
pickup_dakhiliyah|Adam|أدم|Tawi al Ud|طوي العود|22.4514|57.37451|
pickup_dakhiliyah|Adam|أدم|Wadi al Khuzaynah|وادي الخزينة|22.44444|57.27741|
pickup_dakhiliyah|Adam|أدم|Muraybikh|مريبيخ|22.42505|57.25566|
pickup_dakhiliyah|Adam|أدم|As Suwaymiti|الصويمتي|22.42161|57.34095|
pickup_dakhiliyah|Adam|أدم|Ar Raki|الراكي|22.29366|57.44147|
pickup_dakhiliyah|Adam|أدم|Al Fajjah|الفجة|22.357|57.47589|
pickup_dakhiliyah|Adam|أدم|Hulaybah|حليبة|22.40517|57.44745|
pickup_dakhiliyah|Adam|أدم|As Samiti|الصامتي|22.40049|57.42859|
pickup_dakhiliyah|Adam|أدم|Ghadir al Hawd|غدير الحوض|22.41115|57.39985|
pickup_dakhiliyah|Adam|أدم|Al Khuzaynah|الخزينة|22.44187|57.46413|Al Khizaynah
pickup_dakhiliyah|Adam|أدم|Sayh as Saraya|سيح السرايا|22.46059|57.42719|
pickup_dakhiliyah|Adam|أدم|Sana|صنعاء|22.46364|57.49649|
pickup_dakhiliyah|Adam|أدم|Wadi at Tall|وادي التل|22.1733|57.1405|
pickup_dakhiliyah|Adam|أدم|Az Zahiyah|الزاهية|22.03039|57.35072|
pickup_dakhiliyah|Adam|أدم|Al Manaif al Janubiyah|المنائف الجنوبية|22.48341|57.53817|
pickup_dakhiliyah|Adam|أدم|Ruban|روبان|22.33593|57.54726|
pickup_dakhiliyah|Adam|أدم|Al Qaah ash Shamaliyah|القاعة الشمالية|22.31136|57.53535|
pickup_dakhiliyah|Adam|أدم|Al Qaah al Janubiyah|القاعة الجنوبية|22.30552|57.53722|
pickup_dakhiliyah|Adam|أدم|Al Hajir|الحاجر|22.28571|57.57368|
pickup_dakhiliyah|Adam|أدم|Al Hadithah|الحديثة|22.25749|57.58697|
pickup_dakhiliyah|Adam|أدم|Tuwiyan Bu Rusaylah|طويان بو رسيلة|22.25514|57.67308|
pickup_dakhiliyah|Adam|أدم|Shubat ar Rakah|شعبة الراكة|22.19038|57.61012|
pickup_dakhiliyah|Adam|أدم|Musayhin|مصيحين|22.18704|57.6108|
pickup_dakhiliyah|Adam|أدم|Al Ushaysh|العشيش|22.16635|57.61919|
pickup_dakhiliyah|Adam|أدم|Salil Nizwa|سليل نزوى|22.08624|57.59468|
pickup_dakhiliyah|Adam|أدم|Adabah|عدابة|22.05425|57.65761|
pickup_dakhiliyah|Adam|أدم|Ifar|عفار|22.10449|57.62788|
pickup_dakhiliyah|Adam|أدم|Ash Shaar|الشعر|22.0713|57.75302|
pickup_dakhiliyah|Adam|أدم|Badah|بدح|22.0175|57.81999|
pickup_dakhiliyah|Adam|أدم|Wadi Abu Thaylah|أبو ثيلة|21.44493|57.15645|وادي أبو ثيلة
pickup_dakhiliyah|Adam|أدم|Al Ghabah|الغابة|21.37722|57.25351|
pickup_dakhiliyah|Adam|أدم|Al Mukhtalat|المختلط|21.68845|57.99206|
pickup_dakhiliyah|Adam|أدم|Ghabat al Huqf|غابة الحقف|21.26537|57.38156|
pickup_dakhiliyah|Adam|أدم|Jafr Sharkhuti|جفر شرخوتي|21.59455|57.98969|
pickup_dakhiliyah|Adam|أدم|Hajir al Amud|حاجر العمود|21.67747|57.99352|
pickup_dakhiliyah|Adam|أدم|Al Huwayjir|الحويجر|21.82478|57.89474|
pickup_dakhiliyah|Adam|أدم|Al Ghayzaranah|الغيظرانة|21.79343|57.90287|
pickup_dakhiliyah|Adam|أدم|Al Mindassah|المندسة|21.85133|57.8976|
pickup_dakhiliyah|Adam|أدم|Ar Rabah|الربعة|21.86015|56.79489|Ar Rabaah
pickup_dakhiliyah|Adam|أدم|Biraymah|بريمة|21.78769|57.92549|
pickup_dakhiliyah|Adam|أدم|Al Kharr|الخر|21.78091|57.94506|Al Khar
pickup_dakhiliyah|Adam|أدم|Abu Tuwaynah|أبو طوينة|21.747|57.9482|
pickup_dakhiliyah|Adam|أدم|Al Limayat|اللميعات|21.74338|57.95744|
pickup_dakhiliyah|Adam|أدم|Qarn Alam||21.30119|57.10455|
pickup_dakhiliyah|Adam|أدم|Al Ghabah||21.5|57.33333|Ghaba
pickup_dakhiliyah|Izki|إزكي|Izki|إزكي|22.93333|57.76667|Ziki
pickup_dakhiliyah|Izki|إزكي|Sayma ash Shamaliyah|سيماء الشمالية|22.97262|57.90999|
pickup_dakhiliyah|Izki|إزكي|Ar Risays|الرسيس|22.89417|57.77129|
pickup_dakhiliyah|Izki|إزكي|Qarut al Janubiyah|قاروت الجنوبية|22.98571|57.77966|
pickup_dakhiliyah|Izki|إزكي|Qarut ash Shamaliyah|قاروت الشمالية|22.99437|57.77676|
pickup_dakhiliyah|Izki|إزكي|Muqazzah|مقزح|22.95171|57.89776|Mukaysah
pickup_dakhiliyah|Izki|إزكي|Maghyuth|مغيوث|22.93793|57.77894|
pickup_dakhiliyah|Izki|إزكي|Harat ar Raha|حارة الرحى|22.95|57.76216|
pickup_dakhiliyah|Izki|إزكي|Wadi al Hajar|وادي الحجر|22.89908|57.7457|
pickup_dakhiliyah|Izki|إزكي|At Tawq|الطوق|22.91345|57.73991|
pickup_dakhiliyah|Izki|إزكي|Quraysah|قريصة|22.99155|57.79095|
pickup_dakhiliyah|Izki|إزكي|Al Ghalil|الغليل|22.94709|57.7592|
pickup_dakhiliyah|Izki|إزكي|Tawi al Aqabah|طوي العقبة|22.94296|57.75711|
pickup_dakhiliyah|Izki|إزكي|Al Wudayy|الودي|22.93198|57.75954|Al Wuday
pickup_dakhiliyah|Izki|إزكي|An Nizar|النزار|22.93639|57.76433|
pickup_dakhiliyah|Izki|إزكي|Al Yaman|اليمن|22.93085|57.76662|
pickup_dakhiliyah|Izki|إزكي|Saddi|سدي|22.94438|57.77248|
pickup_dakhiliyah|Izki|إزكي|Harat Bani Husayn|حارة بني حسين|22.92449|57.76033|
pickup_dakhiliyah|Izki|إزكي|Al Musaffiya|المصفيا|22.92513|57.7751|
pickup_dakhiliyah|Izki|إزكي|Al Alam|العلم|22.92897|57.77311|
pickup_dakhiliyah|Izki|إزكي|Al Uwaynah|العوينة|22.90673|57.76914|Al Iwaynah
pickup_dakhiliyah|Izki|إزكي|Az Zahir|الظاهر|22.91033|57.76582|
pickup_dakhiliyah|Izki|إزكي|At Tayyibi|الطيبي|22.90837|57.76369|
pickup_dakhiliyah|Izki|إزكي|Suq al Qadim|سوق القديم|22.82794|57.75768|
pickup_dakhiliyah|Izki|إزكي|Zukayt|زكيت|22.88041|57.75095|
pickup_dakhiliyah|Izki|إزكي|As Sulaymi|السليمي|22.76392|57.84712|
pickup_dakhiliyah|Izki|إزكي|As Sayyahi|السياحي|22.78777|57.74661|Siyyah
pickup_dakhiliyah|Izki|إزكي|Shafi|شافع|22.76197|57.76038|
pickup_dakhiliyah|Izki|إزكي|Qalat al Awamir|قلعة العوامر|22.82198|57.75441|Al Qalah;Qila
pickup_dakhiliyah|Izki|إزكي|Imti|إمطي|23.00289|57.77719|
pickup_dakhiliyah|Izki|إزكي|Al Kharma|الخرماء|22.85487|57.9612|
pickup_dakhiliyah|Izki|إزكي|Al Humaydah|الحميضة|22.90583|57.91319|
pickup_dakhiliyah|Izki|إزكي|Al Humaydiyin|الحميضيين|22.78872|57.80769|
pickup_dakhiliyah|Izki|إزكي|Habil al Hadid|حبل الحديد|22.80923|57.72775|
pickup_dakhiliyah|Izki|إزكي|Al Aqil|العاقل|22.7828|57.85039|
pickup_dakhiliyah|Izki|إزكي|Al Qaryatayn|القريتين|22.89628|57.93129|
pickup_dakhiliyah|Izki|إزكي|Al Hilayu|الحليو|22.78288|57.82258|
pickup_dakhiliyah|Izki|إزكي|Al Waljah|الولجة|23.05594|57.83038|
pickup_dakhiliyah|Izki|إزكي|As Sahamah|السحاماة|23.03325|57.807|
pickup_dakhiliyah|Izki|إزكي|Shiraj al Hilf|شراج الحلف|23.02839|57.80015|
pickup_dakhiliyah|Izki|إزكي|Ar Rahad|الرهض|23.02806|57.76835|
pickup_dakhiliyah|Izki|إزكي|Az Zuwayhir|الظويهر|23.01008|57.75921|
pickup_dakhiliyah|Izki|إزكي|Tawi al Athlah|طوي الأثلة|23.02214|57.79016|
pickup_dakhiliyah|Izki|إزكي|Tawi Hammam|طوي همام|23.01571|57.87165|
pickup_dakhiliyah|Izki|إزكي|Wadi Muqazzah|وادي مقزح|23.01185|57.87349|
pickup_dakhiliyah|Izki|إزكي|Ash Shaghiyah|الشاغية|23.02194|57.88624|
pickup_dakhiliyah|Izki|إزكي|Tawi Umran|طوي عمران|23.02291|57.88695|
pickup_dakhiliyah|Izki|إزكي|Habub|حبوب|22.8089|57.71013|
pickup_dakhiliyah|Izki|إزكي|Al Wasit|الواسط|22.81003|57.74345|
pickup_dakhiliyah|Izki|إزكي|Al Badah|البدعة|22.82922|57.74197|
pickup_dakhiliyah|Izki|إزكي|Shaghi al Falaj|شاغي الفلج|22.89631|57.80181|
pickup_dakhiliyah|Izki|إزكي|Muqwa|مقوع|22.83699|57.78424|
pickup_dakhiliyah|Izki|إزكي|Al Ahwar|الأهوار|22.81283|57.80794|
pickup_dakhiliyah|Izki|إزكي|An Nabbagh|النباغ|22.77814|57.87719|
pickup_dakhiliyah|Izki|إزكي|Ad Dukhkhah|الدخة|22.75775|57.96473|
pickup_dakhiliyah|Izki|إزكي|Qarn Qitar|قرن قطار|22.81615|57.90822|
pickup_dakhiliyah|Izki|إزكي|Murijjbah|مرجبة|22.85527|57.98607|Mirijjbah
pickup_dakhiliyah|Izki|إزكي|Ash Shibak|الشباك|22.91095|57.87752|
pickup_dakhiliyah|Izki|إزكي|Wadi Samm|وادي صم|22.92237|57.93059|
pickup_dakhiliyah|Izki|إزكي|Qufaysa|قفيصاء|22.93686|57.89161|
pickup_dakhiliyah|Izki|إزكي|Awabi Qari|عوابي قري|22.94409|57.91508|
pickup_dakhiliyah|Izki|إزكي|Al Malhah|الملحة|22.9565|57.90634|
pickup_dakhiliyah|Izki|إزكي|Qurayhah|قريحة|22.55869|57.65665|
pickup_dakhiliyah|Izki|إزكي|An Naqiyah|النقية|22.6044|57.71061|An Naqiyyh
pickup_dakhiliyah|Izki|إزكي|Marash|معرش|22.68351|57.74771|
pickup_dakhiliyah|Izki|إزكي|Al Khudayd|الخديد|22.7429|57.80687|Al Khidayd
pickup_dakhiliyah|Izki|إزكي|Uwaysan|عويسان|22.71117|57.78959|
pickup_dakhiliyah|Izki|إزكي|Umm Jahus|أم جاحوس|22.67406|57.78165|
pickup_dakhiliyah|Izki|إزكي|Qazbat|قظبات|22.65055|57.83678|
pickup_dakhiliyah|Izki|إزكي|Al Alim|العليم|22.69008|57.91416|Al Ilaym
pickup_dakhiliyah|Izki|إزكي|At Tasawir|التصاوير|22.7382|57.95646|
pickup_dakhiliyah|Izki|إزكي|Sayma al Janubiyah|سيماء الجنوبية|22.96092|57.91304|
pickup_dakhiliyah|Samail|سمائل|Sufalat Samail||23.31667|58.01667|
pickup_dakhiliyah|Samail|سمائل|Al Manabik|المنابك|23.2819|57.92199|
pickup_dakhiliyah|Samail|سمائل|Al Hawb|الهوب|23.32884|57.95374|
pickup_dakhiliyah|Samail|سمائل|Hil|هيل|23.28712|57.92089|
pickup_dakhiliyah|Samail|سمائل|Ilayat Samail|علاية سمائل|23.29353|57.95358|Sumayel
pickup_dakhiliyah|Samail|سمائل|Al Faghirah|الفاغرة|23.28833|57.9693|Fujayrah
pickup_dakhiliyah|Samail|سمائل|As Saltiyah|الصلطية|23.28918|57.97367|
pickup_dakhiliyah|Samail|سمائل|Khudayra|خديرا|23.29353|57.96883|
pickup_dakhiliyah|Samail|سمائل|As Siyab|السياب|23.29707|57.97856|
pickup_dakhiliyah|Samail|سمائل|Ash Shaq|الشاق|23.30099|57.98668|
pickup_dakhiliyah|Samail|سمائل|Al Jafariyah|الجعفرية|23.30406|57.98129|Al Jafriyyah
pickup_dakhiliyah|Samail|سمائل|Al Jammar|الجمار|23.30624|57.98714|
pickup_dakhiliyah|Samail|سمائل|Daghal|دغال|23.30889|57.9925|
pickup_dakhiliyah|Samail|سمائل|As Suwayrij|الصويريج|23.28737|57.94725|
pickup_dakhiliyah|Samail|سمائل|Al Azm|العزم|23.28214|57.96892|Al Azim
pickup_dakhiliyah|Samail|سمائل|Ar Rufayyaah|الرفيعة|23.2944|57.97844|Ar Rifayyah
pickup_dakhiliyah|Samail|سمائل|Al Harithiyah|الحارثية|23.2936|57.99048|
pickup_dakhiliyah|Samail|سمائل|Hannah|حنة|23.29252|57.91839|
pickup_dakhiliyah|Samail|سمائل|Hillat Al Sad|حلة آل سعد|23.29816|57.98254|
pickup_dakhiliyah|Samail|سمائل|Al Ibrahimiyah|الإبراهيمية|23.29998|57.99043|
pickup_dakhiliyah|Samail|سمائل|Hillat al Bakriyn|حلة البكريين|23.3031|57.99198|
pickup_dakhiliyah|Samail|سمائل|Al Ajam|العجم|23.30586|57.9962|Al Ijam
pickup_dakhiliyah|Samail|سمائل|Al Khuzamiyah|الخزامية|23.30647|57.99428|
pickup_dakhiliyah|Samail|سمائل|Al Mudarib|المضارب|23.30916|57.99237|
pickup_dakhiliyah|Samail|سمائل|Tassin|طسين|23.30328|57.98546|
pickup_dakhiliyah|Samail|سمائل|Sahra|سحراء|23.30107|57.98304|
pickup_dakhiliyah|Samail|سمائل|Hillat al Qadimah|حلة القديمة|23.30088|57.97953|
pickup_dakhiliyah|Samail|سمائل|An Nahdah|النهضة|23.29896|57.96703|
pickup_dakhiliyah|Samail|سمائل|Al Habbas|الحباس|23.29573|57.96913|
pickup_dakhiliyah|Samail|سمائل|Al Qurayn|القرين|23.29233|57.97609|Al Qirayn
pickup_dakhiliyah|Samail|سمائل|Az Zufayr|الظفير|23.2962|57.96105|
pickup_dakhiliyah|Samail|سمائل|Qarn al Jariyah|قرن الجارية|23.3004|57.95197|
pickup_dakhiliyah|Samail|سمائل|Khayfiyah||23.29325|57.9766|
pickup_dakhiliyah|Samail|سمائل|Hayli||23.29499|57.97549|
pickup_dakhiliyah|Samail|سمائل|Sharqatayn||23.30324|57.98045|
pickup_dakhiliyah|Samail|سمائل|Manal|منال|23.1807|57.86661|
pickup_dakhiliyah|Samail|سمائل|Ash Shuwayi|الشويعي|23.23933|58.11411|
pickup_dakhiliyah|Samail|سمائل|Sayja|سيجاء|23.21138|57.87832|Sayjah
pickup_dakhiliyah|Samail|سمائل|As Sayh|السيح|23.02745|58.01145|
pickup_dakhiliyah|Samail|سمائل|Surur|سرور|23.35238|58.10751|
pickup_dakhiliyah|Samail|سمائل|Sawmara|صومراء|23.08859|58.11158|
pickup_dakhiliyah|Samail|سمائل|Wusad|وصاد|23.1567|57.85392|
pickup_dakhiliyah|Samail|سمائل|Rissat Bu Mibasli|رسة بو مباسلي|23.22656|58.0801|Rissah
pickup_dakhiliyah|Samail|سمائل|Rida||23.34342|58.09553|
pickup_dakhiliyah|Samail|سمائل|Nidab|نداب|23.21961|58.13821|
pickup_dakhiliyah|Samail|سمائل|An Nahdah|النهدة|23.23584|58.07666|Nahdah;An Nihdah
pickup_dakhiliyah|Samail|سمائل|Al Mughbariyah|المغبارية|23.10673|57.8347|
pickup_dakhiliyah|Samail|سمائل|Al Mutib|المطيب|23.05472|57.95611|
pickup_dakhiliyah|Samail|سمائل|Mahram|محرم|23.02408|57.99384|
pickup_dakhiliyah|Samail|سمائل|Luzugh al Qadimah|لزغ القديمة|23.33179|58.12413|Luzuq;Luzugh
pickup_dakhiliyah|Samail|سمائل|Wadi Qari|وادي قري|23.16292|57.85517|
pickup_dakhiliyah|Samail|سمائل|Al Janah|الجناة|23.14712|57.8517|
pickup_dakhiliyah|Samail|سمائل|Al Faljat|الفلجات|23.35603|58.03913|
pickup_dakhiliyah|Samail|سمائل|Falaj al Maraghah|فلج المراغة|23.17925|57.90888|
pickup_dakhiliyah|Samail|سمائل|Bawri|بوري|23.1647|57.92513|
pickup_dakhiliyah|Samail|سمائل|Biyaq|بياق|23.17765|57.86909|
pickup_dakhiliyah|Samail|سمائل|Biban||23.09527|57.8289|
pickup_dakhiliyah|Samail|سمائل|Al Biah|البيعة|23.01594|58.02207|Bayah
pickup_dakhiliyah|Samail|سمائل|Al Jaylah|الجيلة|23.3519|58.01757|Al Qaylah;Qaylah;Jaylah
pickup_dakhiliyah|Samail|سمائل|Al Mahall|المحل|23.11339|57.83761|
pickup_dakhiliyah|Samail|سمائل|Al Bir|البير|23.37135|57.97176|
pickup_dakhiliyah|Samail|سمائل|Al Ayn|العين|23.14145|57.84472|
pickup_dakhiliyah|Samail|سمائل|Hassas|هصاص|23.31608|58.07347|
pickup_dakhiliyah|Samail|سمائل|Al Jibayliyat|الجبيليات|23.31533|58.00845|
pickup_dakhiliyah|Samail|سمائل|Al Mahbub|المهبوب|23.32069|58.02175|
pickup_dakhiliyah|Samail|سمائل|As Sifa|الصفا|23.31142|58.01043|
pickup_dakhiliyah|Samail|سمائل|Al Ghubrah|الغبرة|23.31029|58.01675|غبرة;Ghubrah
pickup_dakhiliyah|Samail|سمائل|Al Khubar|الخوبار|23.30778|58.03906|
pickup_dakhiliyah|Samail|سمائل|Wadi as Sijani|وادي السيجاني|23.22805|58.06439|
pickup_dakhiliyah|Samail|سمائل|As Sinsulah|السنسلة|23.21006|58.08354|Sinsilah;As Sinslah
pickup_dakhiliyah|Samail|سمائل|At Tuwayyah|الطوية|23.21644|58.07802|
pickup_dakhiliyah|Samail|سمائل|Al Ghuzayfi|الغظيفي|23.09754|58.03475|
pickup_dakhiliyah|Samail|سمائل|Al Juhaylah|الجحيلة|23.08689|58.04259|
pickup_dakhiliyah|Samail|سمائل|Balghilan|بالغيلان|23.06231|58.07357|
pickup_dakhiliyah|Samail|سمائل|Al Qubbah|القبة|23.05375|58.08416|Qibah
pickup_dakhiliyah|Samail|سمائل|An Nujayd|النجيد|23.06431|58.12841|Najid;An Nijayd
pickup_dakhiliyah|Samail|سمائل|Ad Dahiyah|الدحية|23.08307|58.1537|
pickup_dakhiliyah|Samail|سمائل|Al Aswad|الأسود|23.09146|58.23404|Aswad
pickup_dakhiliyah|Samail|سمائل|Al Bir|البير|23.07768|58.23553|Bir
pickup_dakhiliyah|Samail|سمائل|Sayh ar Rafi|سيح الرفيع|23.04326|58.09067|Mirah
pickup_dakhiliyah|Samail|سمائل|Ar Rissah|الرسة|23.12154|57.83997|Rissah
pickup_dakhiliyah|Samail|سمائل|Al Lawhah|اللوحة|23.10335|57.93448|
pickup_dakhiliyah|Samail|سمائل|Al Jabat|الجبات|23.07778|57.9438|
pickup_dakhiliyah|Samail|سمائل|Al Khawr|الخور|23.06664|57.94935|
pickup_dakhiliyah|Samail|سمائل|Yawrakh|يورخ|23.02906|57.98018|Jurakh
pickup_dakhiliyah|Samail|سمائل|Al Qawasim|القواسم|23.03752|57.97577|
pickup_dakhiliyah|Samail|سمائل|Al Hajir|الحاجر|23.06249|57.94824|
pickup_dakhiliyah|Samail|سمائل|Al Mudayrah|المديرة|23.04556|57.96194|Al Mudirah;Al Midayrah
pickup_dakhiliyah|Samail|سمائل|Al Uyaynah|العيينة|23.06128|57.95377|Al Iyaynah
pickup_dakhiliyah|Samail|سمائل|Al Buwayda|البويضاء|23.05398|57.95592|
pickup_dakhiliyah|Samail|سمائل|Khillah|خلة|22.99966|58.0173|Khilah
pickup_dakhiliyah|Samail|سمائل|Wadi Mayh|وادي ميه|23.42807|57.97532|
pickup_dakhiliyah|Samail|سمائل|Ash Shuiyah|الشوعية|23.18804|57.85925|
pickup_dakhiliyah|Samail|سمائل|Sayh az Zahir|سيح الظاهر|23.18722|57.87763|
pickup_dakhiliyah|Samail|سمائل|Al Ghubrah|الغبرة|23.17064|57.85887|
pickup_dakhiliyah|Samail|سمائل|Al Afiyah|العافية|23.10339|57.819|
pickup_dakhiliyah|Samail|سمائل|Mazra al Ghanimi|مزرع الغانمي|23.12912|57.85417|
pickup_dakhiliyah|Samail|سمائل|Al Faljayn|الفلجين|23.09929|57.85995|
pickup_dakhiliyah|Samail|سمائل|Ar Rusayl|الرسيل|23.08492|57.87656|
pickup_dakhiliyah|Samail|سمائل|As Suwayrij|الصويريج|23.01666|57.91045|
pickup_dakhiliyah|Samail|سمائل|Wadi Dima|وادي دماء|23.04186|57.9037|
pickup_dakhiliyah|Samail|سمائل|Al Mahdar|المحضر|23.02051|57.99733|
pickup_dakhiliyah|Samail|سمائل|Hayy al Wadi|حي الوادي|23.02143|57.99204|
pickup_dakhiliyah|Samail|سمائل|At Tuwayyah|الطوية|23.04467|57.98223|
pickup_dakhiliyah|Samail|سمائل|Al Buwayt|البويت|23.0418|57.96746|
pickup_dakhiliyah|Samail|سمائل|As Sidafiyah|السيدافية|23.06057|57.9543|
pickup_dakhiliyah|Samail|سمائل|Ash Shuhaysiyah|الشحيسية|23.05996|57.96492|
pickup_dakhiliyah|Samail|سمائل|Az Zukhayriyah|الزخيرية|23.08693|57.94178|Az Zikhayriyyah
pickup_dakhiliyah|Samail|سمائل|Al Masilah|المسيلة|23.08708|57.94026|
pickup_dakhiliyah|Samail|سمائل|Sayh az Zahir|سيح الظاهر|23.08937|57.94365|
pickup_dakhiliyah|Samail|سمائل|Tawi al Muqayyad|طوي المقيد|23.09362|57.94184|
pickup_dakhiliyah|Samail|سمائل|Taff|طف|23.10488|57.95726|
pickup_dakhiliyah|Samail|سمائل|Dawli|ضولي|23.10493|57.91278|
pickup_dakhiliyah|Samail|سمائل|Ar Raddah|الردة|23.17041|57.91775|
pickup_dakhiliyah|Samail|سمائل|Tawi an Nisf|طوي النصف|23.24893|57.94148|
pickup_dakhiliyah|Samail|سمائل|Al Wasit|الواسط|23.22927|58.07526|
pickup_dakhiliyah|Samail|سمائل|Al Fankh|الفنخ|23.23309|58.07963|
pickup_dakhiliyah|Samail|سمائل|As Sub|السوب|23.2285|58.12281|As Sawb
pickup_dakhiliyah|Samail|سمائل|Ar Raddah|الردة|23.16328|58.1026|
pickup_dakhiliyah|Samail|سمائل|Al Uqaydah|العقيدة|23.13963|58.11725|Al Iqaydah
pickup_dakhiliyah|Samail|سمائل|As Saqqari|السقاري|23.08919|58.041|
pickup_dakhiliyah|Samail|سمائل|Ash Shaq|الشاق|23.07216|58.05338|
pickup_dakhiliyah|Samail|سمائل|Milaht|ملحت|23.04038|58.01338|
pickup_dakhiliyah|Samail|سمائل|Muzayra|مزيرع|23.04304|58.12893|Mizayra
pickup_dakhiliyah|Samail|سمائل|Salil Liqsad|سليل لقصد|23.0717|58.21957|
pickup_dakhiliyah|Samail|سمائل|An Nahdah|النهدة|23.0888|58.19834|An Nihdah
pickup_dakhiliyah|Samail|سمائل|Al Jilban|الجلبان|23.11973|58.21574|
pickup_dakhiliyah|Samail|سمائل|Ar Rahbah|الرحبة|23.1117|58.20432|
pickup_dakhiliyah|Samail|سمائل|Jahas|جهاص|23.11252|58.19141|
pickup_dakhiliyah|Samail|سمائل|Jibbu|جبو|23.11246|58.16607|
pickup_dakhiliyah|Samail|سمائل|Muraywah|مريوة|23.20558|58.13924|Miraywah
pickup_dakhiliyah|Samail|سمائل|Ash Shawaghi|الشواغي|23.2117|58.13715|
pickup_dakhiliyah|Samail|سمائل|Ash Sharjah|الشرجة|23.21507|58.14452|
pickup_dakhiliyah|Samail|سمائل|Khatun|خاتون|23.22454|58.15436|
pickup_dakhiliyah|Samail|سمائل|Maqayid|مقاييد|23.02266|58.14446|
pickup_dakhiliyah|Samail|سمائل|Ar Rissah|الرسة|23.23578|58.07835|
pickup_dakhiliyah|Samail|سمائل|Qaur|قاعر|22.99071|58.0191|
pickup_dakhiliyah|Samail|سمائل|Sayya|صياء|23.2836|58.03931|
pickup_dakhiliyah|Samail|سمائل|Tawi al Qadimah|طوي القديمة|23.29398|58.18289|
pickup_dakhiliyah|Samail|سمائل|Tawi Dahman|طوي دهمان|23.30302|58.04237|
pickup_dakhiliyah|Samail|سمائل|Faruh|فاروه|23.30389|58.03395|
pickup_dakhiliyah|Samail|سمائل|Luzugh al Jadidah|لزغ الجديدة|23.32619|58.10114|
pickup_dakhiliyah|Samail|سمائل|Widayy Juhhah|ودي جحة|23.27129|58.14452|
pickup_dakhiliyah|Samail|سمائل|Al Manzifah|المنزفة|23.12954|58.26815|
pickup_dakhiliyah|Samail|سمائل|Al Jannuriyah|الجنورية|23.31865|58.01903|
pickup_dakhiliyah|Samail|سمائل|Ad Dann|الدن|23.30457|58.02953|Ad Dan
pickup_dakhiliyah|Samail|سمائل|Ar Rumrami|الرمرامي|23.32936|58.16381|
pickup_dakhiliyah|Samail|سمائل|As Sahmiyah|السحمية|23.26095|58.14493|
pickup_dakhiliyah|Samail|سمائل|Ash Shiriah|الشريعة|23.36003|58.1072|
pickup_dakhiliyah|Samail|سمائل|Al Ghubayra|الغبيراء|23.3408|58.20671|
pickup_dakhiliyah|Samail|سمائل|Al Murr|المر|23.30736|58.02514|Al Mur
pickup_dakhiliyah|Samail|سمائل|Al Mazra|المزرع|23.30589|58.04546|
pickup_dakhiliyah|Samail|سمائل|Al Misih|المسيح|23.29449|58.04412|
pickup_dakhiliyah|Samail|سمائل|An Niaymah|النعيمة|23.31121|58.04939|
pickup_dakhiliyah|Samail|سمائل|An Nujayd|النجيد|23.3757|58.04262|
pickup_dakhiliyah|Samail|سمائل|Al Mulayhah|المليحة|23.36812|58.05296|
pickup_dakhiliyah|Samail|سمائل|Al Ula|العلاء|23.35585|58.04845|
pickup_dakhiliyah|Samail|سمائل|Fayhah|فيحة|23.35495|58.04245|
pickup_dakhiliyah|Samail|سمائل|Al Misfah|المسفاة|23.35593|58.0317|
pickup_dakhiliyah|Samail|سمائل|Wadi al Birak|وادي البرك|23.27878|58.07758|
pickup_dakhiliyah|Samail|سمائل|As Samyah|الصمية|23.27417|58.18084|
pickup_dakhiliyah|Samail|سمائل|Al Khatu|الخطو|23.35937|58.02974|
pickup_dakhiliyah|Samail|سمائل|Al Muqsad|المقصاد|23.05616|57.95943|
pickup_dakhiliyah|Samail|سمائل|Al Uwaynah|العوينة|23.29894|58.06174|
pickup_dakhiliyah|Samail|سمائل|Wughlah||23.10486|57.83124|
pickup_dakhiliyah|Samail|سمائل|Tawiyah||23.28048|58.03893|
pickup_dakhiliyah|Samail|سمائل|Qarn Sawadiyah||23.07854|57.93758|Qurn Sawadiya
pickup_dakhiliyah|Samail|سمائل|Mudrah||23.29933|58.06036|
pickup_dakhiliyah|Samail|سمائل|Karku||23.36667|58.05|
pickup_dakhiliyah|Samail|سمائل|Hamma||23.10664|57.8232|
pickup_dakhiliyah|Samail|سمائل|Al Haqq||23.15|57.81667|
pickup_dakhiliyah|Samail|سمائل|Bayt Jabal||23.31386|58.00714|
pickup_dakhiliyah|Samail|سمائل|Madarah||23.30493|58.00211|
pickup_dakhiliyah|Samail|سمائل|Murih||23.30884|58.00494|
pickup_dakhiliyah|Samail|سمائل|Ghayl ad Dakk||23.31645|58.01559|
pickup_dakhiliyah|Samail|سمائل|Uwaynah||23.29949|58.04226|
pickup_dakhiliyah|Samail|سمائل|Shurayjah||23.30944|58.01444|
pickup_dakhiliyah|Samail|سمائل|Rasibah||23.30984|58.02112|
pickup_dakhiliyah|Samail|سمائل|Hajir Rakah||23.31396|58.03613|
pickup_dakhiliyah|Samail|سمائل|Tawidah||23.30699|58.03324|
pickup_dakhiliyah|Samail|سمائل|Badi||23.35677|58.04649|
pickup_dakhiliyah|Samail|سمائل|Thina||23.25111|58.09028|
pickup_dakhiliyah|Samail|سمائل|Dasir||23.25111|58.10111|Uqq
pickup_dakhiliyah|Samail|سمائل|Sharik||23.23361|58.07972|
pickup_dakhiliyah|Samail|سمائل|Al Madrah Samail||23.31034|57.94554|
pickup_dakhiliyah|Bidbid|بدبد|Bidbid|بدبد|23.40787|58.1283|
pickup_dakhiliyah|Bidbid|بدبد|Hayy Murtafaat al Furfarah|حي مرتفعات الفرفارة|23.40803|58.07916|
pickup_dakhiliyah|Bidbid|بدبد|Hayy Wadi ad Dabaun|حي وادي الضبعون|23.41991|58.11743|
pickup_dakhiliyah|Bidbid|بدبد|Al Wasit|الواسط|23.15609|58.31181|
pickup_dakhiliyah|Bidbid|بدبد|Waghlat Awlad Wadi|وغلة أولاد وادي|23.42961|58.1312|Waghlah
pickup_dakhiliyah|Bidbid|بدبد|Thumayd|ثميد|23.42679|58.09492|
pickup_dakhiliyah|Bidbid|بدبد|At Tasawir|التصاوير|23.48824|58.1042|
pickup_dakhiliyah|Bidbid|بدبد|Sial|سعال|23.45072|58.21966|
pickup_dakhiliyah|Bidbid|بدبد|Qurta|قرطاع|23.41671|58.13636|
pickup_dakhiliyah|Bidbid|بدبد|Qiayd|قعيد|23.45054|58.11089|Qayd;Quayd
pickup_dakhiliyah|Bidbid|بدبد|Mazra Wadi an Nujum|مزرع وادي النجوم|23.41727|58.14699|
pickup_dakhiliyah|Bidbid|بدبد|Naqsi|نقصي|23.10892|58.35386|
pickup_dakhiliyah|Bidbid|بدبد|Nafaa|نفعاء|23.39851|58.14395|Nafah
pickup_dakhiliyah|Bidbid|بدبد|Al Maghrah|المغرة|23.45829|58.22695|Mughrah
pickup_dakhiliyah|Bidbid|بدبد|Ghirabah|غرابة|23.33242|58.2266|Mughrabah;Gharbah
pickup_dakhiliyah|Bidbid|بدبد|Tawi Mansur|طوي منصور|23.4673|58.10146|
pickup_dakhiliyah|Bidbid|بدبد|Jurdmanah|جردمانة|23.23972|58.23417|
pickup_dakhiliyah|Bidbid|بدبد|Hindarut|هندروت|23.12206|58.363|
pickup_dakhiliyah|Bidbid|بدبد|Hammim|حميم|23.4443|58.09748|
pickup_dakhiliyah|Bidbid|بدبد|Fanja|فنجاء|23.45794|58.09861|Fanjah
pickup_dakhiliyah|Bidbid|بدبد|As Sukhnah|السخنة|23.43776|58.20329|Sukhnah
pickup_dakhiliyah|Bidbid|بدبد|Al Amqat|العمقات|23.44445|58.12839|
pickup_dakhiliyah|Bidbid|بدبد|Al Mulaynah|الملينة|23.43481|58.13633|Al Mulayyinah;Al Mulayyanah;Al Milaynah
pickup_dakhiliyah|Bidbid|بدبد|Al Furfarah|الفرفارة|23.41251|58.09012|
pickup_dakhiliyah|Bidbid|بدبد|Al Hann|الحن|23.32399|58.2262|
pickup_dakhiliyah|Bidbid|بدبد|Musibit|مسبت|23.29686|58.22551|Misibt
pickup_dakhiliyah|Bidbid|بدبد|Al Khazinah|الخزينة|23.11708|58.31684|
pickup_dakhiliyah|Bidbid|بدبد|Minaythirah|منيثيرة|23.1079|58.30508|
pickup_dakhiliyah|Bidbid|بدبد|Al Khatm|الخطم|23.45525|58.10983|
pickup_dakhiliyah|Bidbid|بدبد|Hillat ad Diwayyah|حلة الدوية|23.47266|58.10581|
pickup_dakhiliyah|Bidbid|بدبد|As Saadi|السعادي|23.44761|58.11755|
pickup_dakhiliyah|Bidbid|بدبد|Hillat ash Shishah|حلة الشيشة|23.46004|58.1227|
pickup_dakhiliyah|Bidbid|بدبد|Hillat az Zalam|حلة الظلام|23.46468|58.10903|
pickup_dakhiliyah|Bidbid|بدبد|Hillat al Quds|حلة القدس|23.46901|58.1114|
pickup_dakhiliyah|Bidbid|بدبد|Sib Mahri|سيب مهري|23.47331|58.10869|
pickup_dakhiliyah|Bidbid|بدبد|Sayh al Ahmar|سيح الأحمر|23.46567|58.15874|
pickup_dakhiliyah|Bidbid|بدبد|Al Batha|البطحاء|23.45246|58.17636|
pickup_dakhiliyah|Bidbid|بدبد|Al Janib ash Sharqi|الجانب الشرقي|23.45666|58.10661|
pickup_dakhiliyah|Bidbid|بدبد|Al Hanjuriyah|الحنجورية|23.3434|58.22336|
pickup_dakhiliyah|Bidbid|بدبد|Ash Sharjah|الشرجة|23.48003|58.1075|
pickup_dakhiliyah|Bidbid|بدبد|Al Aqabah|العقبة|23.45622|58.11143|Al Aqbah
pickup_dakhiliyah|Bidbid|بدبد|Al Manqal|المنقل|23.44245|58.13141|
pickup_dakhiliyah|Bidbid|بدبد|An Nitayil|النطايل|23.45919|58.10443|
pickup_dakhiliyah|Bidbid|بدبد|Al Waljah|الولجة|23.29212|58.22635|
pickup_dakhiliyah|Bidbid|بدبد|Hillat As Suq|حلة السوق|23.46129|58.11168|
pickup_dakhiliyah|Bidbid|بدبد|Hillat as Sayh ash Sharqi|حلة السيح الشرقي|23.47441|58.1131|
pickup_dakhiliyah|Bidbid|بدبد|Sayh ar Rissah|سيح الرسة|23.29283|58.23257|
pickup_dakhiliyah|Bidbid|بدبد|Mazraat Hurayb|مزرعة حريب|23.45417|58.20032|
pickup_dakhiliyah|Bidbid|بدبد|Maan ar Rahbiyin|معن الرحبيين|23.09679|58.29783|
pickup_dakhiliyah|Bidbid|بدبد|As Suwayqimah|السويقمة|23.26322|58.22775|As Suwayqmah
pickup_dakhiliyah|Bidbid|بدبد|Al Milayhah|المليحة|23.31692|58.2251|
pickup_dakhiliyah|Bidbid|بدبد|Al Muhayrib|المهيريب|23.27923|58.19808|
pickup_dakhiliyah|Bidbid|بدبد|Al Jirjar|الجرجار|23.14124|58.31922|
pickup_dakhiliyah|Bidbid|بدبد|Al Hushi|الحوشي|23.1157|58.31281|
pickup_dakhiliyah|Bidbid|بدبد|Ad Duwayyah|الدوية|23.21649|58.31322|
pickup_dakhiliyah|Bidbid|بدبد|Al Umqiyah|العمقية|23.13206|58.32047|
pickup_dakhiliyah|Bidbid|بدبد|Al Ghubayrah|الغبيرة|23.14085|58.31459|
pickup_dakhiliyah|Bidbid|بدبد|Al Mizayrat ath Thalathah|المزيرعات الثلاثة|23.20353|58.30574|
pickup_dakhiliyah|Bidbid|بدبد|Al Qawrah|القورة|23.10842|58.33376|
pickup_dakhiliyah|Bidbid|بدبد|Hafri|حفري|23.11327|58.34617|
pickup_dakhiliyah|Bidbid|بدبد|Hillat al Buwayrah|حلة البويرة|23.16711|58.31244|
pickup_dakhiliyah|Bidbid|بدبد|Sayh as Sud|سيح السود|23.13635|58.31923|
pickup_dakhiliyah|Bidbid|بدبد|At Tuwayyat al Janubiyah|الطويات الجنوبية|23.47151|58.23671|
pickup_dakhiliyah|Bidbid|بدبد|Najd al Wasit|نجد الواسط|23.16983|58.3108|
pickup_dakhiliyah|Bidbid|بدبد|Al Khubi|الخوبي|23.41309|58.13426|
pickup_dakhiliyah|Bidbid|بدبد|Sayh al Miaydin|سيح المعيدن|23.38903|58.10238|
pickup_dakhiliyah|Bidbid|بدبد|Al Multaqa al Janubiyah|الملتقى الجنوبية|23.3816|58.10051|
pickup_dakhiliyah|Bidbid|بدبد|Al Multaqa ash Shamaliyah|الملتقى الشمالية|23.37447|58.08964|
pickup_dakhiliyah|Bidbid|بدبد|Mazra Bint Sad|مزرع بنت سعد|23.42868|58.11837|
pickup_dakhiliyah|Bidbid|بدبد|Al Buwayrid|البويرد|23.40635|58.12545|
pickup_dakhiliyah|Bidbid|بدبد|Az Zuwayhir|الظويهر|23.22933|58.31368|
pickup_dakhiliyah|Bidbid|بدبد|Al Jahmani|الجهمني|23.08594|58.28585|
pickup_dakhiliyah|Bidbid|بدبد|Al Muhaydith|المحيدث|23.41329|58.1127|
pickup_dakhiliyah|Bidbid|بدبد|Waghlat Awlad Hamid|وغلة أولاد حامد|23.43416|58.10965|
pickup_dakhiliyah|Bidbid|بدبد|Ar Rissah|الرسة|23.45218|58.11572|
pickup_dakhiliyah|Bidbid|بدبد|Mazra al Ghaf|مزرع الغاف|23.27328|58.25649|
pickup_dakhiliyah|Bidbid|بدبد|Al Mazra|المزرع|23.42175|58.13328|
pickup_dakhiliyah|Bidbid|بدبد|Qarn||23.41667|58.1|
pickup_dakhiliyah|Bidbid|بدبد|Multaqa Hadriyah||23.38858|58.10196|
pickup_dakhiliyah|Bidbid|بدبد|Multaqa Alwiyah||23.3736|58.09081|
pickup_dakhiliyah|Bidbid|بدبد|Mazra al Ghaf||23.23425|58.23163|
pickup_dakhiliyah|Bidbid|بدبد|Khawbi||23.41232|58.12429|
pickup_dakhiliyah|Bidbid|بدبد|Busayliyat||23.48082|58.08575|
pickup_dakhiliyah|Bidbid|بدبد|Al Wasit||23.3|58.21667|
pickup_dakhiliyah|Bidbid|بدبد|Mazraat al Hilaylah||23.26309|58.22752|
pickup_dakhiliyah|Bidbid|بدبد|Mazraat al Abyad||23.18139|58.31889|
pickup_dakhiliyah|Bidbid|بدبد|Jaylah||23.10645|58.30481|
pickup_dakhiliyah|Bidbid|بدبد|Khush||23.12421|58.31611|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Qurayyah||23.06872|57.68032|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Az Zikt|الزكت|23.09383|57.43014|Zikt
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Ash Shurayjah|الشريجة|23.07669|57.64534|Ash Shuraiqa;Surayjah;Sharaijah;Shurayjah
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Sayq|سيق|23.0744|57.63965|As Saiq;Saiq
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Sallut|سلوت|23.05318|57.65873|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Ar Rus|الروس|23.15752|57.54203|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Ar Rahbah|الرحبة|22.98575|57.5851|Rakhbah
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Qiyut|قيوت|23.14065|57.4717|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Sab Qashi|ساب قاشع|23.10562|57.51533|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Masirat ar Rawajih|مصيرة الرواجح|23.04349|57.67008|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Mabat|معبت|23.11791|57.45076|Mibat
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Kahf al Hamir|كهف الحمير|23.08856|57.55483|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Ghulayyil|الغليل|23.11889|57.5775|Al Ghilayyil
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Hulaylat|الحليلات|23.13393|57.5609|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Hayl al Yaman|حيل اليمن|23.06974|57.69449|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Hayl al Law|حيل اللاو|22.97224|57.69474|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Ad Duwaykhilah|الدويخلة|23.07904|57.70917|Ad Duwaykhlah
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Wadi Bani Habib|وادي بني حبيب|23.07797|57.60673|Habib
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Maqal|المعقل|23.07736|57.53417|Al Maqul
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|As Sarab|السراب|23.14911|57.55841|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Aqabat al Buyut|عقبة البيوت|23.11789|57.52512|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Ar Rahbah|الرحبة|23.09081|57.52348|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Ilayilinah|العليعلينة|23.11379|57.57814|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Ar Rahdayn|الرهضين|23.12548|57.56822|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Sufalat al Jarir|سفالة الجرير|23.10022|57.55377|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Khutaym|الخطيم|23.09603|57.56458|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Ilayat al Jarir|علاية الجرير|23.09788|57.5564|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|As Saqah|الساقة|23.10337|57.55663|Saqah
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Daan al Hamra|دعن الحمراء|23.06171|57.57236|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Qanfarah|القنفرة|23.06183|57.6677|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Qasha|القشع|23.06632|57.66331|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Aqr|العقر|23.07243|57.66621|Al Aqar;Al Aqur
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Biban|البيبان|23.09274|57.73075|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|As Saqah|الساقة|23.08702|57.74025|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Manakhir|المناخر|23.09173|57.73337|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Ghabah|الغابة|23.08811|57.74041|Al Ghaba
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Muhaybis|المحيبس|23.15351|57.53922|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Masmudah|المسمودة|23.11576|57.52347|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Far|الفرع|23.08223|57.50814|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Ras ash Shaykh|رأس الشيخ|23.088|57.55654|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Safi Sahra|صفي صحراء|23.09449|57.55622|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Jarir|الجرير|23.09793|57.55169|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Marwah|مروح|23.01958|57.59379|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|As Sab|الساب|23.07167|57.60451|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Kahf al Ahmar|كهف الأحمر|23.13206|57.58682|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Daan al Busaytin|دعن البسيتين|23.13415|57.58839|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Riyad al Jabal|رياض الجبل|23.12431|57.62432|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Dar al Atm|دار العتم|23.11651|57.66159|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Jabal al Akhdar|الجبل الأخضر|23.08148|57.67924|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Hillat ash Sharaf|حلة الشرف|23.06623|57.64185|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Sayh Qutnah|سيح قطنة|23.07343|57.67567|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Ash Shayif|الشيف|23.0252|57.69318|Ash Shayf
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|As Sarah|السراة|23.04009|57.71239|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Ruways al Ahmar|رويس الأحمر|23.05419|57.72698|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Majazah|المجازة|23.06348|57.69679|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Ras al Muhtajilah|رأس المحتجلة|23.07432|57.72007|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Aqabat Izah|عقبة إزح|23.09238|57.6939|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Murwah al Jadidah|مروح الجديدة|22.99397|57.58478|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Hayl Sisah|حيل سيسة|22.99463|57.70478|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Yawiyah||23.14222|57.44722|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Saqrah||23.13838|57.66813|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Sharjat Saqabah||23.14486|57.56321|Shurayjat Thuqbah
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Shanut||23.11629|57.66007|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Misfah al Halfayn||23.09417|57.75639|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Hayl||23.08333|57.51667|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Asaqat Bilarb||23.10792|57.56423|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Khutaym||23.14972|57.52944|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Ras al Qaraah||23.13069|57.59001|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Qarr Shamis||23.16121|57.53809|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Mukhayti||23.13656|57.67214|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Khadirah||23.07663|57.53673|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Huwir||23.07417|57.55|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Salaylah||23.1125|57.54111|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Ala||23.08091|57.61399|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Ayn||23.0726|57.6625|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Al Haqq||23.09611|57.75861|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Rasin||23.00795|57.69803|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Zekt||23.09414|57.42996|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Hayil Aleshaishat||23.10358|57.44794|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Hayil Aldeyar||23.14375|57.53909|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Alhad||23.10592|57.57913|
pickup_dakhiliyah|Al Jabal Al Akhdar|الجبل الأخضر|Alkanfarah||23.06175|57.66713|
pickup_batinah|Sohar|صحار|Sohar Industrial Area|منطقة صحار الصناعية|24.42968|56.57029|Mantaqat Suhar as Sinaiyah;Suhar Industrial Area
pickup_batinah|Sohar|صحار|Falaj Al Awhi Industrial Area|منطقة فلج العوهي الصناعية|24.38482|56.65295|Mantaqat Falaj al Awhi as Sinaiyah
pickup_batinah|Sohar|صحار|Az Zafaran|الزعفران|24.41232|56.70476|
pickup_batinah|Sohar|صحار|Wayt|ويت|23.90374|56.52351|
pickup_batinah|Sohar|صحار|Ath Thuwayb|الثويب|24.15246|56.45511|Tuwaybah
pickup_batinah|Sohar|صحار|As Suwayhirah as Sahil|الصويحرة الساحل|24.31642|56.78289|Sawaiharah;Suwaihara
pickup_batinah|Sohar|صحار|As Suhaylah ash Sharqiyah|السهيلة الشرقية|24.26789|56.37106|Sahaiah;Sahailah;Sahaila;Suhaylah
pickup_batinah|Sohar|صحار|Ash Sharjah|الشرجة|24.1025|56.41664|Sharjah
pickup_batinah|Sohar|صحار|Sham|شام|23.88933|56.54024|
pickup_batinah|Sohar|صحار|As Sanqar|الصنقر|24.43386|56.6793|
pickup_batinah|Sohar|صحار|Sallan|صلان|24.3937|56.72721|
pickup_batinah|Sohar|صحار|Sahban|صهبان|24.19098|56.31814|Sahiban
pickup_batinah|Sohar|صحار|Majz al Kubra|مجز الكبرى|24.24736|56.83033|Majiz
pickup_batinah|Sohar|صحار|Majis|مجيس|24.45593|56.65508|
pickup_batinah|Sohar|صحار|Huwaylat Ghala|حويلات غلا|24.19283|56.29478|Khuwaylah
pickup_batinah|Sohar|صحار|Al Khubaytah|الخبيتة|24.00589|56.50995|Khubayfah;Khabeifa;Khubaytah
pickup_batinah|Sohar|صحار|Khawr as Siyabi|خور السيابي|24.29225|56.77931|
pickup_batinah|Sohar|صحار|Khawr al Hulw|خور الحلو|24.30711|56.79067|
pickup_batinah|Sohar|صحار|Al Khan|الخان|24.22195|56.34925|Khan
pickup_batinah|Sohar|صحار|Hillat ash Shaykh Hassan|حلة الشيخ حسان|24.34415|56.76422|
pickup_batinah|Sohar|صحار|Hayl al Ashkhariyin|حيل الاشخريين|24.04963|56.56734|
pickup_batinah|Sohar|صحار|Haybi|حيبي|23.91643|56.55417|
pickup_batinah|Sohar|صحار|Hillat as Sibarah|حلة الصبارة|24.34985|56.75917|
pickup_batinah|Sohar|صحار|Hansi|حنصي|24.21785|56.36067|
pickup_batinah|Sohar|صحار|Halahil Bani Ghayth|حلاحل بني غيث|24.0714|56.38804|
pickup_batinah|Sohar|صحار|Al Hazirah|الحظيرة|24.37145|56.743|
pickup_batinah|Sohar|صحار|Ghayl ash Shabul as Sahil|غيل الشبول الساحل|24.33521|56.77069|Al Ghayl
pickup_batinah|Sohar|صحار|Al Farfar|الفرفار|24.19635|56.35877|
pickup_batinah|Sohar|صحار|Falaj al Qabail|فلج القبائل|24.42509|56.60743|
pickup_batinah|Sohar|صحار|Al Awhi|العوهي|24.40202|56.66893|Uhi;Auhi
pickup_batinah|Sohar|صحار|Ath Thuqbah|الثقبة|24.26172|56.31393|Ath Thaqbah
pickup_batinah|Sohar|صحار|Ath Thabat|الثبات|24.09086|56.43128|
pickup_batinah|Sohar|صحار|Arja||24.45|56.56667|
pickup_batinah|Sohar|صحار|Umq|عمق|24.44053|56.67276|Amq
pickup_batinah|Sohar|صحار|Al Uwaynat as Sahil|العوينات الساحل|24.27269|56.81484|
pickup_batinah|Sohar|صحار|Al Khadd|الخد|23.8548|56.55533|Al Khaddah;Al Khad
pickup_batinah|Sohar|صحار|Huyul Bani Isa|حيول بني عيسى|23.93183|56.39892|
pickup_batinah|Sohar|صحار|Al Hushaymiyah|الهشيمية|23.93293|56.42004|Al Hishmah;Al Hishaymiyyah
pickup_batinah|Sohar|صحار|Al Ghuzayfah|الغظيفة|23.98833|56.48583|Ghairaifah;Gharaifah;Al Ghuraifa;Al Ghurayfah
pickup_batinah|Sohar|صحار|Uqayr Bani Isa|عقير بني عيسى|23.98207|56.40908|
pickup_batinah|Sohar|صحار|Al Umayrah|العميرة|24.15542|56.4273|
pickup_batinah|Sohar|صحار|Al Ablah|العبلة|24.08404|56.47017|Al Isbalah
pickup_batinah|Sohar|صحار|Katm|كتم|23.89623|56.56426|Aktam
pickup_batinah|Sohar|صحار|Al Jall|الجل|23.92966|56.40964|Al Jull;Al Jul
pickup_batinah|Sohar|صحار|Qufays|قفيص|23.95651|56.43753|
pickup_batinah|Sohar|صحار|Al Khabat|الخبات|23.98438|56.49166|
pickup_batinah|Sohar|صحار|Al Hijal|الحجال|23.93707|56.54691|
pickup_batinah|Sohar|صحار|Kabyat|كبيات|23.93715|56.56435|
pickup_batinah|Sohar|صحار|Hajz|حجز|23.92091|56.56611|
pickup_batinah|Sohar|صحار|Al Afifah|العفيفة|24.42307|56.69189|
pickup_batinah|Sohar|صحار|Majan|مجان|24.41862|56.57791|
pickup_batinah|Sohar|صحار|Harat ash Shaykh|حارة الشيخ|24.43633|56.64566|
pickup_batinah|Sohar|صحار|Al Khuwayriyah|الخويرية|24.44707|56.63285|Al Khuwayrah
pickup_batinah|Sohar|صحار|Khushayshat al Milh|خشيشة الملح|24.37441|56.51759|
pickup_batinah|Sohar|صحار|Al Wuqaybah|الوقيبة|24.36071|56.73797|Al Waqaybah;Al Wiqaybah
pickup_batinah|Sohar|صحار|Al Ghushbah|الغشبة|24.39783|56.69356|Al Ghashbah
pickup_batinah|Sohar|صحار|Baynunah|بينونة|24.23702|56.82585|
pickup_batinah|Sohar|صحار|Al Jaja|الجعجاع|23.99404|56.54293|
pickup_batinah|Sohar|صحار|Hayl Muhanna|حيل مهنا|23.99407|56.53411|
pickup_batinah|Sohar|صحار|Al Husayyah|الحصية|24.19853|56.52088|
pickup_batinah|Sohar|صحار|Ad Duhaybah|الدهيبة|24.19493|56.51263|Ad Dihaybah
pickup_batinah|Sohar|صحار|Raddat as Sidr|ردة السدر|24.154|56.52943|
pickup_batinah|Sohar|صحار|Zahrat ar Riyamah|ظهرة الريامة|24.13942|56.50156|
pickup_batinah|Sohar|صحار|An Nuwayrinjah|النويرنجة|24.12698|56.50939|
pickup_batinah|Sohar|صحار|Rakkat ar Rawashid|ركة الرواشد|24.07342|56.50878|
pickup_batinah|Sohar|صحار|Al Ghushayn|الغشين|24.06938|56.51254|
pickup_batinah|Sohar|صحار|Dalah|ضالة|24.05999|56.53277|
pickup_batinah|Sohar|صحار|Al Jamud|الجامود|24.02584|56.51396|
pickup_batinah|Sohar|صحار|Al Khuwayriyah|الخويرية|24.02339|56.50733|
pickup_batinah|Sohar|صحار|Al Asil|الأسيل|24.01992|56.52424|Al Asayl
pickup_batinah|Sohar|صحار|Sharjat ad Dab|شرجة الضبع|24.01448|56.53748|
pickup_batinah|Sohar|صحار|As Suwaydi|السويدي|24.0028|56.55285|
pickup_batinah|Sohar|صحار|As Sahlah|السهلة|24.05825|56.54351|
pickup_batinah|Sohar|صحار|Ash Shubaybat|الشبيبات|24.06346|56.5586|
pickup_batinah|Sohar|صحار|Al Huzaymat|الحزيمات|24.10623|56.5285|
pickup_batinah|Sohar|صحار|At Tuwa|الطوا|24.1364|56.55601|
pickup_batinah|Sohar|صحار|Al Fajj|الفج|24.18212|56.54689|Al Faj
pickup_batinah|Sohar|صحار|Tawi al Hamra|طوي الحمراء|24.19045|56.55059|
pickup_batinah|Sohar|صحار|Al Maghar|المغر|24.20909|56.54335|
pickup_batinah|Sohar|صحار|Al Jihal|الجحل|24.23378|56.55653|
pickup_batinah|Sohar|صحار|Ar Rissah|الرسة|24.24839|56.58578|
pickup_batinah|Sohar|صحار|Uqdat ash Shikal|عقدة الشكل|24.24347|56.57766|
pickup_batinah|Sohar|صحار|Al Ashkharah|الأشخرة|24.19614|56.57487|
pickup_batinah|Sohar|صحار|Sadah|سعدة|24.19016|56.55875|
pickup_batinah|Sohar|صحار|Batha al Maaniq|بطحاء المعانيق|24.13824|56.56398|
pickup_batinah|Sohar|صحار|Jarurah|جرورة|24.08942|56.57528|
pickup_batinah|Sohar|صحار|Khubayyah|خبية|24.07292|56.57736|
pickup_batinah|Sohar|صحار|Nuslat Wadi al Faras|نصلة وادي الفرس|24.12072|56.59811|
pickup_batinah|Sohar|صحار|Az Zulayqah|الزليقة|24.20399|56.59028|Az Zilayqah
pickup_batinah|Sohar|صحار|Al Anbar|العنبر|24.21865|56.6113|
pickup_batinah|Sohar|صحار|Ghubbat al Muslal|غبة المصلال|24.24896|56.59099|
pickup_batinah|Sohar|صحار|Al Mudayrib|المضيرب|24.19495|56.62159|
pickup_batinah|Sohar|صحار|Bir Jamm|بير جم|24.16555|56.63503|
pickup_batinah|Sohar|صحار|As Sifayy|الصفي|24.19826|56.65635|
pickup_batinah|Sohar|صحار|Al Huqban|الحقبان|24.22101|56.66847|
pickup_batinah|Sohar|صحار|Sayh al Burayr|سيح البرير|23.97868|56.50777|
pickup_batinah|Sohar|صحار|Al Ajma|العجماء|23.95234|56.53866|
pickup_batinah|Sohar|صحار|Al Qarn al Akhdar|القرن الأخضر|23.92502|56.52026|
pickup_batinah|Sohar|صحار|Halahil Bani Isa|حلاحل بني عيسى|23.91438|56.51188|
pickup_batinah|Sohar|صحار|Suwaydi|سويدي|23.88657|56.53518|
pickup_batinah|Sohar|صحار|Dafa al Hayl|دفأ الحيل|23.88846|56.58892|
pickup_batinah|Sohar|صحار|Rawl Ghanshur|رول غنشور|23.89151|56.58734|
pickup_batinah|Sohar|صحار|Hayl Lusayl|حيل لسيل|23.92844|56.55116|
pickup_batinah|Sohar|صحار|Misyal as Sidr|مسيال السدر|24.35494|56.51261|
pickup_batinah|Sohar|صحار|Wali|ولي|24.34325|56.51706|
pickup_batinah|Sohar|صحار|Shafan|شفان|24.30229|56.5573|
pickup_batinah|Sohar|صحار|Wadi Bargha|وادي برغا|24.27599|56.52553|
pickup_batinah|Sohar|صحار|Yanbu|ينبع|24.25208|56.53619|
pickup_batinah|Sohar|صحار|Al Uwaynat|العوينات|24.25955|56.61043|
pickup_batinah|Sohar|صحار|Al Farjah|الفرجة|24.29979|56.57381|Al Furjah
pickup_batinah|Sohar|صحار|Al Burayd|البريد|24.43921|56.61915|
pickup_batinah|Sohar|صحار|Al Jafrah|الجفرة|24.43227|56.65089|Al Jufrah
pickup_batinah|Sohar|صحار|Al Multaqa|الملتقى|24.41904|56.6719|
pickup_batinah|Sohar|صحار|Masham|مشام|24.26659|56.64919|
pickup_batinah|Sohar|صحار|Muwaylih|مويلح|24.30961|56.68871|
pickup_batinah|Sohar|صحار|Harat ash Sharjah|حارة الشرجة|24.33698|56.71901|
pickup_batinah|Sohar|صحار|Al Hambar|الهمبار|24.34051|56.74208|
pickup_batinah|Sohar|صحار|At Turayf|الطريف|24.36001|56.71766|
pickup_batinah|Sohar|صحار|Al Hijrah|الحجرة|24.36448|56.74737|
pickup_batinah|Sohar|صحار|Karwan|كروان|24.38401|56.73356|
pickup_batinah|Sohar|صحار|Falaj as Suq|فلج السوق|24.37829|56.56061|
pickup_batinah|Sohar|صحار|Dafra|دفرا|23.93114|56.47754|
pickup_batinah|Sohar|صحار|Al Juwar|الجوار|23.96243|56.42613|
pickup_batinah|Sohar|صحار|Al Bayda|البيضاء|23.96004|56.44524|
pickup_batinah|Sohar|صحار|Zahirat as Sidaf|ظاهرة السيداف|23.95793|56.45412|
pickup_batinah|Sohar|صحار|Ash Shuwayi|الشويعي|23.96985|56.4732|
pickup_batinah|Sohar|صحار|Zahrat Walay|ظهرة ولاي|24.32113|56.4996|
pickup_batinah|Sohar|صحار|Al Yass|اليس|24.27781|56.30693|Al Yas
pickup_batinah|Sohar|صحار|As Sudayf|السديف|24.29443|56.35742|
pickup_batinah|Sohar|صحار|Hayl al Udah|حيل العضاة|24.29891|56.3552|
pickup_batinah|Sohar|صحار|As Suwayh|السويح|24.30586|56.33699|
pickup_batinah|Sohar|صحار|Al Faqarah|الفقارة|24.31343|56.33613|
pickup_batinah|Sohar|صحار|Wadi al Huwayl|وادي الحويل|24.25963|56.39003|
pickup_batinah|Sohar|صحار|Al Ghubrah|الغبرة|24.25446|56.4616|
pickup_batinah|Sohar|صحار|Wadi Nasil|وادي نسيل|24.28457|56.4302|
pickup_batinah|Sohar|صحار|Wadi al Uwaynah|وادي العوينة|24.28875|56.47742|
pickup_batinah|Sohar|صحار|As Saghah|الصاغة|24.33348|56.47285|
pickup_batinah|Sohar|صحار|Madiq|مضيق|24.33578|56.49828|
pickup_batinah|Sohar|صحار|Hawawah|حواوة|24.37973|56.48136|
pickup_batinah|Sohar|صحار|As Suhaylah al Gharbiyah|السهيلة الغربية|24.26255|56.36429|As Sihaylah al Gharbiyyah
pickup_batinah|Sohar|صحار|As Siya|السياء|24.23361|56.29649|
pickup_batinah|Sohar|صحار|Al Milhi|الملحي|24.234|56.30925|
pickup_batinah|Sohar|صحار|Al Jahili|الجاهلي|24.20097|56.3159|
pickup_batinah|Sohar|صحار|Al Qutun|القطن|24.08121|56.35863|
pickup_batinah|Sohar|صحار|Ash Shuhaysah|الشحيسة|24.17938|56.35891|
pickup_batinah|Sohar|صحار|Hayl al Jawari|حيل الجواري|24.21165|56.35508|
pickup_batinah|Sohar|صحار|Sayh Zahr al Kharij|سيح ظهر الخارج|24.22511|56.32982|
pickup_batinah|Sohar|صحار|Al Huwaylat|الحويلات|24.2279|56.31949|
pickup_batinah|Sohar|صحار|Al Jall|الجل|24.22841|56.35266|Al Jal
pickup_batinah|Sohar|صحار|Zahran at Tawi|ظهران الطوي|24.23612|56.34963|
pickup_batinah|Sohar|صحار|Hayl al Ghawani|حيل الغواني|24.21176|56.3846|
pickup_batinah|Sohar|صحار|Liajmi|لعجمي|24.20845|56.42934|
pickup_batinah|Sohar|صحار|Al Khabat|الخبات|24.15002|56.4287|
pickup_batinah|Sohar|صحار|Abu Khatwatayn|أبو خطوتين|24.09568|56.42905|
pickup_batinah|Sohar|صحار|Al Mutaarshah|المتعارشة|24.07508|56.42203|
pickup_batinah|Sohar|صحار|Al Masaqah|المساقة|24.0798|56.43142|
pickup_batinah|Sohar|صحار|Ash Sharah|الشعرة|24.05824|56.39447|
pickup_batinah|Sohar|صحار|Zahrat ar Raqq|ظهرة الرق|24.0517|56.38821|
pickup_batinah|Sohar|صحار|Zahir az Zurub|ظاهر الزروب|24.05437|56.381|
pickup_batinah|Sohar|صحار|Wadi Sadam|وادي صدم|24.05134|56.42495|
pickup_batinah|Sohar|صحار|Rawgh Wadi Abalah|روغ وادي عبالة|24.0231|56.48629|
pickup_batinah|Sohar|صحار|As Sudayfah|الصديفة|24.02731|56.48389|
pickup_batinah|Sohar|صحار|Al Jayf|الجيف|24.03295|56.47718|Al Jiyaf
pickup_batinah|Sohar|صحار|Al Khabt|الخبت|24.07976|56.45778|
pickup_batinah|Sohar|صحار|Al Ubaylah|العبيلة|24.07908|56.47909|
pickup_batinah|Sohar|صحار|Al Uqayr|العقير|24.09119|56.44574|Al Iqayr
pickup_batinah|Sohar|صحار|Hayyid|حيض|24.0941|56.45206|
pickup_batinah|Sohar|صحار|Al Batnan|البطنان|24.09803|56.47286|Al Butnan
pickup_batinah|Sohar|صحار|Al Matrah|المطرح|24.10435|56.4697|
pickup_batinah|Sohar|صحار|Maghshiyah|مغشية|24.1375|56.46391|
pickup_batinah|Sohar|صحار|Hayl Nakhl|حيل نخل|24.15564|56.4341|
pickup_batinah|Sohar|صحار|Al Bathah|البطحة|24.14481|56.49992|
pickup_batinah|Sohar|صحار|Fajj al Ghaf|فج الغاف|24.16168|56.48592|
pickup_batinah|Sohar|صحار|As Suwaydiqiyah|السويدقية|24.16092|56.49876|As Siwaydqiyyah
pickup_batinah|Sohar|صحار|Qubur Zalim|قبور ظالم|24.17423|56.46977|
pickup_batinah|Sohar|صحار|Al Furaysh|الفريش|24.19024|56.4737|Al Firaysh
pickup_batinah|Sohar|صحار|Wadi al Aqaq|وادي العقق|24.21136|56.46955|
pickup_batinah|Sohar|صحار|Al Mughayrif|المغيريف|24.21786|56.47139|Al Mighayrif
pickup_batinah|Sohar|صحار|Al Qabrah|القبرة|24.24768|56.45059|
pickup_batinah|Sohar|صحار|Al Ghuraf|الغرف|24.28261|56.80627|
pickup_batinah|Sohar|صحار|Al Uwaynat|العوينات|24.28585|56.73581|
pickup_batinah|Sohar|صحار|As Suwayhirah|الصويحرة|24.31189|56.77242|
pickup_batinah|Sohar|صحار|Suwar||24.01667|56.46667|
pickup_batinah|Sohar|صحار|Sihlat||24.33173|56.5155|
pickup_batinah|Sohar|صحار|Sarid||23.92809|56.39111|
pickup_batinah|Sohar|صحار|Riqqah||24.08333|56.46667|
pickup_batinah|Sohar|صحار|Hillat al Balush||24.31778|56.78222|
pickup_batinah|Sohar|صحار|Hayl Hamiyah||24.15|56.4|
pickup_batinah|Sohar|صحار|Hayl al Musakhkhar||24.1|56.41667|
pickup_batinah|Sohar|صحار|Ash Shizaw||24.35472|56.75417|
pickup_batinah|Sohar|صحار|Wadi Forest||24.18333|56.65|
pickup_batinah|Sohar|صحار|Fasiqah||24.42222|56.69194|
pickup_batinah|Sohar|صحار|Al Hunaynah||24.41667|56.7|
pickup_batinah|Sohar|صحار|Al Malab||24.43556|56.64639|
pickup_batinah|Shinas|شناص|Umm Samasim||24.73333|56.45|
pickup_batinah|Shinas|شناص|Al Wudayyat|الوديات|24.77849|56.45487|Al Widayyat;Widayyat
pickup_batinah|Shinas|شناص|Turayf Hajji|طريف حجي|24.67294|56.4785|
pickup_batinah|Shinas|شناص|Tumayt|طميت|24.75581|56.22465|Tamait
pickup_batinah|Shinas|شناص|Hillat al Khusaybi|حلة الخصيبي|24.66004|56.51295|
pickup_batinah|Shinas|شناص|Sur Bani Khuzaymah|سور بني خزيمة|24.66891|56.50522|
pickup_batinah|Shinas|شناص|Sur al Mazari|سور المزاريع|24.64425|56.50694|
pickup_batinah|Shinas|شناص|Sur al Balush|سور البلوش|24.62182|56.52385|
pickup_batinah|Shinas|شناص|Sur al Abri|سور العبري|24.65167|56.50456|
pickup_batinah|Shinas|شناص|Rajma|رجماء|24.62786|56.27528|
pickup_batinah|Shinas|شناص|Muslaf|مسلف|24.70013|56.29193|Mislif
pickup_batinah|Shinas|شناص|Al Mushabbah|المشبح|24.7998|56.20326|Mushebba
pickup_batinah|Shinas|شناص|Khatmat Milahah|خطمة ملاحة|24.9739|56.36494|
pickup_batinah|Shinas|شناص|Humayra|حميراء|24.69446|56.46639|
pickup_batinah|Shinas|شناص|Al Makhamirah|المخامرة|24.61544|56.53645|
pickup_batinah|Shinas|شناص|Fayd|فيض|24.70368|56.30288|
pickup_batinah|Shinas|شناص|Al Farfarah|الفرفارة|24.70892|56.45805|
pickup_batinah|Shinas|شناص|Ad Dawanij|الدوانيج|24.58278|56.55639|
pickup_batinah|Shinas|شناص|Abu Baqarah|أبو بقرة|24.86801|56.40387|
pickup_batinah|Shinas|شناص|Aswad|أسود|24.86981|56.32471|
pickup_batinah|Shinas|شناص|Al Aqr|العقر|24.80935|56.43813|Aqr;Al Aqur
pickup_batinah|Shinas|شناص|Murayr al Matarish|مرير المطاريش|24.92999|56.38816|Murair;Al Murair;Murayr;Al Murayr
pickup_batinah|Shinas|شناص|Khadrawayn|خضراوين|24.85444|56.40333|Al Khadhrawain;Khadhrawain
pickup_batinah|Shinas|شناص|Al Bulaydah|البليدة|24.84157|56.41588|Al Bilaydah
pickup_batinah|Shinas|شناص|Asrar Bani Umar|أسرار بني عمر|24.60037|56.53595|
pickup_batinah|Shinas|شناص|Asrar Bani Sad|أسرار بني سعد|24.58714|56.52919|
pickup_batinah|Shinas|شناص|Ajib|عجيب|24.77778|56.28972|
pickup_batinah|Shinas|شناص|Al Hawz|الحوز|24.59571|56.54782|
pickup_batinah|Shinas|شناص|As Sayfiyah|السيفية|24.82702|56.43003|
pickup_batinah|Shinas|شناص|Al Umani|العماني|24.75108|56.46591|Umm al Anah
pickup_batinah|Shinas|شناص|Al Hamiliyah|الهاملية|24.73397|56.45284|
pickup_batinah|Shinas|شناص|Sur Bani Hammad|سور بني حماد|24.6697|56.48425|
pickup_batinah|Shinas|شناص|Al Hayl|الحيل|24.69839|56.26474|
pickup_batinah|Shinas|شناص|Ad Dar|الدار|24.63544|56.28885|
pickup_batinah|Shinas|شناص|Zahrat ad Durfan|ظهرة الضرفان|24.63484|56.29987|
pickup_batinah|Shinas|شناص|Az Zahrah|الظهرة|24.62665|56.27279|
pickup_batinah|Shinas|شناص|Al Falaj|الفلج|24.62765|56.28169|
pickup_batinah|Shinas|شناص|Al Jaja|الجعجاع|24.62336|56.27715|
pickup_batinah|Shinas|شناص|Al Hajir|الحاجر|24.57782|56.28665|
pickup_batinah|Shinas|شناص|Al Alya|العليا|24.57917|56.28954|
pickup_batinah|Shinas|شناص|Duwayqah|ضويقة|24.57821|56.29325|
pickup_batinah|Shinas|شناص|Al Maghrazah|المغرازة|24.57589|56.28665|
pickup_batinah|Shinas|شناص|Ath Thawwarah|الثوارة|24.58071|56.31822|
pickup_batinah|Shinas|شناص|Shuwaykil|شويكل|24.62492|56.31838|Shiwaykil
pickup_batinah|Shinas|شناص|Al Hashm|الهشم|24.62696|56.33774|
pickup_batinah|Shinas|شناص|Saharah|صحارة|24.62983|56.31819|
pickup_batinah|Shinas|شناص|Mawyah|موياة|24.64568|56.34084|
pickup_batinah|Shinas|شناص|Ar Ralah|الرعلة|24.71023|56.32605|
pickup_batinah|Shinas|شناص|Buwaydir|بويدر|24.70162|56.33983|
pickup_batinah|Shinas|شناص|Asayy|عصي|24.69702|56.34232|
pickup_batinah|Shinas|شناص|Zahir Sayh az Zahir|ظهير سيح الظاهر|24.71237|56.32016|
pickup_batinah|Shinas|شناص|Zahir ash Shakka|ظهير الشكاع|24.71449|56.32319|
pickup_batinah|Shinas|شناص|Ar Ruwaybiyah|الرويبية|24.71243|56.35632|Ar Ruwaybyah
pickup_batinah|Shinas|شناص|Al Qutaynah|القطينة|24.67573|56.36768|
pickup_batinah|Shinas|شناص|Tawi Munhaz|طوي منحاز|24.66269|56.37261|
pickup_batinah|Shinas|شناص|Al Misdar|المصدار|24.61492|56.36688|
pickup_batinah|Shinas|شناص|Al Maldagh|الملدغ|24.57684|56.35229|
pickup_batinah|Shinas|شناص|Al Ukayrishah|العكيرشة|24.54737|56.35708|
pickup_batinah|Shinas|شناص|Al Badah|البدعة|24.63934|56.4296|
pickup_batinah|Shinas|شناص|Wadi Shuraym|وادي شريم|24.66241|56.39483|
pickup_batinah|Shinas|شناص|Rissat al Milh|رسة الملح|24.67958|56.39664|
pickup_batinah|Shinas|شناص|Al Hisn|الحصن|24.68375|56.40792|
pickup_batinah|Shinas|شناص|Al Jalta|الجلتا|24.69203|56.38682|
pickup_batinah|Shinas|شناص|Al Uwayr|العوير|24.68446|56.39648|
pickup_batinah|Shinas|شناص|Ar Ruwaybiyah|الرويبية|24.74718|56.40355|Ar Riwaybyah
pickup_batinah|Shinas|شناص|Al Fulayj|الفليج|24.74991|56.39876|Al Filayj
pickup_batinah|Shinas|شناص|Al Ghurayfah|الغريفة|24.74661|56.45132|Al Ghirayfah
pickup_batinah|Shinas|شناص|Al Ghawabi|الغوابي|24.7307|56.44826|
pickup_batinah|Shinas|شناص|Kudayran|كديران|24.66861|56.43879|
pickup_batinah|Shinas|شناص|Ar Rawdah|الروضة|24.61342|56.46321|
pickup_batinah|Shinas|شناص|Umm as Safafir|أم الصفافير|24.59939|56.43507|
pickup_batinah|Shinas|شناص|Shahs|شحص|24.68431|56.28775|
pickup_batinah|Shinas|شناص|Ar Rujaymah|الرجيمة|24.64022|56.28421|Ar Rijaymah
pickup_batinah|Shinas|شناص|Al Maqhamah|المقحمة|24.63615|56.29666|
pickup_batinah|Shinas|شناص|Manazif|منازف|24.63561|56.29288|
pickup_batinah|Shinas|شناص|Masutah|مسوطة|24.61809|56.30538|
pickup_batinah|Shinas|شناص|Al Fayh|الفيه|24.61963|56.31002|
pickup_batinah|Shinas|شناص|Hayl Bani Amir|حيل بني عامر|24.57664|56.28337|
pickup_batinah|Shinas|شناص|Hayl Subayt|حيل سبيت|24.58243|56.30889|
pickup_batinah|Shinas|شناص|Wadi Nimah|وادي نعمة|24.58439|56.31876|
pickup_batinah|Shinas|شناص|Al Fayy|الفي|24.58492|56.32407|Al Fay
pickup_batinah|Shinas|شناص|Tawam|توأم|24.69028|56.3171|
pickup_batinah|Shinas|شناص|Tawi as Sidrah|طوي السدرة|24.68962|56.36121|
pickup_batinah|Shinas|شناص|Wadi al Hinna|وادي الحناء|24.65152|56.37475|
pickup_batinah|Shinas|شناص|Turayf al Makhamirah|طريف المخامرة|24.6753|56.47261|
pickup_batinah|Shinas|شناص|Ad Daymaniyah|الديمانية|24.77565|56.21715|
pickup_batinah|Shinas|شناص|Sayh ad Daymaniyah|سيح الديمانية|24.78032|56.22055|
pickup_batinah|Shinas|شناص|Nasib|ناصب|24.78644|56.23303|
pickup_batinah|Shinas|شناص|Ashar|عشر|24.755|56.35419|
pickup_batinah|Shinas|شناص|Al Ghunah|الغونة|24.78779|56.44543|
pickup_batinah|Shinas|شناص|Al Harrabah|الحرابة|24.77441|56.28853|
pickup_batinah|Shinas|شناص|Al Hashimah|الحشيمة|24.84879|56.34558|
pickup_batinah|Shinas|شناص|Al Jufayr|الجفير|24.80715|56.30613|
pickup_batinah|Shinas|شناص|Al Majazah|المجازة|24.8472|56.28556|
pickup_batinah|Shinas|شناص|Al Malhah|الملحة|24.83641|56.35147|
pickup_batinah|Shinas|شناص|Al Mudayrib|المضيرب|24.82511|56.31663|
pickup_batinah|Shinas|شناص|Al Murrah|المرة|24.8234|56.34098|
pickup_batinah|Shinas|شناص|Al Musbakh|المصباخ|24.89264|56.32301|
pickup_batinah|Shinas|شناص|An Nizari|النزاري|24.79724|56.44563|
pickup_batinah|Shinas|شناص|Jafr al Masjid|جفر المسجد|24.79954|56.29289|
pickup_batinah|Shinas|شناص|Milahah|ملاحة|24.94127|56.3727|
pickup_batinah|Shinas|شناص|Murayr ad Daramikah|مرير الدرامكة|24.91841|56.38243|
pickup_batinah|Shinas|شناص|Musaydarah|مصيدرة|24.77982|56.33503|
pickup_batinah|Shinas|شناص|Shaghi adh Dhib|شاغي الذيب|24.77465|56.31591|
pickup_batinah|Shinas|شناص|Umm al Jamamil|أم الجماميل|24.77306|56.31291|
pickup_batinah|Shinas|شناص|Umm al Muhtadi|أم المهتدي|24.80281|56.32722|
pickup_batinah|Shinas|شناص|Wadi al Bahayis|وادي البحايص|24.88369|56.38858|
pickup_batinah|Shinas|شناص|An Numa|النعمى|24.61277|56.52439|
pickup_batinah|Shinas|شناص|Al Ghawnah|الغونة|24.6027|56.52635|
pickup_batinah|Shinas|شناص|Umm al Unnah||24.6125|56.53778|Umm al Inah
pickup_batinah|Shinas|شناص|Falara||24.75|56.46667|
pickup_batinah|Shinas|شناص|Husayfin||24.63222|56.52806|Haseifin
pickup_batinah|Liwa|لوى|Liwa|لوى|24.53077|56.563|
pickup_batinah|Liwa|لوى|Az Zuhaymi|الزهيمي|24.44972|56.29442|
pickup_batinah|Liwa|لوى|Zabyan|ظبيان|24.35858|56.362|
pickup_batinah|Liwa|لوى|Dabayn|ضبعين|24.51454|56.36535|
pickup_batinah|Liwa|لوى|Harmul|حرمول|24.52733|56.59653|
pickup_batinah|Liwa|لوى|As Sibakh|الصباخ|24.51037|56.45652|
pickup_batinah|Liwa|لوى|Ar Rumaylah|الرميلة|24.57246|56.55284|Rumaylah
pickup_batinah|Liwa|لوى|Rahab|رحب|24.35235|56.37061|
pickup_batinah|Liwa|لوى|Nabr|نبر|24.56479|56.56188|
pickup_batinah|Liwa|لوى|Mukhaylif|مخيليف|24.50918|56.5682|
pickup_batinah|Liwa|لوى|Majhal|مجهل|24.48294|56.31914|
pickup_batinah|Liwa|لوى|Al Washil|الوشيل|24.5236|56.39914|Al Wishayl
pickup_batinah|Liwa|لوى|Al Humaydah|الحميضة|24.57513|56.39452|
pickup_batinah|Liwa|لوى|Al Hadd|الحد|24.48278|56.57812|
pickup_batinah|Liwa|لوى|Al Ghuzayyil|الغزيل|24.48676|56.5883|Ghuzayyil
pickup_batinah|Liwa|لوى|Ghadfan|غضفان|24.47205|56.60195|
pickup_batinah|Liwa|لوى|Fizh|فزح|24.50873|56.44572|Fazah
pickup_batinah|Liwa|لوى|Bayda|بيضاء|24.36318|56.40808|
pickup_batinah|Liwa|لوى|Harat ash Shaykh|حارة الشيخ|24.49683|56.56474|
pickup_batinah|Liwa|لوى|Ash Sharjah|الشرجة|24.53258|56.27997|
pickup_batinah|Liwa|لوى|Bat|بات|24.52167|56.277|
pickup_batinah|Liwa|لوى|Al Mijnab|المجناب|24.53038|56.29322|
pickup_batinah|Liwa|لوى|Al Ukayhif|الأكيهف|24.52726|56.29317|Al Akayhif
pickup_batinah|Liwa|لوى|Luqtani|لقطاني|24.51659|56.32711|
pickup_batinah|Liwa|لوى|Al Mukhatta|المخطا|24.52514|56.33186|
pickup_batinah|Liwa|لوى|Al Husayn|الحصين|24.53646|56.30373|
pickup_batinah|Liwa|لوى|As Sam|السام|24.51348|56.3551|
pickup_batinah|Liwa|لوى|Bin Hurayz|بن حريز|24.50462|56.39571|
pickup_batinah|Liwa|لوى|Al Ghatal|الغتل|24.59597|56.40488|
pickup_batinah|Liwa|لوى|Umm Jari|أم جري|24.57667|56.42767|
pickup_batinah|Liwa|لوى|Al Muwaythil|المويثيل|24.56167|56.43607|
pickup_batinah|Liwa|لوى|Shiyah|شية|24.55332|56.429|
pickup_batinah|Liwa|لوى|Ar Rusays|الرسيس|24.54838|56.4622|Ar Risays
pickup_batinah|Liwa|لوى|Shariat Abu Affan|شريعة أبو عفان|24.50425|56.43013|
pickup_batinah|Liwa|لوى|Al Muhaydir|المحيضر|24.51644|56.46035|
pickup_batinah|Liwa|لوى|Al Fulayj|الفليج|24.52457|56.4675|Al Filayj
pickup_batinah|Liwa|لوى|Abu Habbarah|أبو حبارة|24.53685|56.48197|
pickup_batinah|Liwa|لوى|Al Jaylah|الجيلة|24.53334|56.49277|
pickup_batinah|Liwa|لوى|Shaghi as Sidr|شاغي السدر|24.48245|56.51463|
pickup_batinah|Liwa|لوى|Ar Ruwaydat|الرويضات|24.43909|56.50525|
pickup_batinah|Liwa|لوى|Wadi al Qasab|وادي القصب|24.49843|56.57813|
pickup_batinah|Liwa|لوى|Uqdat al Mawani|عقدة الموانع|24.50371|56.57251|
pickup_batinah|Liwa|لوى|Al Hambiyah|الهمبية|24.55266|56.57211|
pickup_batinah|Liwa|لوى|Az Zahiyah|الزاهية|24.54237|56.56429|
pickup_batinah|Liwa|لوى|Liwa al Jadidah|لوى الجديدة|24.52392|56.56323|
pickup_batinah|Liwa|لوى|Hillat ash Shaykh|حلة الشيخ|24.51441|56.56501|
pickup_batinah|Liwa|لوى|Al Jashami|الجعشمي|24.50711|56.57084|
pickup_batinah|Liwa|لوى|Al Fijaj|الفجاج|24.45804|56.26854|
pickup_batinah|Liwa|لوى|Al Ghubrah|الغبرة|24.45284|56.2786|
pickup_batinah|Liwa|لوى|Al Uyaynah|العيينة|24.44158|56.27217|Al Iyaynah
pickup_batinah|Liwa|لوى|Hayl al Ghafah|حيل الغافة|24.35105|56.33984|
pickup_batinah|Liwa|لوى|Shitah|شيتة|24.35117|56.35733|
pickup_batinah|Liwa|لوى|Al Huyul|الحيول|24.36099|56.35891|
pickup_batinah|Liwa|لوى|Ad Dinari|الديناري|24.36436|56.34514|
pickup_batinah|Liwa|لوى|Al Juwayn|الجوين|24.43518|56.35681|
pickup_batinah|Liwa|لوى|Al Husayyah|الحصية|24.44459|56.32188|
pickup_batinah|Liwa|لوى|Al Hulaylah|الحليلة|24.44601|56.31573|
pickup_batinah|Liwa|لوى|Ad Duraysiyat|الدريسيات|24.46974|56.32232|
pickup_batinah|Liwa|لوى|Al Qutaytirah|القطيطيرة|24.48873|56.36668|
pickup_batinah|Liwa|لوى|Wadi al Asil|وادي الأسيل|24.49196|56.40932|
pickup_batinah|Liwa|لوى|Rissat al Misbakh|رسة المصباخ|24.4692|56.40026|
pickup_batinah|Liwa|لوى|Umm al Jamamil|أم الجماميل|24.45931|56.4085|
pickup_batinah|Liwa|لوى|Luhsayyah|لحصية|24.43071|56.39945|
pickup_batinah|Liwa|لوى|Al Khurayzah|الخريزة|24.41555|56.37709|
pickup_batinah|Liwa|لوى|Sidr al Hawajir|سدر الحواجر|24.409|56.39207|
pickup_batinah|Liwa|لوى|Jafr an Nudud|جفر الندود|24.39976|56.40964|
pickup_batinah|Liwa|لوى|Az Zahir|الزاهر|24.37299|56.42048|
pickup_batinah|Liwa|لوى|Al Mithjar|المثجار|24.3562|56.38104|
pickup_batinah|Liwa|لوى|At Tuwa|الطوا|24.31652|56.37419|
pickup_batinah|Liwa|لوى|Al Ghiwar|الغيوار|24.38618|56.43567|
pickup_batinah|Liwa|لوى|Al Khuwayrish|الخويريش|24.40011|56.43614|
pickup_batinah|Liwa|لوى|Musallamah|مسلمة|24.40744|56.43527|Misallamah
pickup_batinah|Liwa|لوى|As Safa|الصفا|24.4158|56.46472|
pickup_batinah|Liwa|لوى|Al Ghadfah|الغضفة|24.41861|56.45459|
pickup_batinah|Liwa|لوى|Al Ayn|العين|24.43887|56.46373|
pickup_batinah|Liwa|لوى|Al Mulayhah|المليحة|24.44136|56.4848|
pickup_batinah|Liwa|لوى|Al Arja|العرجاء|24.36341|56.42927|
pickup_batinah|Liwa|لوى|Dabbagh||24.54028|56.56472|
pickup_batinah|Liwa|لوى|An Naqdah||24.49556|56.58861|
pickup_batinah|Saham|صحم|Saham|صحم|24.17222|56.88861|Saham Town;Sahb
pickup_batinah|Saham|صحم|Harat al Marakah||24.05722|57.00667|
pickup_batinah|Saham|صحم|Umm al Jaarif|أم الجعاريف|24.11247|56.93986|
pickup_batinah|Saham|صحم|Sur ash Shiyadi|سور الشيادي|24.18947|56.87802|
pickup_batinah|Saham|صحم|Sur al Balush|سور البلوش|24.16809|56.88633|
pickup_batinah|Saham|صحم|Shidah|شيدة|23.98302|56.64439|
pickup_batinah|Saham|صحم|Suhaydah|صحيدة|23.68893|56.75518|Suwaida
pickup_batinah|Saham|صحم|Ruwaylat al Badu|رويلة البدو|24.16023|56.89701|Ruwaylat Badw
pickup_batinah|Saham|صحم|Ruwaylat az Zaab|رويلة الزعاب|24.16773|56.89348|Ruwaylah;Ruwaila
pickup_batinah|Saham|صحم|Ar Rawdah|الروضة|24.04848|56.78598|Al Raudha;Ar Raudha
pickup_batinah|Saham|صحم|Ar Rakbi|الراكبي|24.16647|56.83655|
pickup_batinah|Saham|صحم|Ar Raddah|الردة|24.09173|56.96395|Raddah
pickup_batinah|Saham|صحم|Qasbiyat al Birayk|قصبية البريك|24.02436|57.05407|
pickup_batinah|Saham|صحم|Majz as Sughra|مجز الصغرى|24.23006|56.84441|
pickup_batinah|Saham|صحم|Maqaisah|مقاعسة|24.07342|56.98746|Majasaa
pickup_batinah|Saham|صحم|Al Mahab|المهاب|24.01241|56.69585|
pickup_batinah|Saham|صحم|Al Layhaban|الليهبان|23.79083|56.87306|
pickup_batinah|Saham|صحم|Al Khishdah|الخشدة|24.21009|56.86044|Khishdah
pickup_batinah|Saham|صحم|Khawr al Hammam|خور الحمام|24.14295|56.90997|
pickup_batinah|Saham|صحم|Khawr al Milh|خور الملح|24.03835|57.038|
pickup_batinah|Saham|صحم|Hillat al Burj|حلة البرج|24.05486|57.01087|
pickup_batinah|Saham|صحم|Haylashi|حيلشي|23.78402|56.71834|
pickup_batinah|Saham|صحم|Hafit|حفيت|24.06109|56.99915|
pickup_batinah|Saham|صحم|Al Furfar|الفرفار|23.76832|56.84869|Furfur
pickup_batinah|Saham|صحم|Al Filayj|الفليج|24.07528|56.77981|Falaj al Hirith
pickup_batinah|Saham|صحم|Duqal|دقال|23.87083|56.90889|Doqal;Dogal
pickup_batinah|Saham|صحم|Dil Al Birayk|ديل آل بريك|24.07832|56.98067|
pickup_batinah|Saham|صحم|Dil Al Abd as Salam|ديل آل عبد السلام|24.07198|56.95605|
pickup_batinah|Saham|صحم|Al Qasir|القصير|24.11996|56.80078|
pickup_batinah|Saham|صحم|Al Masan|المسن|23.73333|56.76667|Al Mumsam;Al Misan
pickup_batinah|Saham|صحم|Mikhaylif|مخيليف|24.1235|56.92955|
pickup_batinah|Saham|صحم|Uqayr al Abriyin|عقير العبريين|23.77953|56.62352|Al Uqayr;Al Khayr;Iqayr al Abriyyin
pickup_batinah|Saham|صحم|Laslat|لسلات|23.70275|56.7535|Lislat
pickup_batinah|Saham|صحم|Al Ghayz|الغيز|23.76208|56.77895|Al Ghuwayz
pickup_batinah|Saham|صحم|Al Ghuwaysah|الغويصة|24.17453|56.86196|
pickup_batinah|Saham|صحم|Abu ad Durus|أبو الضروس|24.19768|56.87407|
pickup_batinah|Saham|صحم|Khulayba|خليباء|23.76955|56.62954|Khulaybah
pickup_batinah|Saham|صحم|Hawra|حوراء|23.7644|56.79628|
pickup_batinah|Saham|صحم|Mutayd|مطيد|23.71568|56.88667|
pickup_batinah|Saham|صحم|As Sayh|الصيح|24.21844|56.83014|
pickup_batinah|Saham|صحم|Hillat ar Rawashid|حلة الرواشد|24.20349|56.85309|
pickup_batinah|Saham|صحم|Murtafaat Saham|مرتفعات صحم|24.14929|56.86775|
pickup_batinah|Saham|صحم|Al Huwayl|الحويل|24.15754|56.87095|
pickup_batinah|Saham|صحم|Al Qishay|القشيع|24.18632|56.86253|
pickup_batinah|Saham|صحم|Siya|صياء|24.02248|56.57007|
pickup_batinah|Saham|صحم|As Sudi|السودي|24.00872|56.56175|
pickup_batinah|Saham|صحم|Wam|وم|24.01283|56.602|
pickup_batinah|Saham|صحم|Hayl as Sarm|حيل الصرم|24.02133|56.60968|
pickup_batinah|Saham|صحم|Wajjat an Numayrah|وجة النميرة|24.0312|56.61466|
pickup_batinah|Saham|صحم|As Salam|السلام|24.08408|56.6124|
pickup_batinah|Saham|صحم|Mituwwah|متوة|24.07783|56.62043|
pickup_batinah|Saham|صحم|Al Ghubayrah|الغبيرة|24.05163|56.64191|
pickup_batinah|Saham|صحم|As Safwah|الصفوة|24.02706|56.64661|
pickup_batinah|Saham|صحم|Al Huwwah|الهوة|24.02112|56.6482|
pickup_batinah|Saham|صحم|An Nasil|النسيل|24.03413|56.6524|
pickup_batinah|Saham|صحم|Makhatta al Haraiq|مخطى الحرائق|24.04194|56.65379|
pickup_batinah|Saham|صحم|Al Ghushnah|الغشنة|24.05257|56.66351|
pickup_batinah|Saham|صحم|An Nujayd|النجيد|24.05703|56.67039|An Nijayd
pickup_batinah|Saham|صحم|Wijhat ash Shikharah|وجهة الشخرة|24.07373|56.64885|Wajhat ash Shakhrah
pickup_batinah|Saham|صحم|Umm Khalifah|أم خليفة|24.08481|56.67104|
pickup_batinah|Saham|صحم|Al Ghubayb|الغبيب|24.13298|56.6842|
pickup_batinah|Saham|صحم|Limsaytih|لمسيطيح|24.07516|56.68158|
pickup_batinah|Saham|صحم|Al Hayl|الهيل|24.05573|56.6793|
pickup_batinah|Saham|صحم|Wadi as Sukhn|وادي السخن|24.05254|56.69951|
pickup_batinah|Saham|صحم|Al Muhayriq|المحيرق|24.04788|56.69825|
pickup_batinah|Saham|صحم|Al Ghubayrah|الغبيرة|24.04334|56.68883|
pickup_batinah|Saham|صحم|Ar Rissah|الرسة|24.0359|56.69399|
pickup_batinah|Saham|صحم|As Sumaydah|السميدة|24.00769|56.7426|As Simaydah
pickup_batinah|Saham|صحم|Dahwa|دهوى|24.05118|56.70654|
pickup_batinah|Saham|صحم|Ghar al Asfar|غار الأصفر|24.06023|56.73256|
pickup_batinah|Saham|صحم|As Salbukh|الصلبوخ|24.06907|56.71495|
pickup_batinah|Saham|صحم|Huzaylah|هزيلة|24.1049|56.73354|Hizaylah
pickup_batinah|Saham|صحم|Al Ghubrah|الغبرة|23.75134|56.6087|
pickup_batinah|Saham|صحم|Al Ajamah|العجمة|23.78347|56.63999|Al Ajmah
pickup_batinah|Saham|صحم|Wadi al Maghar|وادي المغار|23.97458|56.74323|
pickup_batinah|Saham|صحم|Al Muzayfirah|المظيفيرة|23.98537|56.71503|
pickup_batinah|Saham|صحم|Al Mazjah|المزجة|23.99913|56.68353|
pickup_batinah|Saham|صحم|As Saali|السعالي|23.99923|56.66889|
pickup_batinah|Saham|صحم|Al Hayl|الحيل|23.99252|56.6519|
pickup_batinah|Saham|صحم|Tawi al Quraynat|طوي القرينات|23.9949|56.75726|
pickup_batinah|Saham|صحم|Umah|عومة|23.97159|56.81454|
pickup_batinah|Saham|صحم|As Sifay|الصفي|23.89276|56.84874|
pickup_batinah|Saham|صحم|As Sukayah|السكيعة|23.82062|56.84591|As Sikayah
pickup_batinah|Saham|صحم|Al Janf|الجنف|23.81872|56.87338|
pickup_batinah|Saham|صحم|Dar al Bayda|دار البيضاء|23.79957|56.84141|
pickup_batinah|Saham|صحم|Ar Rahbah|الرحبة|23.7949|56.8675|
pickup_batinah|Saham|صحم|Shasab|شسب|23.77658|56.81433|
pickup_batinah|Saham|صحم|Al Jarwah|الجروة|23.76707|56.80121|
pickup_batinah|Saham|صحم|At Tawi|الطوي|23.75418|56.83682|
pickup_batinah|Saham|صحم|Buqaylah|بقيلة|23.75993|56.85442|Biqaylah
pickup_batinah|Saham|صحم|Diyaq|ضياق|23.76506|56.83727|
pickup_batinah|Saham|صحم|Al Hurayjah|الحريجة|23.785|56.86574|
pickup_batinah|Saham|صحم|Al Qaryah|القرية|23.76156|56.89387|
pickup_batinah|Saham|صحم|Uwaynat al Murrah|عوينة المرة|23.75594|56.89352|
pickup_batinah|Saham|صحم|Daraj al Khashf|درج الخشف|23.84487|56.91656|
pickup_batinah|Saham|صحم|Ash Shurayjah|الشريجة|23.85226|56.89588|Ash Shirayjah
pickup_batinah|Saham|صحم|Al Musayliyah|المسيلية|23.83451|56.8804|Al Misaylyah
pickup_batinah|Saham|صحم|Al Juwayrat|الجويرات|23.86693|56.89703|
pickup_batinah|Saham|صحم|Zahrat Limgharrah|ظهرة لمغرة|23.80571|56.88782|
pickup_batinah|Saham|صحم|Al Busaytin|البسيتين|23.79556|56.88668|
pickup_batinah|Saham|صحم|Maskabt|مسكبت|23.72243|56.7657|
pickup_batinah|Saham|صحم|Hayl al Harim|حيل الحريم|23.71506|56.76089|
pickup_batinah|Saham|صحم|Al Jall|الجل|23.70899|56.75566|Al Jal
pickup_batinah|Saham|صحم|Qusay|قصي|23.70814|56.7724|
pickup_batinah|Saham|صحم|Zahrat at Tawi|ظهرة الطوي|23.685|56.76046|
pickup_batinah|Saham|صحم|Sawqam|سوقم|23.6791|56.77467|
pickup_batinah|Saham|صحم|Hayl at Tariq|حيل الطريق|23.66831|56.77777|
pickup_batinah|Saham|صحم|Al Qafas|القفص|23.72135|56.81717|
pickup_batinah|Saham|صحم|Tahdif|تهدف|23.70475|56.79745|
pickup_batinah|Saham|صحم|Al Manzafah|المنزفة|23.63288|56.81077|Al Manzfah
pickup_batinah|Saham|صحم|As Suqayah|الصقيعة|23.62584|56.81042|
pickup_batinah|Saham|صحم|Hayl an Nakhal|حيل النخل|23.64258|56.82679|
pickup_batinah|Saham|صحم|Liayn|لعين|23.67825|56.83367|
pickup_batinah|Saham|صحم|Mahdam|مهضم|23.71613|56.82639|
pickup_batinah|Saham|صحم|Al Barkah|البركة|23.73037|56.83228|Al Barakah
pickup_batinah|Saham|صحم|Kurayb|كريب|23.65413|56.85496|Kirayb
pickup_batinah|Saham|صحم|Al Khabbayn|الخبين|23.61805|56.86103|
pickup_batinah|Saham|صحم|As Sawi|السوي|23.66176|56.8809|
pickup_batinah|Saham|صحم|Hillat as Suq|حلة السوق|24.17423|56.88721|
pickup_batinah|Saham|صحم|Khawr az Zabi|خور الظبي|24.23388|56.84453|
pickup_batinah|Saham|صحم|Khawr al Wishar|خور الوشار|24.22317|56.85175|
pickup_batinah|Saham|صحم|Al Bash|البش|24.20741|56.81499|
pickup_batinah|Saham|صحم|Al Jadaah|الجدعة|24.09105|56.79341|Al Jadah
pickup_batinah|Saham|صحم|Al Hadib|الحضيب|24.1791|56.8424|
pickup_batinah|Saham|صحم|Ash Shiriah|الشريعة|24.08025|56.79905|
pickup_batinah|Saham|صحم|Al Marfa|المرفع|24.18026|56.81935|
pickup_batinah|Saham|صحم|Al Maaqalah|المعقلة|24.16416|56.86462|Al Maqalah
pickup_batinah|Saham|صحم|Al Mintayfah|المنطيفة|24.05951|57.00547|
pickup_batinah|Saham|صحم|Al Manqal|المنقل|24.16535|56.88715|
pickup_batinah|Saham|صحم|Hisn ash Shaykh|حصن الشيخ|24.16209|56.8713|
pickup_batinah|Saham|صحم|Hillat al Kahahil|حلة الكحاحيل|24.05267|57.01573|
pickup_batinah|Saham|صحم|Tawi Kirayb|طوي كريب|24.14067|56.77606|
pickup_batinah|Saham|صحم|Ar Ruwaylah|الرويلة|24.10556|56.91391|
pickup_batinah|Saham|صحم|Ar Ridayd|الرديد|24.17327|56.78635|
pickup_batinah|Saham|صحم|Ad Dahiyah|الضاحية|24.176|56.75855|
pickup_batinah|Saham|صحم|Thuqbat Hayl ad Disi|ثقبة حيل الديسي|24.05235|56.7719|
pickup_batinah|Saham|صحم|Al Hashim|الهشيم|24.04019|56.7626|
pickup_batinah|Saham|صحم|Zahrat al Qashi|ظهرة القاشع|24.01882|56.77865|
pickup_batinah|Saham|صحم|Al Musammah|المسماه|24.03837|56.88197|
pickup_batinah|Saham|صحم|Muntayfah||24.05203|57.01608|
pickup_batinah|Saham|صحم|Mahmum||24.15722|56.83889|
pickup_batinah|Saham|صحم|Khawr al Asrah||24.22361|56.85056|
pickup_batinah|Saham|صحم|Tawi Dahwa||24.05889|56.73|
pickup_batinah|Saham|صحم|Al Khazain||24.22222|56.83167|
pickup_batinah|Saham|صحم|As Samidah||24.015|56.75278|
pickup_batinah|Saham|صحم|Tawi al Qarinat||24.0075|56.74139|
pickup_batinah|Al Khaburah|الخابورة|Al Khaburah|الخابورة|23.97144|57.09313|Al Khaboura;Khabura;Al-Khabourah
pickup_batinah|Al Khaburah|الخابورة|Murtafaat al Khaburah|مرتفعات الخابورة|23.95205|57.09354|
pickup_batinah|Al Khaburah|الخابورة|Al Masilah|المسيلة|23.98023|57.08597|
pickup_batinah|Al Khaburah|الخابورة|Khawr Rusul|خور رسل|23.99483|57.09093|Khawr Rasal
pickup_batinah|Al Khaburah|الخابورة|Al Wasit|الواسط|23.98742|57.09917|
pickup_batinah|Al Khaburah|الخابورة|Muhaydib|محيضيب|23.97997|57.10765|
pickup_batinah|Al Khaburah|الخابورة|Hillat al Hisn|حلة الحصن|23.97746|57.11091|
pickup_batinah|Al Khaburah|الخابورة|Khawr al Hind|خور الهند|23.97304|57.11672|
pickup_batinah|Al Khaburah|الخابورة|Al Harah al Jadidah|الحارة الجديدة|23.96635|57.10605|
pickup_batinah|Al Khaburah|الخابورة|Murtafaat Qasbiyat al Burayk|مرتفعات قصبية البريك|23.94706|57.12093|
pickup_batinah|Al Khaburah|الخابورة|Suri|سوري|23.60641|56.96905|
pickup_batinah|Al Khaburah|الخابورة|As Sayharah|السيهرة|23.8619|56.64309|Shayrah;As Sayhrah
pickup_batinah|Al Khaburah|الخابورة|Shakhbut|شخبوط|23.69267|56.91595|Al Ghub;Ghab
pickup_batinah|Al Khaburah|الخابورة|Sana Bani Ghafir|صنعاء بني غافر|23.80492|57.14016|
pickup_batinah|Al Khaburah|الخابورة|As Safa|الصفا|23.79237|56.69615|
pickup_batinah|Al Khaburah|الخابورة|Saddan|صدان|23.76274|56.93067|
pickup_batinah|Al Khaburah|الخابورة|Al Qulayah|القليعة|23.75927|57.1165|Qulayyah
pickup_batinah|Al Khaburah|الخابورة|Qasbiyat al Hawasnah|قصبية الحواسنة|24.01369|57.06712|Qasbiya
pickup_batinah|Al Khaburah|الخابورة|Qasbiyat al Busaid|قصبية البوسعيد|24.01665|57.06223|
pickup_batinah|Al Khaburah|الخابورة|Mashin|ماشن|23.76979|57.0181|
pickup_batinah|Al Khaburah|الخابورة|Majzi|مجزي|23.62717|56.95322|
pickup_batinah|Al Khaburah|الخابورة|Al Khuwayrat|الخويرات|23.93289|57.12267|Al Kwairat
pickup_batinah|Al Khaburah|الخابورة|Al Qasaf|القصف|23.91837|57.02161|Qusuf;Qasaf
pickup_batinah|Al Khaburah|الخابورة|Al Khabt|الخبت|23.83219|56.63004|Khabt
pickup_batinah|Al Khaburah|الخابورة|Liqnut|لقنوت|23.88833|56.73359|
pickup_batinah|Al Khaburah|الخابورة|Hulayhil|حليحل|23.73845|57.04436|
pickup_batinah|Al Khaburah|الخابورة|Hayl Bani Kathir|حيل بني كثير|23.76387|56.66014|
pickup_batinah|Al Khaburah|الخابورة|Al Harmali|الحرملي|23.66779|56.92681|Harmaliyah
pickup_batinah|Al Khaburah|الخابورة|Khuzam|خزام|23.79234|57.11047|Kharm
pickup_batinah|Al Khaburah|الخابورة|Al Harim|الحريم|23.62241|56.93802|
pickup_batinah|Al Khaburah|الخابورة|Halhal|حلحل|23.7216|57.03573|
pickup_batinah|Al Khaburah|الخابورة|Al Ghizayn|الغيزين|23.81339|56.98382|Ghazain;Ghaidhain;Ghayzayn;Ghuzayn
pickup_batinah|Al Khaburah|الخابورة|Al Fujayj|الفجيج|23.91965|56.75491|Fujayj;Al Fijayj
pickup_batinah|Al Khaburah|الخابورة|Fayyah|فية|23.91833|56.6725|
pickup_batinah|Al Khaburah|الخابورة|Al Furdah|الفرضة|23.82002|57.12029|
pickup_batinah|Al Khaburah|الخابورة|Falaj Bani Rabiah|فلج بني ربيعة|23.84166|57.09835|
pickup_batinah|Al Khaburah|الخابورة|Az Zalilah|الظليلة|23.75292|56.68359|
pickup_batinah|Al Khaburah|الخابورة|Al Budayah|البديعة|23.72106|56.90346|Budayah;Al Bidayah
pickup_batinah|Al Khaburah|الخابورة|Biayq|بيعيق|23.8431|56.78263|Buayq
pickup_batinah|Al Khaburah|الخابورة|Az Zuwayhir|الظويهر|23.91817|56.7146|
pickup_batinah|Al Khaburah|الخابورة|Al Qalah|القلعة|23.81439|56.61358|Al Qala
pickup_batinah|Al Khaburah|الخابورة|Khadra al Makatim|خضراء المكاتيم|23.84535|56.56858|
pickup_batinah|Al Khaburah|الخابورة|Ar Rakkah|الركة|23.92105|56.69709|Ruqqah
pickup_batinah|Al Khaburah|الخابورة|Hayl ar Rasah|حيل الراسة|23.91895|56.72909|
pickup_batinah|Al Khaburah|الخابورة|Al Aqli|العقلي|23.80814|56.76922|
pickup_batinah|Al Khaburah|الخابورة|Al Mahdath|المحدث|23.76922|56.64948|
pickup_batinah|Al Khaburah|الخابورة|Al Ghushayn|الغشين|23.7655|56.67543|
pickup_batinah|Al Khaburah|الخابورة|Ar Rudaydah|الرديدة|23.99124|57.09505|Ar Ridaydah
pickup_batinah|Al Khaburah|الخابورة|Sur ad Dawahinah|سور الدواحنة|23.98612|57.0914|
pickup_batinah|Al Khaburah|الخابورة|As Sarhat|السرحات|23.96125|57.06842|
pickup_batinah|Al Khaburah|الخابورة|Harat ar Rumram|حارة الرمرام|23.99493|57.08527|
pickup_batinah|Al Khaburah|الخابورة|Sur Qutayt|سور قطيط|23.96513|57.09848|
pickup_batinah|Al Khaburah|الخابورة|Al Muwaylihat|المويلحات|23.95393|57.11091|
pickup_batinah|Al Khaburah|الخابورة|Abbasah|عباسة|23.96449|57.12738|
pickup_batinah|Al Khaburah|الخابورة|Al Gharba|الغرباء|23.75698|57.01911|
pickup_batinah|Al Khaburah|الخابورة|Al Khurays|الخريس|23.7007|57.02617|
pickup_batinah|Al Khaburah|الخابورة|Janah|جنح|23.89689|56.60496|
pickup_batinah|Al Khaburah|الخابورة|Al Qafsah|القفصة|23.88533|56.59592|
pickup_batinah|Al Khaburah|الخابورة|Sakhiyat|سخيات|23.83503|56.57811|
pickup_batinah|Al Khaburah|الخابورة|Al Ajamah|العجمة|23.83132|56.59449|Al Ajmah
pickup_batinah|Al Khaburah|الخابورة|Mawa|ماوى|23.83248|56.62371|
pickup_batinah|Al Khaburah|الخابورة|As Salil|السليل|23.82|56.61628|
pickup_batinah|Al Khaburah|الخابورة|Ar Rawgh|الروغ|23.82822|56.62622|
pickup_batinah|Al Khaburah|الخابورة|Lufayyah|لفية|23.76801|56.66987|Lafyah
pickup_batinah|Al Khaburah|الخابورة|Al Manzalah|المنزلة|23.77323|56.66573|
pickup_batinah|Al Khaburah|الخابورة|Uwayqilah|عويقلة|23.77323|56.6638|Iwayqlah
pickup_batinah|Al Khaburah|الخابورة|Sharjat Bani Sad|شرجة بني سعد|23.78603|56.68127|
pickup_batinah|Al Khaburah|الخابورة|Hayl as Say|حيل الصي|23.77974|56.73383|
pickup_batinah|Al Khaburah|الخابورة|Dafa al Masabikh|دفع المصابيخ|23.82836|56.73937|
pickup_batinah|Al Khaburah|الخابورة|Rawgh ad Dabun|روغ الضبعون|23.82629|56.72377|
pickup_batinah|Al Khaburah|الخابورة|Al Bulaydah Wadi Qabdh|البليدة|23.82439|56.71934|Al Bulaydah;دفع الخشة;Dafa al Khashshah;Dafa al Khishshah;البليدة وادي قبض
pickup_batinah|Al Khaburah|الخابورة|Wadi Qabdh|قبض|23.82566|56.70538|
pickup_batinah|Al Khaburah|الخابورة|Sufayyat Dabah|صفيات ضبح|23.84056|56.65208|
pickup_batinah|Al Khaburah|الخابورة|Al Baks|البكس|23.83403|56.63683|
pickup_batinah|Al Khaburah|الخابورة|Ash Sharjah|الشرجة|23.84049|56.62688|
pickup_batinah|Al Khaburah|الخابورة|Hayl al Wahayib|حيل الوهايب|23.87777|56.7196|
pickup_batinah|Al Khaburah|الخابورة|Hazm al Qarat|هزم القرط|23.89525|56.7442|
pickup_batinah|Al Khaburah|الخابورة|An Naamah|النعامة|23.87896|56.64709|
pickup_batinah|Al Khaburah|الخابورة|Al Harim|الحريم|23.91656|56.69692|
pickup_batinah|Al Khaburah|الخابورة|Al Murayjil|المريجيل|23.96091|56.6942|
pickup_batinah|Al Khaburah|الخابورة|Liqfas|لقفاص|23.96573|56.69165|
pickup_batinah|Al Khaburah|الخابورة|Bidi Manna|بدي مناع|23.97523|56.71077|
pickup_batinah|Al Khaburah|الخابورة|Al Qaah|القاعة|23.95197|56.7705|
pickup_batinah|Al Khaburah|الخابورة|Al Khulu|الخلو|23.94537|56.77515|
pickup_batinah|Al Khaburah|الخابورة|Hazm ash Shikal|هزم الشكل|23.92535|56.75078|
pickup_batinah|Al Khaburah|الخابورة|Al Fayyad|الفياض|23.92124|56.80321|
pickup_batinah|Al Khaburah|الخابورة|Wadi al Umayrat|وادي العميرات|23.90693|56.87585|
pickup_batinah|Al Khaburah|الخابورة|Al Ghubrah|الغبرة|23.88301|56.76309|
pickup_batinah|Al Khaburah|الخابورة|Al Muhayriq|المحيريق|23.8746|56.75674|
pickup_batinah|Al Khaburah|الخابورة|Libyud|لبيوض|23.85307|56.8088|
pickup_batinah|Al Khaburah|الخابورة|Al Hulu|الحلو|23.8534|56.81524|
pickup_batinah|Al Khaburah|الخابورة|As Suwayb|السويب|23.76289|56.92548|
pickup_batinah|Al Khaburah|الخابورة|Ash Shurayshah|الشريشة|23.76232|56.95911|Ash Shirayshah
pickup_batinah|Al Khaburah|الخابورة|Ar Rufayah|الرفيعة|23.79376|56.96266|Ar Rifayyah
pickup_batinah|Al Khaburah|الخابورة|Ash Sharjah|الشرجة|23.80975|56.98811|
pickup_batinah|Al Khaburah|الخابورة|Ar Ruwaydat|الرويضات|23.83628|56.95442|
pickup_batinah|Al Khaburah|الخابورة|Al Hashm|الهشم|23.86864|56.96993|Al Hashim
pickup_batinah|Al Khaburah|الخابورة|Zahrat at Tawi|ظهرة الطوي|23.92024|56.99201|
pickup_batinah|Al Khaburah|الخابورة|Al Yabisah|اليابسة|23.91984|56.91524|
pickup_batinah|Al Khaburah|الخابورة|As Suhaylah|السهيلة|23.97525|56.95067|As Sihaylah
pickup_batinah|Al Khaburah|الخابورة|Hayl az Zam|حيل الزام|23.61124|56.92738|
pickup_batinah|Al Khaburah|الخابورة|Zahrat as Salam|ظهرة السلم|23.65282|56.9252|
pickup_batinah|Al Khaburah|الخابورة|Al Mandil|المنديل|23.66512|56.91028|Al Mindayl
pickup_batinah|Al Khaburah|الخابورة|Hujayjah|حجيجة|23.68978|56.91967|
pickup_batinah|Al Khaburah|الخابورة|Falaj al Majajiah|فلج المجاجعة|23.70321|56.90794|
pickup_batinah|Al Khaburah|الخابورة|Hajjah|حجة|23.67987|56.93544|
pickup_batinah|Al Khaburah|الخابورة|Sadah|سعدة|23.63525|56.94591|
pickup_batinah|Al Khaburah|الخابورة|Wadi ar Rak|وادي الراك|23.61602|56.95777|
pickup_batinah|Al Khaburah|الخابورة|Hayl Kilabi|حيل كلابي|23.60414|56.95747|
pickup_batinah|Al Khaburah|الخابورة|Al Ajam|العجم|23.57421|56.95285|Al Ijam
pickup_batinah|Al Khaburah|الخابورة|Wadi Ayyas|وادي عياص|23.55693|56.93711|
pickup_batinah|Al Khaburah|الخابورة|As Suhaylah|السهيلة|23.55931|56.9495|As Sihaylah
pickup_batinah|Al Khaburah|الخابورة|Al Ayanah|العيانة|23.54954|56.95161|
pickup_batinah|Al Khaburah|الخابورة|Hazm Qashi|هزم قاشع|23.59504|56.97244|
pickup_batinah|Al Khaburah|الخابورة|Dakk al Musayriiyah|دك المسيرعية|23.5787|56.9853|Dak al Misayriyyah
pickup_batinah|Al Khaburah|الخابورة|Al Harjah|الهرجة|23.57299|56.99156|
pickup_batinah|Al Khaburah|الخابورة|Al Burayk|البريك|23.74954|56.97445|
pickup_batinah|Al Khaburah|الخابورة|Al Busayri|البصيري|23.74645|56.98357|
pickup_batinah|Al Khaburah|الخابورة|Mayhat Bani Kuyum|ميحة بني كيوم|23.68001|57.07082|
pickup_batinah|Al Khaburah|الخابورة|Al Kaybi|الكيبي|23.68656|57.07816|
pickup_batinah|Al Khaburah|الخابورة|Kahlah|كحلة|23.73138|57.0577|
pickup_batinah|Al Khaburah|الخابورة|Murtafaat Qasbiyat al Hawasinah|مرتفعات قصبية الحواسنة|23.98281|57.06247|
pickup_batinah|Al Khaburah|الخابورة|Wadi al Himd|وادي الحمض|23.88064|57.04897|
pickup_batinah|Al Khaburah|الخابورة|Fulayj as Sawalim|فليج السوالم|23.7827|57.02727|
pickup_batinah|Al Khaburah|الخابورة|Al Arqanah|العرقانة|23.75996|57.0226|
pickup_batinah|Al Khaburah|الخابورة|Juwar an Naghalah|جوار النغالة|23.80227|57.08705|
pickup_batinah|Al Khaburah|الخابورة|Al Mundassah|المندسة|23.81892|57.08875|Al Mindassah
pickup_batinah|Al Khaburah|الخابورة|Al Awan|العوان|23.943|57.13865|
pickup_batinah|Al Khaburah|الخابورة|Al Quwayrah|القويرة|23.82394|57.1065|
pickup_batinah|Al Khaburah|الخابورة|Al Hijari ash Sharqiyah|الهجاري الشرقية|24.0292|57.00424|
pickup_batinah|Al Khaburah|الخابورة|Al Harimah|الحريمة|23.7846|57.07484|
pickup_batinah|Al Khaburah|الخابورة|Al Falaj|الفلج|23.83805|57.0743|
pickup_batinah|Al Khaburah|الخابورة|Suwayyah||23.67624|57.06894|
pickup_batinah|Al Khaburah|الخابورة|Sanhiyat||23.88333|56.65|
pickup_batinah|Al Khaburah|الخابورة|Sadam||23.75058|56.97509|
pickup_batinah|Al Khaburah|الخابورة|Rahab||23.85|56.68333|
pickup_batinah|Al Khaburah|الخابورة|Qasabiyat az Zaab||24.00451|57.08056|
pickup_batinah|Al Khaburah|الخابورة|Nakhshah||23.7625|56.67972|
pickup_batinah|Al Khaburah|الخابورة|Maqyubi||23.68333|56.9|
pickup_batinah|Al Khaburah|الخابورة|Huzayn||23.78273|57.02224|Hazain
pickup_batinah|Al Khaburah|الخابورة|Hijari||24.00394|56.97759|
pickup_batinah|Al Khaburah|الخابورة|Fulayj||23.71611|56.905|Falaj;Al Falaj
pickup_batinah|Al Khaburah|الخابورة|Al Asansar||23.71667|56.9|
pickup_batinah|Al Khaburah|الخابورة|Al Akhri||23.8|56.76667|
pickup_batinah|Al Khaburah|الخابورة|Al Hajul||23.82028|56.60861|
pickup_batinah|Al Khaburah|الخابورة|Mazraat al Qasf||23.96861|57.07528|
pickup_batinah|Al Khaburah|الخابورة|wadi Qabdh||23.82484|56.72887|
pickup_batinah|Al Suwaiq|السويق|Ziyan||23.88383|57.31426|
pickup_batinah|Al Suwaiq|السويق|Ath Tharmad|الثرمد|23.78854|57.52274|Thermod;Tharmad
pickup_batinah|Al Suwaiq|السويق|As Subaykhi|الصبيخي|23.84197|57.38394|
pickup_batinah|Al Suwaiq|السويق|Ar Raddah|الردة|23.86042|57.40161|Raddah
pickup_batinah|Al Suwaiq|السويق|Hillat al Jud|حلة الجود|23.86811|57.37177|
pickup_batinah|Al Suwaiq|السويق|Al Manfash|المنفش|23.79702|57.50351|
pickup_batinah|Al Suwaiq|السويق|Al Qarhah|القرحة|23.8545|57.42447|
pickup_batinah|Al Suwaiq|السويق|Khadra Al Saad|خضراء آل سعد|23.8571|57.32759|Khadhr;Al Khadhra;Khadhra
pickup_batinah|Al Suwaiq|السويق|Hillat al Balush|حلة البلوش|23.90101|57.23065|
pickup_batinah|Al Suwaiq|السويق|Sur al Maghabishah|سور المغابشة|23.84623|57.38722|
pickup_batinah|Al Suwaiq|السويق|Al Ghalilah|الغليلة|23.86974|57.36654|Al Ghulaylah
pickup_batinah|Al Suwaiq|السويق|Hillat an Nahdah|حلة النهضة|23.91446|57.17948|
pickup_batinah|Al Suwaiq|السويق|Al Hujayrah as Sahil|الحجيرة الساحل|23.94369|57.16075|
pickup_batinah|Al Suwaiq|السويق|Al Ghalil|الغليل|23.92326|57.18549|
pickup_batinah|Al Suwaiq|السويق|Sur Al Bu Qurayn|سور آل بو قرين|23.91242|57.19888|
pickup_batinah|Al Suwaiq|السويق|Ruwayhah|رويحة|23.90836|57.19788|
pickup_batinah|Al Suwaiq|السويق|Ad Damus|الدموس|23.89822|57.20588|
pickup_batinah|Al Suwaiq|السويق|Diyan al Jahawir|ضيان الجهاور|23.89287|57.24852|
pickup_batinah|Al Suwaiq|السويق|Qarih Bani Kharus|قارح بني خروص|23.90558|57.22071|
pickup_batinah|Al Suwaiq|السويق|Diyan Albu Said|ضيان البو سعيد|23.90019|57.24114|
pickup_batinah|Al Suwaiq|السويق|Al Mutamar|المعتمر|23.91719|57.22242|
pickup_batinah|Al Suwaiq|السويق|Al Uwaydat|العويدات|23.91256|57.23435|
pickup_batinah|Al Suwaiq|السويق|Qarhat ar Rams|قرحة الرمس|23.90884|57.24512|
pickup_batinah|Al Suwaiq|السويق|Hillat al Jinabah|حلة الجنبة|23.89655|57.28047|
pickup_batinah|Al Suwaiq|السويق|Hillat as Sawabi|حلة السوابع|23.86397|57.32238|
pickup_batinah|Al Suwaiq|السويق|Ar Rudaydah|الرديدة|23.88358|57.32247|Ar Ridaydah
pickup_batinah|Al Suwaiq|السويق|Sur al Baqaqir|سور البقاقير|23.88232|57.3275|
pickup_batinah|Al Suwaiq|السويق|Qarhat al Khadra|قرحة الخضراء|23.88004|57.33678|
pickup_batinah|Al Suwaiq|السويق|Sur Hayyan|سور هيان|23.87682|57.34663|
pickup_batinah|Al Suwaiq|السويق|Hillat as Sawalih|حلة الصوالح|23.87452|57.3531|
pickup_batinah|Al Suwaiq|السويق|Jazma|جزماء|23.86289|57.39029|
pickup_batinah|Al Suwaiq|السويق|Hillat as Suli|حلة الصولي|23.87199|57.35915|
pickup_batinah|Al Suwaiq|السويق|Batha al Ud|بطحاء العود|23.85775|57.41224|
pickup_batinah|Al Suwaiq|السويق|Al Hillah al Qadimah|الحلة القديمة|23.85119|57.43232|
pickup_batinah|Al Suwaiq|السويق|Batha as Sahil|بطحاء الساحل|23.85544|57.40745|
pickup_batinah|Al Suwaiq|السويق|Al Hadib|الحضيب|23.82824|57.44908|
pickup_batinah|Al Suwaiq|السويق|Ash Shuraysah|الشريسة|23.84692|57.4479|Ash Shiraysah
pickup_batinah|Al Suwaiq|السويق|Al Misannah|المسنة|23.79843|57.51621|
pickup_batinah|Al Suwaiq|السويق|Al Ghurayfah|الغريفة|23.79847|57.51088|Al Ghirayfah
pickup_batinah|Al Suwaiq|السويق|Uwaydat||23.89556|57.28167|
pickup_batinah|Al Suwaiq|السويق|Tubbah||23.81639|57.47139|
pickup_batinah|Al Suwaiq|السويق|Qizmi||23.85873|57.40476|
pickup_batinah|Al Suwaiq|السويق|Al Muhtariq||23.89972|57.27056|
pickup_batinah|Al Suwaiq|السويق|As Suraymah||23.87987|57.33718|
pickup_batinah|Al Suwaiq|السويق|Al Qarah||23.8975|57.27667|
pickup_batinah|Al Suwaiq|السويق|Khadra Al Saad||23.86687|57.36116|
pickup_batinah|Al Suwaiq|السويق|Sur Yal Bu Rashid||23.8575|57.37389|
pickup_batinah|Al Suwaiq|السويق|Al Widyah al Hadriyah|الودية الحدرية|23.64482|57.2029|
pickup_batinah|Al Suwaiq|السويق|Khabbat al Maawil|خبة المعاول|23.83865|57.48104|
pickup_batinah|Al Suwaiq|السويق|Sur Al Hilal|سور آل هلال|23.84234|57.35891|
pickup_batinah|Al Suwaiq|السويق|As Sayyah|السياح|23.78371|57.1495|
pickup_batinah|Al Suwaiq|السويق|Mashayiq Bani Kharus|مشايق بني خروص|23.79696|57.16034|Mushayq
pickup_batinah|Al Suwaiq|السويق|Al Musayfiyah|المسيفية|23.61142|57.13879|Al Misayfyah
pickup_batinah|Al Suwaiq|السويق|Al Mabrah|المبرح|23.6577|57.1593|
pickup_batinah|Al Suwaiq|السويق|Khadra Al Bu Rashid|خضراء آل بو رشيد|23.88917|57.30006|
pickup_batinah|Al Suwaiq|السويق|Khabbat Sur Rabi|خبة سور ربيع|23.83488|57.49077|Khabbah
pickup_batinah|Al Suwaiq|السويق|Al Haylayn|الحيلين|23.6366|57.1186|Hailain
pickup_batinah|Al Suwaiq|السويق|Diyan Albu Said|ضيان البو سعيد|23.90666|57.25195|
pickup_batinah|Al Suwaiq|السويق|Diyan al Bawarih|ضيان البوارح|23.89016|57.26925|
pickup_batinah|Al Suwaiq|السويق|Al Badah ash Sharqiyah|البدعة الشرقية|23.84036|57.4706|Budayah
pickup_batinah|Al Suwaiq|السويق|Bidit|بدت|23.65074|57.0915|Beda
pickup_batinah|Al Suwaiq|السويق|Batha Hilal|بطحاء هلال|23.83201|57.41196|
pickup_batinah|Al Suwaiq|السويق|Bidayuh|بديعوه|23.82831|57.50803|Badaj Ud
pickup_batinah|Al Suwaiq|السويق|Umm Sayh|أم سيح|23.81179|57.48707|
pickup_batinah|Al Suwaiq|السويق|Al Bidayah|البداية|23.91815|57.16784|
pickup_batinah|Al Suwaiq|السويق|Ghalil al Masaid|غليل المساعيد|23.92729|57.19685|
pickup_batinah|Al Suwaiq|السويق|Ghalil al Hanadis|غليل الهناديس|23.93463|57.18075|
pickup_batinah|Al Suwaiq|السويق|Diyan||23.89|57.29944|
pickup_batinah|Al Suwaiq|السويق|Mazraat al Khadra|مزرعة الخضراء|23.83361|57.355|
pickup_batinah|Al Suwaiq|السويق|Al Afrad|الأفراض|23.83547|57.4452|
pickup_batinah|Al Suwaiq|السويق|Harat as Suq|حارة السوق|23.8454|57.42084|As Suwayq
pickup_batinah|Al Suwaiq|السويق|An Nabrah|النبرة|23.8557|57.37096|
pickup_batinah|Al Suwaiq|السويق|Mazraat ar Raja|مزرعة الرجاء|23.80373|57.38979|
pickup_batinah|Al Suwaiq|السويق|Al Baridah|الباردة|23.7858|57.49865|Baridah
pickup_batinah|Al Suwaiq|السويق|Al Huyul|الحيول|23.64833|57.07499|
pickup_batinah|Al Suwaiq|السويق|Al Hulwah|الحلوة|23.68263|57.10924|
pickup_batinah|Al Suwaiq|السويق|Al Furayah|الفريعة|23.65973|57.1048|Al Firayah
pickup_batinah|Al Suwaiq|السويق|Al Qulul|القلول|23.66835|57.12741|
pickup_batinah|Al Suwaiq|السويق|Hazm Furayj|هزم فريج|23.63591|57.16645|Hazm Firayj
pickup_batinah|Al Suwaiq|السويق|Al Hur|الحور|23.69501|57.20443|
pickup_batinah|Al Suwaiq|السويق|Hujayrat Albu Qurayn|حجيرة البو قرين|23.92798|57.1481|
pickup_batinah|Al Suwaiq|السويق|Bidi al Amud|بدي العمود|23.89013|57.21969|
pickup_batinah|Al Suwaiq|السويق|Ghurfat ash Sharif|غرفة الشريف|23.89201|57.27886|
pickup_batinah|Al Suwaiq|السويق|Abu Hulayfah|أبو حليفة|23.87714|57.2832|
pickup_batinah|Al Suwaiq|السويق|Murtafaat Khadra Al Bu Rashid|مرتفعات خضراء آل بو رشيد|23.87161|57.29313|
pickup_batinah|Al Suwaiq|السويق|Al Abiyah|العابية|23.77005|57.33183|
pickup_batinah|Al Suwaiq|السويق|Hillat Bani Ghidanah|حلة بني غدانة|23.87272|57.31218|
pickup_batinah|Al Suwaiq|السويق|Al Urayq|العريق|23.84864|57.33298|Al Irayq
pickup_batinah|Al Suwaiq|السويق|Ash Shatir|الشاطر|23.82117|57.38901|
pickup_batinah|Al Suwaiq|السويق|Al Wasit|الواسط|23.85918|57.35965|
pickup_batinah|Al Suwaiq|السويق|Abu Raghwah|أبو رغوة|23.86517|57.38287|
pickup_batinah|Al Suwaiq|السويق|Hillat al Qaanin|حلة القعانين|23.79228|57.45064|
pickup_batinah|Al Suwaiq|السويق|Khabbat an Nawafil|خبة النوافل|23.81676|57.47306|
pickup_batinah|Al Suwaiq|السويق|Al Faw|الفاو|23.83472|57.46174|
pickup_batinah|Al Suwaiq|السويق|Al Wusta|الوسطى|23.83978|57.43561|
pickup_batinah|Al Suwaiq|السويق|Al Hindiyah|الهندية|23.83885|57.45048|
pickup_batinah|Al Suwaiq|السويق|Al Badah al Gharbiyah|البدعة الغربية|23.84364|57.4646|
pickup_batinah|Al Suwaiq|السويق|Khabbat an Naman|خبة النعمان|23.82078|57.48719|
pickup_batinah|Al Suwaiq|السويق|Khabbat Al Khamis|خبة آل خميس|23.80996|57.4705|
pickup_batinah|Al Suwaiq|السويق|Khabbat Al Abd Allah|خبة آل عبدالله|23.80704|57.47902|
pickup_batinah|Al Suwaiq|السويق|Wadi al Hamamidah|وادي الحمامدة|23.80405|57.4873|
pickup_batinah|Al Suwaiq|السويق|Wadiyah al Ulya||23.65717|57.21842|
pickup_batinah|Al Suwaiq|السويق|Tawi Bedi Guish||23.86722|57.37361|
pickup_batinah|Al Suwaiq|السويق|Sur Yal Bu Rashid||23.87702|57.26229|
pickup_batinah|Al Suwaiq|السويق|Siyaq||23.82806|57.45111|
pickup_batinah|Al Suwaiq|السويق|Qasabiyat az Zaab||23.93333|57.18333|
pickup_batinah|Al Suwaiq|السويق|Dayan Albawarih||23.9|57.26667|Albawarih
pickup_batinah|Al Suwaiq|السويق|Khadra||23.85086|57.39832|
pickup_batinah|Al Suwaiq|السويق|Hajirah||23.90667|57.24972|
pickup_batinah|Al Suwaiq|السويق|Batha Jibah||23.85333|57.42667|
pickup_batinah|Al Suwaiq|السويق|Al Abbasah||23.91667|57.21667|
pickup_batinah|Al Suwaiq|السويق|Al Burayk||23.94214|57.15846|
pickup_batinah|Al Suwaiq|السويق|Qasini||23.86086|57.39247|
pickup_batinah|Al Suwaiq|السويق|Al Badah||23.83021|57.472|
pickup_batinah|Al Suwaiq|السويق|Al Ghu||23.82528|57.48472|
pickup_batinah|Al Suwaiq|السويق|As Sayrasah||23.82972|57.35556|
pickup_batinah|Al Suwaiq|السويق|Al Sawadi||23.82461|57.49832|
pickup_south_batinah|Al Rustaq|الرستاق|Dahiz||23.39581|57.42012|
pickup_south_batinah|Al Rustaq|الرستاق|Al Alayah|العلاية|23.38115|57.43775|
pickup_south_batinah|Al Rustaq|الرستاق|Falaj al Hadith|فلج الحديث|23.39654|57.4029|
pickup_south_batinah|Al Rustaq|الرستاق|Tawi an Nazwani|طوي النزواني|23.38415|57.42853|
pickup_south_batinah|Al Rustaq|الرستاق|Tawi Thani|طوي ثاني|23.38663|57.42265|
pickup_south_batinah|Al Rustaq|الرستاق|Bayt al Qarn|بيت القرن|23.38931|57.41677|
pickup_south_batinah|Al Rustaq|الرستاق|Ayni|عيني|23.39025|57.41456|
pickup_south_batinah|Al Rustaq|الرستاق|Al Jubbah|الجبة|23.39379|57.41327|
pickup_south_batinah|Al Rustaq|الرستاق|Al Marba|المرباء|23.40035|57.41875|
pickup_south_batinah|Al Rustaq|الرستاق|Al Khilayw|الخليو|23.40753|57.41988|Al Khalayw
pickup_south_batinah|Al Rustaq|الرستاق|Al Juruf|الجروف|23.42457|57.42368|
pickup_south_batinah|Al Rustaq|الرستاق|Hillat al Araqi|حلة العراقي|23.42996|57.42169|
pickup_south_batinah|Al Rustaq|الرستاق|Hayy an Nahdah|حي النهضة|23.45556|57.43122|
pickup_south_batinah|Al Rustaq|الرستاق|Al Ayn|العين|23.45178|57.43647|
pickup_south_batinah|Al Rustaq|الرستاق|Al Jazirah|الجزيرة|23.39164|57.43906|
pickup_south_batinah|Al Rustaq|الرستاق|Shurayjah||23.39739|57.43205|
pickup_south_batinah|Al Rustaq|الرستاق|Ayniyah||23.38751|57.42438|
pickup_south_batinah|Al Rustaq|الرستاق|Az Zuwayhir|الظويهر|23.55417|57.23056|
pickup_south_batinah|Al Rustaq|الرستاق|Az Zahur|الظاهر|23.42088|57.15038|
pickup_south_batinah|Al Rustaq|الرستاق|Dabaah|ضبعة|23.45012|57.11427|Zaybah
pickup_south_batinah|Al Rustaq|الرستاق|Az Zawajir|الزواجر|23.46037|57.31434|
pickup_south_batinah|Al Rustaq|الرستاق|Az Zamah|الزامة|23.21695|57.40342|Zammah
pickup_south_batinah|Al Rustaq|الرستاق|Yiqa|يقاء|23.38576|57.18907|
pickup_south_batinah|Al Rustaq|الرستاق|Al Wuqaybah|الوقيبة|23.44912|57.56965|
pickup_south_batinah|Al Rustaq|الرستاق|Al Wushayl|الوشيل|23.47442|57.44085|Al Wishayl
pickup_south_batinah|Al Rustaq|الرستاق|Wajmah|وجمة|23.22053|57.30684|Wijmah
pickup_south_batinah|Al Rustaq|الرستاق|Wibil|وبل|23.42999|57.43691|
pickup_south_batinah|Al Rustaq|الرستاق|At Tikhah|الطيخة|23.27157|57.44674|
pickup_south_batinah|Al Rustaq|الرستاق|At Tayyib|الطيب|23.42627|57.16291|
pickup_south_batinah|Al Rustaq|الرستاق|Tawi al Badu|طوي البدو|23.52695|57.3308|
pickup_south_batinah|Al Rustaq|الرستاق|At Tikhah|الطيخة|23.42881|57.44091|
pickup_south_batinah|Al Rustaq|الرستاق|At Tabaqah|الطباقة|23.38773|57.31358|
pickup_south_batinah|Al Rustaq|الرستاق|Sinni|سني|23.41175|57.11911|
pickup_south_batinah|Al Rustaq|الرستاق|Sumaysim|سميسم|23.21255|57.45565|Simaysim
pickup_south_batinah|Al Rustaq|الرستاق|As Sudi|السودي|23.4787|57.19355|Sudi
pickup_south_batinah|Al Rustaq|الرستاق|Ash Shubaykah|الشبيكة|23.53752|57.4711|Shubaykah
pickup_south_batinah|Al Rustaq|الرستاق|Ash Shariah|الشريعة|23.44476|57.32169|Shariyah
pickup_south_batinah|Al Rustaq|الرستاق|Salma|صلماء|23.19622|57.36971|Salmah
pickup_south_batinah|Al Rustaq|الرستاق|As Salam|السلم|23.47104|57.29915|Salam
pickup_south_batinah|Al Rustaq|الرستاق|Ar Rajlah|الرجلة|23.40673|57.17107|
pickup_south_batinah|Al Rustaq|الرستاق|An Nuzuh|النزوح|23.48231|57.29248|Nazwah
pickup_south_batinah|Al Rustaq|الرستاق|Murri|مري|23.45856|57.03553|
pickup_south_batinah|Al Rustaq|الرستاق|Al Marji|المرجي|23.40027|57.24226|
pickup_south_batinah|Al Rustaq|الرستاق|Al Mayhah|الميحة|23.33499|57.31398|
pickup_south_batinah|Al Rustaq|الرستاق|Al Maqham|المقحم|23.43017|57.12424|Mukayhim;Maqham
pickup_south_batinah|Al Rustaq|الرستاق|Al Misfah|المسفاة|23.52135|57.4847|
pickup_south_batinah|Al Rustaq|الرستاق|Al Mazra|المزرع|23.26737|57.27842|Mazra
pickup_south_batinah|Al Rustaq|الرستاق|Al Mazahit|المزاحيط|23.46527|57.45082|
pickup_south_batinah|Al Rustaq|الرستاق|Al Mayhah|الميحة|23.44226|57.11908|
pickup_south_batinah|Al Rustaq|الرستاق|Al Maydan|الميدان|23.41897|57.13087|
pickup_south_batinah|Al Rustaq|الرستاق|Al Bashshuq|البشوق|23.24064|57.3027|
pickup_south_batinah|Al Rustaq|الرستاق|Maqammah|مقمة|23.24742|57.31693|
pickup_south_batinah|Al Rustaq|الرستاق|Al Mansur|المنصور|23.51142|57.54947|
pickup_south_batinah|Al Rustaq|الرستاق|Al Mahduth|المحدوث|23.505|57.18917|
pickup_south_batinah|Al Rustaq|الرستاق|Al Mahbab|المهبب|23.45719|57.08597|Mahbab
pickup_south_batinah|Al Rustaq|الرستاق|Madruj|مدروج|23.24488|57.28569|
pickup_south_batinah|Al Rustaq|الرستاق|Al Ghashab|الغشب|23.41817|57.42885|Al Ghashub
pickup_south_batinah|Al Rustaq|الرستاق|Khafdi|خفدي|23.42623|57.29221|
pickup_south_batinah|Al Rustaq|الرستاق|Jamma|جماء|23.56049|57.55589|Al Jamma;Jammah
pickup_south_batinah|Al Rustaq|الرستاق|Huffi|حفي|23.51201|57.36739|
pickup_south_batinah|Al Rustaq|الرستاق|Al Hazm|الحزم|23.55167|57.47617|Hazam
pickup_south_batinah|Al Rustaq|الرستاق|Al Haymali|الحيملي|23.58706|57.22888|
pickup_south_batinah|Al Rustaq|الرستاق|Hayl al Ghafah|حيل الغافة|23.56478|57.18652|
pickup_south_batinah|Al Rustaq|الرستاق|Al Hayl|الحيل|23.45065|57.31784|Hayl
pickup_south_batinah|Al Rustaq|الرستاق|Al Hawqayn|الحوقين|23.54522|57.33478|
pickup_south_batinah|Al Rustaq|الرستاق|Hat|هاط|23.18531|57.41054|
pickup_south_batinah|Al Rustaq|الرستاق|Al Hashah|الحشاة|23.43117|57.32151|
pickup_south_batinah|Al Rustaq|الرستاق|Hajir Bani Umar|حاجر بني عمر|23.54548|57.21326|
pickup_south_batinah|Al Rustaq|الرستاق|Al Ghubrah|الغبرة|23.52954|57.19373|Ghawrah
pickup_south_batinah|Al Rustaq|الرستاق|Al Gharwah|الغروة|23.59566|57.2415|Gharwah;Al Ghurwah
pickup_south_batinah|Al Rustaq|الرستاق|Al Farraah|الفراعة|23.22051|57.31649|
pickup_south_batinah|Al Rustaq|الرستاق|Fijri|فجري|23.4834|57.18291|
pickup_south_batinah|Al Rustaq|الرستاق|Fasah|فسح|23.31035|57.32102|
pickup_south_batinah|Al Rustaq|الرستاق|Al Far|الفرع|23.31533|57.48193|Far
pickup_south_batinah|Al Rustaq|الرستاق|Falaj al Wusta|فلج الوسطى|23.56306|57.44417|
pickup_south_batinah|Al Rustaq|الرستاق|Falaj ash Shurah|فلج الشراة|23.4908|57.45428|
pickup_south_batinah|Al Rustaq|الرستاق|Falaj as Saidi|فلج السعيدي|23.5589|57.33804|
pickup_south_batinah|Al Rustaq|الرستاق|Falaj al Ali|فلج العالي|23.5513|57.44846|
pickup_south_batinah|Al Rustaq|الرستاق|Disli|ديسلي|23.51861|57.22417|
pickup_south_batinah|Al Rustaq|الرستاق|Ad Dahas|الدهاس|23.41853|57.34763|
pickup_south_batinah|Al Rustaq|الرستاق|Ad Daf|الدفع|23.3913|57.21675|Ad Difi
pickup_south_batinah|Al Rustaq|الرستاق|Daris|دارس|23.57278|57.44536|
pickup_south_batinah|Al Rustaq|الرستاق|Al Buwayriq|البويرق|23.63218|57.27152|Buwayrik
pickup_south_batinah|Al Rustaq|الرستاق|Balad Sayt|بلد سيت|23.1899|57.38804|
pickup_south_batinah|Al Rustaq|الرستاق|Ayn Umq|عين عمق|23.25554|57.33638|Ayn Amq
pickup_south_batinah|Al Rustaq|الرستاق|An Nid|النيد|23.22757|57.32983|
pickup_south_batinah|Al Rustaq|الرستاق|Umq|عمق|23.28653|57.33182|Amq
pickup_south_batinah|Al Rustaq|الرستاق|Al Aqd|العقد|23.45263|57.31053|
pickup_south_batinah|Al Rustaq|الرستاق|Al Khumayra|الخميراء|23.21609|57.32604|Al Uqmayrah
pickup_south_batinah|Al Rustaq|الرستاق|Al Qarti|القرطي|23.40141|57.17822|
pickup_south_batinah|Al Rustaq|الرستاق|Al Qaryah|القرية|23.57577|57.20945|
pickup_south_batinah|Al Rustaq|الرستاق|Al Qasmitayn|القصمتين|23.28042|57.46539|
pickup_south_batinah|Al Rustaq|الرستاق|Al Mabu|المبوء|23.22356|57.33411|
pickup_south_batinah|Al Rustaq|الرستاق|Al Misannah|المسنة|23.38391|57.21117|
pickup_south_batinah|Al Rustaq|الرستاق|Al Madinah|المدينة|23.48487|57.306|
pickup_south_batinah|Al Rustaq|الرستاق|Al Khadra|الخضراء|23.36147|57.31113|
pickup_south_batinah|Al Rustaq|الرستاق|Al Jufar|الجفر|23.26684|57.39814|
pickup_south_batinah|Al Rustaq|الرستاق|Huwayl as Safil|حويل السافل|23.46729|57.30912|Al Huwayl
pickup_south_batinah|Al Rustaq|الرستاق|Al Hawb|الهوب|23.23376|57.28791|
pickup_south_batinah|Al Rustaq|الرستاق|Hayl Awlad Badr|حيل أولاد بدر|23.25682|57.29977|
pickup_south_batinah|Al Rustaq|الرستاق|Al Hajir|الحاجر|23.26118|57.28232|
pickup_south_batinah|Al Rustaq|الرستاق|Al Bir|البير|23.21968|57.4433|
pickup_south_batinah|Al Rustaq|الرستاق|Al Ir|العير|23.21384|57.45925|Al Ayr
pickup_south_batinah|Al Rustaq|الرستاق|Mabah|مبح|23.26923|57.32743|
pickup_south_batinah|Al Rustaq|الرستاق|Al Aqr|العقر|23.44824|57.3189|Al Aqur
pickup_south_batinah|Al Rustaq|الرستاق|Saya|سيع|23.48763|57.11157|Say
pickup_south_batinah|Al Rustaq|الرستاق|Yisab|يصب|23.30661|57.23439|Saab
pickup_south_batinah|Al Rustaq|الرستاق|Kurb|كرب|23.27589|57.21649|Kirub
pickup_south_batinah|Al Rustaq|الرستاق|Al Ghawr|الغور|23.22332|57.32003|
pickup_south_batinah|Al Rustaq|الرستاق|Al Birr|البر|23.22211|57.33191|Al Burr;Al Bir
pickup_south_batinah|Al Rustaq|الرستاق|Al Huwayb|الهويب|23.21032|57.33848|Al Hiwayb
pickup_south_batinah|Al Rustaq|الرستاق|Al Ghubayrah|الغبيرة|23.24621|57.3736|
pickup_south_batinah|Al Rustaq|الرستاق|Bima|بيما|23.20806|57.38139|
pickup_south_batinah|Al Rustaq|الرستاق|Al Mahyul|المحيول|23.48293|57.59471|
pickup_south_batinah|Al Rustaq|الرستاق|Al Ghayl|الغيل|23.46025|57.59348|
pickup_south_batinah|Al Rustaq|الرستاق|Al Lassab|اللساب|23.60032|57.19292|
pickup_south_batinah|Al Rustaq|الرستاق|Al Malhah|الملحة|23.57192|57.17314|
pickup_south_batinah|Al Rustaq|الرستاق|Al Waljah|الولجة|23.57026|57.21498|
pickup_south_batinah|Al Rustaq|الرستاق|Al Hujrah|الحجرة|23.5714|57.21744|
pickup_south_batinah|Al Rustaq|الرستاق|Az Zahir|الظاهر|23.56909|57.20162|
pickup_south_batinah|Al Rustaq|الرستاق|Al Bustan|البستان|23.57674|57.21447|
pickup_south_batinah|Al Rustaq|الرستاق|Al Lambjah|اللمبجة|23.57383|57.21247|
pickup_south_batinah|Al Rustaq|الرستاق|Al Ghurayfah|الغريفة|23.57263|57.22065|Al Ghirayfah
pickup_south_batinah|Al Rustaq|الرستاق|As Sarm|الصرم|23.57365|57.22408|
pickup_south_batinah|Al Rustaq|الرستاق|As Sawad|السواد|23.58398|57.24637|
pickup_south_batinah|Al Rustaq|الرستاق|Nabs|نبص|23.59317|57.28172|
pickup_south_batinah|Al Rustaq|الرستاق|Al Ghazah|الغظاة|23.57652|57.28816|
pickup_south_batinah|Al Rustaq|الرستاق|Al Muqaybirat|المقيبرات|23.53612|57.25029|
pickup_south_batinah|Al Rustaq|الرستاق|Az Zaribah|الزريبة|23.53318|57.32993|
pickup_south_batinah|Al Rustaq|الرستاق|At Tuyan|الطويان|23.54256|57.32528|
pickup_south_batinah|Al Rustaq|الرستاق|Wadi al Muaydin|وادي المعيدن|23.56893|57.29928|
pickup_south_batinah|Al Rustaq|الرستاق|Kabija|كبيجا|23.62065|57.32878|
pickup_south_batinah|Al Rustaq|الرستاق|Tawi al Lajam|طوي اللجم|23.67203|57.33108|
pickup_south_batinah|Al Rustaq|الرستاق|Madsah|مدسة|23.65136|57.36282|
pickup_south_batinah|Al Rustaq|الرستاق|Al Masudah|المسعودة|23.64477|57.36479|
pickup_south_batinah|Al Rustaq|الرستاق|Al Hanash|الحنش|23.62497|57.3539|
pickup_south_batinah|Al Rustaq|الرستاق|Al Muraykhah|المريخة|23.61602|57.35305|
pickup_south_batinah|Al Rustaq|الرستاق|Wadi al Muwaylih|وادي المويلح|23.58044|57.36774|
pickup_south_batinah|Al Rustaq|الرستاق|Al Khatwah|الخطوة|23.54155|57.34198|
pickup_south_batinah|Al Rustaq|الرستاق|Lihafasat|لحفصت|23.50799|57.33745|
pickup_south_batinah|Al Rustaq|الرستاق|Ad Dar al Kabirah|الدار الكبيرة|23.51255|57.40311|
pickup_south_batinah|Al Rustaq|الرستاق|Tuwayyat al Abd|طوية العبد|23.53263|57.40711|
pickup_south_batinah|Al Rustaq|الرستاق|Al Khayisah|الخايسة|23.57915|57.39637|
pickup_south_batinah|Al Rustaq|الرستاق|As Salil|السليل|23.61746|57.40134|
pickup_south_batinah|Al Rustaq|الرستاق|As Sayighi|الصايغي|23.61333|57.41951|
pickup_south_batinah|Al Rustaq|الرستاق|Al Qall|القل|23.53042|57.42553|Al Qal
pickup_south_batinah|Al Rustaq|الرستاق|Al Jahani|الجهاني|23.50519|57.42881|
pickup_south_batinah|Al Rustaq|الرستاق|Al Fajrah|الفجرة|23.54002|57.51573|Al Fijrah
pickup_south_batinah|Al Rustaq|الرستاق|Marabit al Khayl|مرابط الخيل|23.5283|57.55965|
pickup_south_batinah|Al Rustaq|الرستاق|Hayy as Saadah|حي السعادة|23.54313|57.5328|
pickup_south_batinah|Al Rustaq|الرستاق|Harat ar Raddah|حارة الردة|23.55497|57.55541|
pickup_south_batinah|Al Rustaq|الرستاق|Murya|موريا|23.59727|57.54919|
pickup_south_batinah|Al Rustaq|الرستاق|Al Irq|العرق|23.59343|57.57961|Al Urq
pickup_south_batinah|Al Rustaq|الرستاق|Harat al Buwayrid|حارة البويرد|23.55851|57.5608|
pickup_south_batinah|Al Rustaq|الرستاق|Jafr Wadi al Ghayl|جفر وادي الغيل|23.5111|57.61661|
pickup_south_batinah|Al Rustaq|الرستاق|As Saqi|الساقي|23.56739|57.58737|
pickup_south_batinah|Al Rustaq|الرستاق|Al Muaydin|المعيدن|23.47532|57.50721|Al Miaydin
pickup_south_batinah|Al Rustaq|الرستاق|Wadi Hawda|وادي حودا|23.47958|57.54551|
pickup_south_batinah|Al Rustaq|الرستاق|Khabb al Waraq|خب الورق|23.47132|57.56421|Khab al Waraq
pickup_south_batinah|Al Rustaq|الرستاق|Al Hammatayn|الحمتين|23.4435|57.51876|
pickup_south_batinah|Al Rustaq|الرستاق|Al Maidah|المائدة|23.42404|57.52589|
pickup_south_batinah|Al Rustaq|الرستاق|Zawlah|زولة|23.46612|57.26941|
pickup_south_batinah|Al Rustaq|الرستاق|Tawi ash Shamiyah|طوي الشامية|23.4314|57.25897|
pickup_south_batinah|Al Rustaq|الرستاق|Tuyan ash Shuyukh|طويان الشيوخ|23.41898|57.26006|
pickup_south_batinah|Al Rustaq|الرستاق|Say|ساي|23.41314|57.26528|
pickup_south_batinah|Al Rustaq|الرستاق|Al Khadah|الخاضة|23.40396|57.26741|
pickup_south_batinah|Al Rustaq|الرستاق|Wadi al Ghariz|وادي الغريز|23.37837|57.25035|
pickup_south_batinah|Al Rustaq|الرستاق|As Saw|الصوع|23.2942|57.2809|
pickup_south_batinah|Al Rustaq|الرستاق|Al Jaww|الجو|23.28256|57.27809|Al Jaw
pickup_south_batinah|Al Rustaq|الرستاق|An Naqab|النقب|23.30973|57.30682|
pickup_south_batinah|Al Rustaq|الرستاق|At Tuyan|الطويان|23.32001|57.31349|
pickup_south_batinah|Al Rustaq|الرستاق|Zaharat al Qud|ظهرة القود|23.38553|57.30095|
pickup_south_batinah|Al Rustaq|الرستاق|Al Juhaylah|الجحيلة|23.38733|57.29779|
pickup_south_batinah|Al Rustaq|الرستاق|Al Misfah|المسفاة|23.426|57.30298|
pickup_south_batinah|Al Rustaq|الرستاق|Al Uqaq|العقق|23.4254|57.29599|
pickup_south_batinah|Al Rustaq|الرستاق|Al Badayi|البدايع|23.43012|57.30586|
pickup_south_batinah|Al Rustaq|الرستاق|Al Amar|العمار|23.45568|57.31394|
pickup_south_batinah|Al Rustaq|الرستاق|Al Ghabah|الغابة|23.45999|57.31065|
pickup_south_batinah|Al Rustaq|الرستاق|Al Manazif|المنازف|23.46265|57.30918|
pickup_south_batinah|Al Rustaq|الرستاق|Mali|ملي|23.46475|57.30115|
pickup_south_batinah|Al Rustaq|الرستاق|Iqd an Nuzuh al Ali|عقد النزوح العالي|23.47595|57.29837|
pickup_south_batinah|Al Rustaq|الرستاق|Al Buwaydah|البويضة|23.48115|57.29624|
pickup_south_batinah|Al Rustaq|الرستاق|As Sib|السيب|23.48104|57.31762|
pickup_south_batinah|Al Rustaq|الرستاق|Al Khursan|الخرصان|23.46288|57.3128|
pickup_south_batinah|Al Rustaq|الرستاق|As Sarm|الصرم|23.45444|57.3179|
pickup_south_batinah|Al Rustaq|الرستاق|Al Manzaf|المنزف|23.45263|57.31905|
pickup_south_batinah|Al Rustaq|الرستاق|As Sur|السور|23.4511|57.32002|
pickup_south_batinah|Al Rustaq|الرستاق|Al Asur|العصور|23.44048|57.32059|
pickup_south_batinah|Al Rustaq|الرستاق|Wadi Bani Hani|وادي بني هني|23.43439|57.31775|
pickup_south_batinah|Al Rustaq|الرستاق|Al Huwayjir|الحويجر|23.32647|57.31237|
pickup_south_batinah|Al Rustaq|الرستاق|Manjah|منجة|23.3223|57.31474|
pickup_south_batinah|Al Rustaq|الرستاق|Liqawah|لقعوة|23.29985|57.31306|
pickup_south_batinah|Al Rustaq|الرستاق|Wadi Jardi|وادي جردي|23.29525|57.34198|
pickup_south_batinah|Al Rustaq|الرستاق|Al Mahda|المهدا|23.28368|57.3242|
pickup_south_batinah|Al Rustaq|الرستاق|Bir Wadi al Falaj|بئر وادي الفلج|23.28083|57.34206|
pickup_south_batinah|Al Rustaq|الرستاق|Dabut|ضبعوت|23.28336|57.3606|
pickup_south_batinah|Al Rustaq|الرستاق|Rak al Ghaliz|راك الغليظ|23.28639|57.33937|
pickup_south_batinah|Al Rustaq|الرستاق|Al Kawr|الكور|23.30858|57.36113|
pickup_south_batinah|Al Rustaq|الرستاق|Al Fatiyah|الفتية|23.31256|57.36827|
pickup_south_batinah|Al Rustaq|الرستاق|Wadi Hayl Bint|وادي حيل بنت|23.38628|57.3522|
pickup_south_batinah|Al Rustaq|الرستاق|Hayy as Sarah|حي السرح|23.40969|57.35538|
pickup_south_batinah|Al Rustaq|الرستاق|At Tuwayyah|الطوية|23.42307|57.36617|
pickup_south_batinah|Al Rustaq|الرستاق|Al Ghadi|الغاضي|23.48528|57.39127|
pickup_south_batinah|Al Rustaq|الرستاق|Maqih|مقيح|23.47891|57.37325|
pickup_south_batinah|Al Rustaq|الرستاق|Dawi|ضوي|23.30772|57.40281|
pickup_south_batinah|Al Rustaq|الرستاق|Al Uqdah|العقدة|23.38645|57.45165|Al Iqdah
pickup_south_batinah|Al Rustaq|الرستاق|Hayy ash Sharaf|حي الشرف|23.37416|57.45202|
pickup_south_batinah|Al Rustaq|الرستاق|Darat al Alim|ضارت العليم|23.36325|57.45933|
pickup_south_batinah|Al Rustaq|الرستاق|Wadi as Sinn|وادي السن|23.34911|57.46061|
pickup_south_batinah|Al Rustaq|الرستاق|Al Baridah|الباردة|23.27055|57.43083|
pickup_south_batinah|Al Rustaq|الرستاق|Al Uqaybah|العقيبة|23.26709|57.43447|Al Iqaybah
pickup_south_batinah|Al Rustaq|الرستاق|Ayn Huwayt|عين حويت|23.25253|57.43263|
pickup_south_batinah|Al Rustaq|الرستاق|Ar Rukhkhah|الرخة|23.27206|57.45701|
pickup_south_batinah|Al Rustaq|الرستاق|Wadi Mawal|وادي معول|23.43602|57.46229|
pickup_south_batinah|Al Rustaq|الرستاق|Mafal|مفعل|23.4633|57.48153|
pickup_south_batinah|Al Rustaq|الرستاق|Al Mudayrah|المديرة|23.48931|57.45978|Al Midayrah
pickup_south_batinah|Al Rustaq|الرستاق|Manaqi|مناقي|23.49396|57.46801|
pickup_south_batinah|Al Rustaq|الرستاق|Sunayn al Fuhud|سنين الفهود|23.36895|57.49654|
pickup_south_batinah|Al Rustaq|الرستاق|As Sayr|الصير|23.22906|57.2937|
pickup_south_batinah|Al Rustaq|الرستاق|Al Alah|العلاه|23.23432|57.30526|
pickup_south_batinah|Al Rustaq|الرستاق|Ash Shaji|الشجي|23.22479|57.32209|
pickup_south_batinah|Al Rustaq|الرستاق|Zahrat al Qallayn|ظهرة القلين|23.23718|57.33613|
pickup_south_batinah|Al Rustaq|الرستاق|As Sahariyah|الصحارية|23.2286|57.33619|
pickup_south_batinah|Al Rustaq|الرستاق|Ar Rawgh|الروغ|23.21977|57.3354|
pickup_south_batinah|Al Rustaq|الرستاق|As Safa|الصفاء|23.22004|57.3324|
pickup_south_batinah|Al Rustaq|الرستاق|Al Khutaymat|الخطيمات|23.19677|57.36445|
pickup_south_batinah|Al Rustaq|الرستاق|Al Hajir|الحاجر|23.19429|57.39388|
pickup_south_batinah|Al Rustaq|الرستاق|Marqamt|مرقمت|23.23452|57.45065|
pickup_south_batinah|Al Rustaq|الرستاق|Darki|دركي|23.22526|57.41312|
pickup_south_batinah|Al Rustaq|الرستاق|Talhah|طلحة|23.22648|57.40056|
pickup_south_batinah|Al Rustaq|الرستاق|Mahah|ماحة|23.22045|57.40678|
pickup_south_batinah|Al Rustaq|الرستاق|Al Hulayfiyah|الحليفية|23.22419|57.38301|
pickup_south_batinah|Al Rustaq|الرستاق|Huwayl al Ali|حويل العالي|23.46376|57.31124|
pickup_south_batinah|Al Rustaq|الرستاق|Al Hiraydah|الحريضة|23.36939|57.20903|
pickup_south_batinah|Al Rustaq|الرستاق|Ar Rahbah|الرحبة|23.40804|57.13683|
pickup_south_batinah|Al Rustaq|الرستاق|Ar Riwaybah|الرويبة|23.39804|57.21663|
pickup_south_batinah|Al Rustaq|الرستاق|Ash Shakhar|الشخر|23.45238|57.06595|
pickup_south_batinah|Al Rustaq|الرستاق|Al Qabil|القبيل|23.38329|57.22128|
pickup_south_batinah|Al Rustaq|الرستاق|Al Kahf|الكهف|23.42109|57.13885|
pickup_south_batinah|Al Rustaq|الرستاق|Al Mukayyinah|المكينة|23.4342|57.12651|Al Mikaynnah
pickup_south_batinah|Al Rustaq|الرستاق|Al Mansuriyah|المنصورية|23.3878|57.16086|
pickup_south_batinah|Al Rustaq|الرستاق|Hayl as Sawaluh|حيل الصوالح|23.42439|57.20241|
pickup_south_batinah|Al Rustaq|الرستاق|Qilal|قلال|23.39789|57.20721|
pickup_south_batinah|Al Rustaq|الرستاق|Al Mays|الميس|23.39182|57.16385|
pickup_south_batinah|Al Rustaq|الرستاق|Majhis|مجحس|23.29063|57.23576|
pickup_south_batinah|Al Rustaq|الرستاق|Madfa|مدفأ|23.41787|57.24042|
pickup_south_batinah|Al Rustaq|الرستاق|Wadi Yiqa|وادي يقاء|23.37458|57.19069|
pickup_south_batinah|Al Rustaq|الرستاق|Tawi Wadi ash Shakhar|طوي وادي الشخر|23.44196|57.07397|
pickup_south_batinah|Al Rustaq|الرستاق|Zayzah|ظيظة|23.42049|57.10285|
pickup_south_batinah|Al Rustaq|الرستاق|Tawi as Subaykha|طوي الصبيخاء|23.42263|57.16486|
pickup_south_batinah|Al Rustaq|الرستاق|Al Arin|العرين|23.41747|57.14366|
pickup_south_batinah|Al Rustaq|الرستاق|Al Marrat|المارات|23.27648|57.18916|
pickup_south_batinah|Al Rustaq|الرستاق|Al Wusum|الوصوم|23.41203|57.2301|
pickup_south_batinah|Al Rustaq|الرستاق|Al Jammah|الجمه|23.45423|57.15582|
pickup_south_batinah|Al Rustaq|الرستاق|Naqa|نقعاء|23.32953|57.1847|
pickup_south_batinah|Al Rustaq|الرستاق|Al Qulayat|القليعات|23.3849|57.14824|
pickup_south_batinah|Al Rustaq|الرستاق|Hayl Rab|حيل راب|23.44021|57.19273|
pickup_south_batinah|Al Rustaq|الرستاق|Hayl al Maqabil|حيل المقابيل|23.44289|57.18944|
pickup_south_batinah|Al Rustaq|الرستاق|Samya|صمياء|23.45349|57.21274|
pickup_south_batinah|Al Rustaq|الرستاق|Al Khawr|الخور|23.48195|57.2878|
pickup_south_batinah|Al Rustaq|الرستاق|Al Hayl|الحيل|23.2265|57.38565|
pickup_south_batinah|Al Rustaq|الرستاق|Suhal||23.47382|57.60278|
pickup_south_batinah|Al Rustaq|الرستاق|Sayr||23.48333|57.11667|
pickup_south_batinah|Al Rustaq|الرستاق|Rushayd||23.41133|57.43023|
pickup_south_batinah|Al Rustaq|الرستاق|Mazra||23.19683|57.36509|
pickup_south_batinah|Al Rustaq|الرستاق|Khawr Zammah||23.17266|57.43347|
pickup_south_batinah|Al Rustaq|الرستاق|Khadfier||23.40186|57.30034|
pickup_south_batinah|Al Rustaq|الرستاق|Huwayl||23.6101|57.2527|
pickup_south_batinah|Al Rustaq|الرستاق|Hayl||23.3975|57.21667|
pickup_south_batinah|Al Rustaq|الرستاق|Falbirah||23.46232|57.30927|
pickup_south_batinah|Al Rustaq|الرستاق|Falaj Milli||23.46528|57.31|
pickup_south_batinah|Al Rustaq|الرستاق|Falaj al Khawr||23.4757|57.29832|
pickup_south_batinah|Al Rustaq|الرستاق|Al Wasit||23.28343|57.46494|
pickup_south_batinah|Al Rustaq|الرستاق|Sidaq||23.43528|57.04694|Al Qaryah
pickup_south_batinah|Al Rustaq|الرستاق|Al Ajal||23.26639|57.26778|
pickup_south_batinah|Al Rustaq|الرستاق|Talh||23.29861|57.16861|
pickup_south_batinah|Al Awabi|العوابي|Al Awabi|العوابي|23.30611|57.53111|Awbi
pickup_south_batinah|Al Awabi|العوابي|Bayt al Awabi||23.30324|57.52459|
pickup_south_batinah|Al Awabi|العوابي|Zahur||23.3036|57.53424|
pickup_south_batinah|Al Awabi|العوابي|Dakam|دكم|23.18482|57.49031|Thaqub;Taqub
pickup_south_batinah|Al Awabi|العوابي|Tawi as Sayh|طوي السيح|23.30278|57.55|
pickup_south_batinah|Al Awabi|العوابي|Sana|صنعاء|23.19303|57.62868|
pickup_south_batinah|Al Awabi|العوابي|Sunaybi|صنيبع|23.19556|57.5575|Hijar Sajr Sanaiba;Sanaiba;Sunaybah
pickup_south_batinah|Al Awabi|العوابي|As Subaykha|الصبيخاء|23.38226|57.66112|
pickup_south_batinah|Al Awabi|العوابي|Al Mahsanah|المحصنة|23.18582|57.63661|
pickup_south_batinah|Al Awabi|العوابي|Misfat ash Shurayqiyn|مسفاة الشريقيين|23.18335|57.6077|
pickup_south_batinah|Al Awabi|العوابي|Sital|ستال|23.21612|57.55403|
pickup_south_batinah|Al Awabi|العوابي|Al Hijar|الهجار|23.18806|57.57417|
pickup_south_batinah|Al Awabi|العوابي|Falaj Bani Khuzayr|فلج بني خزير|23.31918|57.58171|Falad Beni Khazair;Falaj Bani Khazair
pickup_south_batinah|Al Awabi|العوابي|Al Hujayr|الهجير|23.20422|57.51109|Al Hijayr
pickup_south_batinah|Al Awabi|العوابي|Al Manzur|المنظور|23.39537|57.66186|
pickup_south_batinah|Al Awabi|العوابي|Ghayz al Muhayniya|غيز المحينيا|23.36084|57.65249|
pickup_south_batinah|Al Awabi|العوابي|Al Wulayja|الوليجاء|23.30121|57.54022|Layjah
pickup_south_batinah|Al Awabi|العوابي|Mina||23.22806|57.55944|
pickup_south_batinah|Al Awabi|العوابي|Ad Dass|الدص|23.24036|57.53473|Ad Das
pickup_south_batinah|Al Awabi|العوابي|Misfat al Hatatilah|مسفاة الهطاطلة|23.20745|57.56123|Misfah
pickup_south_batinah|Al Awabi|العوابي|Shuh|شوه|23.19099|57.56017|Shuwah
pickup_south_batinah|Al Awabi|العوابي|Thaqib|ثقب|23.18802|57.56504|Thaqub
pickup_south_batinah|Al Awabi|العوابي|Bidi|بدي|23.18821|57.61011|
pickup_south_batinah|Al Awabi|العوابي|Hadas|حدس|23.18556|57.61817|
pickup_south_batinah|Al Awabi|العوابي|Al Hawdiniyah|الهودنية|23.18632|57.62432|Al Hawdniyyah
pickup_south_batinah|Al Awabi|العوابي|Al Alya|العلياء|23.18184|57.64388|Al Ulyah
pickup_south_batinah|Al Awabi|العوابي|Sabkhat al Ghaf|سبخة الغاف|23.33309|57.59826|
pickup_south_batinah|Al Awabi|العوابي|Al Qufaysi|القفيصي|23.33163|57.50507|
pickup_south_batinah|Al Awabi|العوابي|Al Hulayfiyah|الحليفية|23.29461|57.52985|
pickup_south_batinah|Al Awabi|العوابي|Wadi Sufun|وادي صفون|23.28545|57.52763|
pickup_south_batinah|Al Awabi|العوابي|Ar Rami|الرامي|23.29976|57.5341|
pickup_south_batinah|Al Awabi|العوابي|Az Zahir|الظاهر|23.30123|57.54568|
pickup_south_batinah|Al Awabi|العوابي|Ar Rajmah|الرجمة|23.3022|57.55469|
pickup_south_batinah|Al Awabi|العوابي|Al Mutayrifiyah|المطيرفية|23.30947|57.58159|
pickup_south_batinah|Al Awabi|العوابي|Al Junaynah|الجنينة|23.31192|57.58266|Al Jinaynah
pickup_south_batinah|Al Awabi|العوابي|Al Mahduth|المحدوث|23.32306|57.55174|
pickup_south_batinah|Al Awabi|العوابي|Tahab|طحب|23.30719|57.60927|
pickup_south_batinah|Al Awabi|العوابي|As Sahal|السهل|23.30742|57.59165|
pickup_south_batinah|Al Awabi|العوابي|Al Ghawj|الغوج|23.32951|57.59604|
pickup_south_batinah|Al Awabi|العوابي|Wadi ar Rahbah|وادي الرحبة|23.27215|57.51638|
pickup_south_batinah|Al Awabi|العوابي|Hayl al Athar|حيل الأثر|23.20761|57.49005|
pickup_south_batinah|Al Awabi|العوابي|Sab Shughayl|ساب شغيل|23.23659|57.55037|
pickup_south_batinah|Al Awabi|العوابي|Ar Rudaydah|الرديدة|23.22894|57.54783|Ar Ridaydah
pickup_south_batinah|Al Awabi|العوابي|Tawi Milh|طوي ملح|23.23365|57.51949|
pickup_south_batinah|Al Awabi|العوابي|At Tayif|الطايف|23.22088|57.50754|
pickup_south_batinah|Al Awabi|العوابي|Az Zahrah|الظهرة|23.20579|57.50228|
pickup_south_batinah|Al Awabi|العوابي|Ayn Karfas|عين كرفس|23.18983|57.63064|
pickup_south_batinah|Al Awabi|العوابي|Al Mal|المال|23.18656|57.63189|
pickup_south_batinah|Al Awabi|العوابي|Al Marakh|المرخ|23.18523|57.62826|
pickup_south_batinah|Al Awabi|العوابي|Ar Rahbah|الرحبة|23.17957|57.64923|
pickup_south_batinah|Al Awabi|العوابي|Saqr|صقر|23.1811|57.65005|
pickup_south_batinah|Al Awabi|العوابي|Sahkun|سحكون|23.18127|57.65427|
pickup_south_batinah|Al Awabi|العوابي|Shaww||23.16667|57.68333|
pickup_south_batinah|Al Awabi|العوابي|Al Barmiyah||23.38783|57.66192|
pickup_south_batinah|Al Awabi|العوابي|Al Mazraah||23.37467|57.6603|
pickup_south_batinah|Al Awabi|العوابي|Far||23.21061|57.55589|
pickup_south_batinah|Nakhal|نخل|Nakhal|نخل|23.39849|57.8218|Nakhl
pickup_south_batinah|Nakhal|نخل|Sabah|صعبة|23.39034|57.83791|
pickup_south_batinah|Nakhal|نخل|Bab az Zufur|باب الظفور|23.40882|57.81867|
pickup_south_batinah|Nakhal|نخل|Al Uqaybah|العقيبة|23.38614|57.82363|Al Iqaybah
pickup_south_batinah|Nakhal|نخل|Al Mashabit|المشابط|23.38277|57.82923|
pickup_south_batinah|Nakhal|نخل|Al Musahimah|المساهمة|23.39278|57.83056|
pickup_south_batinah|Nakhal|نخل|Al Ghurayfah|الغريفة|23.37971|57.82741|
pickup_south_batinah|Nakhal|نخل|Ayn ath Thawwarah|عين الثوارة|23.37572|57.82893|
pickup_south_batinah|Nakhal|نخل|Al Qatah|القطعة|23.37758|57.82545|
pickup_south_batinah|Nakhal|نخل|Tawi Sital|طوي ستال|23.37606|57.82434|
pickup_south_batinah|Nakhal|نخل|Alayah||23.37743|57.82567|
pickup_south_batinah|Nakhal|نخل|Wukan|وكان|23.14331|57.73473|Wakan
pickup_south_batinah|Nakhal|نخل|At Taww|الطو|23.49972|57.96164|Tau;At Tau;Tan
pickup_south_batinah|Nakhal|نخل|As Saliyah|الصلية|23.44493|57.70066|Salaiyah
pickup_south_batinah|Nakhal|نخل|Al Mahalil|المهاليل|23.35515|57.63366|
pickup_south_batinah|Nakhal|نخل|Al Khatm|الخطم|23.48449|57.68649|
pickup_south_batinah|Nakhal|نخل|Al Qarrah|القارة|23.4879|57.91912|
pickup_south_batinah|Nakhal|نخل|Hijar||23.14|57.74194|
pickup_south_batinah|Nakhal|نخل|Al Hijar|الهجار|23.15694|57.74139|
pickup_south_batinah|Nakhal|نخل|Halban|حلبان|23.58138|58.03829|
pickup_south_batinah|Nakhal|نخل|Hadash|حدش|23.12639|57.75389|
pickup_south_batinah|Nakhal|نخل|Al Fayq|الفيق|23.2|57.67944|Firaq
pickup_south_batinah|Nakhal|نخل|Buwah|بوة|23.49282|58.0409|
pickup_south_batinah|Nakhal|نخل|Al Husayn|الحصين|23.44583|57.63278|
pickup_south_batinah|Nakhal|نخل|Al Abyad|الأبيض|23.46556|57.66611|Abyadh;Al Bayd
pickup_south_batinah|Nakhal|نخل|Al Hayl|الحيل|23.45821|57.66273|
pickup_south_batinah|Nakhal|نخل|Saqlah|سقلة|23.22734|57.64458|
pickup_south_batinah|Nakhal|نخل|Hayl al Qawf|حيل القوف|23.2102|57.67298|
pickup_south_batinah|Nakhal|نخل|Al Muwaybin|المويبين|23.20748|57.66262|
pickup_south_batinah|Nakhal|نخل|Al Uwaynat|العوينات|23.21333|57.66295|
pickup_south_batinah|Nakhal|نخل|Al Qawrah|القورة|23.13917|57.73469|Al Qurah
pickup_south_batinah|Nakhal|نخل|Al Khadra|الخضراء|23.14161|57.75544|
pickup_south_batinah|Nakhal|نخل|Al Budayah|البديعة|23.15313|57.73647|Al Bidayah
pickup_south_batinah|Nakhal|نخل|Al Ghaff|الغف|23.15153|57.77619|Al Ghuf;Al Ghaf
pickup_south_batinah|Nakhal|نخل|Tawi Lijni|طوي لجني|23.50261|57.66766|
pickup_south_batinah|Nakhal|نخل|Qalqal|قلقل|23.50785|57.73467|
pickup_south_batinah|Nakhal|نخل|Al Birr|البر|23.51231|57.95747|Al Bar
pickup_south_batinah|Nakhal|نخل|Safsaf|صفصف|23.34927|57.58873|
pickup_south_batinah|Nakhal|نخل|Al Hushayyah|الحشية|23.31801|57.63784|
pickup_south_batinah|Nakhal|نخل|Al Madrah|المدرة|23.34484|57.67666|
pickup_south_batinah|Nakhal|نخل|Al Muhbayl|المحبيل|23.37427|57.71516|
pickup_south_batinah|Nakhal|نخل|Ad Dahiyah|الضاحية|23.44597|57.74173|
pickup_south_batinah|Nakhal|نخل|Al Ghafat|الغافات|23.49552|57.72842|
pickup_south_batinah|Nakhal|نخل|Al Ghubayrah|الغبيرة|23.47974|57.68094|
pickup_south_batinah|Nakhal|نخل|Al Marafid|المرافض|23.47067|57.74291|
pickup_south_batinah|Nakhal|نخل|Jabbat al Janah|جبة الجناة|23.53954|58.01163|
pickup_south_batinah|Nakhal|نخل|Ghubrat at Taww|غبرة الطو|23.51103|58.00047|
pickup_south_batinah|Nakhal|نخل|As Sadiyah|السعدية|23.38598|57.808|
pickup_south_batinah|Nakhal|نخل|Tawi al Qasfah|طوي القصفة|23.34765|57.7873|
pickup_south_batinah|Nakhal|نخل|Tawi al Qurun|طوي القرون|23.33969|57.7564|
pickup_south_batinah|Nakhal|نخل|Wadi al Hadak|وادي الهدك|23.36563|57.89545|
pickup_south_batinah|Nakhal|نخل|Al Ghazaliyah|الغزالية|23.43947|57.87516|
pickup_south_batinah|Nakhal|نخل|Al Hasnat|الحسنات|23.45521|57.88742|
pickup_south_batinah|Nakhal|نخل|Qalqal|قلقل|23.49306|57.75037|
pickup_south_batinah|Nakhal|نخل|Al Hajir|الحاجر|23.23174|57.66963|
pickup_south_batinah|Nakhal|نخل|Tawi al Ghayl|طوي الغيل|23.22142|57.66979|
pickup_south_batinah|Nakhal|نخل|Al Aqr|العقر|23.14106|57.74204|Al Aqur
pickup_south_batinah|Nakhal|نخل|Al Hayl|الحيل|23.15697|57.74533|
pickup_south_batinah|Nakhal|نخل|Aqba|عقباء|23.20234|57.79636|
pickup_south_batinah|Nakhal|نخل|Ash Shubayk|الشبيك|23.19749|57.79127|
pickup_south_batinah|Nakhal|نخل|Mayaqi|مياقع|23.18086|57.75508|
pickup_south_batinah|Nakhal|نخل|Az Zahir|الظاهر|23.1541|57.77136|
pickup_south_batinah|Nakhal|نخل|Al Khudad|الخدد|23.14691|57.76054|Al Khidad
pickup_south_batinah|Nakhal|نخل|As Subayb|السبيب|23.14766|57.75028|As Sibayb
pickup_south_batinah|Nakhal|نخل|Taww||23.55028|58.02222|At Tau;Tan;Tau
pickup_south_batinah|Nakhal|نخل|Misin||23.28333|57.83333|
pickup_south_batinah|Nakhal|نخل|Khubrah||23.45583|57.88833|
pickup_south_batinah|Nakhal|نخل|Hayzan||23.49299|58.03948|
pickup_south_batinah|Nakhal|نخل|Al Jaylah||23.4325|57.635|
pickup_south_batinah|Nakhal|نخل|As Suwayr||23.44444|57.65389|
pickup_south_batinah|Nakhal|نخل|Al Adan||23.43806|57.67111|
pickup_south_batinah|Nakhal|نخل|Ash Shuiyah||23.4625|57.67444|
pickup_south_batinah|Nakhal|نخل|Hajar||23.45626|57.66538|
pickup_south_batinah|Nakhal|نخل|Ar Rahbah||23.28778|57.83028|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Wadi Al Maawil|وادي المعاول|23.46423|57.82177|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Muslimat|مسلمات|23.42012|57.81124|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Hubra|حبراء|23.48952|57.83169|Herda;Hebra
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Afi|أفي|23.44183|57.80764|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Wadi ar Rubkhah|وادي الربخة|23.47547|57.84044|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Al Farham|الفرهم|23.44854|57.81415|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Al Murayghah|المريغة|23.43168|57.81163|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Al Wasit|الواسط|23.51716|57.84928|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|At Tuwayyah|الطوية|23.39697|57.76928|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Al Ghubrah|الغبرة|23.27435|57.69954|Ghubrah
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Al Lajal|اللاجال|23.51186|57.91495|Sheria
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Imti|إمطي|23.20464|57.73399|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Hillat Sayhut|حلة سيحوت|23.51093|57.84354|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Al Farah|الفرعة|23.54641|57.90861|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|As Subhiyah|الصبحية|23.27904|57.69196|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Al Maragh|المراغ|23.26982|57.70179|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Raddat Muwayzah|ردة مويزة|23.26018|57.73289|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Al Matali|المطالع|23.33424|57.72635|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Safa al Abayd|صفاء الأبيض|23.32541|57.70755|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Al Urayq|العريق|23.48874|57.81265|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Ash Shalli|الشلي|23.46575|57.80523|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Wajmah|وجمة|23.27888|57.75923|Wijmah
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Qays|قيس|23.22004|57.70056|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Danant|دعننت|23.23446|57.80021|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Hasma|حسماء|23.22748|57.76692|
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Al Katkiyah|الكتكية|23.19116|57.75309|Al Kitkiyyah
pickup_south_batinah|Wadi Al Maawil|وادي المعاول|Al Jaylah|الجيلة|23.18903|57.78777|
pickup_south_batinah|Barka|بركاء|As Sawmahan al Janubiyah|الصومحان الجنوبية|23.65358|57.88936|
pickup_south_batinah|Barka|بركاء|Hayy Asim|حي عاصم|23.68965|57.96186|
pickup_south_batinah|Barka|بركاء|Al Haradi|الحرادي|23.70653|57.93316|
pickup_south_batinah|Barka|بركاء|Al Basit|الباسط|23.70654|57.91299|
pickup_south_batinah|Barka|بركاء|Qarhat al Balush|قرحة البلوش|23.7089|57.88287|
pickup_south_batinah|Barka|بركاء|Harat ash Shamal|حارة الشمال|23.70723|57.89351|
pickup_south_batinah|Barka|بركاء|Hillat az Zadjal|حلة الزدجال|23.70628|57.8909|
pickup_south_batinah|Barka|بركاء|Hillat ash Shamamir|حلة الشمامير|23.70624|57.89575|
pickup_south_batinah|Barka|بركاء|Hillat al Ajam|حلة العجم|23.70549|57.89838|
pickup_south_batinah|Barka|بركاء|Hillat al Hisn|حلة الحصن|23.70739|57.89926|
pickup_south_batinah|Barka|بركاء|Hillat al Fawaris|حلة الفوارس|23.70882|57.89883|
pickup_south_batinah|Barka|بركاء|Al Maragh|المراغ|23.70795|57.90545|
pickup_south_batinah|Barka|بركاء|Haradi as Sahil|حرادي الساحل|23.70555|57.92675|
pickup_south_batinah|Barka|بركاء|Al Khuwayrat|الخويرات|23.70168|57.89616|
pickup_south_batinah|Barka|بركاء|Al Junaynah|الجنينة|23.69076|57.87271|Al Jinaynah
pickup_south_batinah|Barka|بركاء|Ath Tharamid|الثرامد|23.68738|57.8639|
pickup_south_batinah|Barka|بركاء|Al Juhaylah|الجحيلة|23.68627|57.89471|
pickup_south_batinah|Barka|بركاء|Hayy as Salam|حي السلام|23.67612|57.87894|
pickup_south_batinah|Barka|بركاء|As Sawmahan|الصومحان|23.66885|57.89527|
pickup_south_batinah|Barka|بركاء|As Saqsuq|السقسوق|23.65448|57.86051|
pickup_south_batinah|Barka|بركاء|Al Mudhdharriyah|المذرية|23.70293|57.9054|Al Midhdharryah
pickup_south_batinah|Barka|بركاء|Al Muraysi al Jadidah|المريصي الجديدة|23.71027|57.86023|
pickup_south_batinah|Barka|بركاء|An Naman|النعمان|23.70141|57.84836|
pickup_south_batinah|Barka|بركاء|Al Uqdah al Gharbiyah|العقدة الغربية|23.70841|57.79046|Uqdah
pickup_south_batinah|Barka|بركاء|As Sawadi al Hakman|السوادي الحكمان|23.73943|57.73565|
pickup_south_batinah|Barka|بركاء|As Sawadi as Sahil|السوادي الساحل|23.76917|57.76528|
pickup_south_batinah|Barka|بركاء|Ash Shakhakhit|الشخاخيط|23.69863|58.04001|
pickup_south_batinah|Barka|بركاء|Ar Rumays|الرميس|23.68386|57.99525|Ar Rumaidh;Rumaidh;Rumais;Rumays
pickup_south_batinah|Barka|بركاء|Al Muraysi|المريصي|23.71833|57.85573|
pickup_south_batinah|Barka|بركاء|Al Murayghat|المريغات|23.71592|57.7754|
pickup_south_batinah|Barka|بركاء|Al Hafri as Sahil|الحفري الساحل|23.7263|57.83802|
pickup_south_batinah|Barka|بركاء|Al Hafri as Sur|الحفري السور|23.71507|57.83025|
pickup_south_batinah|Barka|بركاء|Al Hadib|الحضيب|23.72922|57.74367|
pickup_south_batinah|Barka|بركاء|Al Billah|البلة|23.72062|57.75494|Billa;Billah
pickup_south_batinah|Barka|بركاء|Al Fulayj|الفليج|23.59565|57.99079|Al Filayj
pickup_south_batinah|Barka|بركاء|Abu an Nakhil|أبو النخيل|23.71119|58.03006|
pickup_south_batinah|Barka|بركاء|Al Qurayhah|القريحة|23.67599|57.73684|
pickup_south_batinah|Barka|بركاء|Qarhat Hayri|قرحة هيري|23.73105|57.73465|
pickup_south_batinah|Barka|بركاء|Al Bidi|البدي|23.69382|57.74575|
pickup_south_batinah|Barka|بركاء|As Suraymah|الصريمة|23.74882|57.73037|
pickup_south_batinah|Barka|بركاء|As Sawadi|السوادي|23.76599|57.76958|
pickup_south_batinah|Barka|بركاء|Al Udhaybah|العذيبة|23.73774|57.76121|Al Idhaybah
pickup_south_batinah|Barka|بركاء|Hillat al Wadi|حلة الوادي|23.71155|57.75616|
pickup_south_batinah|Barka|بركاء|Abu Mahhar|أبو محار|23.70939|57.77986|
pickup_south_batinah|Barka|بركاء|Hillat as Sumayrat|حلة السميرات|23.70398|57.79311|
pickup_south_batinah|Barka|بركاء|Al Wahrah|الوهرة|23.67451|57.76038|
pickup_south_batinah|Barka|بركاء|Al Hafri al Janubiyah|الحفري الجنوبية|23.68094|57.79031|
pickup_south_batinah|Barka|بركاء|Al Faghirah|الفاغرة|23.66942|57.77801|
pickup_south_batinah|Barka|بركاء|Al Uqayr|العقير|23.67082|57.83993|Al Iqayr
pickup_south_batinah|Barka|بركاء|Al Jahis|الجاحس|23.67407|57.82004|
pickup_south_batinah|Barka|بركاء|Al Ibar|العبر|23.69255|57.82114|
pickup_south_batinah|Barka|بركاء|Al Uqdah ash Sharqiyah|العقدة الشرقية|23.71174|57.7993|
pickup_south_batinah|Barka|بركاء|Salwa|سلوى|23.70635|57.81949|
pickup_south_batinah|Barka|بركاء|Sayh al Birak|سيح البرك|23.61244|57.858|
pickup_south_batinah|Barka|بركاء|Mazra al Harth|مزرع الحرث|23.68112|57.90367|
pickup_south_batinah|Barka|بركاء|Al Harm|الهرم|23.68182|57.93165|
pickup_south_batinah|Barka|بركاء|As Sallahah|السلاحة|23.66468|57.93909|
pickup_south_batinah|Barka|بركاء|Al Amirah|العامرة|23.68913|57.97497|
pickup_south_batinah|Barka|بركاء|Al Hasnat|الحسنات|23.66716|57.83801|
pickup_south_batinah|Barka|بركاء|Qari|قري|23.68765|58.01387|Qiray
pickup_south_batinah|Barka|بركاء|Ar Rumays|الرميس|23.67938|58.03721|
pickup_south_batinah|Barka|بركاء|Maghsil||23.73031|57.74979|
pickup_south_batinah|Barka|بركاء|Ad Duwaykah||23.69861|58.03722|Al Duwika
pickup_south_batinah|Al Musannah|المصنعة|Al Musannah|المصنعة|23.77997|57.64014|Al Masnaah;Al Musanaah;Al Mussanah;Musannah
pickup_south_batinah|Al Musannah|المصنعة|Wudam as Sahil|ودام الساحل|23.80921|57.55092|
pickup_south_batinah|Al Musannah|المصنعة|Shirs Al Burayk|شرس آل بريك|23.79215|57.59912|
pickup_south_batinah|Al Musannah|المصنعة|Al Musaynaah al Gharbiyah|المصينعة الغربية|23.7765|57.65075|
pickup_south_batinah|Al Musannah|المصنعة|Al Quraym|القريم|23.78602|57.61851|Juraym;Al Qiraym
pickup_south_batinah|Al Musannah|المصنعة|Abu Abali as Sahil|أبو عبالي الساحل|23.76977|57.68697|
pickup_south_batinah|Al Musannah|المصنعة|Qari|قري|23.7563|57.62867|Qiray
pickup_south_batinah|Al Musannah|المصنعة|Shirs al Hadadibah|شرس الهدادبة|23.78903|57.6107|
pickup_south_batinah|Al Musannah|المصنعة|Al Uwayd|العويد|23.79623|57.5868|
pickup_south_batinah|Al Musannah|المصنعة|Al Qarat|القرط|23.78213|57.53388|
pickup_south_batinah|Al Musannah|المصنعة|Ghurfat Al Hamad|غرفة آل حمد|23.7841|57.52918|
pickup_south_batinah|Al Musannah|المصنعة|Bidi as Sadun|بدي السعدون|23.77506|57.53019|
pickup_south_batinah|Al Musannah|المصنعة|Harat al Ayn|حارة العين|23.809|57.55654|
pickup_south_batinah|Al Musannah|المصنعة|At Tawl|التول|23.79389|57.59385|
pickup_south_batinah|Al Musannah|المصنعة|Al Budayah|البديعة|23.77662|57.62991|Al Bidayah
pickup_south_batinah|Al Musannah|المصنعة|Al Adabah|العدابة|23.76139|57.62325|
pickup_south_batinah|Al Musannah|المصنعة|Ash Shuaybah|الشعيبة|23.76408|57.64611|Ash Shiaybah
pickup_south_batinah|Al Musannah|المصنعة|Qurhat al Jarjur|قرحة الجرجور|23.7787|57.64429|
pickup_south_batinah|Al Musannah|المصنعة|Al Musaynaah al Gharbiyah ash Sharqiyah|المصينعة الشرقية|23.77607|57.65951|
pickup_south_batinah|Al Musannah|المصنعة|Ar Raddah|الردة|23.77114|57.67753|
pickup_south_batinah|Al Musannah|المصنعة|Khawr al Milh|خور الملح|23.7673|57.69684|
pickup_south_batinah|Al Musannah|المصنعة|Murarah||23.77129|57.64506|
pickup_south_batinah|Al Musannah|المصنعة|Muqshur||23.77259|57.63725|
pickup_south_batinah|Al Musannah|المصنعة|Abu al Hisn||23.78105|57.63282|
pickup_south_batinah|Al Musannah|المصنعة|At Turayf|الطريف|23.74641|57.6216|
pickup_south_batinah|Al Musannah|المصنعة|Burj Al Khamis|برج آل خميس|23.75577|57.63988|
pickup_south_batinah|Al Musannah|المصنعة|Abu Asim|أبو عاصم|23.70027|57.60178|
pickup_south_batinah|Al Musannah|المصنعة|Abu Abali|أبو عبالي|23.74499|57.66729|
pickup_south_batinah|Al Musannah|المصنعة|Al Muladdah|الملدة|23.74749|57.56934|Muladdah;Al Musanna;Musanna;Musanaa
pickup_south_batinah|Al Musannah|المصنعة|Al Buwayrid|البويرد|23.7674|57.52718|
pickup_south_batinah|Al Musannah|المصنعة|Al Jazirah|الجزيرة|23.75983|57.53187|
pickup_south_batinah|Al Musannah|المصنعة|As Salil|السليل|23.76333|57.55487|
pickup_south_batinah|Al Musannah|المصنعة|Wudam al Ghaf|ودام الغاف|23.77268|57.54823|
pickup_south_batinah|Al Musannah|المصنعة|Al Qurayhat|القريحات|23.78213|57.60176|
pickup_south_batinah|Al Musannah|المصنعة|Al Ays|العيص|23.76061|57.60356|
pickup_south_batinah|Al Musannah|المصنعة|Ad Duwayyah|الدوية|23.76024|57.61625|
pickup_south_batinah|Al Musannah|المصنعة|Al Maraghah|المراغة|23.75463|57.66899|
pickup_south_batinah|Al Musannah|المصنعة|Ruwayhah|رويحة|23.72375|57.59369|
pickup_south_batinah|Al Musannah|المصنعة|Al Bidi|البدي|23.74223|57.60864|
pickup_south_batinah|Al Musannah|المصنعة|Harf al Abyad|حرف الأبيض|23.69379|57.63617|
pickup_south_batinah|Al Musannah|المصنعة|Al Mityakh|المطياخ|23.64977|57.64577|
pickup_south_batinah|Al Musannah|المصنعة|Al Uqaydah|العقيدة|23.69483|57.64901|Al Iqaydah
pickup_south_batinah|Al Musannah|المصنعة|Bidi al Ghawarib|بدي الغوارب|23.7195|57.66696|
pickup_south_batinah|Al Musannah|المصنعة|Al Maghsar|المغسر|23.74038|57.68251|
pickup_south_batinah|Al Musannah|المصنعة|Maharah|محارة|23.74963|57.70788|
pickup_south_batinah|Al Musannah|المصنعة|Al Maghsar Janub|المغسر جنوب|23.72297|57.68588|Maghsar South
pickup_south_batinah|Al Musannah|المصنعة|Bidi Al Khamis|بدي آل خميس|23.71968|57.69268|
pickup_south_batinah|Al Musannah|المصنعة|Bidi ad Dawahinah|بدي الدواحنة|23.71207|57.67054|
pickup_south_batinah|Al Musannah|المصنعة|Wadi Shirs||23.77439|57.61751|
pickup_south_batinah|Al Musannah|المصنعة|Jurayd||23.7946|57.53171|
pickup_south_batinah|Al Musannah|المصنعة|Bulaytah||23.79056|57.53722|
pickup_south_batinah|Al Musannah|المصنعة|Mussanah||23.80419|57.56922|
pickup_south_batinah|Al Musannah|المصنعة|Oman Smart Future City||23.6527|57.59926|Oman Smart City
pickup_south_batinah|Al Musannah|المصنعة|Oman Smart City||23.65317|57.60711|
pickup_sharqiyah|Sur|صور|Ras Al Hadd|رأس الحد|22.52308|59.79117|Had;Hadd
pickup_sharqiyah|Sur|صور|Abu Qalah|أبو قلعة|22.53411|59.48345|Abu Qala
pickup_sharqiyah|Sur|صور|Al Ghalilah|الغليلة|22.60838|59.44132|
pickup_sharqiyah|Sur|صور|Makha|مخا|22.56518|59.53388|
pickup_sharqiyah|Sur|صور|Nimah|نعمة|22.56761|59.53169|
pickup_sharqiyah|Sur|صور|As Sabkhah|الصبخة|22.56667|59.5302|As Sabkha
pickup_sharqiyah|Sur|صور|As Sat|السط|22.56373|59.53092|
pickup_sharqiyah|Sur|صور|Ar Rashah|الرشة|22.56167|59.53364|
pickup_sharqiyah|Sur|صور|Harat al Balush|حارة البلوش|22.57127|59.52754|
pickup_sharqiyah|Sur|صور|Jabal al Id|جبل العيد|22.57472|59.51841|Jabal al Eid
pickup_sharqiyah|Sur|صور|Hillat al Kahraba|حلة الكهرباء|22.57343|59.51147|
pickup_sharqiyah|Sur|صور|Ar Rusagh|الرصاغ|22.5868|59.50018|
pickup_sharqiyah|Sur|صور|Ash Shabiyah|الشعبية|22.58287|59.50234|Ash Shaabiyah
pickup_sharqiyah|Sur|صور|Ghubaynah|غبينة|22.56194|59.48376|
pickup_sharqiyah|Sur|صور|As Subakh|الصباخ|22.56225|59.49044|
pickup_sharqiyah|Sur|صور|Al Khaysah|الخيصة|22.55706|59.4861|
pickup_sharqiyah|Sur|صور|Harat al Aqbah|حارة العقبة|22.55512|59.49231|
pickup_sharqiyah|Sur|صور|Birmanah|بيرمانة|22.55447|59.48344|
pickup_sharqiyah|Sur|صور|Al Hasa|الحساء|22.55161|59.48496|
pickup_sharqiyah|Sur|صور|Sayh al Qadim|سيح القديم|22.54694|59.48664|
pickup_sharqiyah|Sur|صور|Sayh al Matar|سيح المطار|22.54182|59.48383|
pickup_sharqiyah|Sur|صور|Al Janah|الجناة|22.5731|59.47938|
pickup_sharqiyah|Sur|صور|Husayniyah|حصينية|22.56349|59.47627|
pickup_sharqiyah|Sur|صور|Sunaysilah||22.57917|59.50028|
pickup_sharqiyah|Sur|صور|Shurayjah||22.57819|59.51247|
pickup_sharqiyah|Sur|صور|Ash Shab||22.83704|59.24863|Ghail al Ghab
pickup_sharqiyah|Sur|صور|Muqraymatayn||22.56326|59.52423|
pickup_sharqiyah|Sur|صور|Jurayf||22.82166|59.26233|
pickup_sharqiyah|Sur|صور|Quff||22.82722|59.25611|
pickup_sharqiyah|Sur|صور|Ramlah||22.82993|59.25286|
pickup_sharqiyah|Sur|صور|At Tawiyan||22.60302|59.46411|
pickup_sharqiyah|Sur|صور|Wad|واد|22.5682|59.29178|
pickup_sharqiyah|Sur|صور|Tiwi|طيوي|22.82608|59.25796|Taiwa;Taywah;Taiwi;Tiwa
pickup_sharqiyah|Sur|صور|Tayma|تيماء|22.51275|59.34147|
pickup_sharqiyah|Sur|صور|Sukaykirah|سكيكرة|22.54605|59.50777|
pickup_sharqiyah|Sur|صور|Shufi|شوفي|22.6353|59.29634|
pickup_sharqiyah|Sur|صور|Sayma|سيماء|22.78639|59.22826|Aqr
pickup_sharqiyah|Sur|صور|Qasah|قصعة|22.64792|59.25956|
pickup_sharqiyah|Sur|صور|Qalhat|قلهات|22.69956|59.36938|
pickup_sharqiyah|Sur|صور|Qaab|قعب|22.6467|59.27121|Qab
pickup_sharqiyah|Sur|صور|Mibam|ميبام|22.77207|59.21491|
pickup_sharqiyah|Sur|صور|Maslaq|مسلق|22.51631|59.41398|Misliq
pickup_sharqiyah|Sur|صور|Kabda|كبدا|22.67897|59.30339|
pickup_sharqiyah|Sur|صور|Qawda|قوضا|22.64929|59.34674|Jawzah
pickup_sharqiyah|Sur|صور|Halam|حلم|22.65652|59.21989|
pickup_sharqiyah|Sur|صور|Harat al Hisn|حارة الحصن|22.80172|59.24386|
pickup_sharqiyah|Sur|صور|Hawl|حول|22.64535|59.24875|
pickup_sharqiyah|Sur|صور|Harat Badah|حارة بدة|22.79929|59.23925|
pickup_sharqiyah|Sur|صور|Harat Bani Isa|حارة بني عيسى|22.79763|59.23265|
pickup_sharqiyah|Sur|صور|Al Filayj|الفليج|22.42833|59.36151|Fulayj
pickup_sharqiyah|Sur|صور|Ifta|إفتاء|22.53907|59.38313|
pickup_sharqiyah|Sur|صور|Barr Buwayrah|بر بويرة|22.61191|59.46533|Bar Buwayrah
pickup_sharqiyah|Sur|صور|Bilad Sur|بلاد صور|22.55532|59.48721|
pickup_sharqiyah|Sur|صور|Al Ayjah|العيجة|22.56615|59.54469|Ayqa;Ayqah
pickup_sharqiyah|Sur|صور|Abat|عبات|22.54952|59.32687|
pickup_sharqiyah|Sur|صور|Khawr Jirama|خور جراما|22.49453|59.71524|
pickup_sharqiyah|Sur|صور|Shiya|شياع|22.55625|59.61667|
pickup_sharqiyah|Sur|صور|Al Mahattah|المحطة|22.46563|59.76826|
pickup_sharqiyah|Sur|صور|Shamah|شامة|22.52857|59.53034|
pickup_sharqiyah|Sur|صور|Qasah|قاصة|22.43075|59.413|
pickup_sharqiyah|Sur|صور|Al Jaylah|الجيلة|22.79202|59.12254|Jaylah
pickup_sharqiyah|Sur|صور|Al Jihal|الجحل|22.80231|59.17172|
pickup_sharqiyah|Sur|صور|Al Ghumb|الغمب|22.79853|59.17822|Al Ghomb
pickup_sharqiyah|Sur|صور|Safan|صفن|22.64194|59.28802|Sufun
pickup_sharqiyah|Sur|صور|Shubaykah|شبيكة|22.61727|59.2957|Ash Shubaykah;Shibaykah
pickup_sharqiyah|Sur|صور|Addah|عدة|22.59956|59.26782|
pickup_sharqiyah|Sur|صور|Sanaf|سناف|22.58852|59.28603|
pickup_sharqiyah|Sur|صور|Al Fayha lil Mawashi|الفيحاء للمواشي|22.5517|59.47202|Al Feha Sheep Farm
pickup_sharqiyah|Sur|صور|Al Isa lil Mawashi|العيسى للمواشي|22.54611|59.47456|Issa Sheep Farm
pickup_sharqiyah|Sur|صور|Murtafaat Sukaykirah|مرتفعات سكيكرة|22.5567|59.50277|
pickup_sharqiyah|Sur|صور|Nismah|نسمة|22.54984|59.52187|
pickup_sharqiyah|Sur|صور|Sayh al Hasanat|سيح الحسنات|22.49918|59.45912|
pickup_sharqiyah|Sur|صور|Qaran|قران|22.82836|59.09764|
pickup_sharqiyah|Sur|صور|Fazhi|فظحي|22.79913|59.07895|
pickup_sharqiyah|Sur|صور|Thiqab|ثقاب|22.77|59.12863|
pickup_sharqiyah|Sur|صور|Sawi|سوي|22.77726|59.22266|
pickup_sharqiyah|Sur|صور|Gharubah|غروبة|22.86702|59.21235|
pickup_sharqiyah|Sur|صور|Halut|حلوت|22.72529|59.11712|
pickup_sharqiyah|Sur|صور|Al Washal|الوشل|22.74327|59.31373|
pickup_sharqiyah|Sur|صور|Fayha|فيحاء|22.74193|59.32391|
pickup_sharqiyah|Sur|صور|Farhat|فرحات|22.72319|59.34134|
pickup_sharqiyah|Sur|صور|Ayn al Qashin|عين القشن|22.68989|59.30331|
pickup_sharqiyah|Sur|صور|Maghdifatayn|مغضيفتين|22.63501|59.29914|
pickup_sharqiyah|Sur|صور|Int|عنت|22.55967|59.34144|
pickup_sharqiyah|Sur|صور|Hawajir|حواجر|22.54462|59.35773|
pickup_sharqiyah|Sur|صور|Ash Sharkhah|الشرخة|22.63789|59.42994|
pickup_sharqiyah|Sur|صور|Maqsayd|مقصيد|22.47909|59.39155|
pickup_sharqiyah|Sur|صور|Sayh al Barqah|سيح البرقة|22.45383|59.37089|
pickup_sharqiyah|Sur|صور|Uyun|عيون|22.45484|59.35144|
pickup_sharqiyah|Sur|صور|Al Jabi|الجبي|22.42714|59.38647|
pickup_sharqiyah|Sur|صور|Mazra|مزرع|22.48467|59.30528|
pickup_sharqiyah|Sur|صور|Ar Ruwaydah|الرويضة|22.43409|59.82709|
pickup_sharqiyah|Sur|صور|Al Murr|المر|22.26224|59.69369|Al Mur
pickup_sharqiyah|Sur|صور|Al Wudyan|االوديان|22.38699|59.78473|
pickup_sharqiyah|Sur|صور|Qurun al Birr|قرون البر|22.22453|59.57006|
pickup_sharqiyah|Sur|صور|Rafsah||22.49439|59.39013|Ar Rafsa
pickup_sharqiyah|Sur|صور|Qataah||22.8344|59.23249|
pickup_sharqiyah|Sur|صور|As Saruwi||22.83156|59.22539|
pickup_sharqiyah|Sur|صور|Junayz al Janubi||22.4359|59.82698|
pickup_sharqiyah|Sur|صور|Junayz ash Shamali||22.44861|59.82806|
pickup_sharqiyah|Sur|صور|Bu Fashiqah||22.26138|59.69389|
pickup_sharqiyah|Sur|صور|Gharayfah||22.45032|59.37243|
pickup_sharqiyah|Sur|صور|Al Jibai||22.43551|59.38561|
pickup_sharqiyah|Sur|صور|Ghamd||22.78921|59.12723|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Al Kamil Wal Wafi|الكامل والوافي|22.20772|59.20643|Al Kamil Wa Al Wafi
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Tahwah|طهوة|22.40283|59.24381|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Sayq|سيق|22.50958|59.12292|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Sabt|سبت|22.4773|59.12452|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Yastin|يستن|22.41571|59.17704|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Ghararah|غرارة|22.3941|59.32441|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Al Ghubrah|الغبرة|22.48733|59.07898|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Tawi Haqayn|طوي حقين|22.47446|59.0626|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Musaybikh|مصيبيخ|22.45475|59.09615|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Wadi Markhah|وادي مرخة|22.44283|59.10812|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Ar Ruqq|الرق|22.37448|59.03903|Ar Ruq
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Tawi Najuri|طوي ناجوري|22.31015|59.20477|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Tawi Mubarak|طوي مبارك|22.33764|59.19389|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Wadi al Milh|وادي الملح|22.41799|59.20943|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Mazra|مزرع|22.48197|59.15326|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Sayh Khiyam|سيح خيام|22.49563|59.13012|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Al Kitt|الكت|22.50524|59.08327|Al Kit
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Wadi Bay|وادي باي|22.50803|59.13784|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|An Nuwayb|النويب|22.40017|59.3239|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Qifayhah|قفيحة|22.34192|59.32632|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Al Murrah|المرة|22.38131|59.27548|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Tayy|طي|22.40967|59.33235|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Wadi La|وادي لا|22.42417|59.25429|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Tawi Aishah|طوي عائشة|22.26168|59.26321|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Abu Harshah|أبو حرشة|22.2511|59.32003|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Umm Bashir|أم بشير|22.23241|59.20833|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Al Qitar|القطار|22.23448|59.31873|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Hasinah|حصينة|22.219|59.14251|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Al Batin|الباطن|22.51203|59.11921|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Layh||22.42248|59.25315|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Jadid||22.17988|59.22727|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Buwayrid||22.25438|59.22723|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Al Wafi||22.16361|59.235|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Al Kamil||22.21684|59.20093|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|Al Batin||22.46912|59.10709|
pickup_sharqiyah|Al Kamil Wal Wafi|الكامل والوافي|At Tawayb||22.40939|59.32815|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Jalan Bani Bu Hassan|جعلان بني بوحسن|22.0888|59.27853|Jaalan Bani Bu Hasan;Jalan Bani Bu Hasan
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Falj al Mashayikh|فلج المشايخ|22.13439|59.17275|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Khatm|الخطم|22.09135|59.352|Al Khutum
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Aqrah|العقرة|21.32811|59.12044|Al Uqrah
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Qudaymah|قديمة|21.31733|59.11415|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Jushayr|جشير|21.24597|59.02331|Jishayr
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Quwayrah|القويرة|21.0666|58.84973|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Quhayd|قحيد|21.16089|58.94071|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Umm Yumum|أم يموم|21.35484|58.84662|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|As Subayt|السبيط|21.51226|59.18476|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Bandar Qurun|بندر قرون|21.42871|59.32114|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Qurun|قرون|21.44612|59.29517|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Mijayriftayn|مجيرفتين|21.52006|59.20712|Mujayrifatayn
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Thuqban|ثقبان|21.51657|59.22651|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Khamrah|الخمرة|21.50836|59.2602|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Ghinah|الغينة|21.53813|59.24014|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Abu Sarimah|أبو صريمة|22.38154|59.57403|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Ayn al Masharifah|عين المشارفة|22.35588|59.55191|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|At Tawi|الطوي|22.33647|59.59919|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Murafis|مرافس|22.31183|59.52712|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Jurayf al Musharifah|جريف المشارفة|22.27729|59.47717|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Mutanatahin|المتناطحين|22.22322|59.44164|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Jahlah|الجحلة|22.22989|59.50911|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|At Tuyan|الطويان|22.23446|59.49796|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Sayh al Lisaywid|سيح اللسيود|22.20996|59.46558|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Faqarah|فقارة|22.18566|59.47484|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Mulaydagh|مليدغ|22.17612|59.42974|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Bulaydah|بليدة|22.15507|59.4402|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Uwaybiyat|عويبيات|22.23081|59.54474|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Ashkhariyah|الأشخرية|22.19966|59.11562|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Abu Yunah|ابو يونة|22.18189|59.13931|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Tawi Khamis|طوي خميس|22.10256|59.19161|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Washbah|الوشبة|22.065|59.21032|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Khuwayrah|الخويرة|22.08669|59.20327|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|As Suraymah|الصريمة|22.08295|59.20642|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Sikaykirah|سكيكرة|22.05084|59.21991|Sikaykrah
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Khazwah|الخزوة|22.04256|59.22276|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Munqadat|المنقادات|22.03814|59.23146|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Khazinah|خزينة|22.01452|59.23932|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Tawi Shaykhah|طوي شيخة|22.0303|59.22837|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Tawi Said|طوي سعيد|22.06392|59.21674|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Ajir|العاجر|22.05951|59.18721|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Tawi Salim|طوي سالم|22.12012|59.1907|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Tawi Salimah|طوي سالمة|22.11267|59.19334|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Tawi Jinaybi|طوي جنيبي|22.12999|59.21065|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Himaysah|حميسة|22.15811|59.15803|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Thuqbat Ilayqam|ثقبة عليقم|22.15596|59.14718|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Hamdah|حمدة|22.15328|59.15762|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Umm al Izam|أم العظام|22.08561|59.13474|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Uwad|العواد|22.09355|59.31139|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Ghamlul|الغملول|22.10669|59.3551|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|As Salil|السليل|22.1275|59.36219|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Uqdah|العقدة|22.13694|59.27407|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Al Muntijah|المنتجة|22.16961|59.29396|Al Mantajah
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Sariq Haryah|سارق هرية|22.19117|59.30426|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Tawi Amir Muhammad|طوي عامر محمد|22.11316|59.3152|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Musalla al Mashayikh|مصلى المشايخ|22.08269|59.34169|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Qirayn|قرين|22.06964|59.34013|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Sayh al Masdi|سيح المسدي|22.07511|59.38671|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Jabiyat ad Dima|جابية الدماء|22.11671|59.40437|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Tawi al Farraji|طوي الفراجي|21.9558|59.2678|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Sharkh||21.23467|59.01712|Shirkho;Sherkh
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Bilad Bani Bu Hasan||22.08167|59.28565|Balad Bani Bu Hassan
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Dumi||22.12788|59.40528|
pickup_sharqiyah|Jalan Bani Bu Hassan|جعلان بني بوحسن|Hulayfah||22.1184|59.4038|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Jalan Bani Bu Ali|جعلان بني بو علي|22.01559|59.33381|Jaalan Bani Bu Ali
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Ar Ruways|الرويس|22.18087|59.76401|Ras ar Ruays;Ar Ruays
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Abu Qalat|أبو قلاط|21.10635|58.88636|Ghalat
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|As Siwayh|السويح|22.08738|59.68681|Suweih;As Suwaih;Suwaih
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Khabbah|الخبة|22.2274|59.79964|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Ad Daffah|الدفة|22.29509|59.8209|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Ruwaydah|رويدة|22.1464|59.63684|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Musawi|مصاوي|22.13164|59.62253|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Wadi Sal|وادي سال|22.11064|59.60925|Sal
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Haddah|الحدة|22.12906|59.72159|Al Khaddah
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Bandar al Jadid|بندر الجديد|22.12024|59.71543|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|As Salbah|الصلبة|22.01459|59.66199|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Hilayah|الحلية|22.05925|59.45037|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Uyun|العيون|22.03286|59.49047|Ayun
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Hadd|الحد|21.29462|59.08694|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|At Taliah|الطليعة|21.27555|59.05384|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Khuwaymah|خويمة|21.36793|59.18337|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Abu al Akarish|أبو العكارش|21.03823|58.8269|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Athlatayn|الأثلتين|21.18627|58.9656|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Qarhat ar Ramsah|قرحة الرمسة|21.99477|59.24927|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|As Saqlah|الصقلة|21.51782|59.37563|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Wadi Sawad|وادي سواد|21.66323|59.27493|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Wadi Khiraykhir|وادي خريخر|21.6129|59.29004|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|An Nashwah|النشوة|21.63333|59.26607|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Irayfat|عريفات|21.63712|59.30722|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|An Nihayyan|النهيان|21.68174|59.30946|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Sariq|سارق|21.66186|59.44949|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Wadi Muwaylah|وادي مويلح|21.58724|59.2982|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Ma Kharbush|ماء خربوش|21.59851|59.28426|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Asilah|أصيلة|21.95882|59.63671|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Ghadinah|غضينة|21.79978|59.52245|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Falj al Hawajir|فلج الهواجر|22.10523|59.60915|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Faf|الفاف|22.25568|59.60692|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Abu Fishayghah|أبو فشيغة|22.25161|59.65473|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Muhaynyah|محينية|22.34591|59.7107|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Hurah|الحورة|22.35672|59.80223|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Az Zabay|الزباي|22.22222|59.71235|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Wadi ash Shaklah|وادي الشكلة|22.24184|59.68993|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Mudayrib|المضيرب|22.17651|59.64551|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Faqarah|فقارة|22.14282|59.56727|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Jurayf|جريف|22.10884|59.57904|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Qarhat al Add|قرحة العد|22.05955|59.53884|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Jifan|الجفن|21.72387|59.47586|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Wadi Malahi|وادي ملاحي|22.29525|59.73033|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Wadi Salabah|وادي صلابة|22.04297|59.55159|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Sayh as Simah|سيح السمة|22.02864|59.56957|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Qilayah|قليعة|22.12493|59.47065|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Shayjar|شيجر|22.14815|59.50207|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Hadir|حضير|22.13471|59.49196|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Hasid|حاصد|22.0733|59.20953|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Abu Sadirah|أبو سديرة|22.05445|59.39|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Ghuwaylah|غويلة|22.04606|59.41503|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Qarih|قريح|22.01602|59.411|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Fulayyat Wilad Hamdah|فليات ولاد حمده|22.03764|59.4785|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Khafyah|خفية|21.99272|59.64992|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Jiays|الجعيس|21.95888|59.60226|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Qurayshah|قريشعة|21.97702|59.53822|Qirayshah
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Abu Rahlayn|أبو رحلين|21.93967|59.52304|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Ayn|العين|21.87806|59.55115|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Abu Himar|أبو حمار|21.91093|59.57244|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Ar Rumaylah|الرميلة|21.94586|59.49233|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Ar Rabaiyah|الرباعية|21.95973|59.44079|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Sayh al Inab|سيح العنب|21.95281|59.41054|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Qarhah|القرحة|21.99034|59.35325|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Hallut|حلوت|21.98491|59.29017|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Tawi Salim Khinayfir|طوي سالم خنيفر|21.98837|59.26758|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Tawi al Jadid|طوي الجديد|21.95387|59.26539|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Urf Lukhdar|عرف لخضر|21.91035|59.29477|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Minayzlah|منيزلة|21.89511|59.30321|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Ash Shariah|الشريعة|21.83232|59.31229|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Kabid|كابد|21.82873|59.30761|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Ma Harqus|ما حرقوص|21.77913|59.31912|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Abu Rawah|أبو رواح|21.77401|59.32312|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Khazin|خزين|21.74698|59.31371|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Wadi al Jinabah|وادي الجنبة|21.72841|59.31035|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Muhtaraqat|المحترقات|21.7109|59.30872|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Tawi Hamad|طوي حمد|21.69317|59.30653|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Qumaylah||22.05|59.63333|Al Jumaylah;Jumaila;Jumaylah;Jumailah
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Bilad Bani Bu Ali||22.01318|59.32556|Balad Bani Bu Ali
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Jawabi||22.03712|59.47872|Juwaibi
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Ashkharah|ال اشخاراه|21.84728|59.57158|Lashkharah;Al Ashkhara;Al Ashkhirah
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Fulayj||22.02695|59.44654|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Qutaytirah||22.02189|59.44639|
pickup_sharqiyah|Jalan Bani Bu Ali|جعلان بني بو علي|Al Bulaydah||22.01601|59.36393|
pickup_sharqiyah|Masirah|مصيرة|Hilf|حلف|20.66178|58.87408|
pickup_sharqiyah|Masirah|مصيرة|Irf|عرف|20.24858|58.73393|Urf
pickup_sharqiyah|Masirah|مصيرة|Marsays|مرصيص|20.47047|58.78919|
pickup_sharqiyah|Masirah|مصيرة|Sur Musayrah|صور مصيرة|20.41608|58.73485|Masirah;Sur-i-Masira
pickup_sharqiyah|Masirah|مصيرة|Shanazi|شعنزي|20.5617|58.92958|
pickup_sharqiyah|Masirah|مصيرة|Safayij|صفايج|20.44022|58.7729|Safaij
pickup_sharqiyah|Masirah|مصيرة|Rasya|راسيا|20.52294|58.94563|Rassier
pickup_sharqiyah|Masirah|مصيرة|Hiqil|حقل|20.36138|58.78946|Huqul
pickup_sharqiyah|Masirah|مصيرة|Dawwah|دوة|20.54523|58.80514|Wally Camp;Dhuwwah
pickup_sharqiyah|Masirah|مصيرة|Dafiyat|دفيات|20.59914|58.85103|
pickup_sharqiyah|Masirah|مصيرة|Ayjit|عيجيت|20.5695|58.82268|Aged;Ayjayt
pickup_sharqiyah|Masirah|مصيرة|Shaghaf|شغف|20.50828|58.78678|
pickup_sharqiyah|Masirah|مصيرة|As Samar|السمر|20.56054|58.84342|Qaryat as Samar;As Sumur
pickup_sharqiyah|Masirah|مصيرة|Al Ayjah|العيجة|20.5922|58.9039|Qaryat al Ayjah
pickup_sharqiyah|Masirah|مصيرة|Sawir al Harim|صاور الحريم|20.57396|58.92322|
pickup_sharqiyah|Masirah|مصيرة|Al Ghiray|الغيراي|20.54926|58.933|
pickup_sharqiyah|Masirah|مصيرة|Naghat|نغت|20.47979|58.90077|Naft
pickup_sharqiyah|Masirah|مصيرة|Umq|عمق|20.42281|58.81567|Qaryat Umq
pickup_sharqiyah|Masirah|مصيرة|Maghilah|ماغلة|20.40438|58.81436|
pickup_sharqiyah|Masirah|مصيرة|Ghudayyir|غدير|20.60404|58.86544|Ghidayyir
pickup_sharqiyah|Masirah|مصيرة|Al Faw|الفاو|20.57959|58.86562|
pickup_sharqiyah|Masirah|مصيرة|As Safrah|الصفرة|20.55239|58.86601|
pickup_sharqiyah|Masirah|مصيرة|Az Zubayriyah|الزبيرية|20.54821|58.86862|Az Zibayriyyah
pickup_sharqiyah|Masirah|مصيرة|Jishar ash Shaykh|جشار الشيخ|20.2124|58.63501|
pickup_sharqiyah|Masirah|مصيرة|Ad Darah|الدارة|20.17595|58.63813|
pickup_sharqiyah|Masirah|مصيرة|Jibuti|جيبوتي|20.20815|58.6974|
pickup_sharqiyah|Masirah|مصيرة|As Suwayr|الصوير|20.18662|58.66061|
pickup_sharqiyah|Masirah|مصيرة|Al Khillat|الخلات|20.18793|58.66504|
pickup_sharqiyah|Masirah|مصيرة|Khasit|خصيت|20.29548|58.77368|
pickup_sharqiyah|Masirah|مصيرة|Macula||20.40258|58.81625|
pickup_sharqiyah|Masirah|مصيرة|Camp||20.66667|58.88333|
pickup_sharqiyah|Masirah|مصيرة|Al Qarin||20.35|58.68333|
pickup_sharqiyah|Masirah|مصيرة|Al Humr||20.41667|58.75|
pickup_sharqiyah|Masirah|مصيرة|Qaryat Dafiyat||20.59917|58.85417|
pickup_sharqiyah|Masirah|مصيرة|Al Hatm||20.46139|58.78139|
pickup_north_sharqiyah|Ibra|إبراء|Al Hazm|الحزم|22.71543|58.51816|
pickup_north_sharqiyah|Ibra|إبراء|Al Mutarid|المعترض|22.73067|58.53179|
pickup_north_sharqiyah|Ibra|إبراء|Ad Dukayk|الدكيك|22.71175|58.54193|Ad Dikayk
pickup_north_sharqiyah|Ibra|إبراء|An Najadi|النجادي|22.69476|58.53665|
pickup_north_sharqiyah|Ibra|إبراء|Al Khuwayliyah|الخويلية|22.67775|58.52736|Al Khiwayliyyah
pickup_north_sharqiyah|Ibra|إبراء|As Sibakh|السباخ|22.68329|58.53585|
pickup_north_sharqiyah|Ibra|إبراء|Al Aqbah|العقبة|22.69659|58.55056|
pickup_north_sharqiyah|Ibra|إبراء|As Sufayh|الصفيح|22.68881|58.55124|
pickup_north_sharqiyah|Ibra|إبراء|Al Muwaylih|المويلح|22.67967|58.5371|
pickup_north_sharqiyah|Ibra|إبراء|Ilayat Ibra|علاية إبراء|22.70491|58.5328|
pickup_north_sharqiyah|Ibra|إبراء|Ath Thabiti|الثابتي|22.73276|58.52826|
pickup_north_sharqiyah|Ibra|إبراء|As Sarirah|السريرة|22.68952|58.54492|
pickup_north_sharqiyah|Ibra|إبراء|An Nasib|النصيب|22.72011|58.50833|
pickup_north_sharqiyah|Ibra|إبراء|Al Mazru|المزروع|22.84539|58.4134|Mazra
pickup_north_sharqiyah|Ibra|إبراء|Masrun|مصرون|22.64612|58.53312|
pickup_north_sharqiyah|Ibra|إبراء|Qufayfah|قفيفة|22.90027|58.42322|Qifayfah
pickup_north_sharqiyah|Ibra|إبراء|Al Qillah|القلة|22.69318|58.54692|Ghayl
pickup_north_sharqiyah|Ibra|إبراء|Al Fulayj|الفليج|22.63235|58.55345|Fulayj;Al Filayj
pickup_north_sharqiyah|Ibra|إبراء|Al Yahmadi|اليحمدي|22.76726|58.50126|
pickup_north_sharqiyah|Ibra|إبراء|Abu Zalma|أبو ظلماء|22.58166|58.39126|
pickup_north_sharqiyah|Ibra|إبراء|Al Qanatir|القناطر|22.69091|58.53457|
pickup_north_sharqiyah|Ibra|إبراء|Ash Shubayhat|الشبيهات|22.88785|58.30102|
pickup_north_sharqiyah|Ibra|إبراء|Wadi Zayb|وادي زيب|22.88551|58.34416|
pickup_north_sharqiyah|Ibra|إبراء|Nasf|نسف|22.89228|58.35643|Nisf
pickup_north_sharqiyah|Ibra|إبراء|Qazz|قظ|22.86096|58.3036|
pickup_north_sharqiyah|Ibra|إبراء|Al Mulaydah|المليدة|22.86402|58.31256|Al Milaydah
pickup_north_sharqiyah|Ibra|إبراء|As Suwaydifi|السويديفي|22.8432|58.32449|
pickup_north_sharqiyah|Ibra|إبراء|Al Huwaymah|الحويمة|22.86278|58.35189|
pickup_north_sharqiyah|Ibra|إبراء|Al Mukhaybiyah|المخيبية|22.84504|58.37274|Al Mikhaybyah
pickup_north_sharqiyah|Ibra|إبراء|Al Himali|الحمالي|22.83466|58.35232|
pickup_north_sharqiyah|Ibra|إبراء|Al Fajj|الفج|22.81989|58.32972|Al Faj
pickup_north_sharqiyah|Ibra|إبراء|Al Majazah|المجازة|22.76385|58.29548|
pickup_north_sharqiyah|Ibra|إبراء|Al Hah|الهاه|22.77676|58.3176|
pickup_north_sharqiyah|Ibra|إبراء|Rau|رعو|22.75915|58.41059|
pickup_north_sharqiyah|Ibra|إبراء|Al Judhayiyah|الجذيعية|22.75931|58.47454|Al Jidhayiyyah
pickup_north_sharqiyah|Ibra|إبراء|Al Qufaysi|القفيصي|22.76626|58.45003|
pickup_north_sharqiyah|Ibra|إبراء|Khanadiq|خنادق|22.77254|58.45409|
pickup_north_sharqiyah|Ibra|إبراء|Al Marrani|المراني|22.79153|58.46836|
pickup_north_sharqiyah|Ibra|إبراء|Qurun al Fujjar|قرون الفجار|22.79021|58.44536|
pickup_north_sharqiyah|Ibra|إبراء|Al Habna|الحبناء|22.80058|58.47375|
pickup_north_sharqiyah|Ibra|إبراء|Banun|بنون|22.78694|58.41258|
pickup_north_sharqiyah|Ibra|إبراء|Khallat|خلات|22.81918|58.41468|
pickup_north_sharqiyah|Ibra|إبراء|Ar Ruwaykah|الرويكة|22.81606|58.46963|Ar Riwaykah
pickup_north_sharqiyah|Ibra|إبراء|Ar Rudaydat|الرديدات|22.85472|58.45043|
pickup_north_sharqiyah|Ibra|إبراء|Al Hayimah|الحايمة|22.83544|58.41722|
pickup_north_sharqiyah|Ibra|إبراء|Al Qa|القاع|22.84663|58.39491|
pickup_north_sharqiyah|Ibra|إبراء|Jafr Sawwad|جفر سواد|22.83826|58.38176|
pickup_north_sharqiyah|Ibra|إبراء|Al Khudad|الخدد|22.8676|58.43213|Al Khidad
pickup_north_sharqiyah|Ibra|إبراء|Al Maylah|الميلح|22.88286|58.3954|
pickup_north_sharqiyah|Ibra|إبراء|Al Habna|الحبناء|22.88416|58.45667|
pickup_north_sharqiyah|Ibra|إبراء|As Salamiyah|السلامية|22.89244|58.42749|
pickup_north_sharqiyah|Ibra|إبراء|Mika|مكاء|22.90684|58.42828|
pickup_north_sharqiyah|Ibra|إبراء|Sayh al Marwah|سيح المروح|22.95233|58.40033|
pickup_north_sharqiyah|Ibra|إبراء|Al Jarwalah|الجرولة|22.96205|58.38399|
pickup_north_sharqiyah|Ibra|إبراء|Sayh al Qaham|سيح القحم|22.60875|58.42811|
pickup_north_sharqiyah|Ibra|إبراء|Jafr Muhammadani|جفر محمداني|22.61115|58.44946|
pickup_north_sharqiyah|Ibra|إبراء|Al Ghadir|الغدير|22.61042|58.48145|Al Ghidayyir
pickup_north_sharqiyah|Ibra|إبراء|Al Muqaybarah|المقيبرة|22.62058|58.39208|Al Miqaybrah
pickup_north_sharqiyah|Ibra|إبراء|Jafr Subayh|جفر سبيح|22.64034|58.47033|
pickup_north_sharqiyah|Ibra|إبراء|Al Jubayyah|الجبية|22.66073|58.48316|
pickup_north_sharqiyah|Ibra|إبراء|Jafr Ghurab|جفر غراب|22.65803|58.39207|
pickup_north_sharqiyah|Ibra|إبراء|Ar Ruhaybah|الرحيبة|22.72186|58.47824|
pickup_north_sharqiyah|Ibra|إبراء|Wadi ar Raki|وادي الراكي|22.7211|58.42006|
pickup_north_sharqiyah|Ibra|إبراء|Ad Duaymah|الدعيمة|22.72293|58.40185|Ad Diaymah
pickup_north_sharqiyah|Ibra|إبراء|Sillan an Naqah|سلان الناقة|22.74851|58.45728|
pickup_north_sharqiyah|Ibra|إبراء|Shars|شرص|22.73399|58.38949|
pickup_north_sharqiyah|Ibra|إبراء|Jidya|جديا|22.85907|58.5239|
pickup_north_sharqiyah|Ibra|إبراء|An Namar|النمار|22.85728|58.56003|
pickup_north_sharqiyah|Ibra|إبراء|Sakk|صك|22.86385|58.60594|
pickup_north_sharqiyah|Ibra|إبراء|Al Farah|الفرعة|22.86259|58.61934|
pickup_north_sharqiyah|Ibra|إبراء|Al Khuzaynah|الخزينة|22.81509|58.54957|
pickup_north_sharqiyah|Ibra|إبراء|Al Kudayr|الكدير|22.80333|58.5166|
pickup_north_sharqiyah|Ibra|إبراء|Mughaydir|مغيدر|22.78583|58.53189|
pickup_north_sharqiyah|Ibra|إبراء|Mahin|ماحن|22.78609|58.51006|
pickup_north_sharqiyah|Ibra|إبراء|Makhal|مكحل|22.77527|58.50875|
pickup_north_sharqiyah|Ibra|إبراء|Hiyam|حيم|22.86449|58.64673|
pickup_north_sharqiyah|Ibra|إبراء|Al Qufaysi|القفيصي|22.68606|58.56457|
pickup_north_sharqiyah|Ibra|إبراء|Sayh ash Shubul|سيح الشبول|22.66889|58.50742|
pickup_north_sharqiyah|Ibra|إبراء|Al Fulayj al Jadidah|الفليج الجديدة|22.66317|58.591|
pickup_north_sharqiyah|Ibra|إبراء|An Nimmah|النمة|22.62414|58.59214|
pickup_north_sharqiyah|Ibra|إبراء|Sayh al Qata|سيح القطا|22.59002|58.55505|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Fulayj|الفليج|22.86196|58.05844|Falayj;Falaj;Al Filayj
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Akhdar|الأخضر|22.84136|58.17364|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ash Shariah|الشريعة|22.8333|58.16918|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Aynayn|العينين|22.58015|58.13179|Aynayn
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|At Tanijah|التانجة|22.8054|58.15246|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Qari|القري|22.8133|58.15636|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Hadithah|الحديثة|22.81233|58.15326|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Hillat al Khubayb|حلة الخبيب|22.81664|58.15524|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Harah al Gharbiyah|الحارة الغربية|22.56862|58.11076|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Harah ash Sharqiyah|الحارة الشرقية|22.57222|58.14095|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Khudar||22.82282|58.1591|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Ulya||22.88333|58.21667|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Aynayn||22.6696|58.03699|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Washal|الوشل|22.92953|58.07968|Al Wishal
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Washihi al Lithli|واشحي اللثلي|22.57323|58.19381|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Umm Idaylat|أم عديلات|21.69592|58.64161|Umm Adailan
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Likhaydir|اللخيضر|22.62635|58.00695|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ash Shariq|الشارق|22.52034|58.13064|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Samad ash Shan|سمد الشأن|22.8238|58.16262|As Samad;Samad Town
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ar Raddah|الردة|22.50437|58.11703|Roda;Ruddah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ar Rawdah|الروضة|22.87285|58.21871|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Qabil Al Bu Said|قابل آل بو سعيد|22.60344|58.18478|Quabil
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Mutayla|المطيلع|22.55334|58.00628|Mitali
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Mukhtara|المخترع|22.67119|57.98993|Mukhtari;Al Mukhtru
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Mazbar|مزبر|23.1408|58.41341|Mizbar
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Muyassar|الميسر|22.80136|58.12868|Maysar
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Majazah|المجازة|22.78447|58.0012|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Lizq|لزق|22.71557|58.17262|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Khadra Bani Daffa|خضراء بني دفاع|22.81125|57.99397|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Hubat|الحباط|22.91309|58.04855|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Ghubayrah|الغبيرة|22.80438|58.02797|Fulayj;Ghubayrah;Al Ghibayrah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Gharyayn|الغريين|22.88811|58.01477|Al Ghuryayn
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Fath|الفتح|22.61656|58.1403|Fatah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Az Zahib|الزاهب|22.54043|58.11807|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Bulaydah|البليدة|22.56551|58.19637|Bulaydah;Al Bilaydah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|As Sudayrah|السديرة|22.57867|58.01456|Sadairah;Sidaira;Sudayrah;As Sidayrah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Wafi|الوافي|22.61975|57.99839|Wafi
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Aflaj|الأفلاج|22.38548|58.21303|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ar Rubkhah|الربخة|23.01637|58.1476|Rubkah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Muqayhifah|مقيحفة|23.012|58.22616|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Sawadah|سوادة|23.04062|58.19846|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Muhtafyah|المحتفية|23.04407|58.31356|المختبية
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Alya|العلياء|22.92624|58.05504|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Mazari|المزارع|22.9161|58.07286|Al Mazra
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Jububiyat|الجبوبيات|22.90596|58.0785|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Sufalat al Musfah|سفالة المسفاة|22.96071|58.28801|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Wariyah|الوارية|22.98678|58.29274|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ilayat al Musfah|علاية المسفاة|22.97091|58.29487|Alayat Misfah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Muaydin|المعيدن|22.97783|58.25978|Al Miaydin
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Khashabah|الخشبة|22.6599|58.04429|Khashbah;Al Khashbah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Buwaytin|البويطن|22.61802|58.04056|Buwaytin
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Mallah|الملاح|22.62826|58.14824|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Mintarib|المنترب|22.56053|58.03775|Mintirib
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Az Zaydi|الزيدي|22.54753|58.17643|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|As Suhayli|السهيلي|22.52417|58.16096|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ash Shakalah|الشكلة|23.00655|58.13095|Ash Shikalah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Wadi al Husayn|وادي الحصين|23.01131|58.15216|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Muhaysin|محيصين|23.01547|58.21387|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Jarda|الجرداء|23.02051|58.21232|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Mundassah|المندسة|23.03073|58.19626|Al Mindassah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Murayghat|المريغات|23.02683|58.17823|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Khars|الخرص|23.03375|58.22989|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Wadi ar Rak|وادي الراك|23.0459|58.23667|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Qurayhah|القريحة|21.16399|58.64172|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Umaq|العماق|22.94511|58.00361|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Arsh|عرش|22.96659|58.10096|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ijalah|عجالة|22.99658|58.10141|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Hillat al Lafaywah|حلة اللفيوح|22.99742|58.0895|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ash Shuub|الشعوب|22.54383|57.99913|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Sayh al Budur|سيح البدور|22.9234|58.06103|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Manqal|المنقل|22.92859|58.07213|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Sayh as Sarah|سيح السراة|22.93382|58.06627|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Khabb al Haban|خب الحبن|22.8575|58.05478|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Mazra Sultan|مزرع سلطان|22.852|58.053|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ilayyah|علية|22.87111|58.11559|Al Iliyyah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Jaylah|الجيلة|22.82324|58.0447|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Khurays|الخريص|22.78035|58.00952|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Daadi|ضعاضع|22.80855|58.17044|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Mamurah|المعمورة|22.79638|58.15043|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ayn Wushaylah|عين وشيلة|22.83644|58.1324|Ayn Wishayah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Alu|العلو|22.90107|58.2259|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Zakt|زكت|22.92029|58.20078|Zikt
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Shiyah|شيه|22.94247|58.20193|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ar Ram|الرام|22.94233|58.22083|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Hawrah|الحورة|22.94756|58.24983|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Zakt|زكت|22.99518|58.15305|Zikt
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Wadi Suqm|وادي سقم|22.87008|58.18302|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ar Rif|الريف|22.95101|58.22135|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Wuqbah|الوقبة|22.93913|58.27697|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Uwaynat al Hamra|عوينة الحمراء|22.91344|58.27609|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Salil Ubayd|سليل عبيد|22.89544|58.2625|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ash Shuwayi|الشويعي|22.74267|58.03609|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Muqsha|مقشاع|22.71788|58.08425|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Batha|البطحاء|22.7271|58.12399|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ar Ruwaydah|الرويضة|22.63666|58.09484|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Qabrayn|القبرين|22.60133|58.09327|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Qari as Sudaydah|قري السديدة|22.59192|58.04944|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Maramihah|المرامحة|22.54437|58.04367|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|At Tulul al Janubiyah|التلول الجنوبية|22.50757|58.14844|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|At Tulul ash Shamaliyah|التلول الشمالية|22.53422|58.14188|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Umm Sidrah|أم سدرة|22.55086|58.14795|Um Sidrah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ar Rahbah|الرحبة|22.55292|58.20555|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Gharib|الغريب|22.58957|58.24563|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Mazra Wadi Mukhat|مزرع وادي مخاط|22.61151|58.20618|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Makinat Wadd as Salimi|ماكينة ود السالمي|22.61616|58.22288|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Jidar|الجدر|22.63013|58.2224|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ar Rakhi|الرخي|22.62242|58.20328|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Subaykah|سبيكة|22.65669|58.13862|Sibaykah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Kahlah|الكحلة|22.67347|58.22898|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Mukhtabiyah|المختبية|22.71038|58.24764|Al Mukhtibyah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Bu Mazar|بو مزار|22.7213|58.24528|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Wadi Daqiq|وادي دقيق|22.71542|58.21451|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|As Salil|السليل|22.72454|58.19683|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Muayqil|المعيقل|22.74884|58.23486|Al Miayqil
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Farash|الفرش|22.74487|58.16447|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Ghubayrah|الغبيرة|22.70767|58.32034|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|As Sidriyah|السدرية|22.68222|58.27959|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Hulu|الحلو|22.51603|58.28087|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Qunayb al Ud|قنيب العود|22.49927|58.24005|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Ghumaysah|الغميصة|22.44972|58.09893|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Kubarah|كبارة|22.28327|58.24229|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Jafr Aydun|جفر عيدون|22.29761|58.21517|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Khuwayr|الخوير|22.30645|58.22456|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Muwaythil|المويثيل|22.33918|58.24428|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ar Rumayliyah|الرميلية|22.3424|58.2333|Ar Ramayliyyah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Khurah|الخورة|22.34301|58.22161|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Az Zahra|الزهراء|22.34488|58.18115|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Uqdah|العقدة|22.36847|58.24963|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ar Ruways|الرويس|22.39986|58.20064|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Jafr Humud|جفر حمود|22.40495|58.21941|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ar Rafqah|الرفقة|22.44314|58.20753|Ar Rufqah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Jafr Aishah|جفر عائشة|22.46678|58.20802|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|An Nuhaydah|النهيدة|22.49612|58.18633|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Atbiyah|العتبية|22.48641|58.13211|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Harr|الحار|22.34717|58.24936|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Wadi Miyah|وادي مياه|22.47893|58.2777|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Musawraj|المصورج|22.46284|58.25721|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Hammah|الحمة|22.44038|58.37105|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Mutarid|المعترض|22.40977|58.3038|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Jafr Rashid|جفر راشد|22.40017|58.28638|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Haylah|الهيلة|22.30624|58.37688|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Abu Sulb|أبو صلب|22.29985|58.39938|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Bard|برض|22.27156|58.38713|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|As Salilah|السليلة|22.24943|58.33299|As Sulaylah
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Jafr al Harithi|جفر الحارثي|22.15821|58.27979|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Sabsub|صبصوب|22.09457|58.2909|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Sumrat as Sud|سمرات السود|22.07186|58.26579|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|At Tuwayyah|الطوية|22.01321|58.26612|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Hayl|الهيل|22.13688|58.24838|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Hayyalah|الهيالة|22.18827|58.22393|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Az Zahirah|الزاهرة|22.12965|58.29406|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Murayr|مرير|21.45519|58.67077|Mirayr
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Khuwasiyat|الخواسيات|21.8724|58.47894|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Bud|بعد|23.09115|58.34619|Bad
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Sayh al Akshah|سيح الأكشة|23.05749|58.30337|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Qayrun Khudayr|قيرون خضير|23.06919|58.32315|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Ayn|العين|23.02349|58.24736|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Zibarah||21.41432|58.39763|Zabara
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Saydah||22.5147|58.1557|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Said Bin Sahran||22.8|58|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Majrirah||22.89922|58.02319|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Al Khaysah||21.58333|58.61667|Al Khaisa
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Sabkhat||23.02555|58.21425|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Ayn||23.0329|58.27944|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Suwiqah||22.94305|58.02869|
pickup_north_sharqiyah|Al Mudhaibi|المضيبي|Mazraat Shuwayi||22.77494|58.01972|
pickup_north_sharqiyah|Bidiyah|بدية|Shahik|شاحك|22.43089|58.77181|
pickup_north_sharqiyah|Bidiyah|بدية|Ar Rakah|الراكة|22.41575|58.78401|
pickup_north_sharqiyah|Bidiyah|بدية|Al Jahis|الجاحس|22.45233|58.79511|
pickup_north_sharqiyah|Bidiyah|بدية|Al Hawiyah|الحوية|22.38971|58.8529|Hawiya
pickup_north_sharqiyah|Bidiyah|بدية|Hatuh|هاتوة|22.45847|58.78628|
pickup_north_sharqiyah|Bidiyah|بدية|Dubayk|دبيك|22.61177|58.80247|Daybik;Dibayk
pickup_north_sharqiyah|Bidiyah|بدية|Az Zahir|الظاهر|22.60226|58.82519|
pickup_north_sharqiyah|Bidiyah|بدية|Al Wasil|الواصل|22.50083|58.74287|
pickup_north_sharqiyah|Bidiyah|بدية|Al Mintarib|المنترب|22.4301|58.80591|Mintirib;Al Muntarib;Muntarib;Al Mintirib
pickup_north_sharqiyah|Bidiyah|بدية|Al Ghabbi|الغبي|22.43725|58.81298|
pickup_north_sharqiyah|Bidiyah|بدية|Al Aswad|الأسود|22.52152|58.74445|
pickup_north_sharqiyah|Bidiyah|بدية|Tawi Hilal|طوي هلال|22.64021|58.80053|
pickup_north_sharqiyah|Bidiyah|بدية|Al Uqd|العقد|22.63179|58.81705|
pickup_north_sharqiyah|Bidiyah|بدية|Al Hayli|الحيلي|22.62497|58.81919|
pickup_north_sharqiyah|Bidiyah|بدية|Jurayh|جريح|22.60751|58.81119|
pickup_north_sharqiyah|Bidiyah|بدية|Al Wulay|الولاي|22.61427|58.82083|
pickup_north_sharqiyah|Bidiyah|بدية|Az Zafrah|الظفرة|22.59961|58.84042|
pickup_north_sharqiyah|Bidiyah|بدية|Tawi Anji|طوي أنجي|22.59037|58.8578|
pickup_north_sharqiyah|Bidiyah|بدية|As Salil|السليل|22.56206|58.805|
pickup_north_sharqiyah|Bidiyah|بدية|Al Lasak|اللسك|22.53598|58.84213|
pickup_north_sharqiyah|Bidiyah|بدية|Shawf al Ayn|شوف العين|22.44492|58.82637|
pickup_north_sharqiyah|Bidiyah|بدية|Tawi Rashid|طوي راشد|22.4813|58.78905|
pickup_north_sharqiyah|Bidiyah|بدية|Tawi Hamad|طوي حمد|22.48291|58.84943|
pickup_north_sharqiyah|Bidiyah|بدية|Al Wayriyah|الويرية|22.4703|58.88441|
pickup_north_sharqiyah|Bidiyah|بدية|Tawi Nasir Muhammad|طوي ناصر محمد|22.45982|58.87607|
pickup_north_sharqiyah|Bidiyah|بدية|Ruq Amur Bin Ali al Hajari|رق عامر بن علي الحجري|22.44498|58.85501|
pickup_north_sharqiyah|Bidiyah|بدية|Jirayh|جريح|22.43255|58.8712|
pickup_north_sharqiyah|Bidiyah|بدية|Ar Ribath|الربث|22.41491|58.83567|
pickup_north_sharqiyah|Bidiyah|بدية|Az Zafrah|الظفرة|22.46886|58.926|Adh Dhafrah
pickup_north_sharqiyah|Bidiyah|بدية|Ad Duwayqah|الضويقة|22.39899|58.83186|
pickup_north_sharqiyah|Bidiyah|بدية|Umm Halq|ام حلق|22.40294|58.82145|
pickup_north_sharqiyah|Bidiyah|بدية|Iraysh|عريش|22.39757|58.84211|
pickup_north_sharqiyah|Bidiyah|بدية|Shijjat Shawjab|شجة شوجب|22.39112|58.86489|
pickup_north_sharqiyah|Bidiyah|بدية|Al Jarisah|الجريسة|22.39675|58.81004|
pickup_north_sharqiyah|Bidiyah|بدية|Ath Tharmidiyah|الثرمدية|22.2357|58.73523|Ath Tharmdiyyah
pickup_north_sharqiyah|Bidiyah|بدية|Shijjat ar Rakah|شجة الراكة|22.37883|58.77931|
pickup_north_sharqiyah|Bidiyah|بدية|Shaghi Umm Yimum|شاغي أم يموم|22.38254|58.88777|
pickup_north_sharqiyah|Bidiyah|بدية|Umm Sarhah|أم سرحة|22.38475|58.87798|
pickup_north_sharqiyah|Bidiyah|بدية|Umm Yimum|أم يموم|22.36977|58.90245|
pickup_north_sharqiyah|Bidiyah|بدية|Shijjat as Sayh|شجة السيح|22.36729|58.91871|
pickup_north_sharqiyah|Bidiyah|بدية|Shaghi al Madahish|شاغي المداهيش|22.36231|58.93776|
pickup_north_sharqiyah|Bidiyah|بدية|Daghir al Hawiyah|داغر الحوية|22.28836|58.86777|
pickup_north_sharqiyah|Bidiyah|بدية|Umm al Yidar|أم اليدر|22.30563|58.96964|Um al Yidar
pickup_north_sharqiyah|Bidiyah|بدية|Ad Duwayjah|الضويجة|22.31272|58.983|
pickup_north_sharqiyah|Bidiyah|بدية|Shibak|شباك|22.46781|58.7099|
pickup_north_sharqiyah|Bidiyah|بدية|Umm Khirays|أم خريس|22.35725|58.69195|Um Khirays
pickup_north_sharqiyah|Bidiyah|بدية|Muzlimah|مظلمة|22.4382|58.74571|Mudhlmah
pickup_north_sharqiyah|Bidiyah|بدية|Liayma|لعيما|22.48554|58.72967|
pickup_north_sharqiyah|Bidiyah|بدية|Safah|صفاة|22.4595|58.73614|
pickup_north_sharqiyah|Bidiyah|بدية|Al Ghubrah|الغبرة|22.49001|58.75444|
pickup_north_sharqiyah|Bidiyah|بدية|Shibak Buwazim|شباك بوازم|22.32829|58.65871|
pickup_north_sharqiyah|Bidiyah|بدية|Rahyah|راهية|22.07168|58.6333|
pickup_north_sharqiyah|Bidiyah|بدية|Ghubrat Ghilayfayt|غبرة غليفيط|22.17251|58.70852|
pickup_north_sharqiyah|Bidiyah|بدية|Ar Rimaylat|الرميلات|21.87655|58.71079|
pickup_north_sharqiyah|Bidiyah|بدية|Rakbat Atiq|ركبة عتيق|21.90196|58.68672|
pickup_north_sharqiyah|Al Qabil|القابل|Al Qabil|القابل|22.571|58.69472|Gabil;Qabil
pickup_north_sharqiyah|Al Qabil|القابل|Harat ash Shawar|حارة الشوار|22.60637|58.68223|
pickup_north_sharqiyah|Al Qabil|القابل|Al Munjarid|المنجرد|22.7431|58.65096|Munjarid;Al Minjrid
pickup_north_sharqiyah|Al Qabil|القابل|Al Ghallaji|الغلاجي|22.64278|58.66144|
pickup_north_sharqiyah|Al Qabil|القابل|Battin|بطين|22.78035|58.6816|
pickup_north_sharqiyah|Al Qabil|القابل|As Sarm|الصرم|22.75578|58.65534|
pickup_north_sharqiyah|Al Qabil|القابل|An Naba|النبأ|22.73413|58.69162|
pickup_north_sharqiyah|Al Qabil|القابل|Al Mudayrib|المضيرب|22.61345|58.66766|Mudhayrib;Mudhairib
pickup_north_sharqiyah|Al Qabil|القابل|Izz|عز|22.55116|58.68637|Al Izz
pickup_north_sharqiyah|Al Qabil|القابل|Ad Dariz|الدريز|22.584|58.68375|
pickup_north_sharqiyah|Al Qabil|القابل|Al Haju|الحجو|22.76263|58.65281|
pickup_north_sharqiyah|Al Qabil|القابل|Al Qufaysi|القفيصي|22.87944|58.77516|
pickup_north_sharqiyah|Al Qabil|القابل|Al Mutarid|المعترض|22.72462|58.65201|
pickup_north_sharqiyah|Al Qabil|القابل|Sayh al Ghubar|سيح الغبار|22.55094|58.45804|
pickup_north_sharqiyah|Al Qabil|القابل|Al Jubayyat|الجبيات|22.48574|58.4885|
pickup_north_sharqiyah|Al Qabil|القابل|Ash Shaghi|الشغي|22.76124|58.63765|
pickup_north_sharqiyah|Al Qabil|القابل|Ghudayr|غدير|22.75316|58.70981|Ghidayr
pickup_north_sharqiyah|Al Qabil|القابل|Al Masraj|المصرج|22.79382|58.69008|
pickup_north_sharqiyah|Al Qabil|القابل|Al Hidmah|الهدمة|22.81134|58.64302|
pickup_north_sharqiyah|Al Qabil|القابل|Al Madiq|المضيق|22.798|58.72176|
pickup_north_sharqiyah|Al Qabil|القابل|Al Uqaydah|العقيدة|22.81526|58.63688|Al Iqaydah
pickup_north_sharqiyah|Al Qabil|القابل|Ar Rissah|الرسة|22.85267|58.71716|
pickup_north_sharqiyah|Al Qabil|القابل|Al Qattarah|القطارة|22.88699|58.7585|
pickup_north_sharqiyah|Al Qabil|القابل|Shanah|شنة|22.88608|58.75285|
pickup_north_sharqiyah|Al Qabil|القابل|As Saqah|الساقة|22.85468|58.76248|
pickup_north_sharqiyah|Al Qabil|القابل|An Najd|النجد|22.82728|58.85975|
pickup_north_sharqiyah|Al Qabil|القابل|Dabahah|ضباحة|22.78141|58.84098|
pickup_north_sharqiyah|Al Qabil|القابل|Falaj Masud|فلج مسعود|22.58338|58.62481|
pickup_north_sharqiyah|Al Qabil|القابل|Salil|سليل|22.52678|58.50592|Silayyil
pickup_north_sharqiyah|Al Qabil|القابل|Anbar|عنبر|22.53853|58.5334|
pickup_north_sharqiyah|Al Qabil|القابل|Al Labkah|اللبكة|22.53399|58.56393|
pickup_north_sharqiyah|Al Qabil|القابل|As Subayti|السبيطي|22.52942|58.57964|
pickup_north_sharqiyah|Al Qabil|القابل|An Nibagh|النباغ|22.53103|58.61597|
pickup_north_sharqiyah|Al Qabil|القابل|Maghsar|مغسر|22.52044|58.63188|
pickup_north_sharqiyah|Al Qabil|القابل|Fulayj ar Rashashidah|فليج الرشاشدة|22.53816|58.67375|
pickup_north_sharqiyah|Al Qabil|القابل|Al Khurays|الخريص|22.51621|58.65702|
pickup_north_sharqiyah|Al Qabil|القابل|Az Zafrah al Janubiyah|الظفرة الجنوبية|22.57082|58.72434|
pickup_north_sharqiyah|Al Qabil|القابل|Tawi Adi|طوي عدي|22.60688|58.63452|
pickup_north_sharqiyah|Al Qabil|القابل|Az Zafrah ash Shamaliyah|الظفرة الشمالية|22.60706|58.70768|
pickup_north_sharqiyah|Al Qabil|القابل|Ad Dammah|الدمة|22.69593|58.68202|
pickup_north_sharqiyah|Al Qabil|القابل|Qurayhat|قريحات|22.71003|58.6482|
pickup_north_sharqiyah|Al Qabil|القابل|Ar Ruhaybat ash Sharqiyah|الرحيبات الشرقية|22.7184|58.74615|
pickup_north_sharqiyah|Al Qabil|القابل|Ar Ruhaybat al Gharbiyah|الرحيبات الغربية|22.72717|58.72524|
pickup_north_sharqiyah|Al Qabil|القابل|Al Ghubrah|الغبرة|22.74168|58.69408|
pickup_north_sharqiyah|Al Qabil|القابل|Al Waliyah|الولية|22.72517|58.69|Al Walyah
pickup_north_sharqiyah|Al Qabil|القابل|Umm Qarn|أم قرن|22.72702|58.63654|Um Qarn
pickup_north_sharqiyah|Al Qabil|القابل|Qari|قري|22.55874|58.64435|
pickup_north_sharqiyah|Al Qabil|القابل|Qarnah|قرنة|22.69536|58.66134|
pickup_north_sharqiyah|Al Qabil|القابل|Khabb al Marakh|خب المرخ|22.70124|58.77019|Khab al Marakh
pickup_north_sharqiyah|Al Qabil|القابل|Dada|ضعضع|22.71312|58.92304|
pickup_north_sharqiyah|Al Qabil|القابل|Haqla|حقلا|22.47044|58.51186|
pickup_north_sharqiyah|Al Qabil|القابل|Al Jawfa|الجوفاء|22.48403|58.67815|
pickup_north_sharqiyah|Al Qabil|القابل|As Sarhat|السرحات|22.42872|58.60918|
pickup_north_sharqiyah|Al Qabil|القابل|Az Zahayr|الظهير|22.42113|58.58333|Adh Dhahayr
pickup_north_sharqiyah|Al Qabil|القابل|Shibat as Sulayman|شعبة السليمان|22.41247|58.54196|
pickup_north_sharqiyah|Al Qabil|القابل|Haylat Rai Shajarah|هيلة راعي شجرة|22.4268|58.55496|
pickup_north_sharqiyah|Al Qabil|القابل|Al Jadidah|الجديدة|22.32832|58.53502|
pickup_north_sharqiyah|Al Qabil|القابل|Jurayn|جرين|22.35188|58.58515|Jarayn
pickup_north_sharqiyah|Al Qabil|القابل|Tawi Sulaym||22.55226|58.67478|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Uwaynah|العوينة|22.59144|59.08953|Zilaft
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Qaryah|القرية|22.60402|59.08059|Dawwah
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Adfayn|العدفين|22.56821|59.11231|Al Adhfayn
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Amaq|عمق|22.60543|59.08523|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Jahlah|الجحلة|22.60133|59.08047|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Aqr|العقر|22.60232|59.08508|Al Aqur
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Hijrah|الحجرة|22.59724|59.08586|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Sayh al Hayl|سيح الحيل|22.58782|59.08467|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Sayh ar Rafi|سيح الرفيع|22.58356|59.08458|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Khatah|الخطاة|22.5901|59.10066|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Jil Hayyah|جيل حية|22.57857|59.10056|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Shiraj Jadal|شراج جدل|22.57127|59.10901|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Muzayra|مزيرع|22.57508|59.09672|Mizayra
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Muqal|مقل|22.6143|59.09194|Miqil
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Halfa|حلفاء|22.56129|59.10782|Al Qahlah
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Badah|بضعة|22.54957|59.12071|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Ar Raki|الراكي|22.77693|58.9529|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Umm al Hadib|أم الحضيب|22.65671|58.84909|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Hiyal|هيال|22.65133|58.86242|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Ar Rumayl|الرميل|22.5016|58.93615|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Tawi Masad|طوي مسعد|22.53055|58.92708|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Mukhsayr Malik|مخصير مالك|22.54095|58.91583|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Budayah|بديعة|22.54264|58.93662|Bidayah
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Tawi Salim|طوي سليم|22.54913|58.95648|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Wishah|الوشاح|22.54637|58.99686|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Makhabi|مخابي|22.56913|58.98415|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Waljah|الولجة|22.57006|58.96809|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Abiyah|العابية|22.57884|58.97185|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Qusayrah|قصيرة|22.59655|58.90697|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|At Tamr|التمر|22.62078|58.87889|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Qurayshiah|قريشعة|22.68231|58.96977|Qurayshah
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Wadi al Milh|وادي الملح|22.68271|58.94045|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Masayib|مسايب|22.69011|58.97266|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Wadi Usayq|وادي عسيق|22.70088|58.95827|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Habsayn|الحبسين|22.70245|58.89706|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Wadi al Umayqin|وادي العميقين|22.71734|58.94754|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Muraybat|المريبات|22.76601|59.03025|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Shabkut|شبكوت|22.65529|59.07994|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Rahbat|رحبات|22.6366|59.08787|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Wadi Absan|وادي عبسن|22.61988|59.09819|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Hayl as Sidafi|حيل السيدافي|22.5663|59.08058|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Al Qaham|القحم|22.57323|59.0315|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Siyaq|سياق|22.50382|59.17379|
pickup_north_sharqiyah|Wadi Bani Khalid|وادي بني خالد|Ayn ash Shadniyah||22.5454|59.12946|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Waljah|الولجة|22.98956|58.78974|Waljah
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Ilya|العلياء|23.10304|58.56736|Ulyah
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Tawl|تول|23.02406|58.74327|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|As Siwayqami|السويقمي|23.04384|58.65406|Suwaykimi
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Sumut|سموط|22.97241|58.56298|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ismaiyah|إسماعية|22.90927|58.88326|Sumaiya;Sumayyah
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Shat|شات|23.11304|58.51645|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Sawt|سوط|23.04752|58.68834|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Sawmahan|صومحان|22.98377|58.58849|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ar Rihani|الريحاني|23.10049|58.45528|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Mudayrah|المديرة|23.1174|58.47774|Mudayrah
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Miss|مس|23.13308|58.38388|Mis
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Misfah|المسفاة|23.04808|58.51282|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Mahafiz|محافز|23.0761|58.57173|Mazra
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Mihlah|محلاح|23.04298|58.60227|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Khabbah|خبة|22.94768|58.82866|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Hayl|الحيل|22.97863|58.55462|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Murtafaat Harah|مرتفعات حارة|22.96819|58.55716|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Hammam|الحمام|23.11938|58.54259|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Hajir||22.96461|58.80553|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Hajir|الحاجر|22.99198|58.47387|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ghubrat at Tam|غبرة الطام|23.01824|58.74048|Tam
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Ghubayrah|الغبيرة|23.02886|58.58252|Ghubayrah
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ghiyadah|غياضة|23.12386|58.46319|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Ghayyan|الغيان|23.05241|58.6132|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Ghamsah|الغمصة|22.97925|58.52366|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Awf|عوف|22.99226|58.4943|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Qaryah|القرية|22.98175|58.53647|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Hisn|الحصن|22.98265|58.54808|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Bidayat al Jawabir|بديعة الجوابر|23.11784|58.50694|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|As Sibal|السبل|23.11981|58.52832|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Qarr|قر|23.10691|58.55972|Qar
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ihda|إحدى|23.0989|58.57278|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Mudabghah|المدبغة|23.10419|58.58091|Mudbugha
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Aqda|عقداء|23.08384|58.56776|Uqdah
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ajma|عجماء|23.06939|58.61405|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Hayl al Kabir|حيل الكبير|23.07964|58.7324|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ar Rakakiyah|الركاكية|23.04953|58.64474|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|As Sidafi|السيدافي|23.0479|58.62242|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Biyud|البيض|23.04693|58.66277|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Ashkhar|الأشخر|23.03983|58.69775|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ash Sharjatayn|الشرجتين|23.04215|58.54423|Sharyatayn
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Maqta|مقطع|22.82959|58.99118|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Qulayt|القليت|22.98239|58.39897|Al Qilayt
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|As Salmah|الصلمة|22.97575|58.44877|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Kufufiyah|كفوفية|22.97902|58.45049|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Khatm|الخطم|22.98693|58.47477|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Qutayfi|القطيفي|22.98581|58.51214|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Dima|دماء|22.98056|58.51505|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Madrah|مدرة|22.98139|58.52874|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Janah|الجناة|22.98328|58.54138|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Az Zahir|الظاهر|22.97981|58.54816|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Qafsah|القفصة|22.97192|58.55417|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Harah|الحارة|22.97487|58.55587|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ad Dirah|الديرة|22.97195|58.57109|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Sidab|سداب|22.99845|58.76582|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Arjali|العرجلي|22.98718|58.78028|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Qabil|القابل|22.98807|58.78648|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Markhiyah|المرخية|22.98551|58.78941|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Qafsiyah|القفصية|22.97928|58.79369|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Maawziyah|المعوزية|22.97706|58.79619|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Latba|اللطباء|22.97537|58.79802|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ghaf al Ghubayr|غاف الغبير|22.92025|58.86296|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|An Naqib|النقيب|22.93221|58.85648|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ash Shariq|الشارق|22.89953|58.87642|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Hubaynah|الحبينة|22.84173|58.98879|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Hays|الحيس|22.83241|58.96977|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Bu Qutayfah|بو قطيفة|22.85156|58.94067|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Haylah|الحيلة|22.88895|58.95444|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Imbaq|إمباق|22.90008|58.96352|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ar Ramthah|الرمثة|22.89516|58.91862|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Sayh ar Rak|سيح الراك|22.88917|58.89717|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Hajar al Maflaqah|حجر المفلقة|22.91424|58.9695|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Haluf|حلوف|22.90714|58.91912|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Kufuf|الكفوف|22.99638|58.88169|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ar Risayli|الرسيلي|23.13035|58.53707|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Ijf|العجف|23.10155|58.57747|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Murrah|المرة|23.03464|58.70104|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Bidayat ar Rahbiyin|بديعة الرحبيين|23.14157|58.42294|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Timah|تماه|23.17757|58.54353|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Hillat ash Shuqur|حلة الشقور|23.14753|58.39252|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Rikayb|ركيب|23.15236|58.44517|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Sayh Abu Sabakh|سيح أبو صبخ|23.0285|58.72131|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Alka|علكا|23.15236|58.40351|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Imayqah|عميقة|23.15617|58.48319|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Ghuwayf as Silb|غويف الصلب|23.02151|58.74655|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|As Saws|السوس|23.15243|58.4261|مزرع السوس;Mazra as Saws
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|As Sufayyat|الصفيات|23.13273|58.65729|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Malkanah|ملكانة|23.13003|58.64127|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Maas|معس|23.13189|58.62543|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Shiyah|شيه|23.13096|58.61282|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Majzal|مجزل|23.11276|58.64808|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|As Suwayh|السويح|23.00797|58.76709|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Hayl al Harim|حيل الحريم|23.0379|58.81545|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Qarqar|قرقر|23.06759|58.60129|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Salifah||23.21667|58.56667|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Hadi Thabil||22.96158|58.81032|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Bir Ajman||23.06667|58.61667|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Warr||22.95606|58.813|Alwar
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Al Budaah||23.13457|58.3987|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Mazra Zarka||23.06728|58.60179|
pickup_north_sharqiyah|Dima Wa Al Taiyin|دماء والطائيين|Wasi||22.90475|58.88247|
pickup_north_sharqiyah|Sinaw|سناو|Sinaw|سناو|22.50114|58.0301|Sanaw;Sanau
pickup_north_sharqiyah|Sinaw|سناو|Al Maghdar|المغدر|22.5024|58.01605|Maghadar;Maghdar
pickup_north_sharqiyah|Sinaw|سناو|Dastar|دستر|22.4842|58.02957|Distah
pickup_north_sharqiyah|Sinaw|سناو|Al Ghashbah|الغشبة|22.49825|58.01715|
pickup_north_sharqiyah|Sinaw|سناو|Al Arqub|العرقوب|22.49458|58.01623|
pickup_north_sharqiyah|Sinaw|سناو|Al Hanzali|الحنظلي|22.48825|58.02295|
pickup_north_sharqiyah|Sinaw|سناو|Al Wasit|الواسط|22.4493|58.02088|
pickup_north_sharqiyah|Sinaw|سناو|Al Uyun|العيون|22.37093|58.06354|
pickup_north_sharqiyah|Sinaw|سناو|Al Musalla|المصلى|22.41221|58.0297|
pickup_north_sharqiyah|Sinaw|سناو|Abu Id|أبو عيد|22.37199|58.01423|Bu Aid;Buayd
pickup_north_sharqiyah|Sinaw|سناو|Barzaman|برزمان|22.30201|58.07182|
pickup_north_sharqiyah|Sinaw|سناو|Al Yahmadi|اليحمدي|22.43095|58.02004|
pickup_north_sharqiyah|Sinaw|سناو|Ash Shuraykhah|الشريخة|21.45575|58.24352|Ash Shiraykhah
pickup_north_sharqiyah|Sinaw|سناو|Al Khabij|الخابج|21.4782|58.22342|
pickup_north_sharqiyah|Sinaw|سناو|Butayrah|بتيرة|22.50107|57.98061|Bitayrah
pickup_north_sharqiyah|Sinaw|سناو|Shaghi as Salam|شاغي السلم|22.50411|57.98146|
pickup_north_sharqiyah|Sinaw|سناو|Sulaysil|سليسل|22.52233|57.99272|Silaysil
pickup_north_sharqiyah|Sinaw|سناو|Ad Dawh|الدوح|22.54932|57.92564|
pickup_north_sharqiyah|Sinaw|سناو|Jafr Ali|جفر علي|22.28923|57.93781|
pickup_north_sharqiyah|Sinaw|سناو|Fuli|فولي|22.35858|57.90041|
pickup_north_sharqiyah|Sinaw|سناو|Salil ash Shikal|سليل الشكل|22.34786|57.98281|
pickup_north_sharqiyah|Sinaw|سناو|Al Haqbah|الحقبة|22.39646|57.98934|
pickup_north_sharqiyah|Sinaw|سناو|Al Bayda|البيضاء|22.44401|57.92524|
pickup_north_sharqiyah|Sinaw|سناو|Shubat Farah|شعبة فرح|22.46421|57.95778|
pickup_north_sharqiyah|Sinaw|سناو|Hajir Awlad Hammad|حاجر أولاد حماد|22.47158|57.97644|
pickup_north_sharqiyah|Sinaw|سناو|Hajir Indam|حاجر عندام|22.48302|57.98644|
pickup_north_sharqiyah|Sinaw|سناو|Al Faydah|الفيضة|22.02846|57.99005|
pickup_north_sharqiyah|Sinaw|سناو|Qurhat Badran|قرحة بدران|22.03208|57.98427|
pickup_north_sharqiyah|Sinaw|سناو|Al Quwayah|القويعة|22.24242|58.05116|
pickup_north_sharqiyah|Sinaw|سناو|Salil al Huraybah|سليل الحريبة|22.23032|58.07998|
pickup_north_sharqiyah|Sinaw|سناو|Ar Ruqaybah|الرقيبة|22.22822|58.09312|
pickup_north_sharqiyah|Sinaw|سناو|Shubat al Mithmar|شعبة المثمار|22.21336|58.07354|
pickup_north_sharqiyah|Sinaw|سناو|Qurun al Manqa|قرون المنقع|22.20461|58.08948|
pickup_north_sharqiyah|Sinaw|سناو|Al Madfa|المدفأ|22.18585|58.12953|
pickup_north_sharqiyah|Sinaw|سناو|As Sayh an Nafis|السيح النفيس|22.17384|58.03968|
pickup_north_sharqiyah|Sinaw|سناو|Al Qurayhah|القريحة|22.15251|58.01535|
pickup_north_sharqiyah|Sinaw|سناو|Mayqaah|ميقعة|22.12935|58.01354|
pickup_north_sharqiyah|Sinaw|سناو|Abu Mudayk|أبو مديك|22.10656|58.00864|
pickup_north_sharqiyah|Sinaw|سناو|Jafr Muhammad Bin Salim|جفر محمد بن سليم|22.08237|58.21737|
pickup_north_sharqiyah|Sinaw|سناو|Al Kumaymah|الكميمة|22.07968|58.19895|
pickup_north_sharqiyah|Sinaw|سناو|Jafr Wadd Muhammad Bin Salim|جفر ود محمد بن سليم|22.11129|58.17578|
pickup_north_sharqiyah|Sinaw|سناو|As Sulaylat|السليلات|22.49325|58.00378|
pickup_north_sharqiyah|Sinaw|سناو|Jafr Qutbah|جفر قطبة|22.45894|58.03771|
pickup_north_sharqiyah|Sinaw|سناو|Al Huwayd|الحويض|22.39967|58.02942|
pickup_north_sharqiyah|Sinaw|سناو|Al Athath|العثعاث|22.34908|58.01733|
pickup_north_sharqiyah|Sinaw|سناو|Salil al Uquq|سليل العقوق|22.31234|58.03221|
pickup_north_sharqiyah|Sinaw|سناو|An Nakdat|النكدات|22.33862|58.07859|
pickup_north_sharqiyah|Sinaw|سناو|Tawi Ghasi|طوي غاسي|22.30159|58.08532|
pickup_north_sharqiyah|Sinaw|سناو|Al Khurayshifah|الخريشيفة|22.28097|58.04258|
pickup_north_sharqiyah|Sinaw|سناو|Al Jufayr|الجفير|22.27448|58.04035|
pickup_north_sharqiyah|Sinaw|سناو|Ath Thawiyah|الثاوية|22.25784|58.04761|
pickup_north_sharqiyah|Sinaw|سناو|Al Masilah|المسيلة|22.29837|58.14512|
pickup_north_sharqiyah|Sinaw|سناو|Shubat al Ud Bu Musaykah|شعبة العود بو مسيكة|22.11608|58.19748|
pickup_north_sharqiyah|Sinaw|سناو|Al Jammazah|الجمازة|21.68211|58.32158|
pickup_north_sharqiyah|Sinaw|سناو|Az Zafrat|الظفرات|21.5307|58.18441|
pickup_north_sharqiyah|Sinaw|سناو|At Tuwayyat|الطويات|21.56243|58.15457|
pickup_north_sharqiyah|Sinaw|سناو|Al Jadidah|الجديدة|21.88477|58.25638|
pickup_north_sharqiyah|Sinaw|سناو|Al Jizi|الجزع|21.9542|57.96591|
pickup_north_sharqiyah|Sinaw|سناو|Abu Sulayb|أبو صليب|21.74069|58.03006|
pickup_north_sharqiyah|Sinaw|سناو|Ash Sharkhah|الشرخة|21.7587|57.97511|
pickup_north_sharqiyah|Sinaw|سناو|Al Mirayrat|المريرات|21.78836|57.99765|
pickup_north_sharqiyah|Sinaw|سناو|Bu Zammayn|بو زمين|21.82503|57.97672|
pickup_north_sharqiyah|Sinaw|سناو|Al Hashi|الحشي|21.97741|57.97969|
pickup_north_sharqiyah|Sinaw|سناو|Hajir al Buyut|حاجر البيوت|21.91679|57.96364|
pickup_north_sharqiyah|Sinaw|سناو|Al Hafafah|الهفافة|21.88942|57.9703|
pickup_north_sharqiyah|Sinaw|سناو|Makhta|مخطا|21.74904|58.01817|
pickup_north_sharqiyah|Sinaw|سناو|Minayzlah|منيزلة|21.72167|58.02667|
pickup_north_sharqiyah|Sinaw|سناو|Al Uqayr|العقير|21.73298|58.04204|
pickup_north_sharqiyah|Sinaw|سناو|Ash Shurum|الشروم|21.70592|58.03543|
pickup_north_sharqiyah|Sinaw|سناو|Wadi Indam||22.47905|57.98017|
pickup_north_sharqiyah|Sinaw|سناو|Qurayyih al Qata||21.282|58.23076|
pickup_north_sharqiyah|Sinaw|سناو|Multaqa Sharak||22.15422|58.04813|
pickup_dhahirah|Ibri|عبري|Al Mazim|المازم|23.40194|56.28306|Mazam;Al Mazam;Mazum
pickup_dhahirah|Ibri|عبري|Uyun||23.5134|56.92284|Aiyuun
pickup_dhahirah|Ibri|عبري|Tanam|تنعم|23.14501|56.47162|Tanaam
pickup_dhahirah|Ibri|عبري|Shumayt|شميت|23.40044|56.86145|Shimayt
pickup_dhahirah|Ibri|عبري|Shinaytah|شنيتة|23.34486|57.02803|
pickup_dhahirah|Ibri|عبري|Rimi|ريمي|23.37963|56.95973|
pickup_dhahirah|Ibri|عبري|Sadadib|سدادب|23.40571|56.88894|
pickup_dhahirah|Ibri|عبري|Ar Rumaylah|الرميلة|23.38347|57.01224|Rumaylah;Ar Rimaylah
pickup_dhahirah|Ibri|عبري|Ar Rissah|الرسة|23.42656|56.82769|Rissah;Ar Rassah
pickup_dhahirah|Ibri|عبري|Ar Rakzah|الركزة|23.23407|57.04022|Rakzah;Ar Rikzah
pickup_dhahirah|Ibri|عبري|Hayl an Najd|حيل النجد|23.38548|57.02339|Najd
pickup_dhahirah|Ibri|عبري|Al Muqaydih|المقيدح|23.30023|56.65546|Muqaydan
pickup_dhahirah|Ibri|عبري|Mawal|معول|23.11479|56.92585|Miwal
pickup_dhahirah|Ibri|عبري|Al Manzifah|المنزفة|23.49346|57.01405|Minzafah;Minzifah;Al Minzifah;Al Manzfah
pickup_dhahirah|Ibri|عبري|Miskin|مسكن|23.49611|56.83056|Al Maskan;Maskin
pickup_dhahirah|Ibri|عبري|Masharib|مشارب|23.4177|56.27827|
pickup_dhahirah|Ibri|عبري|Maqniyat|مقنيات|23.38074|56.8776|
pickup_dhahirah|Ibri|عبري|Al Mamur|المعمور|23.42217|56.24708|
pickup_dhahirah|Ibri|عبري|Majzi|مجزي|23.54626|56.66655|
pickup_dhahirah|Ibri|عبري|Al Mahyul|المحيول|23.58115|56.64261|
pickup_dhahirah|Ibri|عبري|Kubarah|كبارة|23.0833|56.82101|Kubara
pickup_dhahirah|Ibri|عبري|Khadal Falaj as Safil|خدل فلج السافل|23.46645|56.6565|Khudal;Khadil
pickup_dhahirah|Ibri|عبري|Kahnat|كهنات|23.5512|56.78028|
pickup_dhahirah|Ibri|عبري|Al Yufayf|اليفيف|23.45785|56.21833|Jufayf;Al Yifayf
pickup_dhahirah|Ibri|عبري|Saib|صعب|23.37327|56.95251|
pickup_dhahirah|Ibri|عبري|Ghayl as Sarm|غيل الصرم|23.3848|56.96065|
pickup_dhahirah|Ibri|عبري|Falaj Harran|فلج حران|22.70644|56.84527|Falaj
pickup_dhahirah|Ibri|عبري|Damm|ضم|23.22868|57.06095|
pickup_dhahirah|Ibri|عبري|Zahir al Fawaris|ظاهر الفوارس|23.64716|56.63587|
pickup_dhahirah|Ibri|عبري|Abu Saylah|أبو سيلة|23.44075|56.22206|
pickup_dhahirah|Ibri|عبري|Al Bulaydah|البليدة|23.3842|56.92012|Bulaydah
pickup_dhahirah|Ibri|عبري|Abu Khabi|أبو خابي|23.4485|56.20952|
pickup_dhahirah|Ibri|عبري|Bat|بات|23.25575|56.74508|
pickup_dhahirah|Ibri|عبري|Barut||23.23031|57.04648|
pickup_dhahirah|Ibri|عبري|As Sulayf|السليف|23.19686|56.52266|Salaif;Silaif;Sulayf;As Silayf
pickup_dhahirah|Ibri|عبري|As Subaykhi|الصبيخي|23.32271|56.32397|Sabaikha;As Subaykhah
pickup_dhahirah|Ibri|عبري|An Nujayd|النجيد|23.46529|56.79518|Kujad;Falaj;Nujayd;An Nijayd
pickup_dhahirah|Ibri|عبري|Amla|عملاء|23.13256|56.8907|
pickup_dhahirah|Ibri|عبري|Al Wahrah|الوهرة|23.29511|56.68615|
pickup_dhahirah|Ibri|عبري|Al Qabil|القبيل|23.29473|57.01191|Al Qubayyil
pickup_dhahirah|Ibri|عبري|Al Qali|القلعي|23.22876|56.45908|
pickup_dhahirah|Ibri|عبري|Al Mays|الميس|23.13642|56.91517|
pickup_dhahirah|Ibri|عبري|Hujayrimat|هجيرمات|23.4228|56.72448|
pickup_dhahirah|Ibri|عبري|Al Hajar|الهجر|23.28324|56.9157|Al Hijr
pickup_dhahirah|Ibri|عبري|Hijar|هجار|23.22565|56.47456|
pickup_dhahirah|Ibri|عبري|Al Hayl|الحيل|23.21566|57.01603|
pickup_dhahirah|Ibri|عبري|Al Hawmaniyah|الحومانية|23.42988|56.76158|
pickup_dhahirah|Ibri|عبري|Al Hishayyah|الحشية|23.08974|56.85005|
pickup_dhahirah|Ibri|عبري|Al Basatin|البساتين|23.32488|57.02911|
pickup_dhahirah|Ibri|عبري|Al Banah|البانة|23.28369|56.89503|
pickup_dhahirah|Ibri|عبري|Al Arid|العارض|23.43346|56.62551|Aradh;Arid
pickup_dhahirah|Ibri|عبري|Al Araqi|العراقي|23.27993|56.54834|Araqi
pickup_dhahirah|Ibri|عبري|Al Akhdar|الأخضر|23.22247|56.46042|
pickup_dhahirah|Ibri|عبري|Ad Dariz|الدريز|23.31784|56.61501|
pickup_dhahirah|Ibri|عبري|Al Ablah|العبلة|23.17249|56.91188|Ablah
pickup_dhahirah|Ibri|عبري|Muqur|مقر|23.47417|56.89048|
pickup_dhahirah|Ibri|عبري|Bilad ash Shuhum|بلاد الشهوم|23.39634|56.98847|
pickup_dhahirah|Ibri|عبري|Al Ghabbi|الغبي|23.27382|56.52813|
pickup_dhahirah|Ibri|عبري|Ar Rayibah|الرايبة|23.26046|56.5083|
pickup_dhahirah|Ibri|عبري|Muhaymir|محيمير|23.19422|56.91979|
pickup_dhahirah|Ibri|عبري|Masil|ماسل|23.18118|56.94601|
pickup_dhahirah|Ibri|عبري|Al Ayn|العين|23.21177|56.96444|
pickup_dhahirah|Ibri|عبري|Al Ajuz|العجوز|23.09096|56.92622|
pickup_dhahirah|Ibri|عبري|Al Qaidi|القائدي|23.43688|56.23465|
pickup_dhahirah|Ibri|عبري|Umm Sulb|أم صلب|23.34162|56.3807|
pickup_dhahirah|Ibri|عبري|Al Ariyah|العارية|23.33339|56.40275|
pickup_dhahirah|Ibri|عبري|Al Murayfaah|المريفعة|23.31961|56.43106|Al Murayfah
pickup_dhahirah|Ibri|عبري|Maharij|مهارج|23.19551|56.43405|
pickup_dhahirah|Ibri|عبري|Ad Dubayshi|الدبيشي|23.18039|56.48965|
pickup_dhahirah|Ibri|عبري|Ar Rahbah|الرحبة|23.63779|56.80467|
pickup_dhahirah|Ibri|عبري|Limtabbah|لمتبة|23.22736|57.03972|
pickup_dhahirah|Ibri|عبري|Ar Rudaydah|الرديدة|23.23179|56.51769|Ar Ridaydah
pickup_dhahirah|Ibri|عبري|Al Aynayn|العينين|23.28872|56.5478|Aynayn
pickup_dhahirah|Ibri|عبري|Al Mashaqisah|المشاقصة|23.31286|56.60859|
pickup_dhahirah|Ibri|عبري|Al Hayyal|الهيال|23.43432|56.74355|
pickup_dhahirah|Ibri|عبري|As Safa wa al Manarah|الصفاء و المنارة|23.18646|55.46193|
pickup_dhahirah|Ibri|عبري|Wadi at Tuwayyah|وادي الطوية|22.67438|56.69852|
pickup_dhahirah|Ibri|عبري|Al Muzayri|المزيرع|22.72106|56.72753|Al Mizayri
pickup_dhahirah|Ibri|عبري|Hamra ad Duru|حمراء الدروع|22.721|56.69775|
pickup_dhahirah|Ibri|عبري|Siba|سباع|22.73912|56.70264|
pickup_dhahirah|Ibri|عبري|Al Bayad|البياض|23.10088|56.37976|
pickup_dhahirah|Ibri|عبري|Ash Sharjah|الشرجة|23.18901|56.37774|
pickup_dhahirah|Ibri|عبري|Umm Ruwaykah|أم رويكة|23.08901|56.43518|Um Ruwaykah
pickup_dhahirah|Ibri|عبري|Ayyash|عياش|23.10821|56.45689|
pickup_dhahirah|Ibri|عبري|Ghaliliyah|غليلية|23.12327|56.44115|Ghilayliyyah
pickup_dhahirah|Ibri|عبري|Al Haylah|الهيلة|23.1274|56.42721|
pickup_dhahirah|Ibri|عبري|Al Mukhtabiyah|المختبية|23.1445|56.44664|Al Mukhtibyah
pickup_dhahirah|Ibri|عبري|Al Jahili|الجاهلي|23.2244|56.44706|
pickup_dhahirah|Ibri|عبري|Usaybiq|عسيبق|23.22919|56.46468|Isaybuq
pickup_dhahirah|Ibri|عبري|An Nabah|النبعة|22.96136|56.02271|
pickup_dhahirah|Ibri|عبري|Thumayd|ثميد|22.62755|56.4776|
pickup_dhahirah|Ibri|عبري|Al Farjah|الفرجة|22.44879|55.61894|
pickup_dhahirah|Ibri|عبري|Shubat al Milayh|شعبة المليح|23.66232|56.57557|
pickup_dhahirah|Ibri|عبري|Shuhaysah|شحيسة|23.68217|56.59361|
pickup_dhahirah|Ibri|عبري|Ar Raki|الراكي|23.67699|56.58714|
pickup_dhahirah|Ibri|عبري|Nughayt|نغيط|23.66162|56.58538|
pickup_dhahirah|Ibri|عبري|Al Bukhayrah|البخيرة|23.6617|56.60612|Al Bikhayrah
pickup_dhahirah|Ibri|عبري|Al Ghuzlaniyah|الغزلانية|23.60535|56.6052|
pickup_dhahirah|Ibri|عبري|Khumaykhimah|خميخيمة|23.5889|56.58488|
pickup_dhahirah|Ibri|عبري|Al Hazm|الحزم|23.56046|56.63504|
pickup_dhahirah|Ibri|عبري|Sayh al Mahyul|سيح المحيول|23.59494|56.63171|
pickup_dhahirah|Ibri|عبري|As Saqah|الساقة|23.61367|56.62821|
pickup_dhahirah|Ibri|عبري|Al Furay|الفريع|23.61947|56.62118|
pickup_dhahirah|Ibri|عبري|Al Musayfi|المصيفي|23.62541|56.63777|
pickup_dhahirah|Ibri|عبري|Al Qasimiyah|القاسمية|23.66473|56.63374|
pickup_dhahirah|Ibri|عبري|Al Janah|الجناة|23.67825|56.63597|
pickup_dhahirah|Ibri|عبري|Wadi Najd|وادي نجد|23.69374|56.62516|
pickup_dhahirah|Ibri|عبري|Hayl Umar|حيل عمر|23.70391|56.61738|
pickup_dhahirah|Ibri|عبري|Raddat Majzi|ردة مجزي|23.52728|56.65865|
pickup_dhahirah|Ibri|عبري|Al Musaybih|المسيبيح|23.60538|56.6529|
pickup_dhahirah|Ibri|عبري|Al Ajaji|العجاجي|23.53912|56.68707|
pickup_dhahirah|Ibri|عبري|Hayl al Qashsh|حيل القش|23.54278|56.73841|
pickup_dhahirah|Ibri|عبري|Al Munaysif|المنيصف|23.51681|56.7482|
pickup_dhahirah|Ibri|عبري|Al Washal|الوشل|23.5038|56.7346|Al Wishal
pickup_dhahirah|Ibri|عبري|Hayl al Khabbah|حيل الخبة|23.5426|56.75999|
pickup_dhahirah|Ibri|عبري|Daqiq|دقيق|23.51157|56.76661|
pickup_dhahirah|Ibri|عبري|Bayh|بيح|23.65358|56.79915|
pickup_dhahirah|Ibri|عبري|Al Huwayl|الحويل|23.62782|56.79912|
pickup_dhahirah|Ibri|عبري|Ajilt|عجلت|23.62177|56.8187|Ajalt
pickup_dhahirah|Ibri|عبري|Harah|حارة|23.6205|56.81154|
pickup_dhahirah|Ibri|عبري|Al Jazirah|الجازرة|23.59437|56.80103|
pickup_dhahirah|Ibri|عبري|Al Madrakah|المدركة|23.58177|56.79078|
pickup_dhahirah|Ibri|عبري|Qalat|قلعات|23.58088|56.80334|
pickup_dhahirah|Ibri|عبري|Al Jumaymah|الجميمة|23.56111|56.78504|Al Jimaymah
pickup_dhahirah|Ibri|عبري|As Sidfah|السدفة|23.55121|56.82279|As Sadfah
pickup_dhahirah|Ibri|عبري|Tawi al Muntahit|طوي المنتحت|23.51406|56.84225|
pickup_dhahirah|Ibri|عبري|Ghuwaylimiyah|غويلمية|23.50665|56.85697|Ghuwaylmiyyah
pickup_dhahirah|Ibri|عبري|Wadi Yabt|وادي يبط|23.5356|56.83724|
pickup_dhahirah|Ibri|عبري|Shams|شمس|23.65172|56.84354|
pickup_dhahirah|Ibri|عبري|An Naamah|النعامة|23.64791|56.85516|
pickup_dhahirah|Ibri|عبري|Shuwayhit|شويحط|23.59537|56.87656|
pickup_dhahirah|Ibri|عبري|Tuwyan Miskin|طويان مسكن|23.51279|56.8655|
pickup_dhahirah|Ibri|عبري|Mahadah|محضة|23.51966|56.88873|
pickup_dhahirah|Ibri|عبري|Al Murayfiq|المريفق|23.51085|56.9104|Al Mirayfuq
pickup_dhahirah|Ibri|عبري|Tawi Lihrayjah|طوي لحريجة|23.50132|56.92917|
pickup_dhahirah|Ibri|عبري|Dawkhfat|دوخفات|23.51733|56.92836|
pickup_dhahirah|Ibri|عبري|Likhzaynah|لخزينة|23.52346|56.90684|Lukhzaynah
pickup_dhahirah|Ibri|عبري|Ash Sharjibani|الشرجباني|23.5413|56.91123|
pickup_dhahirah|Ibri|عبري|Al Jihal|الجحل|23.56621|56.90304|
pickup_dhahirah|Ibri|عبري|Jabouh|الجابوح|23.5742|56.88597|
pickup_dhahirah|Ibri|عبري|Shaji|شجي|23.58492|56.88215|
pickup_dhahirah|Ibri|عبري|Ar Ruhaybah|الرحيبة|23.50955|56.95403|
pickup_dhahirah|Ibri|عبري|Al Jamma|الجماء|23.50015|56.8347|
pickup_dhahirah|Ibri|عبري|Al Muzayfirah|المظيفيرة|23.39525|56.16256|
pickup_dhahirah|Ibri|عبري|Al Khatm|الخطم|23.45286|56.2132|
pickup_dhahirah|Ibri|عبري|Al Muruji|المروجي|23.44585|56.22612|
pickup_dhahirah|Ibri|عبري|Al Watah|الوطاة|23.44345|56.22793|
pickup_dhahirah|Ibri|عبري|Al Aflaj|الأفلاج|23.4252|56.2261|
pickup_dhahirah|Ibri|عبري|Al Mahjan|المحجن|23.43931|56.23417|
pickup_dhahirah|Ibri|عبري|Ash Shubayni|الشبيني|23.44155|56.22994|
pickup_dhahirah|Ibri|عبري|Arhab|أرحب|23.3236|56.31368|
pickup_dhahirah|Ibri|عبري|Shubat az Zafrah|شعبة الظفرة|23.37244|56.32666|
pickup_dhahirah|Ibri|عبري|Umm Sulaymah|أم سليمة|23.35133|56.33481|Um Silaymah
pickup_dhahirah|Ibri|عبري|Ghalil al Hayijah|غليل الهايجة|23.3516|56.35113|
pickup_dhahirah|Ibri|عبري|Al Jafrah|الجفرة|23.30954|56.45579|Al Jufrah
pickup_dhahirah|Ibri|عبري|Khuwayr Jawah|خوير جاوة|23.05668|56.06038|
pickup_dhahirah|Ibri|عبري|Al Uqabiyah|العقبية|23.33072|56.52788|Al Aqbiyyah
pickup_dhahirah|Ibri|عبري|As Salami|السلمي|23.25574|56.51921|
pickup_dhahirah|Ibri|عبري|Satwah|سطوة|23.3241|56.59729|
pickup_dhahirah|Ibri|عبري|As Safin|الصافن|23.34401|56.59264|
pickup_dhahirah|Ibri|عبري|As Sabbah|الصبة|23.45726|56.60555|
pickup_dhahirah|Ibri|عبري|Al Hasi|الحاسي|23.39123|56.61226|
pickup_dhahirah|Ibri|عبري|Al Qabil|القابل|23.26557|56.64396|
pickup_dhahirah|Ibri|عبري|Ash Shiab|الشعاب|23.32365|56.65216|
pickup_dhahirah|Ibri|عبري|Ghillan al Qashsh|غلان القش|23.39476|56.64903|
pickup_dhahirah|Ibri|عبري|Khadal Falaj al Ali|خدل فلج العالي|23.47404|56.65786|
pickup_dhahirah|Ibri|عبري|Qarn al Kabsh|قرن الكبش|23.36693|56.68667|
pickup_dhahirah|Ibri|عبري|Al Khatm|الخطم|23.28175|56.70711|
pickup_dhahirah|Ibri|عبري|Al Jari|الجري|23.35529|56.72768|
pickup_dhahirah|Ibri|عبري|Ash Shakhkhut|الشخوط|23.4849|56.71818|
pickup_dhahirah|Ibri|عبري|Ghubrat al Munaysif|غبرة المنيصف|23.4894|56.74752|
pickup_dhahirah|Ibri|عبري|Al Fujayj|الفجيج|23.39667|56.74071|Al Fijayj
pickup_dhahirah|Ibri|عبري|Al Ghubayrah|الغبيرة|23.28815|56.74872|
pickup_dhahirah|Ibri|عبري|Limqaytibah|لمقيطيبة|23.30295|56.80793|
pickup_dhahirah|Ibri|عبري|As Surayr|السرير|23.289|56.78519|As Sirayr
pickup_dhahirah|Ibri|عبري|Sahlah|سهلة|23.25934|56.8211|
pickup_dhahirah|Ibri|عبري|Sharsah|شرصة|23.25064|56.83085|
pickup_dhahirah|Ibri|عبري|Ar Rawdah|الروضة|23.27756|56.83753|
pickup_dhahirah|Ibri|عبري|Al Khan|الخان|23.30516|56.82637|
pickup_dhahirah|Ibri|عبري|Tawi Raghudah|طوي رغودة|23.30452|56.84119|
pickup_dhahirah|Ibri|عبري|Ash Shuqayqah|الشقيقة|23.46976|56.84369|Ash Shiqayqah
pickup_dhahirah|Ibri|عبري|Zahrat al Jumaymah|ظهرة الجميمة|23.46775|56.85724|
pickup_dhahirah|Ibri|عبري|Muhayriqah|محيريقة|23.40967|56.86903|
pickup_dhahirah|Ibri|عبري|Hayl al Khaddam|حيل الخدام|23.3823|56.86856|
pickup_dhahirah|Ibri|عبري|As Sammah|السمة|23.38789|56.84548|
pickup_dhahirah|Ibri|عبري|Al Badah|البدعة|23.37916|56.87009|
pickup_dhahirah|Ibri|عبري|As Subaykah|السبيكة|23.37023|56.87647|As Sibaykah
pickup_dhahirah|Ibri|عبري|Al Khuwayrat|الخويرات|23.28911|56.87178|
pickup_dhahirah|Ibri|عبري|Likhbayb|لخبيب|23.27085|56.88367|
pickup_dhahirah|Ibri|عبري|Bayl|بيل|23.27809|56.89363|
pickup_dhahirah|Ibri|عبري|Al Hajir|الحاجر|23.37111|56.88923|
pickup_dhahirah|Ibri|عبري|Hayl Bani Gharib|حيل بني غريب|23.3911|56.91662|
pickup_dhahirah|Ibri|عبري|Al Khurays|الخريص|23.49616|56.88344|
pickup_dhahirah|Ibri|عبري|Falaj al Ali|فلج العالي|23.3978|56.91552|
pickup_dhahirah|Ibri|عبري|Hayl al Murayr|حيل المرير|23.38892|56.92186|
pickup_dhahirah|Ibri|عبري|Az Zinjiyah|الزنجية|23.37254|56.91034|
pickup_dhahirah|Ibri|عبري|Harat az Zahrah|حارة الظهرة|23.28585|56.92182|
pickup_dhahirah|Ibri|عبري|Musabihiyah|مسبحية|23.28373|56.93138|
pickup_dhahirah|Ibri|عبري|Harat al Hawatim|حارة الحواتم|23.28353|56.9443|
pickup_dhahirah|Ibri|عبري|Az Zakiyah|الزكية|23.26899|56.95912|
pickup_dhahirah|Ibri|عبري|Al Jammtayn|الجمتين|23.3472|56.96513|Al Jamtayn
pickup_dhahirah|Ibri|عبري|Saiba|صعباء|23.37633|56.9656|
pickup_dhahirah|Ibri|عبري|Hayl Busayr|حيل بصير|23.4158|56.97261|
pickup_dhahirah|Ibri|عبري|Shuhaysah|شحيسة|23.49588|56.93924|
pickup_dhahirah|Ibri|عبري|Dayqarah|ديقرة|23.48821|56.96422|Dayqrah
pickup_dhahirah|Ibri|عبري|Al Ghawr|الغور|23.49656|56.99732|
pickup_dhahirah|Ibri|عبري|As Suraymiyah|الصريمية|23.39897|56.96813|
pickup_dhahirah|Ibri|عبري|Ar Rusaysi|الرسيسي|23.3425|56.98262|
pickup_dhahirah|Ibri|عبري|Qilal|قلال|23.2824|56.97489|
pickup_dhahirah|Ibri|عبري|Tawi Tikhah|طوي طيخة|23.39387|56.99485|
pickup_dhahirah|Ibri|عبري|Al Qurayn|القرين|23.21065|56.54581|
pickup_dhahirah|Ibri|عبري|Shalashil|شلاشل|23.20276|56.53744|
pickup_dhahirah|Ibri|عبري|Al Ghuwayl|الغويل|23.14733|56.52633|
pickup_dhahirah|Ibri|عبري|Shukaylat|شكيلات|23.09962|56.50791|
pickup_dhahirah|Ibri|عبري|Rafash|رفاش|23.0422|56.51087|
pickup_dhahirah|Ibri|عبري|Fayrah|فيرة|23.0468|56.58654|
pickup_dhahirah|Ibri|عبري|Al Jubayyah Janub|الجبية جنوب|23.2162|56.58198|Al Jibayyah South
pickup_dhahirah|Ibri|عبري|At Tayyib|الطيب|23.24563|56.56139|
pickup_dhahirah|Ibri|عبري|Al Jubayyah Shamal|الجبية شمال|23.21485|56.63084|Al Jibayyah North
pickup_dhahirah|Ibri|عبري|Muayrid|معيريد|23.2182|56.66712|
pickup_dhahirah|Ibri|عبري|Suwayda al Ma|سويداء الماء|23.18687|56.69723|
pickup_dhahirah|Ibri|عبري|Sharsah|شرصة|23.23888|56.76554|
pickup_dhahirah|Ibri|عبري|Wadi Rafash|وادي رفاش|23.15095|56.75531|
pickup_dhahirah|Ibri|عبري|Liqayya|لقيع|23.13969|56.76063|Liqya
pickup_dhahirah|Ibri|عبري|Malab|ملب|23.12223|56.75474|
pickup_dhahirah|Ibri|عبري|Limdaysah|لمديسة|23.12311|56.78916|Limdayssah
pickup_dhahirah|Ibri|عبري|Luwaymat|لويمات|23.10549|56.78868|
pickup_dhahirah|Ibri|عبري|Difa Wadi al Ayn|دفع وادي العين|23.11137|56.8046|
pickup_dhahirah|Ibri|عبري|As Sabghah|الصبغة|23.05872|56.8199|
pickup_dhahirah|Ibri|عبري|Al Ghantal|الغنطل|23.24872|56.82914|
pickup_dhahirah|Ibri|عبري|At Tarfah|الطرفة|23.23554|56.86983|
pickup_dhahirah|Ibri|عبري|Sannutah|سنوتة|23.20253|56.85234|Sanawtah
pickup_dhahirah|Ibri|عبري|Fajj al Qadab|فج القضب|23.1332|56.83628|
pickup_dhahirah|Ibri|عبري|Rihab|رحاب|23.12992|56.87387|
pickup_dhahirah|Ibri|عبري|Al Uwaynah|العوينة|23.07644|56.84168|
pickup_dhahirah|Ibri|عبري|Ad Dashshah|الدشة|23.0657|56.85127|
pickup_dhahirah|Ibri|عبري|Sumayni|سميني|23.01548|56.83588|
pickup_dhahirah|Ibri|عبري|Al Buwaydah|البويضة|23.0243|56.89122|
pickup_dhahirah|Ibri|عبري|Suni|سوني|23.06548|56.90232|
pickup_dhahirah|Ibri|عبري|Al Jafrah|الجفرة|23.08963|56.89297|Al Jufrah
pickup_dhahirah|Ibri|عبري|Qura ash Shua|قرى الشوعا|23.09629|56.9028|
pickup_dhahirah|Ibri|عبري|Al Likhaydir|اللخيضر|23.16412|56.91476|
pickup_dhahirah|Ibri|عبري|Al Khaburah|الخابورة|23.20711|56.94679|
pickup_dhahirah|Ibri|عبري|Tawi Wurayqah|طوي وريقة|23.19641|56.93863|
pickup_dhahirah|Ibri|عبري|Al Huwayrah|الحويرة|23.15509|56.91332|
pickup_dhahirah|Ibri|عبري|Khuraym|خريم|23.08183|56.90731|Khiraym
pickup_dhahirah|Ibri|عبري|At Tuwayyah|الطوية|23.21219|56.95419|
pickup_dhahirah|Ibri|عبري|Ghayl Subayh|غيل صبيح|23.22703|56.98286|
pickup_dhahirah|Ibri|عبري|Wadi Midilli|وادي مدلي|23.53875|57.00673|
pickup_dhahirah|Ibri|عبري|Al Uyayni|العييني|23.51317|57.00715|
pickup_dhahirah|Ibri|عبري|Wadi al Madiq|وادي المضيق|23.24796|57.02534|
pickup_dhahirah|Ibri|عبري|Rukhaymah|رخيمة|23.24427|57.04921|Rikhaymah
pickup_dhahirah|Ibri|عبري|Barmalah|برملة|23.2334|57.04588|
pickup_dhahirah|Ibri|عبري|Murayfiah|مريفيعة|22.96221|56.59402|
pickup_dhahirah|Ibri|عبري|Khafiyah|خفية|22.78548|56.73838|
pickup_dhahirah|Ibri|عبري|Mitnah|متنة|22.77903|56.68028|
pickup_dhahirah|Ibri|عبري|Futayhah|فتيحة|22.81735|56.73043|
pickup_dhahirah|Ibri|عبري|Kabshat|كبشات|22.90632|56.62621|
pickup_dhahirah|Ibri|عبري|Al Khatmah|الخطمة|22.95192|56.6654|
pickup_dhahirah|Ibri|عبري|As Sudud|السدود|22.95742|56.87239|
pickup_dhahirah|Ibri|عبري|Tawi as Sayh|طوي السيح|22.95372|56.77633|
pickup_dhahirah|Ibri|عبري|Ghunumah|غنومة|22.83995|56.75591|
pickup_dhahirah|Ibri|عبري|Mukaysan|مكيسان|22.76438|56.94835|
pickup_dhahirah|Ibri|عبري|At Tawiyayn|الطويين|22.89703|56.89376|
pickup_dhahirah|Ibri|عبري|Abu Mili|أبو ميلي|22.71463|56.81464|
pickup_dhahirah|Ibri|عبري|Jiah|جيعة|22.71862|56.80075|Jayah
pickup_dhahirah|Ibri|عبري|Harran|حران|22.71041|56.84265|
pickup_dhahirah|Ibri|عبري|Abu Dhikri|أبو ذكري|23.33596|57.02582|
pickup_dhahirah|Ibri|عبري|Al Mazra|المزرع|23.3325|57.02799|
pickup_dhahirah|Ibri|عبري|Dar Ghaf|دار غاف|23.31355|57.03078|
pickup_dhahirah|Ibri|عبري|Ghadafan|غضفان|23.48399|57.04356|
pickup_dhahirah|Ibri|عبري|Al Qawr|القور|23.37728|57.03026|
pickup_dhahirah|Ibri|عبري|Wadi as Safa|وادي الصفاء|23.45597|55.71175|وادي الصفا
pickup_dhahirah|Ibri|عبري|Aqul Hurayth|عاقول حريث|23.30929|57.02675|
pickup_dhahirah|Ibri|عبري|Muaywil|معيول|23.26101|57.04188|
pickup_dhahirah|Ibri|عبري|As Sinun|السنون|23.26964|57.09194|
pickup_dhahirah|Ibri|عبري|Aqbat as Suqbah|عقبة السقبة|23.28729|57.09524|
pickup_dhahirah|Ibri|عبري|Al Jannur|الجنور|23.30777|57.11197|
pickup_dhahirah|Ibri|عبري|Aqbat al Mashbak|عقبة المشبك|23.31453|57.07776|
pickup_dhahirah|Ibri|عبري|Ad Dar al Bayda|الدار البيضاء|23.31911|57.13517|
pickup_dhahirah|Ibri|عبري|Wadi al Khasht|وادي الخشت|23.38937|57.00795|
pickup_dhahirah|Ibri|عبري|Al Harah|الحارة|23.39645|57.0384|
pickup_dhahirah|Ibri|عبري|Sidaq|سداق|23.40524|57.05022|
pickup_dhahirah|Ibri|عبري|Suwayd||23.38806|57.03583|
pickup_dhahirah|Ibri|عبري|Saidah||23.63147|56.80502|Suwaida
pickup_dhahirah|Ibri|عبري|Mawiyah||23.39333|57.0325|
pickup_dhahirah|Ibri|عبري|Insaid||23.44419|56.77986|
pickup_dhahirah|Ibri|عبري|Hamrat ad Duru||22.76723|56.96416|
pickup_dhahirah|Ibri|عبري|Ghubaytah||22.70544|56.80765|
pickup_dhahirah|Ibri|عبري|Busayr||23.39943|56.99079|Bidah
pickup_dhahirah|Ibri|عبري|Al Umqah||23.47417|57.01972|Amqah
pickup_dhahirah|Ibri|عبري|Al Jil||23.2525|57.04528|
pickup_dhahirah|Ibri|عبري|Al Huwaylayn||23.31353|57.0312|
pickup_dhahirah|Ibri|عبري|Al Hiyal||23.49236|57.00401|
pickup_dhahirah|Ibri|عبري|Al Hijrah||23.33222|57.02833|
pickup_dhahirah|Ibri|عبري|Al Hijal||23.42666|56.62766|
pickup_dhahirah|Ibri|عبري|Al Ahjal||23.45|56.88333|
pickup_dhahirah|Ibri|عبري|Huwayl||23.38931|56.91884|
pickup_dhahirah|Ibri|عبري|Rassah||23.38498|56.87644|
pickup_dhahirah|Ibri|عبري|Afranji||23.44928|56.22082|
pickup_dhahirah|Ibri|عبري|Al Uwayridi||23.22084|56.45549|
pickup_dhahirah|Ibri|عبري|Khuldah||23.14514|56.45132|
pickup_dhahirah|Ibri|عبري|Manjurin||23.31097|56.63096|
pickup_dhahirah|Ibri|عبري|Fahud||22.32642|56.51028|
pickup_dhahirah|Ibri|عبري|Al Shabir||23.55339|56.79818|
pickup_dhahirah|Yanqul|ينقل|Sadamat Bani Isa|صدامة بني عيسى|23.87917|56.38222|الحجاج
pickup_dhahirah|Yanqul|ينقل|Sayya|صيع|23.68773|56.55115|
pickup_dhahirah|Yanqul|ينقل|Al Murri|المري|23.6528|56.33529|
pickup_dhahirah|Yanqul|ينقل|Al Khaburah|الخابورة|23.55801|56.53179|Yanqul;Yanqal
pickup_dhahirah|Yanqul|ينقل|Hayl al Manadhirah|حيل المناذرة|23.5328|56.54733|
pickup_dhahirah|Yanqul|ينقل|Hayl ar Ras|حيل الراس|23.906|56.41439|
pickup_dhahirah|Yanqul|ينقل|Falaj as Sudayriyn|فلج السديريين|23.69824|56.50691|Falaj as Sidayriyyin
pickup_dhahirah|Yanqul|ينقل|Bayha|بيحاء|23.86009|56.37694|
pickup_dhahirah|Yanqul|ينقل|Al Wuqbah|الوقبة|23.87376|56.40843|Al Waqbah
pickup_dhahirah|Yanqul|ينقل|Al Musayqah|المسيقة|23.89468|56.44449|Al Masayqah
pickup_dhahirah|Yanqul|ينقل|Al Khubayb|الخبيب|23.66846|56.24053|
pickup_dhahirah|Yanqul|ينقل|Hayl al Khanabishah|حيل الخنابشة|23.93352|56.34759|
pickup_dhahirah|Yanqul|ينقل|Al Hashimah|الهشيمة|23.94098|56.39272|Al Hishaymah
pickup_dhahirah|Yanqul|ينقل|Hamah|هامة|23.85462|56.35032|
pickup_dhahirah|Yanqul|ينقل|Tawi al Harim|طوي الحريم|23.8392|56.34543|
pickup_dhahirah|Yanqul|ينقل|Hayl al Musayqah|حيل المسيقة|23.884|56.4162|Hawil al Musayqah
pickup_dhahirah|Yanqul|ينقل|Al Muaydin|المعيدن|23.81452|56.39673|
pickup_dhahirah|Yanqul|ينقل|Tawi an Nawamiyah|طوي النوامية|23.68976|56.25572|
pickup_dhahirah|Yanqul|ينقل|Ghadya|غضياء|23.66698|56.37147|
pickup_dhahirah|Yanqul|ينقل|Al Udayd|العديد|23.79179|56.53091|
pickup_dhahirah|Yanqul|ينقل|Hayl Lughraf|حيل لغرف|23.95256|56.34191|
pickup_dhahirah|Yanqul|ينقل|Al Jadiyah|الجعدية|23.94387|56.35601|
pickup_dhahirah|Yanqul|ينقل|Hayl as Salam|حيل السلم|23.94037|56.35008|
pickup_dhahirah|Yanqul|ينقل|Hayl al Arab|حيل العرب|23.87377|56.35418|
pickup_dhahirah|Yanqul|ينقل|Sadamat ad Darawishah|صدامة الدراوشة|23.87892|56.37582|
pickup_dhahirah|Yanqul|ينقل|Duwayghthir|دويغثير|23.85205|56.3222|
pickup_dhahirah|Yanqul|ينقل|Wadi al Harim|وادي الحريم|23.83717|56.36273|
pickup_dhahirah|Yanqul|ينقل|Wadi al Uqaybah|وادي العقيبة|23.84029|56.28234|
pickup_dhahirah|Yanqul|ينقل|Haqalah|حقالة|23.75976|56.32029|
pickup_dhahirah|Yanqul|ينقل|Ash Shuiyah|الشوعية|23.76447|56.34408|
pickup_dhahirah|Yanqul|ينقل|Jazirat al Khabb|جزيرة الخب|23.76793|56.37031|
pickup_dhahirah|Yanqul|ينقل|Ash Shaja|الشجاء|23.76195|56.44936|
pickup_dhahirah|Yanqul|ينقل|Al Masarrah|المسرة|23.79111|56.45007|
pickup_dhahirah|Yanqul|ينقل|Ar Rawahah|الرواحة|23.80712|56.48576|
pickup_dhahirah|Yanqul|ينقل|Wal|وال|23.83726|56.46394|
pickup_dhahirah|Yanqul|ينقل|Aqul ath Thawr|عاقول الثور|23.84959|56.45477|
pickup_dhahirah|Yanqul|ينقل|Al Arshi|العرشي|23.83087|56.4167|
pickup_dhahirah|Yanqul|ينقل|Al Jubbah|الجبة|23.6733|56.2659|Al Jabah
pickup_dhahirah|Yanqul|ينقل|Al Qadqadi|القضقاضي|23.66714|56.30711|
pickup_dhahirah|Yanqul|ينقل|Hayl Suwayd|حيل سويد|23.65837|56.31269|
pickup_dhahirah|Yanqul|ينقل|Al Huwayrah al Qadimah|الحويرة القديمة|23.6667|56.35804|
pickup_dhahirah|Yanqul|ينقل|Al Hurayqah|الحريقة|23.66431|56.36155|
pickup_dhahirah|Yanqul|ينقل|Qarn ar Ruwaybiyah|قرن الرويبية|23.64555|56.37266|
pickup_dhahirah|Yanqul|ينقل|Al Buwayridah|البويردة|23.63673|56.48807|Al Buwayrdah
pickup_dhahirah|Yanqul|ينقل|Al Khuzaymiyah|الخزيمية|23.63335|56.46239|
pickup_dhahirah|Yanqul|ينقل|Ghalil al Hind|غليل الهند|23.63886|56.45909|
pickup_dhahirah|Yanqul|ينقل|Ghalil al Qasad|غليل القصد|23.63249|56.44909|
pickup_dhahirah|Yanqul|ينقل|Mazra al Jifr|مزرع الجفر|23.63274|56.39322|Mazra al Jifar
pickup_dhahirah|Yanqul|ينقل|Ash Shawaghi|الشواغي|23.69543|56.45356|
pickup_dhahirah|Yanqul|ينقل|Al Juzayrat|الجزيرات|23.68659|56.43322|
pickup_dhahirah|Yanqul|ينقل|Al Mishak|المشك|23.71335|56.42663|
pickup_dhahirah|Yanqul|ينقل|Wadi al Masah|وادي المساح|23.72803|56.47011|
pickup_dhahirah|Yanqul|ينقل|As Safa|الصفاء|23.72321|56.42478|
pickup_dhahirah|Yanqul|ينقل|Al Muraybi|المريبي|23.72634|56.40388|
pickup_dhahirah|Yanqul|ينقل|Hayl al Baud|حيل البعوض|23.93971|56.33803|
pickup_dhahirah|Yanqul|ينقل|Al Muhayniyat|المحينيات|23.67743|56.5249|
pickup_dhahirah|Yanqul|ينقل|Al Mayd|الميد|23.67568|56.55402|Al Mid
pickup_dhahirah|Yanqul|ينقل|Falaj Abu Luthaybah|فلج أبو لثيبة|23.61151|56.51776|
pickup_dhahirah|Yanqul|ينقل|Al Alu|العلو|23.60739|56.53639|
pickup_dhahirah|Yanqul|ينقل|Al Manjurin|المنجورين|23.57904|56.5257|
pickup_dhahirah|Yanqul|ينقل|At Tulayqiyah|التليقية|23.58454|56.54228|At Tilayqiyyah
pickup_dhahirah|Yanqul|ينقل|As Sawadir|الصوادر|23.59142|56.552|
pickup_dhahirah|Yanqul|ينقل|As Sufri|الصفري|23.57476|56.52094|
pickup_dhahirah|Yanqul|ينقل|Al Madam|المدام|23.57236|56.52346|
pickup_dhahirah|Yanqul|ينقل|Al Jughnah|الجغنة|23.57092|56.52692|
pickup_dhahirah|Yanqul|ينقل|Karsh|كرش|23.55562|56.51752|
pickup_dhahirah|Yanqul|ينقل|Ad Difa|الدفع|23.55095|56.52043|Ad Difi
pickup_dhahirah|Yanqul|ينقل|Al Muammarah|المعمرة|23.54734|56.54191|
pickup_dhahirah|Yanqul|ينقل|Al Muwayih|المويح|23.54111|56.53478|
pickup_dhahirah|Yanqul|ينقل|Al Uqdah|العقدة|23.54772|56.58345|
pickup_dhahirah|Yanqul|ينقل|Umm ar Rus|أم الروس|23.5831|56.56936|
pickup_dhahirah|Yanqul|ينقل|Huwayl al Abdah|حويل العبدة|23.70331|56.54942|
pickup_dhahirah|Yanqul|ينقل|As Sukayni|السكيني|23.56539|56.58705|
pickup_dhahirah|Yanqul|ينقل|Shubat al Kinaniyah|شعبة الكنانية|23.58275|56.51988|
pickup_dhahirah|Yanqul|ينقل|Waqbah||23.66667|56.36667|Wuqbah
pickup_dhahirah|Yanqul|ينقل|Al Kabirat Hayl al Ghaf||23.69639|56.26528|
pickup_dhahirah|Yanqul|ينقل|Al Hayl||23.7|56.26667|
pickup_dhahirah|Yanqul|ينقل|Sadamat al Khanabish||23.87536|56.37781|
pickup_dhahirah|Yanqul|ينقل|Muzaynah||23.6331|56.4441|
pickup_dhahirah|Yanqul|ينقل|Mushir||23.63152|56.4914|
pickup_dhahirah|Yanqul|ينقل|Hayl as Safil||23.68448|56.54282|
pickup_dhahirah|Dhank|ضنك|Harat Khatu|حارة خطو|23.50555|56.46651|
pickup_dhahirah|Dhank|ضنك|Hayy al Azizi|حي العزيزي|23.55811|56.25029|
pickup_dhahirah|Dhank|ضنك|Masakin Shabiyah||23.55368|56.2451|
pickup_dhahirah|Dhank|ضنك|Ar Rumayh|الرميح|23.74885|56.22227|
pickup_dhahirah|Dhank|ضنك|Ar Rumayh|الرميح|23.75502|56.20519|Rumayyah
pickup_dhahirah|Dhank|ضنك|Qumayra|قميرا|23.93277|56.19931|Qumayrah
pickup_dhahirah|Dhank|ضنك|Al Khuzayriyah|الخزيرية|23.75222|56.21389|Khaziriyah;Al Khizayriyyah
pickup_dhahirah|Dhank|ضنك|Al Khalli|الخلي|23.50975|56.5225|
pickup_dhahirah|Dhank|ضنك|Ilayat Fida|علاية فدا|23.50444|56.48596|Al Fida
pickup_dhahirah|Dhank|ضنك|Dawt|دوت|23.53898|56.34332|
pickup_dhahirah|Dhank|ضنك|Bilt|بلت|23.93138|56.23516|
pickup_dhahirah|Dhank|ضنك|Hayl al Baksas|حيل البكسس|23.87746|56.20511|
pickup_dhahirah|Dhank|ضنك|Al Ayn|العين|23.87551|56.19004|
pickup_dhahirah|Dhank|ضنك|Al Furfarah|الفرفارة|23.84783|56.19006|
pickup_dhahirah|Dhank|ضنك|At Taff|الطف|23.54037|56.3045|Altaf
pickup_dhahirah|Dhank|ضنك|Ilayat Dank|علاية ضنك|23.54893|56.28398|
pickup_dhahirah|Dhank|ضنك|Hardi|حرضي|23.53464|56.32578|
pickup_dhahirah|Dhank|ضنك|Harat al Hisn|حارة الحصن|23.54964|56.35795|
pickup_dhahirah|Dhank|ضنك|Harat an Nadd|حارة الند|23.54564|56.36613|
pickup_dhahirah|Dhank|ضنك|Qarut|قاروت|23.5071|56.44865|
pickup_dhahirah|Dhank|ضنك|Al Jahmiyah|الجهمية|23.95175|56.09552|
pickup_dhahirah|Dhank|ضنك|Al Ghubrah|الغبرة|23.96851|56.11215|
pickup_dhahirah|Dhank|ضنك|Al Ajam|العجم|23.88074|56.11622|Al Ijam
pickup_dhahirah|Dhank|ضنك|Al Fath|الفتح|23.76187|56.19939|
pickup_dhahirah|Dhank|ضنك|Raddat Sudah|ردة سودة|23.79415|56.18131|Raddat Sawdah
pickup_dhahirah|Dhank|ضنك|As Sulayf|الصليف|23.79125|56.2222|
pickup_dhahirah|Dhank|ضنك|Al Fujayjah|الفجيجة|23.82447|56.18642|
pickup_dhahirah|Dhank|ضنك|Qarn Salum|قرن سلوم|23.8315|56.1874|
pickup_dhahirah|Dhank|ضنك|Hayl al Fuhaydat|حيل الفهيدات|23.91054|56.19851|
pickup_dhahirah|Dhank|ضنك|Hayl al Ala|حيل الأعلى|23.93941|56.24206|
pickup_dhahirah|Dhank|ضنك|Al Ghurayfah|الغريفة|23.93648|56.24806|
pickup_dhahirah|Dhank|ضنك|Al Muraybi|المريبي|23.94196|56.15458|
pickup_dhahirah|Dhank|ضنك|Wadi as Sumr|وادي السمر|23.96716|56.13278|
pickup_dhahirah|Dhank|ضنك|Al Masilah|المسيلة|23.95294|56.2777|
pickup_dhahirah|Dhank|ضنك|Hayl Khamis|حيل خميس|23.94482|56.28148|
pickup_dhahirah|Dhank|ضنك|Hayl Khadat al Hurayqah|حيل خاضة الحريقة|23.95305|56.26254|
pickup_dhahirah|Dhank|ضنك|As Sudayrah|السديرة|23.94117|56.25437|As Sidayrah
pickup_dhahirah|Dhank|ضنك|As Sayyah|السياح|23.93661|56.26066|
pickup_dhahirah|Dhank|ضنك|Uqayb|عقيب|23.93593|56.2829|Iqayyib
pickup_dhahirah|Dhank|ضنك|Al Bayah|البيه|23.6131|56.08803|Al Bayyah
pickup_dhahirah|Dhank|ضنك|Al Madam|المدام|23.59079|56.0955|
pickup_dhahirah|Dhank|ضنك|Qurayh|قريح|23.54953|56.05482|
pickup_dhahirah|Dhank|ضنك|Qarn Dank|قرن ضنك|23.50475|56.23935|
pickup_dhahirah|Dhank|ضنك|Hayfa|هيفاء|23.54734|56.20726|
pickup_dhahirah|Dhank|ضنك|Sufalat ash Shukur|سفالة الشكور|23.5461|56.23493|
pickup_dhahirah|Dhank|ضنك|Al Mukhudrani|المخضراني|23.55974|56.22514|
pickup_dhahirah|Dhank|ضنك|Al Jufayr|الجفير|23.57582|56.22318|
pickup_dhahirah|Dhank|ضنك|Abu Karabah|أبو كربة|23.56749|56.19892|
pickup_dhahirah|Dhank|ضنك|Bayda Khadd|بيضاء خد|23.58059|56.19135|
pickup_dhahirah|Dhank|ضنك|Al Hijaz|الحجاز|23.56403|56.17266|
pickup_dhahirah|Dhank|ضنك|Qirah Sita|قراح سطاع|23.56852|56.13098|
pickup_dhahirah|Dhank|ضنك|Al Ghuwayfat|الغويفات|23.60834|56.21491|
pickup_dhahirah|Dhank|ضنك|Al Hunayniyat|الحنينيات|23.74671|56.25294|
pickup_dhahirah|Dhank|ضنك|Al Wusta|الوسطى|23.57035|56.27244|
pickup_dhahirah|Dhank|ضنك|Sufalat al Wahshi|سفالة الوحشي|23.56214|56.27724|
pickup_dhahirah|Dhank|ضنك|Harat ash Sharai|حارة الشرائع|23.54026|56.28214|
pickup_dhahirah|Dhank|ضنك|Al Aqbi|العقبي|23.5304|56.26832|
pickup_dhahirah|Dhank|ضنك|Al Madha|المعذا|23.56557|56.25763|
pickup_dhahirah|Dhank|ضنك|Salimah|سالمة|23.54349|56.33258|
pickup_dhahirah|Dhank|ضنك|Al Fulayj|الفليج|23.54753|56.34091|Al Filayj
pickup_dhahirah|Dhank|ضنك|Al Manajir|المناجير|23.53491|56.38218|
pickup_dhahirah|Dhank|ضنك|Limadri|لمدري|23.52597|56.40042|
pickup_dhahirah|Dhank|ضنك|Ghadir at Tuwayyah|غدير الطوية|23.50775|56.41095|
pickup_dhahirah|Dhank|ضنك|Wadi Khaws|وادي خوس|23.50274|56.42513|
pickup_dhahirah|Dhank|ضنك|Al Khabb|الخب|23.51108|56.43735|Al Khab
pickup_dhahirah|Dhank|ضنك|Sufalat Fida|سفالة فدا|23.50596|56.46113|
pickup_dhahirah|Dhank|ضنك|Khimat|خماط|23.50731|56.4979|
pickup_dhahirah|Dhank|ضنك|Wadi al Amd|وادي العمد|23.53259|56.42811|
pickup_dhahirah|Dhank|ضنك|Liwaydi|لودي|23.53311|56.4505|Liwday
pickup_dhahirah|Dhank|ضنك|Kuraybah|كريبة|23.52474|56.53314|Kiraybah
pickup_dhahirah|Dhank|ضنك|Az Zuwayhiriyah|الظويهرية|23.51975|56.54724|
pickup_dhahirah|Dhank|ضنك|Shubat ar Ramath|شعبة الرمث|23.52567|56.56481|Shibat ar Rimth
pickup_dhahirah|Dhank|ضنك|Al Ghubrah|الغبرة|23.50914|56.53096|
pickup_dhahirah|Dhank|ضنك|Al Khadari|الخضاري|23.50294|56.56412|
pickup_dhahirah|Dhank|ضنك|Ghadya|غضياء|23.49404|56.19029|
pickup_dhahirah|Dhank|ضنك|Bajla|بجلاء|23.42032|56.40097|
pickup_dhahirah|Dhank|ضنك|Al Khulli||23.51667|56.5|
pickup_dhahirah|Dhank|ضنك|Musayniiyah||23.92417|56.23361|
pickup_dhahirah|Dhank|ضنك|Sufalat Dank||23.56707|56.26605|
pickup_dhahirah|Dhank|ضنك|Mahaniyah||23.53087|56.31207|
pickup_dhahirah|Dhank|ضنك|Tawi Muqayriyah||23.54111|56.37278|
pickup_wusta|Haima|هيماء|Abu at Tubul|أبو الطبول|20.99786|55.51185|
pickup_wusta|Haima|هيماء|Hayal al Khitan|هيال الختان|20.4273|57.18305|
pickup_wusta|Haima|هيماء|Wadi al Mabar|وادي المعبر|19.91699|56.52547|
pickup_wusta|Haima|هيماء|Abu Madabi|أبو مضابي|19.81152|56.69646|
pickup_wusta|Haima|هيماء|Mazajut|مزعجوت|19.75427|56.78333|
pickup_wusta|Haima|هيماء|Al Udayn|العودين|19.56979|56.61415|
pickup_wusta|Haima|هيماء|Al Ajaiz|العجائز|19.54656|57.17807|
pickup_wusta|Haima|هيماء|Jaluni|جعلوني|19.94575|57.10346|
pickup_wusta|Haima|هيماء|Qarayayn|قريين|19.50834|56.11904|
pickup_wusta|Haima|هيماء|Mukhayzinah|مخيزنة|19.36434|56.45121|Mikhayznah
pickup_wusta|Haima|هيماء|Al Yanzaf|الينزف|19.87546|57.16619|
pickup_wusta|Haima|هيماء|Marjish|مرجيش|19.75533|57.28369|
pickup_wusta|Haima|هيماء|Al Khamsin|الخمسين|19.63687|57.08895|
pickup_wusta|Haima|هيماء|Ud ath Thamam|عود الثمام|19.71237|57.20951|
pickup_wusta|Haima|هيماء|Al Ghafatayn|الغافتين|19.61307|55.5168|
pickup_wusta|Haima|هيماء|Haylat al Khurayshifah|هيلة الخريشيفة|20.60782|57.00329|
pickup_wusta|Haima|هيماء|As Sahmah|السحمة|20.71021|55.43017|
pickup_wusta|Haima|هيماء|Zawliyah||20.53333|55.93333|
pickup_wusta|Haima|هيماء|Shiqqat al Awd||20.31667|56.16667|
pickup_wusta|Haima|هيماء|Ma al Mushash||20.18333|56.03333|Ma al Mishash
pickup_wusta|Haima|هيماء|Kibrit||20.48333|56.25|
pickup_wusta|Haima|هيماء|Haylat Lamia||20.88333|56.11667|Hailat Lamia
pickup_wusta|Haima|هيماء|Haylat Harashif||20.61667|56.93333|Hailat
pickup_wusta|Haima|هيماء|Haylat Bin Aruq||20.78333|56.15|Hailat bin Aruq
pickup_wusta|Haima|هيماء|Haylat Bin Anuz||20.68333|56.5|Hailat bin Anauz;Haylat Bin Anauz
pickup_wusta|Haima|هيماء|Haylat al Ghabarah||20.61667|56.61667|Hailat al Ghabara;Haylat Ghabarah
pickup_wusta|Haima|هيماء|As Safiq||20.03333|55.6|Al Safiq
pickup_wusta|Haima|هيماء|Mukhaizna||19.36184|56.45565|
pickup_wusta|Mahout|محوت|An Najdah|النجدة|20.85002|58.71789|An Nuqdah
pickup_wusta|Mahout|محوت|Hijj|حج|20.76746|58.28525|
pickup_wusta|Mahout|محوت|As Suraymah|الصريمة|21.0624|58.35789|Saraima;Suraima
pickup_wusta|Mahout|محوت|Raqi||20.55|57.51667|
pickup_wusta|Mahout|محوت|Nafi|نافي|21.39478|58.32968|
pickup_wusta|Mahout|محوت|Al Khaluf|الخلوف|20.47031|58.06243|Al Khalaf
pickup_wusta|Mahout|محوت|Filim|فلم|20.617|58.19391|
pickup_wusta|Mahout|محوت|Al Basir|البصير|21.29376|58.35295|Basir
pickup_wusta|Mahout|محوت|Al Ghidin|الغضن|20.59042|58.26701|
pickup_wusta|Mahout|محوت|As Suwayhil|السويحل|20.69477|58.65417|
pickup_wusta|Mahout|محوت|Shannah|شنة|20.7459|58.7279|
pickup_wusta|Mahout|محوت|Dasal|دعصل|20.84007|58.56484|
pickup_wusta|Mahout|محوت|Umm al Qutn|أم القطن|20.91444|58.59422|
pickup_wusta|Mahout|محوت|Ghafat Rashid|غافة راشد|20.90035|58.5918|
pickup_wusta|Mahout|محوت|Sabgha|صبغاء|20.65092|58.03925|
pickup_wusta|Mahout|محوت|Malaqit|ملاقط|20.56357|58.03092|
pickup_wusta|Mahout|محوت|As Sabkhah|الصبخة|20.55723|58.03413|
pickup_wusta|Mahout|محوت|Ghafat al Khadra|غافة الخضراء|20.52123|58.04873|
pickup_wusta|Mahout|محوت|Lahbazah|لحبظة|20.5029|58.03795|
pickup_wusta|Mahout|محوت|Tanbatat|تنبتات|20.59653|58.05472|
pickup_wusta|Mahout|محوت|Hulaybah|حليبة|20.70513|58.14357|
pickup_wusta|Mahout|محوت|Jaww al Hadib|جو الحضيب|20.87366|58.25419|
pickup_wusta|Mahout|محوت|Al Jubah|الجوبة|20.90196|58.24213|
pickup_wusta|Mahout|محوت|Basir|بصير|21.20994|58.34761|
pickup_wusta|Mahout|محوت|Ad Dawi|الضوي|21.16829|58.34934|
pickup_wusta|Mahout|محوت|Midayrah|مديرة|21.11217|58.25674|
pickup_wusta|Mahout|محوت|As Sarayim|الصرايم|21.05286|58.36308|
pickup_wusta|Mahout|محوت|Wadi as Sayl|وادي السيل|21.00143|58.36854|
pickup_wusta|Mahout|محوت|Ash Shuayb|الشعيب|21.11174|58.27041|
pickup_wusta|Mahout|محوت|Qarhat Bidayin|قرحة بديعين|21.07032|58.24006|
pickup_wusta|Mahout|محوت|As Sifayy|الصفي|21.44524|58.25635|
pickup_wusta|Mahout|محوت|Muwayh ash Shair|مويه الشاعر|21.35838|58.34167|
pickup_wusta|Mahout|محوت|Athbaniyah|أثبانية|20.37595|57.87327|
pickup_wusta|Mahout|محوت|Ar Rumayli|الرميلي|20.34686|57.74624|
pickup_wusta|Mahout|محوت|Marati|مراتع|20.05982|57.71885|
pickup_wusta|Mahout|محوت|Shibat Raghab|شعبة رغب|20.21078|57.80333|
pickup_wusta|Mahout|محوت|Sidrah|سدرة|19.91442|57.72745|
pickup_wusta|Mahout|محوت|An Nakhar|النخر|19.95678|57.67038|
pickup_wusta|Mahout|محوت|Qari|قري|20.19228|57.81059|
pickup_wusta|Mahout|محوت|Yadah|يدعة|20.19753|57.73171|
pickup_wusta|Mahout|محوت|Mukhaybiyah|مخيبية|20.46566|57.85178|Mikhaybyah
pickup_wusta|Mahout|محوت|Halfanat|حلفنات|20.43432|58.20532|
pickup_wusta|Mahout|محوت|As Salutiyat|الصلوطيات|20.24989|57.81858|
pickup_wusta|Mahout|محوت|Al Khabbah|الخبة|20.13733|57.81884|
pickup_wusta|Mahout|محوت|Shital|شتال|20.2023|57.73226|
pickup_wusta|Mahout|محوت|Sarab|صراب|20.16184|57.80324|
pickup_wusta|Mahout|محوت|Manazif||20.05|57.73333|Manadhif
pickup_wusta|Mahout|محوت|Ghadw||20.46667|58.05|
pickup_wusta|Duqm|الدقم|Nafun|نفون|19.81438|57.72054|
pickup_wusta|Duqm|الدقم|Haytam|هيتام|18.84628|56.92275|
pickup_wusta|Duqm|الدقم|Qillat Sumayr|قلة سمير|18.7793|56.78484|Qallat Sumayr
pickup_wusta|Duqm|الدقم|Dithab|ديثاب|18.92089|57.10854|
pickup_wusta|Duqm|الدقم|Thalin|ثلين|18.92522|57.17857|
pickup_wusta|Duqm|الدقم|Dharbut|ذربوت|18.89435|57.03353|
pickup_wusta|Duqm|الدقم|Juwayrah|جويرة|18.93092|57.27878|
pickup_wusta|Duqm|الدقم|Madrakah|مدركة|18.98332|57.7865|
pickup_wusta|Duqm|الدقم|Ash Shuayr|الشوعير|19.49407|57.70623|
pickup_wusta|Duqm|الدقم|Sayh an Nasayim|سيح النسايم|19.62432|57.63061|
pickup_wusta|Duqm|الدقم|Ghafat Mahjan|غافة محجان|19.89333|57.68224|
pickup_wusta|Duqm|الدقم|Anjaw|أنجاو|19.90192|57.51411|
pickup_wusta|Duqm|الدقم|Al Hawiyah|الحوية|19.58592|57.64557|
pickup_wusta|Duqm|الدقم|Al Khalaf|الخلف|19.51778|57.69432|Al Khlaf
pickup_wusta|Duqm|الدقم|As Sufayyah|الصفية|19.82525|57.72082|
pickup_wusta|Duqm|الدقم|At Tayyari|الطياري|19.63641|57.62063|
pickup_wusta|Duqm|الدقم|Ad Dafa|الدفع|19.64043|57.63691|
pickup_wusta|Duqm|الدقم|An Naamiyah|النعامية|19.57694|57.68933|
pickup_wusta|Duqm|الدقم|Markaz|مركز|19.24723|57.66879|
pickup_wusta|Duqm|الدقم|Al Lubaytim|اللبيتم|19.07774|57.72508|Al Libaytam
pickup_wusta|Duqm|الدقم|Mafraq Ras Madrakah|مفرق رأس مدركة|19.15892|57.65961|
pickup_wusta|Duqm|الدقم|Zahr|ظهر|19.25273|57.62249|
pickup_wusta|Duqm|الدقم|Zahr||19.1|56.96667|Dhahir
pickup_wusta|Duqm|الدقم|Surayr||19.83333|57.75|
pickup_wusta|Duqm|الدقم|Makhsain||19|56.91667|
pickup_wusta|Al Jazir|الجازر|Watif||18.46667|56.45|
pickup_wusta|Al Jazir|الجازر|Sawqarah|صوقرة|18.15782|56.53858|Sauqara
pickup_wusta|Al Jazir|الجازر|Qaysad|قيصد|18.28599|56.57825|
pickup_wusta|Al Jazir|الجازر|Al Lakbi|اللكبي|18.21224|56.54846|Liqbi
pickup_wusta|Al Jazir|الجازر|Al Kahil|الكحل|18.58185|56.59666|Khahil
pickup_wusta|Al Jazir|الجازر|Al Ghubrah|الغبرة|18.77596|56.13527|الغبرة الشمالية
pickup_wusta|Al Jazir|الجازر|Al Ayniyah|العينية|18.28645|56.4769|
pickup_wusta|Al Jazir|الجازر|Fadi|فاضي|18.24772|56.56224|
pickup_wusta|Al Jazir|الجازر|Barqat|برقت|18.23071|56.5522|Baraqt
pickup_wusta|Al Jazir|الجازر|Al Khadra|الخضراء|18.41509|56.60309|
pickup_wusta|Al Jazir|الجازر|Wadi Ghayl|وادي غيل|18.39371|56.56736|
pickup_wusta|Al Jazir|الجازر|As Sawbih|الصوبيح|18.30742|56.58094|
pickup_wusta|Al Jazir|الجازر|Al Amud|العمود|18.30069|56.58111|
pickup_wusta|Al Jazir|الجازر|Madir|مادر|18.2788|56.57652|
pickup_wusta|Al Jazir|الجازر|Al Awf|العوف|18.14977|56.54784|
pickup_wusta|Al Jazir|الجازر|Al Masnin|المسنين|18.5292|56.58867|
pickup_wusta|Al Jazir|الجازر|Al Jashrib|الجشريب|18.55967|56.58795|
pickup_wusta|Al Jazir|الجازر|Ghashab|غشب|18.60003|56.59567|
pickup_wusta|Al Jazir|الجازر|Habhib|هبهيب|18.71432|56.69431|
pickup_wusta|Al Jazir|الجازر|Ash Sharbuth|الشربوث|18.82049|56.61951|
pickup_wusta|Al Jazir|الجازر|Dhahif|ذحيف|18.52295|56.26157|
pickup_wusta|Al Jazir|الجازر|Al Ghubrah ash Shamaliyah|الغبرة الشمالية|19.06541|56.48555|الغبرة;Al Ghubrah
pickup_wusta|Al Jazir|الجازر|Al Ghubrah al Janubiyah|الغبرة الجنوبية|19.04629|56.45362|
pickup_wusta|Al Jazir|الجازر|Lakbah||18.08333|56.48333|Lakba
pickup_wusta|Al Jazir|الجازر|Hajlat Harad||18.48333|56.05|
pickup_wusta|Al Jazir|الجازر|Nimr||18.6856|55.95337|
''';
