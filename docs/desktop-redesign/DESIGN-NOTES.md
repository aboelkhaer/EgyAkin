# Design notes from the canvas (Arabic, as approved by Mohamed)
Each note sits next to its design board in `designs/`. `issues-*` = problems with the old screen, `changes-*` = what the approved design changes.

## issues

مشاكل الشكل الحالي على الديسكتوب

1. السايدبار فيه 5 عناصر بس وفاضي، والإشعارات والأدوات مش فيه.
2. أهم حاجة (المرضى) بتظهر بعد ~1200px سكرول.
3. كروت المرضى بتاعة الموبايل (ارتفاع الكارت ~250px وزرارين بعرض كامل) بدل جدول.
4. أزرار بنفسجي بعرض كامل في كل مكان (Resume / Outcome / Add comment) فالصفحة كلها بتصرخ.
5. العمود اليمين بيخلص بدري والشمال طويل جدًا، فيه فراغ كبير.
6. Drafts و Outcomes و Consultations تلات أقسام منفصلة لنفس الفكرة: حاجات مستنياك.
7. على شاشة 1920 المحتوى في النص وجنبه فراغ كبير.

## changes

إيه اللي اتغير في المقترح

1. سايدبار كامل: زرار New patient، كل التابات بعدّاداتها، الأدوات، وكارت الدكتور تحت.
2. هيدر واحد: تحية + بحث بـ Ctrl K + إشعارات.
3. 4 أرقام فوق، منهم Pending outcomes باللون البرتقالي لإنه شغل مطلوب.
4. قائمة واحدة "Needs your attention" بتجمع المسودات والـ outcomes والاستشارات، بفلاتر، وكل صف بزرار صغير.
5. المرضى جدول: eGFR ملوّن بالشدة مع الاتجاه، الحالة، آخر تحديث، والأكشنز كلينكات.
6. العمود اليمين: This week، Network insights ببارات، والاستشارات المستنية.
7. نفس الألوان والخط بتوع التطبيق (#6b47e6)، ومتجاوب: تحت 900px بيرجع عمود واحد.

## issues-community

مشاكل الـ Community الحالية

1. الفيد عمود واحد في النص (~800px) وجنبه فراغ كبير يمين وشمال.
2. الهيدر البنفسجي والتابات واخدين مساحة كبيرة فوق.
3. Trending و Groups تابات منفصلة، مفيش حاجة منهم ظاهرة وأنت بتقرا الفيد.
4. خانة كتابة البوست صغيرة ومفيهاش اختصارات (صورة، تصويت، حالة).
5. التصويت مقفول على اختيارين و"See more".

## changes-community

المقترح للـ Community

1. نفس السايدبار بتاع الهوم في كل الصفحات.
2. تابات خفيفة تحت العنوان بدل الهيدر الكبير، وزودت Saved.
3. خانة بوست أكبر بأزرار: Photo، Poll، Share a case، Hashtag.
4. الفيد بعرض مريح للقراية (720px max).
5. عمود يمين: الهاشتاجات الترند، جروباتك، المحفوظات.
6. التصويت بيبان كله ببارات النسب مباشرة.

## issues-patient

مشاكل صفحة المريض الحالية

1. الصفحة عمود 800px والسايدبار بيختفي.
2. السكاشن (أهم حاجة) بتبدأ بعد ~930px سكرول، تحت الـ GFR والاستشارة والكومنتات.
3. كارت MDRD مقصوص من اليمين.
4. كل سكشن بيفتح صفحة جديدة، فالدكتور رايح جاي.
5. Delete جنب Final Submit بنفس الحجم في الفوتر، وده خطر.

## changes-patient

المقترح لصفحة المريض

1. هيدر للمريض: الاسم، البيانات، الحالة، والأكشنز (Ask a doctor، Ask AI، Case chat، Mark).
2. Delete راح في قايمة •••، و Final submit مقفول لحد ما السكاشن تخلص.
3. شمال: قايمة السكاشن الـ 8 بحالتها وشريط تقدم. دوس على سكشن يفتح في النص.
4. النص: السكشن نفسه بيتعدل في مكانه، حقول في عمودين، وحفظ تلقائي كمسودة.
5. يمين: جدول وظائف الكلى (3 معادلات × Current/Basal/Discharge) و BMI، الكومنتات بخانة كتابة، والاستشارة.

## issues-addpatient

مشاكل فورم إضافة مريض الحالي

1. كل سؤال في كارت لوحده بعرض 800px، فالفورم طويل جدًا (14 سؤال = سكرول كتير).
2. أسئلة Yes/No و Male/Female عاملة dropdown، يعني ضغطتين بدل ضغطة.
3. مفيش إحساس بالخطوات: مش واضح إن بعدها 7 سكاشن.
4. مفيش ملخص للحقول الإجبارية الناقصة.

## changes-addpatient

المقترح لفورم إضافة مريض

1. الأسئلة متقسمة مجموعات (Identity، Social، Medical) في جريد عمودين.
2. الاختيارات القليلة (Gender، Residency، DM، HTN) بقت أزرار، والـ multiple بقت chips.
3. شمال: الخطوات الـ 8، و Patient History هي الحالية.
4. يمين: عدّاد الحقول الإجبارية ولينك للناقص. وفكرة "Possible duplicate" محتاجة API جديد من الباك اند.
5. فوتر ثابت: Cancel، Save draft، Create patient and continue.
6. زرار Fill by voice with AI فوق زي ما هو في التطبيق.

## components

شيت الـ components

ده المرجع اللي كل الشاشات هتورث منه على الديسكتوب: الألوان، الخطوط، المسافات، الأزرار، الحقول، التابات، الكروت، صف الجدول، وأجزاء السايدبار.

المقاسات بالبيكسل الثابت، مش ScreenUtil. الموبايل مش بيتأثر.

قاعدة الأسئلة: select فيه 2 أو 3 اختيارات بيتعرض أزرار، و4 أو أكتر بيتعرض dropdown، والـ multiple بيتعرض chips.

## changes-patients

المقترح لقايمة المرضى

1. صفحة واحدة بتابات: My patients و All patients و Marked، بدل 3 صفحات منفصلة.
2. بحث، وزرار Filter بيفتح الفلتر الحالي كبانل جانبي، و Sort بنفس الحقول الموجودة.
3. الفلاتر المفعّلة بتظهر chips فوق الجدول، وتقدر تشيل أي واحد أو تعمل Reset.
4. جدول بدل الكروت: المريض، المستشفى، الدكتور، eGFR ملوّن بالاتجاه، تقدّم السكاشن، الحالة، آخر تحديث.
5. الأكشنز لينكات صغيرة: Resume للمسودة، Outcome للمكتمل، و Comment.
6. Export filtered بيظهر بس للي عنده الصلاحية دلوقتي، و Load more بنفس الـ paging الحالي.

مفيش أي حاجة محتاجة باك اند.

## changes-chats

المقترح للشات

1. المحادثات على الشمال والمحادثة مفتوحة على اليمين في نفس الصفحة، من غير ما تفتح صفحة جديدة.
2. بحث، وزرار + لمحادثة أو جروب جديد، وفلاتر All و Unread و Groups، و Archived تحت.
3. كل صف: الصورة مع نقطة الأونلاين، آخر رسالة، الوقت، وعدد الرسايل الجديدة.
4. هيدر المحادثة: الحالة، وبحث جوه الشات، والميديا، والـ info.
5. الرسالة المثبتة فوق، والردود والـ reactions والفويس نوت والكتابة زي ما هي في التطبيق.
6. خانة الكتابة: مرفقات، إيموجي، تسجيل صوت، وإرسال.

مفيش أي حاجة محتاجة باك اند.

## changes-notifications

الإشعارات

1. فلاتر فوق: All و Unread وحسب النوع (المرضى، الاستشارات، الكوميونيتي، الجروبات، الإنجازات). الفلترة على اللي اتحمّل بس، من غير API جديد.
2. Today و Recent زي التطبيق، وغير المقروء بخلفية بنفسجي فاتح ونقطة.
3. كل صف: الصورة، مين عمل إيه، الوقت، ونوع الإشعار.
4. الضغط على الصف بيفتح نفس الصفحة اللي بيفتحها الموبايل.

## changes-profile

البروفايل

1. كوفر وصورة واسم وتخصص وعلامة Verified، وزرار تغيير الصورة وتعديل البروفايل.
2. الأرقام في صف واحد: المرضى، السكور، البوستات، المحفوظ، المرضى المعلّمين. كل رقم بيفتح صفحته.
3. على الشمال: Account و Achievements و Consultations و Settings و Sign out.
4. على اليمين: تابات Patients و Posts و Saved.

## changes-settings

الإعدادات (More)

نفس العناصر ونفس الترتيب بتاع الموبايل، بس في عمودين كروت: General، Privacy and security، Preferences (الدارك مود)، Support، و Admin للأدمن بس.

## changes-consultations

الاستشارات

1. القايمة على الشمال (My consultations و Received، بحث، وفلتر Open و Closed) والتفاصيل على اليمين في نفس الصفحة.
2. التفاصيل: السؤال، الدكاترة، الردود، وخانة الرد تحت.
3. Add doctors بيفتح بانل جانبي بدل صفحة جديدة.
4. New consultation بيفتح نفس الـ flow بتاع اختيار الدكاترة.

## changes-outcome

الـ Outcome

1. نفس قواعد إضافة مريض: الأسئلة في عمودين، و2 أو 3 اختيارات أزرار، والـ multiple chips.
2. عدّاد للحقول المطلوبة، وفوتر ثابت فيه Cancel و Submit.
3. على اليمين كارت وظائف الكلى.
4. بعد الإرسال الصفحة بتعرض الإجابات للقراءة بس، زي الموبايل.

## changes-gfr

حاسبة الـ GFR

1. اختيار المعادلة فوق كأزرار (CKD-EPI و NKF و MDRD و Sobh)، والحقول بتتغير حسب المعادلة زي ما هي دلوقتي.
2. النتيجة في كارت جنب الفورم بدل الـ popup، مع الـ stage من G1 لـ G5.
3. الهيستوري جدول تحت، ومحفوظ على الجهاز زي ما هو.

## changes-search

البحث

1. خانة بحث كبيرة، و Ctrl K يفتحها من أي مكان.
2. فلاتر All و Patients و Doses.
3. النتايج مقسومة مرضى وجرعات. الجرعات تظهر بس لليوزر اللي عنده صلاحية، زي دلوقتي.

## components2

الجزء التاني من الـ components

1. الـ bottom sheets بتاعة التأكيد بتبقى Dialog في النص.
2. الفلاتر وإضافة الدكاترة والأعضاء بتبقى بانل جانبي.
3. قوايم الأكشنز (تعديل، حذف، ريبورت) بتبقى Menu جنب زرار ⋯.
4. الـ snackbar بيبقى toast تحت على الشمال.
5. اختيار التاريخ popover تحت الحقل.
6. عارض الصور، كارت البوست والتعليق، فقاعات الشات، وصفوف التحميل.

الموبايل بيفضل زي ما هو.

## Boards

| File | Title |
|---|---|
| `designs/Before.dc.html` | Current: home on web at 1440px (development branch) |
| `designs/Main.dc.html` | Proposed: desktop home |
| `designs/CommunityBefore.dc.html` | Current: Community on web at 1440px |
| `designs/Community.dc.html` | Proposed: desktop community |
| `designs/PatientBefore.dc.html` | Current: Patient sections on web at 1440px |
| `designs/Patient.dc.html` | Proposed: desktop patient sections |
| `designs/AddPatientBefore.dc.html` | Current: New patient form on web at 1440px |
| `designs/AddPatient.dc.html` | Proposed: desktop new patient form |
| `designs/Components.dc.html` | Desktop components (900px and wider) |
| `designs/Components2.dc.html` | Desktop components, part 2 (overlays, feedback, community, chat) |
| `designs/PatientsList.dc.html` | Proposed: desktop patients list |
| `designs/Chats.dc.html` | Proposed: desktop chats |
| `designs/Notifications.dc.html` | Proposed: desktop notifications |
| `designs/Profile.dc.html` | Proposed: desktop profile |
| `designs/Settings.dc.html` | Proposed: desktop settings |
| `designs/Consultations.dc.html` | Proposed: desktop consultations |
| `designs/Outcome.dc.html` | Proposed: desktop outcome |
| `designs/Gfr.dc.html` | Proposed: desktop GFR calculator |
| `designs/Search.dc.html` | Proposed: desktop search |
