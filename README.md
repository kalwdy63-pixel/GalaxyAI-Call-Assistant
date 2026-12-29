# Galaxy AI Call Assistant (com.smartcall.assistant)

## 1. ملخص مراجعة المشروع وهيكله
يضم هذا المشروع **17 ملف Kotlin كاملة** متطابقة الأسماء مع الكلاسات وبدون أكواد وهمية أو ملفات فارغة:
- MainActivity.kt (واجهة الإعدادات One UI، اختيار مدة الرد، صوت رجالي/نسائي، اللغة، السرعة، التصفية، عدم الإزعاج، الحظر، السجل، طلب الصلاحيات ودور الاتصال)
- InCallActivity.kt (واجهة المكالمات البديلة الرسمية مع زر Call Assist ونافذة الأوضاع الأربعة وText Call وموافقة حفظ السجل)
- InCallService.kt (الربط الرسمي مع android.telecom.InCallService لالتقاط كائن Call وتنفيذ الرد والإنهاء)
- CallAssistantService.kt (الخدمة الأمامية Foreground Service التي تنسق المؤقت والمساعد الصوتي وحفظ السجل)
- CallScreeningService.kt (فحص المكالمات وحظر القائمة السوداء قبل الرنين)
- CallStateManager.kt (مزامنة الحالة الحية والمحادثة بين الخدمات والواجهات عبر StateFlow)
- IncomingCallManager.kt (قواعد القرار: الحظر، عدم الإزعاج، الجدول الزمني، الكل/المسجلين/غير المسجلين/القائمة البيضاء)
- AutoAnswerManager.kt (مؤقت العد التنازلي الدقيق 2/5/10/15 ثانية مع الإلغاء الفوري)
- VoiceAssistantManager.kt (إدارة أوضاع Call Screening وAuto Answer Voice وText Call مع حماية ضد التكرار عند فشل الميكروفون)
- SpeechToTextManager.kt (تحويل كلام المتصل إلى نص عربي/إنجليزي عبر SpeechRecognizer)
- TextToSpeechManager.kt (تحويل الردود إلى صوت طبيعي مع اختيار صوت رجالي/نسائي وضبط السرعة والنبرة)
- GeminiAssistantManager.kt (اتصال HTTPS آمن بخادم الوسيط Proxy بدون أي مفاتيح API داخل APK)
- AudioManager.kt (توجيه الصوت للسماعة/البلوتوث/مكبر الصوت مع توثيق قيود قناة Uplink TX)
- ContactsManager.kt (البحث الآمن في جهات الاتصال)
- CallHistoryManager.kt (تخزين السجل محلياً بتشفير AES-256 عبر EncryptedSharedPreferences)
- SettingsManager.kt (حفظ كافة الإعدادات والموافقات والقوائم)
- NotificationManager.kt (قناة إشعارات المكالمات مع FullScreenIntent لإيقاظ InCallActivity فوق قفل الشاشة)

## 2. ملاحظات مهمة حول النزاهة التقنية وقيود Android
- **تعديل واجهة Samsung Phone الأصلية**: لا يسمح نظام Android للتطبيقات العادية بتعديل واجهة تطبيق سامسونج المغلق دون صلاحيات نظام أو دعم OEM رسمي. لذلك يعتمد التطبيق رسمياً على واجهة المكالمات البديلة **InCallActivity** عبر **InCallService** بعد منح التطبيق دور **ROLE_DIALER**.
- **حقن صوت TTS في خط الإرسال الخلوي (Uplink TX)**: على الأجهزة غير الروت، يمنع Android معظم التطبيقات العادية من حقن صوت رقمي مباشرة في مسار ميكروفون المكالمة الخلوية للطرف الآخر؛ لذلك يعتمد التطبيق على مكبر الصوت/وضع الاتصال أو دعم الشركة المصنعة (OEM API).
- **ملف gradle-wrapper.jar**: هو ملف ثنائي لا يُولَّد نصياً؛ يشتمل المشروع على gradlew وgradlew.bat وgradle-wrapper.properties. عند فتح المجلد في Android Studio أو تشغيل GitHub Actions يتم البناء مباشرة بدون أي عائق.
- **حالة البناء داخل المتصفح**: بيئة الويب التي أنشأت هذا الأرشيف لا تحتوي على Java/Android SDK/Gradle، لذلك يجب تنفيذ Build الفعلي عبر Android Studio أو GitHub Actions كما هو موضح أدناه.

## 3. الصلاحيات المطلوبة (قياسية ومتاحة للتطبيقات العادية فقط)
- ANSWER_PHONE_CALLS وREAD_PHONE_STATE وREAD_CALL_LOG: لاكتشاف المكالمة والرد التلقائي وتحديد رقم المتصل.
- ROLE_DIALER (دور الاتصال الافتراضي): إلزامي لتشغيل InCallService وعرض InCallActivity.
- ROLE_CALL_SCREENING (دور فحص المكالمات): لفحص وحظر الأرقام قبل الرنين.
- READ_CONTACTS: للتمييز بين الأرقام المسجلة وغير المسجلة وإظهار اسم المتصل.
- RECORD_AUDIO: لالتقاط كلام المتصل وتحويله إلى نص (STT).
- BLUETOOTH_CONNECT (Android 12+): للكشف عن سماعات البلوتوث مثل Galaxy Buds.
- POST_NOTIFICATIONS (Android 13+) وUSE_FULL_SCREEN_INTENT: لعرض شاشة المكالمة وإشعار العد التنازلي فوق القفل.
- FOREGROUND_SERVICE_PHONE_CALL وREQUEST_IGNORE_BATTERY_OPTIMIZATIONS: لاستمرار الخدمة في الخلفية على أجهزة Samsung.

## 4. خطوات بناء APK والتثبيت على هاتف Samsung Galaxy
### الطريقة أ — عبر Android Studio (الكمبيوتر)
1. فك ضغط ملف GalaxyAICallAssistant-AndroidStudio.zip.
2. افتح المجلد في Android Studio (Ladybug / Meerkat أو أحدث) مع JDK 17 وAndroid SDK 35.
3. (اختياري) ضع ملفات الصوت السبعة WAV المولدة من تبويب «المساعد الصوتي» داخل app/src/main/res/raw/.
4. حدّث AI_PROXY_BASE_URL في app/build.gradle.kts برابط خادمك الذي يستضيف /api/ai/respond.
5. اضغط Sync Project with Gradle Files ثم: Build > Build Bundle(s) / APK(s) > Build APK(s).
6. انقل ملف app/build/outputs/apk/debug/app-debug.apk إلى هاتف Samsung وثبّته.

### الطريقة ب — عبر GitHub Actions (سحابياً)
1. أنشئ مستودع GitHub جديداً وارفع محتويات ملف ZIP (بما فيها .github/workflows/build-apk.yml).
2. افتح تبويب Actions وانتظر انتهاء مهمة Build Galaxy AI Call Assistant APK.
3. نزّل ملف GalaxyAICallAssistant-debug-apk من قسم Artifacts وثبّته على هاتفك.

### إعداد الهاتف بعد التثبيت
1. افتح Galaxy AI Call Assistant وامنح جميع الصلاحيات المطلوبة.
2. اضغط «تعيين كتطبيق اتصال افتراضي (ROLE_DIALER)» ثم «دور فحص المكالمات (ROLE_CALL_SCREENING)».
3. اذهب إلى: الإعدادات > التطبيقات > Galaxy AI Call Assistant > البطارية > اختر «غير مقيّد».
