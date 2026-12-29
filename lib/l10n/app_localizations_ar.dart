// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'هاتلي';

  @override
  String get splashTagline => 'قائمة تسوق العائلة لحظة بلحظة';

  @override
  String get loadingWorkspace => 'جاري تحميل مساحة العائلة...';

  @override
  String get loadingLists => 'جاري تحميل قوائم العائلة...';

  @override
  String get preparingWorkspace => 'جاري تجهيز مساحة التسوق المشتركة';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get error => 'خطأ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get save => 'حفظ';

  @override
  String get undo => 'تراجع';

  @override
  String get close => 'إغلاق';

  @override
  String get delete => 'حذف';

  @override
  String get remove => 'إزالة';

  @override
  String get update => 'تحديث';

  @override
  String get allFamily => 'كل العائلة';

  @override
  String subgroupLabel(String name) {
    return 'مجموعة $name';
  }

  @override
  String get unassigned => 'غير محدد';

  @override
  String get unassignedNone => 'غير محدد / بدون مجموعة';

  @override
  String get general => 'عام';

  @override
  String get owner => 'المالك';

  @override
  String get shopper => 'متسوق';

  @override
  String get admin => 'مدير';

  @override
  String get userFallback => 'مستخدم';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navCreate => 'إنشاء';

  @override
  String get navHistory => 'السجل';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String navTabSemantics(String label) {
    return 'تبويب $label';
  }

  @override
  String get loginSubtitle => 'قوائم تسوق مشتركة للعائلة';

  @override
  String get signIn => 'دخول';

  @override
  String get signUp => 'حساب جديد';

  @override
  String get signInTabLabel => 'تبويب تسجيل الدخول';

  @override
  String get signUpTabLabel => 'تبويب إنشاء حساب';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get enterFullName => 'من فضلك أدخل اسمك الكامل';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get enterEmail => 'من فضلك أدخل بريدك الإلكتروني';

  @override
  String get enterValidEmail => 'من فضلك أدخل بريداً إلكترونياً صحيحاً';

  @override
  String get password => 'كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get enterPassword => 'من فضلك أدخل كلمة المرور';

  @override
  String get passwordMinLength => 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get authUnexpectedError => 'حدث خطأ غير متوقع. حاول مرة أخرى.';

  @override
  String get authInvalidCredential =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authEmailInUse => 'يوجد حساب مسجل بهذا البريد الإلكتروني بالفعل.';

  @override
  String get authWeakPassword => 'كلمة المرور ضعيفة. استخدم 6 أحرف على الأقل.';

  @override
  String get welcomeToHatly => 'أهلاً بك في هاتلي';

  @override
  String get setupSubtitle => 'قوائم مشتريات العائلة محدثة لحظياً.';

  @override
  String get firestoreDisabledNotice =>
      'تنبيه: يرجى تفعيل قاعدة بيانات Cloud Firestore من لوحة Firebase.';

  @override
  String requestSentTitle(String name) {
    return 'تم إرسال الطلب إلى \"$name\"';
  }

  @override
  String get requestSentBody =>
      'تم إرسال طلب الانضمام بنجاح. اطلب من مالك العائلة فتح هاتلي والموافقة على طلبك.';

  @override
  String get createHousehold => 'إنشاء عائلة';

  @override
  String get joinHousehold => 'الانضمام لعائلة';

  @override
  String get createHouseholdTabLabel => 'تبويب إنشاء عائلة';

  @override
  String get joinHouseholdTabLabel => 'تبويب الانضمام لعائلة';

  @override
  String get createNewHousehold => 'إنشاء مجموعة عائلة جديدة';

  @override
  String get createHouseholdDesc =>
      'أنشئ مجموعة عائلتك واحصل على رمز دعوة من 8 أحرف لمشاركته.';

  @override
  String get familyName => 'اسم العائلة';

  @override
  String get familyNameHint => 'مثال: عائلة أحمد';

  @override
  String get enterFamilyName => 'من فضلك أدخل اسم العائلة';

  @override
  String get joinExistingHousehold => 'الانضمام إلى عائلة موجودة';

  @override
  String get joinHouseholdDesc =>
      'أدخل رمز الدعوة المكون من 8 أحرف (مثال: HAT-9X82-K4) من مدير العائلة.';

  @override
  String get inviteCode => 'رمز الدعوة';

  @override
  String get inviteCodeUpper => 'رمز الدعوة';

  @override
  String get inviteCodeHint => 'HAT-XXXX-XX';

  @override
  String get enterInviteCode => 'من فضلك أدخل رمز الدعوة';

  @override
  String get requestJoin => 'إرسال طلب انضمام';

  @override
  String get familyGroupUpper => 'مجموعة العائلة';

  @override
  String get activeShoppingListsUpper => 'قوائم التسوق النشطة';

  @override
  String get inviteCodeCopied => 'تم نسخ رمز الدعوة!';

  @override
  String get inviteCodeCopiedClipboard => 'تم نسخ رمز الدعوة إلى الحافظة!';

  @override
  String copyInviteCodeLabel(String code) {
    return 'نسخ رمز الدعوة $code';
  }

  @override
  String errorLoadingLists(String err) {
    return 'خطأ في تحميل القوائم: $err';
  }

  @override
  String get noActiveLists => 'لا توجد قوائم تسوق نشطة';

  @override
  String get noActiveListsOwner =>
      'اضغط على تبويب \"إنشاء\" بالأسفل لإضافة قائمة جديدة لعائلتك.';

  @override
  String get noActiveListsShopper =>
      'بانتظار قيام مالك العائلة بإنشاء قائمة تسوق.';

  @override
  String get deleteList => 'حذف القائمة';

  @override
  String deleteListConfirm(String title) {
    return 'هل أنت متأكد من حذف \"$title\"؟ سيتم حذف القائمة نهائياً لجميع أفراد العائلة.';
  }

  @override
  String listDeleted(String title) {
    return 'تم حذف قائمة \"$title\"';
  }

  @override
  String assignedToTap(String name) {
    return 'مخصصة إلى $name. اضغط للتغيير.';
  }

  @override
  String assignedToLabel(String name) {
    return 'مخصصة إلى $name';
  }

  @override
  String itemsBoughtProgress(int bought, int total) {
    return 'تم شراء $bought من $total';
  }

  @override
  String itemsBoughtShort(int bought, int total) {
    return '$bought من $total تم شراؤها';
  }

  @override
  String get listProgressLabel => 'تقدم قائمة التسوق';

  @override
  String listProgressValue(int percent) {
    return 'اكتمل $percent بالمئة';
  }

  @override
  String get createListHeader => 'إنشاء قائمة';

  @override
  String get listDetailsUpper => 'تفاصيل القائمة';

  @override
  String get listTitleHint => 'عنوان القائمة أو اسم المتجر';

  @override
  String get enterListTitle => 'من فضلك أدخل عنوان القائمة';

  @override
  String get assignToUpper => 'تخصيص إلى';

  @override
  String get loadingMembers => 'جاري تحميل أفراد العائلة...';

  @override
  String get membersLoadFallback =>
      'تعذر تحميل الأفراد. تم التعيين لكل العائلة.';

  @override
  String get quickAddUpper => 'إضافة سريعة';

  @override
  String get typeItemHint => 'اكتب الصنف (مثال: 2 كيلو طماطم)';

  @override
  String get attachReferencePhoto => 'إرفاق صورة مرجعية';

  @override
  String get addItemToList => 'إضافة الصنف للقائمة';

  @override
  String get photoAttached => 'تم إرفاق صورة';

  @override
  String get photoAttachedToItem => 'تم إرفاق صورة للصنف';

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String get photo => 'صورة';

  @override
  String get pasteFromWhatsApp => 'لصق من واتساب / الملاحظات';

  @override
  String get parseBulkTitle => 'تحليل نص متعدد / واتساب';

  @override
  String get parseBulkDesc =>
      'الصق قائمة المشتريات أو رسالة واتساب بالأسفل، وسيقوم هاتلي باستخراج الأصناف وتصنيفها تلقائياً:';

  @override
  String get parseBulkHint =>
      '1. 2 كيلو طماطم\n2. بنادول كولد آند فلو\n- 6 كرواسون طازج';

  @override
  String get parseAndAddItems => 'تحليل وإضافة الأصناف';

  @override
  String get itemsTitle => 'الأصناف';

  @override
  String itemsCount(int count) {
    return '$count صنف';
  }

  @override
  String get noItemsAddedYet =>
      'لم تُضف أصناف بعد. اكتب صنفاً بالأعلى أو الصق من واتساب.';

  @override
  String deleteItemTooltip(String name) {
    return 'حذف \"$name\"';
  }

  @override
  String removeItemTooltip(String name) {
    return 'إزالة الصنف \"$name\"';
  }

  @override
  String get addAtLeastOneItem => 'أضف صنفاً واحداً على الأقل للقائمة';

  @override
  String errorCreatingList(String err) {
    return 'خطأ في إنشاء القائمة: $err';
  }

  @override
  String get listCreatedSuccess => 'تم إنشاء قائمة التسوق بنجاح!';

  @override
  String get createAndSendList => 'إنشاء وإرسال القائمة';

  @override
  String get attachPhotoSheetTitle => 'إرفاق صورة مرجعية للصنف';

  @override
  String get attachPhotoSheetSubtitle =>
      'سيرى المتسوق هذه الصورة عند شراء الصنف';

  @override
  String get takePhotoCamera => 'التقاط صورة (الكاميرا)';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String categoryLabel(String name) {
    return 'فئة $name';
  }

  @override
  String get listNotFoundTitle => 'القائمة غير موجودة';

  @override
  String get listNotFoundBody => 'لم يتم العثور على قائمة التسوق';

  @override
  String get realTimeMonitoring => 'متابعة مباشرة';

  @override
  String liveProgressPercent(int percent) {
    return 'التقدم المباشر: $percent%';
  }

  @override
  String itemAddedToList(String name) {
    return 'تمت إضافة \"$name\" إلى القائمة';
  }

  @override
  String itemRemoved(String name) {
    return 'تمت إزالة الصنف \"$name\"';
  }

  @override
  String listUpdatedSent(String name) {
    return 'تم تحديث القائمة وإرسال إشعار إلى $name';
  }

  @override
  String get addItemLiveHint => 'أضف صنفاً للقائمة مباشرة...';

  @override
  String get tripFinished => 'اكتملت جولة التسوق! نُقلت القائمة للسجل.';

  @override
  String get finishShoppingBtn => 'إنهاء التسوق وأرشفة القائمة';

  @override
  String markAsPending(String name) {
    return 'تحديد $name كغير مشترى';
  }

  @override
  String markAsBought(String name) {
    return 'تحديد $name كمُشترى';
  }

  @override
  String notePrefix(String note) {
    return 'ملاحظة: $note';
  }

  @override
  String viewPhotoOf(String name) {
    return 'عرض صورة $name';
  }

  @override
  String get reportOutOfStock => 'الإبلاغ عن نفاد الصنف';

  @override
  String outOfStockTitle(String name) {
    return 'غير متوفر: $name';
  }

  @override
  String get outOfStockDesc =>
      'أضف ملاحظة سريعة لمنشئ القائمة (مثل: نفد الصنف، تم شراء حجم أصغر...):';

  @override
  String get commentNoteLabel => 'تعليق / ملاحظة';

  @override
  String get commentNoteHint => 'مثال: متوفر عبوة 500 جم فقط...';

  @override
  String get flagOutOfStock => 'تحديد كغير متوفر';

  @override
  String get resetZoom => 'إعادة الضبط';

  @override
  String get zoomHint => 'قرّب بالإصبعين للتكبير / اسحب للتحريك';

  @override
  String get historyHeader => 'السجل والأرشيف';

  @override
  String get noActiveHousehold => 'لا توجد مجموعة عائلة نشطة';

  @override
  String errorLoadingHistory(String err) {
    return 'خطأ في تحميل السجل: $err';
  }

  @override
  String get noCompletedLists => 'لا توجد قوائم مكتملة بعد';

  @override
  String get noCompletedListsOwner =>
      'عند اكتمال جولات التسوق ستظهر هنا لإعادة طلبها بضغطة واحدة.';

  @override
  String get noCompletedListsShopper =>
      'عند اكتمال جولات التسوق ستظهر هنا في سجل رحلاتك.';

  @override
  String get completedBadge => 'مكتملة';

  @override
  String historyListMeta(int count, String date) {
    return '$count صنف • اكتملت في $date';
  }

  @override
  String historyDialogMeta(String name, int count) {
    return 'مخصصة إلى: $name • $count صنف';
  }

  @override
  String get deleteHistoryTitle => 'حذف قائمة من السجل';

  @override
  String deleteHistoryConfirm(String title) {
    return 'هل أنت متأكد من حذف \"$title\" من السجل؟ لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String historyListDeleted(String title) {
    return 'تم حذف \"$title\" من السجل';
  }

  @override
  String get reorderSuffix => '(إعادة طلب)';

  @override
  String get listDuplicatedSent => 'تم نسخ القائمة وإعادة إرسالها!';

  @override
  String get duplicateAndResend => 'نسخ وإعادة إرسال القائمة';

  @override
  String reassignTitle(String title) {
    return 'إعادة تعيين القائمة: $title';
  }

  @override
  String get reassignDesc => 'اختر مستلماً جديداً أو مجموعة فرعية:';

  @override
  String get saveAndNotify => 'حفظ وإرسال إشعار';

  @override
  String listReassigned(String name) {
    return 'تمت إعادة تعيين القائمة إلى $name!';
  }

  @override
  String get settingsHeader => 'الإعدادات';

  @override
  String get myProfileUpper => 'إعدادات حسابي';

  @override
  String get displayName => 'الاسم المعروض';

  @override
  String get yourNameHint => 'اسمك';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي بنجاح!';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get languageSubtitle => 'التبديل بين الإنجليزية والعربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get storeCategoriesUpper => 'فئات المتاجر';

  @override
  String get addCategory => 'إضافة فئة';

  @override
  String editCategoryTooltip(String name) {
    return 'تعديل فئة \"$name\"';
  }

  @override
  String deleteCategoryTooltip(String name) {
    return 'حذف فئة \"$name\"';
  }

  @override
  String get familyGroupManagementUpper => 'إدارة مجموعة العائلة';

  @override
  String get familySubgroupsUpper => 'المجموعات الفرعية';

  @override
  String get addGroup => 'إضافة مجموعة';

  @override
  String deleteSubgroupTooltip(String name) {
    return 'حذف مجموعة $name';
  }

  @override
  String get removeSubgroupTitle => 'إزالة المجموعة';

  @override
  String removeSubgroupConfirm(String name) {
    return 'هل تريد إزالة \"مجموعة $name\"؟ سيصبح أعضاؤها غير محددين.';
  }

  @override
  String get pendingJoinRequests => 'طلبات الانضمام المعلقة';

  @override
  String pendingNewCount(int count) {
    return '$count جديد';
  }

  @override
  String get approvedFamilyMembers => 'أفراد العائلة المعتمدون';

  @override
  String errorLoadingMembers(String err) {
    return 'خطأ في تحميل الأفراد: $err';
  }

  @override
  String get addNewSubgroupTitle => 'إضافة مجموعة فرعية جديدة';

  @override
  String get subgroupNameLabel => 'اسم المجموعة';

  @override
  String get subgroupNameHint => 'مثال: الأبناء، الأولاد، الآباء...';

  @override
  String get addSubgroupBtn => 'إضافة المجموعة';

  @override
  String editCategoryTitle(String name) {
    return 'تعديل الفئة: $name';
  }

  @override
  String get addStoreCategoryTitle => 'إضافة فئة متجر';

  @override
  String get categoryNameLabel => 'اسم الفئة';

  @override
  String get categoryNameHint => 'مثال: حيوانات، سناكس، أطفال...';

  @override
  String get categoryColorLabel => 'لون الفئة:';

  @override
  String get chooseCategoryColorLabel => 'اختر لون الفئة:';

  @override
  String get categoryIconLabel => 'أيقونة الفئة:';

  @override
  String get chooseCategoryIconLabel => 'اختر أيقونة الفئة:';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get saveCategory => 'حفظ الفئة';

  @override
  String assignSubgroupTitle(String name) {
    return 'تعيين مجموعة: $name';
  }

  @override
  String get createNewSubgroup => 'إنشاء مجموعة جديدة';

  @override
  String get newSubgroupNameLabel => 'اسم المجموعة الجديدة';

  @override
  String get newSubgroupNameHint => 'مثال: البنات، السائقين، الأطفال...';

  @override
  String get saveAssignment => 'حفظ التعيين';

  @override
  String get themeSectionTitle => 'المظهر والألوان (10 ثيمات)';

  @override
  String get themeModeDark => 'داكن';

  @override
  String get themeModeLight => 'فاتح';

  @override
  String themeActiveLabel(String emoji, String name) {
    return 'الحالي: $emoji $name';
  }

  @override
  String get themeSectionDesc =>
      'اضغط على أي مظهر بالأسفل لتجربة الألوان مباشرة على التطبيق بالكامل:';

  @override
  String switchThemeLabel(String name) {
    return 'التبديل إلى مظهر $name';
  }

  @override
  String themeSwitched(String emoji, String name) {
    return 'تم التبديل إلى $emoji $name';
  }

  @override
  String get catSupermarket => 'سوبرماركت';

  @override
  String get catPharmacy => 'صيدلية';

  @override
  String get catBakery => 'مخبز';

  @override
  String get catButcher => 'جزارة';

  @override
  String get catOther => 'أخرى';

  @override
  String get themeEmeraldSlateName => 'زمردي داكن';

  @override
  String get themeEmeraldSlateSub => 'أنيق وعصري';

  @override
  String get themeCyberVioletName => 'بنفسجي رقمي';

  @override
  String get themeCyberVioletSub => 'نيون مستقبلي';

  @override
  String get themeOceanicDeepName => 'أعماق المحيط';

  @override
  String get themeOceanicDeepSub => 'سماوي مضيء';

  @override
  String get themeSunsetMirageName => 'سراب الغروب';

  @override
  String get themeSunsetMirageSub => 'كهرماني دافئ';

  @override
  String get themeObsidianAmoledName => 'أسود أموليد';

  @override
  String get themeObsidianAmoledSub => 'أسود نقي وزمردي';

  @override
  String get themeNeonSakuraName => 'ساكورا نيون';

  @override
  String get themeNeonSakuraSub => 'وردي حيوي';

  @override
  String get themeMatchaForestName => 'غابة ماتشا';

  @override
  String get themeMatchaForestSub => 'أخضر هادئ وطبيعي';

  @override
  String get themeTokyoCrimsonName => 'قرمزي طوكيو';

  @override
  String get themeTokyoCrimsonSub => 'أحمر مخملي ومرجاني';

  @override
  String get themeRoyalSovereignName => 'ملكي ذهبي';

  @override
  String get themeRoyalSovereignSub => 'ذهبي وبنفسجي داكن';

  @override
  String get themeNordicGlacierName => 'جليد الشمال';

  @override
  String get themeNordicGlacierSub => 'أزرق جليدي هادئ';

  @override
  String get appUpdatesTitle => 'تحديثات التطبيق';

  @override
  String currentVersionLabel(String version) {
    return 'الإصدار الحالي: v$version';
  }

  @override
  String get checkForUpdates => 'التحقق من التحديثات';

  @override
  String get checkingForUpdates => 'جاري التحقق...';

  @override
  String upToDateMessage(String version) {
    return 'أنت تستخدم أحدث إصدار (v$version)';
  }

  @override
  String get updateCheckFailed =>
      'تعذر التحقق من التحديثات. تحقق من اتصالك بالإنترنت.';

  @override
  String get updateAvailableTitle => 'تحديث جديد متاح';

  @override
  String updateVersionSummary(String current, String latest) {
    return 'v$current → v$latest';
  }

  @override
  String get updateNow => 'تحديث الآن';

  @override
  String get updateLater => 'لاحقاً';

  @override
  String downloadingUpdate(int percent) {
    return 'جاري تحميل التحديث... $percent%';
  }

  @override
  String get downloadingUpdateIndeterminate => 'جاري تحميل التحديث...';

  @override
  String get updateInstallPermissionHint =>
      'اسمح لتطبيق هاتلي بتثبيت التحديثات من إعدادات أندرويد، ثم اضغط تحديث الآن مرة أخرى.';

  @override
  String get updateDownloadFailed => 'فشل التحميل. حاول مرة أخرى.';

  @override
  String get syncingChanges => 'جاري المزامنة…';

  @override
  String get draftListsUpper => 'المسودات';

  @override
  String get draftUnassigned => 'مسودة (غير مُعينة)';

  @override
  String get saveAsDraft => 'حفظ كمسودة';

  @override
  String get draftSavedSuccess => 'تم الحفظ في المسودات!';

  @override
  String get assignAndSend => 'تعيين وإرسال';

  @override
  String assignDraftTitle(String title) {
    return 'إرسال المسودة: $title';
  }

  @override
  String get assignDraftDesc => 'اختر من سيستلم قائمة التسوق:';

  @override
  String draftSentSuccess(String name) {
    return 'تم إرسال القائمة إلى $name!';
  }

  @override
  String get editItemTitle => 'تعديل الصنف';

  @override
  String get itemNameLabel => 'اسم الصنف';

  @override
  String get removePhotoBtn => 'حذف الصورة';

  @override
  String get itemUpdated => 'تم تحديث الصنف';

  @override
  String editItemTooltip(String name) {
    return 'تعديل $name';
  }

  @override
  String get keepKeyboardOpenTitle => 'إبقاء لوحة المفاتيح مفتوحة';

  @override
  String get keepKeyboardOpenSubtitle =>
      'الاستعداد لكتابة الصنف التالي مباشرة بعد الإضافة';

  @override
  String get addMultiplePhotos => 'إضافة صور';

  @override
  String get addMultiplePhotosTile => 'إضافة عدة صور';

  @override
  String get addMultiplePhotosSubtitle =>
      'اختر حتى 15 صورة — كل صورة تصبح صنفاً';

  @override
  String photoItemLabel(int number) {
    return 'صورة #$number';
  }

  @override
  String get photoItemFallback => 'صنف بصورة';

  @override
  String get optionalItemNameHint => 'اسم الصنف (اختياري)';

  @override
  String photosAddedCount(int count) {
    return 'تمت إضافة $count أصناف بالصور';
  }

  @override
  String photosPartialUpload(int added, int failed) {
    return 'تمت إضافة $added صور (فشل $failed)';
  }

  @override
  String get photosUploadFailed => 'تعذر رفع الصور. تحقق من الاتصال بالإنترنت.';
}
