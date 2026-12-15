# خطة تطوير شكل EGYAKIN على الديسكتوب

نسخة محلية من الـ Claude Doc الأصلي (2026-12-13، Mohamed Ibrahim)، بنفس المحتوى من غير لينكات. الكانفاس المذكور هنا موجود في `designs/`.

## الملخص

هنحسّن شكل التطبيق على الديسكتوب من غير ما نعيد بناء الشاشات. الـ cubits والـ API والموبايل هيفضلوا زي ما هما، وكل التغييرات بتشتغل على عرض 900px وأكبر بس.

- **المرحلة الأولى (Claude):** 4 حاجات بتأثر على التطبيق كله: الـ tokens ومكتبة widgets للديسكتوب، الإطار العام بالسايدبار، الأزرار وودجتس الأسئلة المشتركة، والهوم.
- **بعد المراجعة:** باقي الشاشات الأساسية بنفس الـ widgets: صفحة المريض، الفورم، قايمة المرضى، الـ community، والشات.
- **المرجع البصري:** `designs/` (الشكل الحالي جنب المقترح + شيت الـ components) و `DESIGN-NOTES.md`.

## الوضع اللي بدأنا منه

| الموجود | المكان | تأثيره |
|---|---|---|
| Breakpoints (600 / 840 / 1200) و `isWideWindow` | `lib/app/responsive/breakpoints.dart` | جاهز ونستخدمه |
| كل صفحة فوق الهوم كانت عمود في النص (520 / 680 / 800px) والسايدبار بيختفي | `lib/app/routes/route_layout.dart` و `responsive_page_frame.dart` | سبب شكل "الموبايل المتمدد" |
| السايدبار (NavigationRail) كان جوه تابات الهوم بس | `home_screen.dart` (`_HomeNavigationRail`) | طلع للإطار العام |
| ScreenUtil مثبّت على 360×640 وبيكبّر لحد 1.2 | `responsive_design_size.dart` و `main.dart` | `.w` و `.h` بتفضل مقاسات موبايل |
| ثيم الديسكتوب (density، snackbar، scrollbar) | `web_shell_theme.dart` | اتوسّع |

أرقام وقت الخطة: 64 صفحة في `lib/features/*/presentation/pages`، حوالي 3,500 `.w`/`.h`، 873 لون `Color(0x…)` مكتوب يدوي، 1,159 `fontSize` يدوي، 43 `ElevatedButton` و79 `TextFormField` مباشرة.

## قواعد لكل شغل الديسكتوب

1. **الموبايل ممنوع يتغير.** كل layout جديد بشرط `context.isDesktopLayout` (900px وأكبر). تحت كده الـ widget الحالي زي ما هو.
2. **نفس المنطق، شكل جديد بس.** مفيش تغيير في cubits أو use cases أو models أو API. الـ desktop widget بيقرا نفس الـ state وبينادي نفس الـ methods.
3. **مقاسات ثابتة على الديسكتوب.** مفيش `.w` ولا `.h` ولا `.sp` جوه widgets الديسكتوب. القيم من `AppTokens` بالبيكسل.
4. **مفيش ألوان مكتوبة يدوي في الكود الجديد.** من `AppTokens` (`context.tokens`) أو `Theme`، عشان الـ dark mode.
5. **الأزرار بعرض محتواها.** الزرار بعرض الكارت مسموح على الموبايل وفي الـ dialogs بس.
6. **قاعدة الأسئلة:** select فيه 2 أو 3 اختيارات = أزرار segmented، 4 أو أكتر = dropdown، multiple = chips.
7. **المرجع البصري هو الكانفاس** (`designs/`). أي component مش في الشيت يتضاف للشيت الأول قبل الكود.
8. **كل مرحلة commit واضح على `development`**، وليها screenshots ديسكتوب وموبايل قبل وبعد.

## المراحل 1 لحد 4 (اتنفذت)

1. **Tokens + مكتبة widgets:** `lib/app/constants/app_tokens.dart` و `lib/app/shared/widgets/desktop/` (AppButton، AppCard، AppPageHeader، AppTabs، AppStatusPill، AppKpiTile، AppDataTable، AppListRow، AppChoiceField، AppEmptyState) وصفحة `/dev/components` في debug بس.
2. **الإطار والسايدبار:** `desktop_app_shell.dart` و `desktop_sidebar.dart` حوالين الـ Navigator في `MaterialApp.builder`. مش بيظهر في صفحات الدخول (splash، welcome، sign in، register، onboarding، reset password). يوزر normal مالوش Home و Patients.
3. **الأزرار والحقول وودجتس الأسئلة:** `CustomElevatedButton`، `CustomOutlineButton`، `CustomTextFormField`، `BuildSelectValueQuestions`، `BuildMultipleValueQuestions`، `BuildStringValueQuestions`، `ProfessionalSubmitButton`؛ والأسئلة في جريد عمودين في إضافة مريض وتفاصيل السكشن.
4. **الهوم:** `lib/features/home/presentation/widgets/desktop/` من بيانات `/homeNew` الحالية. "Oldest waiting" و "Possible duplicate" اتشالوا لإن مفيش بيانات.

## الشاشات بعد كده (اتنفذت في batches 1 لحد 4)

صفحة المريض، فورم إضافة مريض، قايمة المرضى، الـ Community، الشات، الإشعارات، البروفايل، الاستشارات، الـ outcome، حاسبة GFR، البحث، الإعدادات، بروفايل دكتور تاني، الجروبات، المرضى المعلّمين، فورمات الحساب. التفاصيل في `BATCHES-HANDOFF.md`.

## طريقة الشغل

- local على ماك محمد، على فرع `development` مباشرة، من غير PRs. مفيش push غير لما محمد يطلب.
- commit message بيوصف التغيير بوضوح، author `Mohamed Ibrahim <32494528+mohamedco96@users.noreply.github.com>`، من غير Co-Authored-By ولا أي ذكر للـ AI.
- تشغيل محلي: `fvm spawn 3.47.5 run -d chrome --web-port 5000 --web-browser-flag "--disable-web-security"`.
- Screenshots على 1440 و 1024 و 390، light و dark.
- بعد الموافقة: `scripts/deploy_web.sh dev` وتجربة على https://app-dev.egyakin.com.
- `flutter analyze` والـ tests لازم تعدي.

| الخطر | الحل |
|---|---|
| الموبايل يتغيّر من غير قصد | كل تغيير جوه `isDesktopLayout`، و screenshot للموبايل قبل وبعد |
| العربي (RTL) | `start` و `end` بدل شمال ويمين، ونجرب بالعربي |
| Dark mode | كل الألوان من `AppTokens` بنسختين |
| التطبيق بيكلم production لما يتشغل محليًا | اللينك مكتوب في `api_services.g.dart`. غيّره مؤقتًا لـ test قبل التشغيل، وما تعملوش commit |

## قرارات محمد (13 ديسمبر)

- شكل الديسكتوب لأي شاشة عرضها 900px أو أكتر، ويب أو تابلت أفقي.
- مفيش أي تغيير في الباك اند. كل حاجة في التطبيق تفضل موجودة بشكل يناسب الديسكتوب.
