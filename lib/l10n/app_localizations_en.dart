// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hatly';

  @override
  String get splashTagline => 'Real-Time Family Shopping';

  @override
  String get loadingWorkspace => 'Loading family workspace...';

  @override
  String get loadingLists => 'Loading your family lists...';

  @override
  String get preparingWorkspace =>
      'Preparing your collaborative shopping workspace';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get undo => 'Undo';

  @override
  String get close => 'Close';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get update => 'Update';

  @override
  String get allFamily => 'All Family';

  @override
  String subgroupLabel(String name) {
    return '$name Subgroup';
  }

  @override
  String get unassigned => 'Unassigned';

  @override
  String get unassignedNone => 'Unassigned / None';

  @override
  String get general => 'General';

  @override
  String get owner => 'Owner';

  @override
  String get shopper => 'Shopper';

  @override
  String get admin => 'Admin';

  @override
  String get userFallback => 'User';

  @override
  String get signOut => 'Sign Out';

  @override
  String get navHome => 'Home';

  @override
  String get navCreate => 'Create';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String navTabSemantics(String label) {
    return '$label tab';
  }

  @override
  String get loginSubtitle => 'Collaborative Family Shopping Lists';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get signInTabLabel => 'Sign In tab';

  @override
  String get signUpTabLabel => 'Sign Up tab';

  @override
  String get fullName => 'Full Name';

  @override
  String get enterFullName => 'Please enter your full name';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get enterEmail => 'Please enter your email';

  @override
  String get enterValidEmail => 'Please enter a valid email';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get enterPassword => 'Please enter your password';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get createAccount => 'Create Account';

  @override
  String get authUnexpectedError =>
      'An unexpected error occurred. Please try again.';

  @override
  String get authInvalidCredential =>
      'Incorrect email or password. Please try again.';

  @override
  String get authEmailInUse => 'An account already exists with this email.';

  @override
  String get authWeakPassword =>
      'Password is too weak. Please use at least 6 characters.';

  @override
  String get welcomeToHatly => 'Welcome to Hatly';

  @override
  String get setupSubtitle => 'Shared family grocery lists, updated live.';

  @override
  String get firestoreDisabledNotice =>
      'Notice: Please enable Cloud Firestore Database in Firebase Console.';

  @override
  String requestSentTitle(String name) {
    return 'Request Sent to \"$name\"';
  }

  @override
  String get requestSentBody =>
      'Your join request has been sent! Please ask the family owner to open Hatly and approve your request.';

  @override
  String get createHousehold => 'Create Household';

  @override
  String get joinHousehold => 'Join Household';

  @override
  String get createHouseholdTabLabel => 'Create Household tab';

  @override
  String get joinHouseholdTabLabel => 'Join Household tab';

  @override
  String get createNewHousehold => 'Create New Household';

  @override
  String get createHouseholdDesc =>
      'Create your family group and get a unique 8-character invite code to share.';

  @override
  String get familyName => 'Family Name';

  @override
  String get familyNameHint => 'e.g. The Smith Family';

  @override
  String get enterFamilyName => 'Please enter a family name';

  @override
  String get joinExistingHousehold => 'Join Existing Household';

  @override
  String get joinHouseholdDesc =>
      'Enter the 8-character invite code (e.g. HAT-9X82-K4) sent by your family Admin.';

  @override
  String get inviteCode => 'Invite Code';

  @override
  String get inviteCodeUpper => 'INVITE CODE';

  @override
  String get inviteCodeHint => 'HAT-XXXX-XX';

  @override
  String get enterInviteCode => 'Please enter the invite code';

  @override
  String get requestJoin => 'Request Join';

  @override
  String get familyGroupUpper => 'FAMILY GROUP';

  @override
  String get activeShoppingListsUpper => 'ACTIVE SHOPPING LISTS';

  @override
  String get inviteCodeCopied => 'Invite code copied!';

  @override
  String get inviteCodeCopiedClipboard => 'Invite code copied to clipboard!';

  @override
  String copyInviteCodeLabel(String code) {
    return 'Copy invite code $code';
  }

  @override
  String errorLoadingLists(String err) {
    return 'Error loading lists: $err';
  }

  @override
  String get noActiveLists => 'No active shopping lists';

  @override
  String get noActiveListsOwner =>
      'Tap the \"+\" tab below to create a new list for your family.';

  @override
  String get noActiveListsShopper =>
      'Waiting for the family owner to create a shopping list.';

  @override
  String get deleteList => 'Delete List';

  @override
  String deleteListConfirm(String title) {
    return 'Are you sure you want to delete \"$title\"? This list will be permanently removed for all family members.';
  }

  @override
  String listDeleted(String title) {
    return 'Shopping list \"$title\" deleted';
  }

  @override
  String assignedToTap(String name) {
    return 'Assigned to $name. Tap to change assignment.';
  }

  @override
  String assignedToLabel(String name) {
    return 'Assigned to $name';
  }

  @override
  String itemsBoughtProgress(int bought, int total) {
    return '$bought of $total items bought';
  }

  @override
  String itemsBoughtShort(int bought, int total) {
    return '$bought of $total bought';
  }

  @override
  String get listProgressLabel => 'Shopping list progress';

  @override
  String listProgressValue(int percent) {
    return '$percent percent completed';
  }

  @override
  String get createListHeader => 'Create List';

  @override
  String get listDetailsUpper => 'LIST DETAILS';

  @override
  String get listTitleHint => 'List Title or Store Name';

  @override
  String get enterListTitle => 'Please enter a list title';

  @override
  String get assignToUpper => 'ASSIGN TO';

  @override
  String get loadingMembers => 'Loading family members...';

  @override
  String get membersLoadFallback =>
      'Could not load members. Defaulting to All Family.';

  @override
  String get quickAddUpper => 'QUICK ADD';

  @override
  String get typeItemHint => 'Type item (e.g. 2kg Tomatoes)';

  @override
  String get attachReferencePhoto => 'Attach reference photo';

  @override
  String get addItemToList => 'Add item to list';

  @override
  String get photoAttached => 'Photo attached';

  @override
  String get photoAttachedToItem => 'Photo attached to item';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photo => 'Photo';

  @override
  String get pasteFromWhatsApp => 'Paste from WhatsApp / Notes';

  @override
  String get parseBulkTitle => 'Parse Bulk Text / WhatsApp';

  @override
  String get parseBulkDesc =>
      'Paste raw shopping list text or WhatsApp message below. Hatly will automatically extract and categorize items:';

  @override
  String get parseBulkHint =>
      '1. 2kg Tomatoes\n2. Panadol Cold & Flu\n- 6 Fresh Croissants';

  @override
  String get parseAndAddItems => 'Parse & Add Items';

  @override
  String get itemsTitle => 'Items';

  @override
  String itemsCount(int count) {
    return '$count items';
  }

  @override
  String get noItemsAddedYet =>
      'No items added yet. Type an item above or paste from WhatsApp / Notes.';

  @override
  String deleteItemTooltip(String name) {
    return 'Delete \"$name\"';
  }

  @override
  String removeItemTooltip(String name) {
    return 'Remove item \"$name\"';
  }

  @override
  String get addAtLeastOneItem =>
      'Please add at least one item to the shopping list';

  @override
  String errorCreatingList(String err) {
    return 'Error creating list: $err';
  }

  @override
  String get listCreatedSuccess => 'Shopping list created successfully!';

  @override
  String get createAndSendList => 'Create & Send List';

  @override
  String get attachPhotoSheetTitle => 'Attach Item Reference Photo';

  @override
  String get attachPhotoSheetSubtitle =>
      'Shoppers will see this photo when buying this item';

  @override
  String get takePhotoCamera => 'Take Photo (Camera)';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String categoryLabel(String name) {
    return '$name category';
  }

  @override
  String get listNotFoundTitle => 'List Not Found';

  @override
  String get listNotFoundBody => 'Shopping list not found';

  @override
  String get realTimeMonitoring => 'Real-Time Monitoring';

  @override
  String liveProgressPercent(int percent) {
    return 'Live Progress: $percent%';
  }

  @override
  String itemAddedToList(String name) {
    return '\"$name\" added to list';
  }

  @override
  String itemRemoved(String name) {
    return 'Item \"$name\" removed';
  }

  @override
  String listUpdatedSent(String name) {
    return 'List updated! Notification sent to $name';
  }

  @override
  String get addItemLiveHint => 'Add item to live list...';

  @override
  String get tripFinished => 'Shopping trip finished! List moved to History.';

  @override
  String get finishShoppingBtn => 'Finish Shopping & Archive List';

  @override
  String markAsPending(String name) {
    return 'Mark as pending $name';
  }

  @override
  String markAsBought(String name) {
    return 'Mark as bought $name';
  }

  @override
  String notePrefix(String note) {
    return 'Note: $note';
  }

  @override
  String viewPhotoOf(String name) {
    return 'View photo of $name';
  }

  @override
  String get reportOutOfStock => 'Report out of stock';

  @override
  String outOfStockTitle(String name) {
    return 'Out of Stock: $name';
  }

  @override
  String get outOfStockDesc =>
      'Add a quick note for the list creator (e.g. out of stock, bought smaller size...):';

  @override
  String get commentNoteLabel => 'Comment / Note';

  @override
  String get commentNoteHint => 'e.g. Only 500g box available...';

  @override
  String get flagOutOfStock => 'Flag Out of Stock';

  @override
  String get resetZoom => 'Reset Zoom';

  @override
  String get zoomHint => 'Pinch to zoom in / Double tap to pan';

  @override
  String get historyHeader => 'History & Archive';

  @override
  String get noActiveHousehold => 'No active household selected';

  @override
  String errorLoadingHistory(String err) {
    return 'Error loading history: $err';
  }

  @override
  String get noCompletedLists => 'No Completed Lists Yet';

  @override
  String get noCompletedListsOwner =>
      'When shopping trips are completed, they will appear here for easy 1-tap re-ordering.';

  @override
  String get noCompletedListsShopper =>
      'When shopping trips are completed, they will appear here in your trip history archive.';

  @override
  String get completedBadge => 'Completed';

  @override
  String historyListMeta(int count, String date) {
    return '$count items • Completed on $date';
  }

  @override
  String historyDialogMeta(String name, int count) {
    return 'Assigned to: $name • $count items';
  }

  @override
  String get deleteHistoryTitle => 'Delete History List';

  @override
  String deleteHistoryConfirm(String title) {
    return 'Are you sure you want to delete \"$title\" from history? This action cannot be undone.';
  }

  @override
  String historyListDeleted(String title) {
    return 'History list \"$title\" deleted';
  }

  @override
  String get reorderSuffix => '(Re-order)';

  @override
  String get listDuplicatedSent => 'List duplicated and re-sent!';

  @override
  String get duplicateAndResend => 'Duplicate & Re-Send List';

  @override
  String reassignTitle(String title) {
    return 'Reassign List: $title';
  }

  @override
  String get reassignDesc => 'Select new recipient or family subgroup:';

  @override
  String get saveAndNotify => 'Save & Notify';

  @override
  String listReassigned(String name) {
    return 'List reassigned to $name!';
  }

  @override
  String get settingsHeader => 'Settings';

  @override
  String get myProfileUpper => 'MY PROFILE SETTINGS';

  @override
  String get displayName => 'Display Name';

  @override
  String get yourNameHint => 'Your name';

  @override
  String get profileUpdated => 'Profile updated successfully!';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSubtitle => 'Switch between English and Arabic';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get storeCategoriesUpper => 'STORE CATEGORIES';

  @override
  String get addCategory => 'Add Category';

  @override
  String editCategoryTooltip(String name) {
    return 'Edit category \"$name\"';
  }

  @override
  String deleteCategoryTooltip(String name) {
    return 'Delete category \"$name\"';
  }

  @override
  String get familyGroupManagementUpper => 'FAMILY GROUP MANAGEMENT';

  @override
  String get familySubgroupsUpper => 'FAMILY SUBGROUPS';

  @override
  String get addGroup => 'Add Group';

  @override
  String deleteSubgroupTooltip(String name) {
    return 'Delete $name subgroup';
  }

  @override
  String get removeSubgroupTitle => 'Remove Subgroup';

  @override
  String removeSubgroupConfirm(String name) {
    return 'Remove \"$name Subgroup\"? Members inside it will become unassigned.';
  }

  @override
  String get pendingJoinRequests => 'Pending Join Requests';

  @override
  String pendingNewCount(int count) {
    return '$count New';
  }

  @override
  String get approvedFamilyMembers => 'Approved Family Members';

  @override
  String errorLoadingMembers(String err) {
    return 'Error loading members: $err';
  }

  @override
  String get addNewSubgroupTitle => 'Add New Family Subgroup';

  @override
  String get subgroupNameLabel => 'Subgroup Name';

  @override
  String get subgroupNameHint => 'e.g. Sons, Kids, Drivers, Parents...';

  @override
  String get addSubgroupBtn => 'Add Subgroup';

  @override
  String editCategoryTitle(String name) {
    return 'Edit Category: $name';
  }

  @override
  String get addStoreCategoryTitle => 'Add Store Category';

  @override
  String get categoryNameLabel => 'Category Name';

  @override
  String get categoryNameHint => 'e.g. Pets, Snacks, Baby...';

  @override
  String get categoryColorLabel => 'Category Color:';

  @override
  String get chooseCategoryColorLabel => 'Choose Category Color:';

  @override
  String get categoryIconLabel => 'Category Icon:';

  @override
  String get chooseCategoryIconLabel => 'Choose Category Icon:';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get saveCategory => 'Save Category';

  @override
  String assignSubgroupTitle(String name) {
    return 'Assign Subgroup: $name';
  }

  @override
  String get createNewSubgroup => 'Create New Subgroup';

  @override
  String get newSubgroupNameLabel => 'New Subgroup Name';

  @override
  String get newSubgroupNameHint => 'e.g. Daughters, Drivers, Kids...';

  @override
  String get saveAssignment => 'Save Assignment';

  @override
  String get themeSectionTitle => 'App Theme & Styling (10 Presets)';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get themeModeLight => 'Light';

  @override
  String themeActiveLabel(String emoji, String name) {
    return 'Active: $emoji $name';
  }

  @override
  String get themeSectionDesc =>
      'Tap any theme below to preview and test different color aesthetics across the whole app in real-time:';

  @override
  String switchThemeLabel(String name) {
    return 'Switch to $name theme';
  }

  @override
  String themeSwitched(String emoji, String name) {
    return 'Theme switched to $emoji $name';
  }

  @override
  String get catSupermarket => 'Supermarket';

  @override
  String get catPharmacy => 'Pharmacy';

  @override
  String get catBakery => 'Bakery';

  @override
  String get catButcher => 'Butcher';

  @override
  String get catOther => 'Other';

  @override
  String get themeEmeraldSlateName => 'Emerald Slate';

  @override
  String get themeEmeraldSlateSub => 'Fresh & Modern Fintech';

  @override
  String get themeCyberVioletName => 'Cyber Violet';

  @override
  String get themeCyberVioletSub => 'Futuristic Neon Indigo';

  @override
  String get themeOceanicDeepName => 'Oceanic Deep';

  @override
  String get themeOceanicDeepSub => 'Bioluminescent Cyan';

  @override
  String get themeSunsetMirageName => 'Sunset Mirage';

  @override
  String get themeSunsetMirageSub => 'Sunburst Amber & Copper';

  @override
  String get themeObsidianAmoledName => 'Obsidian AMOLED';

  @override
  String get themeObsidianAmoledSub => 'True Black & Emerald';

  @override
  String get themeNeonSakuraName => 'Neon Sakura';

  @override
  String get themeNeonSakuraSub => 'Vivid Pink Rose Quartz';

  @override
  String get themeMatchaForestName => 'Matcha Forest';

  @override
  String get themeMatchaForestSub => 'Calming Organic Green';

  @override
  String get themeTokyoCrimsonName => 'Tokyo Crimson';

  @override
  String get themeTokyoCrimsonSub => 'Smoked Velvet & Coral';

  @override
  String get themeRoyalSovereignName => 'Royal Sovereign';

  @override
  String get themeRoyalSovereignSub => 'Imperial Gold & Amethyst';

  @override
  String get themeNordicGlacierName => 'Nordic Glacier';

  @override
  String get themeNordicGlacierSub => 'Frosted Arctic Slate';

  @override
  String get appUpdatesTitle => 'App Updates';

  @override
  String currentVersionLabel(String version) {
    return 'Current version: v$version';
  }

  @override
  String get checkForUpdates => 'Check for Updates';

  @override
  String get checkingForUpdates => 'Checking...';

  @override
  String upToDateMessage(String version) {
    return 'You\'re on the latest version (v$version)';
  }

  @override
  String get updateCheckFailed =>
      'Couldn\'t check for updates. Check your connection.';

  @override
  String get updateAvailableTitle => 'Update Available';

  @override
  String updateVersionSummary(String current, String latest) {
    return 'v$current → v$latest';
  }

  @override
  String get updateNow => 'Update Now';

  @override
  String get updateLater => 'Later';

  @override
  String downloadingUpdate(int percent) {
    return 'Downloading update... $percent%';
  }

  @override
  String get downloadingUpdateIndeterminate => 'Downloading update...';

  @override
  String get updateInstallPermissionHint =>
      'Allow Hatly to install updates in Android settings, then tap Update Now again.';

  @override
  String get updateDownloadFailed => 'Download failed. Please try again.';

  @override
  String get syncingChanges => 'Syncing…';

  @override
  String get draftListsUpper => 'DRAFTS';

  @override
  String get draftUnassigned => 'Draft (unassigned)';

  @override
  String get saveAsDraft => 'Save as Draft';

  @override
  String get draftSavedSuccess => 'Saved to Drafts!';

  @override
  String get assignAndSend => 'Assign & Send';

  @override
  String assignDraftTitle(String title) {
    return 'Send Draft: $title';
  }

  @override
  String get assignDraftDesc => 'Choose who should receive this shopping list:';

  @override
  String draftSentSuccess(String name) {
    return 'List sent to $name!';
  }

  @override
  String get editItemTitle => 'Edit Item';

  @override
  String get itemNameLabel => 'Item Name';

  @override
  String get removePhotoBtn => 'Remove Photo';

  @override
  String get itemUpdated => 'Item updated';

  @override
  String editItemTooltip(String name) {
    return 'Edit $name';
  }

  @override
  String get keepKeyboardOpenTitle => 'Keep keyboard open';

  @override
  String get keepKeyboardOpenSubtitle =>
      'Stay ready to type the next item after adding one';

  @override
  String get addMultiplePhotos => 'Add Photos';

  @override
  String get addMultiplePhotosTile => 'Add Multiple Photos';

  @override
  String get addMultiplePhotosSubtitle =>
      'Select up to 15 photos — each becomes an item';

  @override
  String photoItemLabel(int number) {
    return 'Photo #$number';
  }

  @override
  String get photoItemFallback => 'Photo item';

  @override
  String get optionalItemNameHint => 'Optional item name';

  @override
  String photosAddedCount(int count) {
    return '$count photo items added';
  }

  @override
  String photosPartialUpload(int added, int failed) {
    return 'Added $added photos ($failed failed)';
  }

  @override
  String get photosUploadFailed =>
      'Could not upload photos. Check your connection.';
}
