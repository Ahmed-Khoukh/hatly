import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hatly'**
  String get appTitle;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Real-Time Family Shopping'**
  String get splashTagline;

  /// No description provided for @loadingWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Loading family workspace...'**
  String get loadingWorkspace;

  /// No description provided for @loadingLists.
  ///
  /// In en, this message translates to:
  /// **'Loading your family lists...'**
  String get loadingLists;

  /// No description provided for @preparingWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Preparing your collaborative shopping workspace'**
  String get preparingWorkspace;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @allFamily.
  ///
  /// In en, this message translates to:
  /// **'All Family'**
  String get allFamily;

  /// No description provided for @subgroupLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} Subgroup'**
  String subgroupLabel(String name);

  /// No description provided for @unassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassigned;

  /// No description provided for @unassignedNone.
  ///
  /// In en, this message translates to:
  /// **'Unassigned / None'**
  String get unassignedNone;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @shopper.
  ///
  /// In en, this message translates to:
  /// **'Shopper'**
  String get shopper;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @userFallback.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userFallback;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get navCreate;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navTabSemantics.
  ///
  /// In en, this message translates to:
  /// **'{label} tab'**
  String navTabSemantics(String label);

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Collaborative Family Shopping Lists'**
  String get loginSubtitle;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @signInTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Sign In tab'**
  String get signInTabLabel;

  /// No description provided for @signUpTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Sign Up tab'**
  String get signUpTabLabel;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get enterFullName;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get enterEmail;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get enterPassword;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @authUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get authUnexpectedError;

  /// No description provided for @authInvalidCredential.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password. Please try again.'**
  String get authInvalidCredential;

  /// No description provided for @authEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email.'**
  String get authEmailInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Please use at least 6 characters.'**
  String get authWeakPassword;

  /// No description provided for @welcomeToHatly.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Hatly'**
  String get welcomeToHatly;

  /// No description provided for @setupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shared family grocery lists, updated live.'**
  String get setupSubtitle;

  /// No description provided for @firestoreDisabledNotice.
  ///
  /// In en, this message translates to:
  /// **'Notice: Please enable Cloud Firestore Database in Firebase Console.'**
  String get firestoreDisabledNotice;

  /// No description provided for @requestSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Sent to \"{name}\"'**
  String requestSentTitle(String name);

  /// No description provided for @requestSentBody.
  ///
  /// In en, this message translates to:
  /// **'Your join request has been sent! Please ask the family owner to open Hatly and approve your request.'**
  String get requestSentBody;

  /// No description provided for @createHousehold.
  ///
  /// In en, this message translates to:
  /// **'Create Household'**
  String get createHousehold;

  /// No description provided for @joinHousehold.
  ///
  /// In en, this message translates to:
  /// **'Join Household'**
  String get joinHousehold;

  /// No description provided for @createHouseholdTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Create Household tab'**
  String get createHouseholdTabLabel;

  /// No description provided for @joinHouseholdTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Join Household tab'**
  String get joinHouseholdTabLabel;

  /// No description provided for @createNewHousehold.
  ///
  /// In en, this message translates to:
  /// **'Create New Household'**
  String get createNewHousehold;

  /// No description provided for @createHouseholdDesc.
  ///
  /// In en, this message translates to:
  /// **'Create your family group and get a unique 8-character invite code to share.'**
  String get createHouseholdDesc;

  /// No description provided for @familyName.
  ///
  /// In en, this message translates to:
  /// **'Family Name'**
  String get familyName;

  /// No description provided for @familyNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. The Smith Family'**
  String get familyNameHint;

  /// No description provided for @enterFamilyName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a family name'**
  String get enterFamilyName;

  /// No description provided for @joinExistingHousehold.
  ///
  /// In en, this message translates to:
  /// **'Join Existing Household'**
  String get joinExistingHousehold;

  /// No description provided for @joinHouseholdDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter the 8-character invite code (e.g. HAT-9X82-K4) sent by your family Admin.'**
  String get joinHouseholdDesc;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite Code'**
  String get inviteCode;

  /// No description provided for @inviteCodeUpper.
  ///
  /// In en, this message translates to:
  /// **'INVITE CODE'**
  String get inviteCodeUpper;

  /// No description provided for @inviteCodeHint.
  ///
  /// In en, this message translates to:
  /// **'HAT-XXXX-XX'**
  String get inviteCodeHint;

  /// No description provided for @enterInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter the invite code'**
  String get enterInviteCode;

  /// No description provided for @requestJoin.
  ///
  /// In en, this message translates to:
  /// **'Request Join'**
  String get requestJoin;

  /// No description provided for @familyGroupUpper.
  ///
  /// In en, this message translates to:
  /// **'FAMILY GROUP'**
  String get familyGroupUpper;

  /// No description provided for @activeShoppingListsUpper.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE SHOPPING LISTS'**
  String get activeShoppingListsUpper;

  /// No description provided for @inviteCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied!'**
  String get inviteCodeCopied;

  /// No description provided for @inviteCodeCopiedClipboard.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied to clipboard!'**
  String get inviteCodeCopiedClipboard;

  /// No description provided for @copyInviteCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy invite code {code}'**
  String copyInviteCodeLabel(String code);

  /// No description provided for @errorLoadingLists.
  ///
  /// In en, this message translates to:
  /// **'Error loading lists: {err}'**
  String errorLoadingLists(String err);

  /// No description provided for @noActiveLists.
  ///
  /// In en, this message translates to:
  /// **'No active shopping lists'**
  String get noActiveLists;

  /// No description provided for @noActiveListsOwner.
  ///
  /// In en, this message translates to:
  /// **'Tap the \"+\" tab below to create a new list for your family.'**
  String get noActiveListsOwner;

  /// No description provided for @noActiveListsShopper.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the family owner to create a shopping list.'**
  String get noActiveListsShopper;

  /// No description provided for @deleteList.
  ///
  /// In en, this message translates to:
  /// **'Delete List'**
  String get deleteList;

  /// No description provided for @deleteListConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{title}\"? This list will be permanently removed for all family members.'**
  String deleteListConfirm(String title);

  /// No description provided for @listDeleted.
  ///
  /// In en, this message translates to:
  /// **'Shopping list \"{title}\" deleted'**
  String listDeleted(String title);

  /// No description provided for @assignedToTap.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {name}. Tap to change assignment.'**
  String assignedToTap(String name);

  /// No description provided for @assignedToLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {name}'**
  String assignedToLabel(String name);

  /// No description provided for @itemsBoughtProgress.
  ///
  /// In en, this message translates to:
  /// **'{bought} of {total} items bought'**
  String itemsBoughtProgress(int bought, int total);

  /// No description provided for @itemsBoughtShort.
  ///
  /// In en, this message translates to:
  /// **'{bought} of {total} bought'**
  String itemsBoughtShort(int bought, int total);

  /// No description provided for @listProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Shopping list progress'**
  String get listProgressLabel;

  /// No description provided for @listProgressValue.
  ///
  /// In en, this message translates to:
  /// **'{percent} percent completed'**
  String listProgressValue(int percent);

  /// No description provided for @createListHeader.
  ///
  /// In en, this message translates to:
  /// **'Create List'**
  String get createListHeader;

  /// No description provided for @listDetailsUpper.
  ///
  /// In en, this message translates to:
  /// **'LIST DETAILS'**
  String get listDetailsUpper;

  /// No description provided for @listTitleHint.
  ///
  /// In en, this message translates to:
  /// **'List Title or Store Name'**
  String get listTitleHint;

  /// No description provided for @enterListTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter a list title'**
  String get enterListTitle;

  /// No description provided for @assignToUpper.
  ///
  /// In en, this message translates to:
  /// **'ASSIGN TO'**
  String get assignToUpper;

  /// No description provided for @loadingMembers.
  ///
  /// In en, this message translates to:
  /// **'Loading family members...'**
  String get loadingMembers;

  /// No description provided for @membersLoadFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not load members. Defaulting to All Family.'**
  String get membersLoadFallback;

  /// No description provided for @quickAddUpper.
  ///
  /// In en, this message translates to:
  /// **'QUICK ADD'**
  String get quickAddUpper;

  /// No description provided for @typeItemHint.
  ///
  /// In en, this message translates to:
  /// **'Type item (e.g. 2kg Tomatoes)'**
  String get typeItemHint;

  /// No description provided for @attachReferencePhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach reference photo'**
  String get attachReferencePhoto;

  /// No description provided for @addItemToList.
  ///
  /// In en, this message translates to:
  /// **'Add item to list'**
  String get addItemToList;

  /// No description provided for @photoAttached.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get photoAttached;

  /// No description provided for @photoAttachedToItem.
  ///
  /// In en, this message translates to:
  /// **'Photo attached to item'**
  String get photoAttachedToItem;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @pasteFromWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Paste from WhatsApp / Notes'**
  String get pasteFromWhatsApp;

  /// No description provided for @parseBulkTitle.
  ///
  /// In en, this message translates to:
  /// **'Parse Bulk Text / WhatsApp'**
  String get parseBulkTitle;

  /// No description provided for @parseBulkDesc.
  ///
  /// In en, this message translates to:
  /// **'Paste raw shopping list text or WhatsApp message below. Hatly will automatically extract and categorize items:'**
  String get parseBulkDesc;

  /// No description provided for @parseBulkHint.
  ///
  /// In en, this message translates to:
  /// **'1. 2kg Tomatoes\n2. Panadol Cold & Flu\n- 6 Fresh Croissants'**
  String get parseBulkHint;

  /// No description provided for @parseAndAddItems.
  ///
  /// In en, this message translates to:
  /// **'Parse & Add Items'**
  String get parseAndAddItems;

  /// No description provided for @itemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsTitle;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCount(int count);

  /// No description provided for @noItemsAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No items added yet. Type an item above or paste from WhatsApp / Notes.'**
  String get noItemsAddedYet;

  /// No description provided for @deleteItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"'**
  String deleteItemTooltip(String name);

  /// No description provided for @removeItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove item \"{name}\"'**
  String removeItemTooltip(String name);

  /// No description provided for @addAtLeastOneItem.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one item to the shopping list'**
  String get addAtLeastOneItem;

  /// No description provided for @errorCreatingList.
  ///
  /// In en, this message translates to:
  /// **'Error creating list: {err}'**
  String errorCreatingList(String err);

  /// No description provided for @listCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Shopping list created successfully!'**
  String get listCreatedSuccess;

  /// No description provided for @createAndSendList.
  ///
  /// In en, this message translates to:
  /// **'Create & Send List'**
  String get createAndSendList;

  /// No description provided for @attachPhotoSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Attach Item Reference Photo'**
  String get attachPhotoSheetTitle;

  /// No description provided for @attachPhotoSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shoppers will see this photo when buying this item'**
  String get attachPhotoSheetSubtitle;

  /// No description provided for @takePhotoCamera.
  ///
  /// In en, this message translates to:
  /// **'Take Photo (Camera)'**
  String get takePhotoCamera;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} category'**
  String categoryLabel(String name);

  /// No description provided for @listNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'List Not Found'**
  String get listNotFoundTitle;

  /// No description provided for @listNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Shopping list not found'**
  String get listNotFoundBody;

  /// No description provided for @realTimeMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Real-Time Monitoring'**
  String get realTimeMonitoring;

  /// No description provided for @liveProgressPercent.
  ///
  /// In en, this message translates to:
  /// **'Live Progress: {percent}%'**
  String liveProgressPercent(int percent);

  /// No description provided for @itemAddedToList.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" added to list'**
  String itemAddedToList(String name);

  /// No description provided for @itemRemoved.
  ///
  /// In en, this message translates to:
  /// **'Item \"{name}\" removed'**
  String itemRemoved(String name);

  /// No description provided for @listUpdatedSent.
  ///
  /// In en, this message translates to:
  /// **'List updated! Notification sent to {name}'**
  String listUpdatedSent(String name);

  /// No description provided for @addItemLiveHint.
  ///
  /// In en, this message translates to:
  /// **'Add item to live list...'**
  String get addItemLiveHint;

  /// No description provided for @tripFinished.
  ///
  /// In en, this message translates to:
  /// **'Shopping trip finished! List moved to History.'**
  String get tripFinished;

  /// No description provided for @finishShoppingBtn.
  ///
  /// In en, this message translates to:
  /// **'Finish Shopping & Archive List'**
  String get finishShoppingBtn;

  /// No description provided for @markAsPending.
  ///
  /// In en, this message translates to:
  /// **'Mark as pending {name}'**
  String markAsPending(String name);

  /// No description provided for @markAsBought.
  ///
  /// In en, this message translates to:
  /// **'Mark as bought {name}'**
  String markAsBought(String name);

  /// No description provided for @notePrefix.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String notePrefix(String note);

  /// No description provided for @viewPhotoOf.
  ///
  /// In en, this message translates to:
  /// **'View photo of {name}'**
  String viewPhotoOf(String name);

  /// No description provided for @reportOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Report out of stock'**
  String get reportOutOfStock;

  /// No description provided for @outOfStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock: {name}'**
  String outOfStockTitle(String name);

  /// No description provided for @outOfStockDesc.
  ///
  /// In en, this message translates to:
  /// **'Add a quick note for the list creator (e.g. out of stock, bought smaller size...):'**
  String get outOfStockDesc;

  /// No description provided for @commentNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment / Note'**
  String get commentNoteLabel;

  /// No description provided for @commentNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Only 500g box available...'**
  String get commentNoteHint;

  /// No description provided for @flagOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Flag Out of Stock'**
  String get flagOutOfStock;

  /// No description provided for @resetZoom.
  ///
  /// In en, this message translates to:
  /// **'Reset Zoom'**
  String get resetZoom;

  /// No description provided for @zoomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom in / Double tap to pan'**
  String get zoomHint;

  /// No description provided for @historyHeader.
  ///
  /// In en, this message translates to:
  /// **'History & Archive'**
  String get historyHeader;

  /// No description provided for @noActiveHousehold.
  ///
  /// In en, this message translates to:
  /// **'No active household selected'**
  String get noActiveHousehold;

  /// No description provided for @errorLoadingHistory.
  ///
  /// In en, this message translates to:
  /// **'Error loading history: {err}'**
  String errorLoadingHistory(String err);

  /// No description provided for @noCompletedLists.
  ///
  /// In en, this message translates to:
  /// **'No Completed Lists Yet'**
  String get noCompletedLists;

  /// No description provided for @noCompletedListsOwner.
  ///
  /// In en, this message translates to:
  /// **'When shopping trips are completed, they will appear here for easy 1-tap re-ordering.'**
  String get noCompletedListsOwner;

  /// No description provided for @noCompletedListsShopper.
  ///
  /// In en, this message translates to:
  /// **'When shopping trips are completed, they will appear here in your trip history archive.'**
  String get noCompletedListsShopper;

  /// No description provided for @completedBadge.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedBadge;

  /// No description provided for @historyListMeta.
  ///
  /// In en, this message translates to:
  /// **'{count} items • Completed on {date}'**
  String historyListMeta(int count, String date);

  /// No description provided for @historyDialogMeta.
  ///
  /// In en, this message translates to:
  /// **'Assigned to: {name} • {count} items'**
  String historyDialogMeta(String name, int count);

  /// No description provided for @deleteHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete History List'**
  String get deleteHistoryTitle;

  /// No description provided for @deleteHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{title}\" from history? This action cannot be undone.'**
  String deleteHistoryConfirm(String title);

  /// No description provided for @historyListDeleted.
  ///
  /// In en, this message translates to:
  /// **'History list \"{title}\" deleted'**
  String historyListDeleted(String title);

  /// No description provided for @reorderSuffix.
  ///
  /// In en, this message translates to:
  /// **'(Re-order)'**
  String get reorderSuffix;

  /// No description provided for @listDuplicatedSent.
  ///
  /// In en, this message translates to:
  /// **'List duplicated and re-sent!'**
  String get listDuplicatedSent;

  /// No description provided for @duplicateAndResend.
  ///
  /// In en, this message translates to:
  /// **'Duplicate & Re-Send List'**
  String get duplicateAndResend;

  /// No description provided for @reassignTitle.
  ///
  /// In en, this message translates to:
  /// **'Reassign List: {title}'**
  String reassignTitle(String title);

  /// No description provided for @reassignDesc.
  ///
  /// In en, this message translates to:
  /// **'Select new recipient or family subgroup:'**
  String get reassignDesc;

  /// No description provided for @saveAndNotify.
  ///
  /// In en, this message translates to:
  /// **'Save & Notify'**
  String get saveAndNotify;

  /// No description provided for @listReassigned.
  ///
  /// In en, this message translates to:
  /// **'List reassigned to {name}!'**
  String listReassigned(String name);

  /// No description provided for @settingsHeader.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsHeader;

  /// No description provided for @myProfileUpper.
  ///
  /// In en, this message translates to:
  /// **'MY PROFILE SETTINGS'**
  String get myProfileUpper;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get displayName;

  /// No description provided for @yourNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourNameHint;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdated;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch between English and Arabic'**
  String get languageSubtitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @storeCategoriesUpper.
  ///
  /// In en, this message translates to:
  /// **'STORE CATEGORIES'**
  String get storeCategoriesUpper;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @editCategoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit category \"{name}\"'**
  String editCategoryTooltip(String name);

  /// No description provided for @deleteCategoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete category \"{name}\"'**
  String deleteCategoryTooltip(String name);

  /// No description provided for @familyGroupManagementUpper.
  ///
  /// In en, this message translates to:
  /// **'FAMILY GROUP MANAGEMENT'**
  String get familyGroupManagementUpper;

  /// No description provided for @familySubgroupsUpper.
  ///
  /// In en, this message translates to:
  /// **'FAMILY SUBGROUPS'**
  String get familySubgroupsUpper;

  /// No description provided for @addGroup.
  ///
  /// In en, this message translates to:
  /// **'Add Group'**
  String get addGroup;

  /// No description provided for @deleteSubgroupTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete {name} subgroup'**
  String deleteSubgroupTooltip(String name);

  /// No description provided for @removeSubgroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Subgroup'**
  String get removeSubgroupTitle;

  /// No description provided for @removeSubgroupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name} Subgroup\"? Members inside it will become unassigned.'**
  String removeSubgroupConfirm(String name);

  /// No description provided for @pendingJoinRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending Join Requests'**
  String get pendingJoinRequests;

  /// No description provided for @pendingNewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} New'**
  String pendingNewCount(int count);

  /// No description provided for @approvedFamilyMembers.
  ///
  /// In en, this message translates to:
  /// **'Approved Family Members'**
  String get approvedFamilyMembers;

  /// No description provided for @errorLoadingMembers.
  ///
  /// In en, this message translates to:
  /// **'Error loading members: {err}'**
  String errorLoadingMembers(String err);

  /// No description provided for @addNewSubgroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Family Subgroup'**
  String get addNewSubgroupTitle;

  /// No description provided for @subgroupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Subgroup Name'**
  String get subgroupNameLabel;

  /// No description provided for @subgroupNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sons, Kids, Drivers, Parents...'**
  String get subgroupNameHint;

  /// No description provided for @addSubgroupBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Subgroup'**
  String get addSubgroupBtn;

  /// No description provided for @editCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Category: {name}'**
  String editCategoryTitle(String name);

  /// No description provided for @addStoreCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Store Category'**
  String get addStoreCategoryTitle;

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryNameLabel;

  /// No description provided for @categoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Pets, Snacks, Baby...'**
  String get categoryNameHint;

  /// No description provided for @categoryColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Color:'**
  String get categoryColorLabel;

  /// No description provided for @chooseCategoryColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose Category Color:'**
  String get chooseCategoryColorLabel;

  /// No description provided for @categoryIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Icon:'**
  String get categoryIconLabel;

  /// No description provided for @chooseCategoryIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose Category Icon:'**
  String get chooseCategoryIconLabel;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @saveCategory.
  ///
  /// In en, this message translates to:
  /// **'Save Category'**
  String get saveCategory;

  /// No description provided for @assignSubgroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign Subgroup: {name}'**
  String assignSubgroupTitle(String name);

  /// No description provided for @createNewSubgroup.
  ///
  /// In en, this message translates to:
  /// **'Create New Subgroup'**
  String get createNewSubgroup;

  /// No description provided for @newSubgroupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'New Subgroup Name'**
  String get newSubgroupNameLabel;

  /// No description provided for @newSubgroupNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Daughters, Drivers, Kids...'**
  String get newSubgroupNameHint;

  /// No description provided for @saveAssignment.
  ///
  /// In en, this message translates to:
  /// **'Save Assignment'**
  String get saveAssignment;

  /// No description provided for @themeSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'App Theme & Styling (10 Presets)'**
  String get themeSectionTitle;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// No description provided for @themeActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active: {emoji} {name}'**
  String themeActiveLabel(String emoji, String name);

  /// No description provided for @themeSectionDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap any theme below to preview and test different color aesthetics across the whole app in real-time:'**
  String get themeSectionDesc;

  /// No description provided for @switchThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Switch to {name} theme'**
  String switchThemeLabel(String name);

  /// No description provided for @themeSwitched.
  ///
  /// In en, this message translates to:
  /// **'Theme switched to {emoji} {name}'**
  String themeSwitched(String emoji, String name);

  /// No description provided for @catSupermarket.
  ///
  /// In en, this message translates to:
  /// **'Supermarket'**
  String get catSupermarket;

  /// No description provided for @catPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get catPharmacy;

  /// No description provided for @catBakery.
  ///
  /// In en, this message translates to:
  /// **'Bakery'**
  String get catBakery;

  /// No description provided for @catButcher.
  ///
  /// In en, this message translates to:
  /// **'Butcher'**
  String get catButcher;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @themeEmeraldSlateName.
  ///
  /// In en, this message translates to:
  /// **'Emerald Slate'**
  String get themeEmeraldSlateName;

  /// No description provided for @themeEmeraldSlateSub.
  ///
  /// In en, this message translates to:
  /// **'Fresh & Modern Fintech'**
  String get themeEmeraldSlateSub;

  /// No description provided for @themeCyberVioletName.
  ///
  /// In en, this message translates to:
  /// **'Cyber Violet'**
  String get themeCyberVioletName;

  /// No description provided for @themeCyberVioletSub.
  ///
  /// In en, this message translates to:
  /// **'Futuristic Neon Indigo'**
  String get themeCyberVioletSub;

  /// No description provided for @themeOceanicDeepName.
  ///
  /// In en, this message translates to:
  /// **'Oceanic Deep'**
  String get themeOceanicDeepName;

  /// No description provided for @themeOceanicDeepSub.
  ///
  /// In en, this message translates to:
  /// **'Bioluminescent Cyan'**
  String get themeOceanicDeepSub;

  /// No description provided for @themeSunsetMirageName.
  ///
  /// In en, this message translates to:
  /// **'Sunset Mirage'**
  String get themeSunsetMirageName;

  /// No description provided for @themeSunsetMirageSub.
  ///
  /// In en, this message translates to:
  /// **'Sunburst Amber & Copper'**
  String get themeSunsetMirageSub;

  /// No description provided for @themeObsidianAmoledName.
  ///
  /// In en, this message translates to:
  /// **'Obsidian AMOLED'**
  String get themeObsidianAmoledName;

  /// No description provided for @themeObsidianAmoledSub.
  ///
  /// In en, this message translates to:
  /// **'True Black & Emerald'**
  String get themeObsidianAmoledSub;

  /// No description provided for @themeNeonSakuraName.
  ///
  /// In en, this message translates to:
  /// **'Neon Sakura'**
  String get themeNeonSakuraName;

  /// No description provided for @themeNeonSakuraSub.
  ///
  /// In en, this message translates to:
  /// **'Vivid Pink Rose Quartz'**
  String get themeNeonSakuraSub;

  /// No description provided for @themeMatchaForestName.
  ///
  /// In en, this message translates to:
  /// **'Matcha Forest'**
  String get themeMatchaForestName;

  /// No description provided for @themeMatchaForestSub.
  ///
  /// In en, this message translates to:
  /// **'Calming Organic Green'**
  String get themeMatchaForestSub;

  /// No description provided for @themeTokyoCrimsonName.
  ///
  /// In en, this message translates to:
  /// **'Tokyo Crimson'**
  String get themeTokyoCrimsonName;

  /// No description provided for @themeTokyoCrimsonSub.
  ///
  /// In en, this message translates to:
  /// **'Smoked Velvet & Coral'**
  String get themeTokyoCrimsonSub;

  /// No description provided for @themeRoyalSovereignName.
  ///
  /// In en, this message translates to:
  /// **'Royal Sovereign'**
  String get themeRoyalSovereignName;

  /// No description provided for @themeRoyalSovereignSub.
  ///
  /// In en, this message translates to:
  /// **'Imperial Gold & Amethyst'**
  String get themeRoyalSovereignSub;

  /// No description provided for @themeNordicGlacierName.
  ///
  /// In en, this message translates to:
  /// **'Nordic Glacier'**
  String get themeNordicGlacierName;

  /// No description provided for @themeNordicGlacierSub.
  ///
  /// In en, this message translates to:
  /// **'Frosted Arctic Slate'**
  String get themeNordicGlacierSub;

  /// No description provided for @appUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'App Updates'**
  String get appUpdatesTitle;

  /// No description provided for @currentVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Current version: v{version}'**
  String currentVersionLabel(String version);

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get checkForUpdates;

  /// No description provided for @checkingForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get checkingForUpdates;

  /// No description provided for @upToDateMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the latest version (v{version})'**
  String upToDateMessage(String version);

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check for updates. Check your connection.'**
  String get updateCheckFailed;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Available'**
  String get updateAvailableTitle;

  /// No description provided for @updateVersionSummary.
  ///
  /// In en, this message translates to:
  /// **'v{current} → v{latest}'**
  String updateVersionSummary(String current, String latest);

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @downloadingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Downloading update... {percent}%'**
  String downloadingUpdate(int percent);

  /// No description provided for @downloadingUpdateIndeterminate.
  ///
  /// In en, this message translates to:
  /// **'Downloading update...'**
  String get downloadingUpdateIndeterminate;

  /// No description provided for @updateInstallPermissionHint.
  ///
  /// In en, this message translates to:
  /// **'Allow Hatly to install updates in Android settings, then tap Update Now again.'**
  String get updateInstallPermissionHint;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Please try again.'**
  String get updateDownloadFailed;

  /// No description provided for @syncingChanges.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncingChanges;

  /// No description provided for @draftListsUpper.
  ///
  /// In en, this message translates to:
  /// **'DRAFTS'**
  String get draftListsUpper;

  /// No description provided for @draftUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Draft (unassigned)'**
  String get draftUnassigned;

  /// No description provided for @saveAsDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as Draft'**
  String get saveAsDraft;

  /// No description provided for @draftSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved to Drafts!'**
  String get draftSavedSuccess;

  /// No description provided for @assignAndSend.
  ///
  /// In en, this message translates to:
  /// **'Assign & Send'**
  String get assignAndSend;

  /// No description provided for @assignDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Send Draft: {title}'**
  String assignDraftTitle(String title);

  /// No description provided for @assignDraftDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose who should receive this shopping list:'**
  String get assignDraftDesc;

  /// No description provided for @draftSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'List sent to {name}!'**
  String draftSentSuccess(String name);

  /// No description provided for @editItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get editItemTitle;

  /// No description provided for @itemNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get itemNameLabel;

  /// No description provided for @removePhotoBtn.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get removePhotoBtn;

  /// No description provided for @itemUpdated.
  ///
  /// In en, this message translates to:
  /// **'Item updated'**
  String get itemUpdated;

  /// No description provided for @editItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editItemTooltip(String name);

  /// No description provided for @keepKeyboardOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep keyboard open'**
  String get keepKeyboardOpenTitle;

  /// No description provided for @keepKeyboardOpenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stay ready to type the next item after adding one'**
  String get keepKeyboardOpenSubtitle;

  /// No description provided for @addMultiplePhotos.
  ///
  /// In en, this message translates to:
  /// **'Add Photos'**
  String get addMultiplePhotos;

  /// No description provided for @addMultiplePhotosTile.
  ///
  /// In en, this message translates to:
  /// **'Add Multiple Photos'**
  String get addMultiplePhotosTile;

  /// No description provided for @addMultiplePhotosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select up to 15 photos — each becomes an item'**
  String get addMultiplePhotosSubtitle;

  /// No description provided for @photoItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo #{number}'**
  String photoItemLabel(int number);

  /// No description provided for @photoItemFallback.
  ///
  /// In en, this message translates to:
  /// **'Photo item'**
  String get photoItemFallback;

  /// No description provided for @optionalItemNameHint.
  ///
  /// In en, this message translates to:
  /// **'Optional item name'**
  String get optionalItemNameHint;

  /// No description provided for @photosAddedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} photo items added'**
  String photosAddedCount(int count);

  /// No description provided for @photosPartialUpload.
  ///
  /// In en, this message translates to:
  /// **'Added {added} photos ({failed} failed)'**
  String photosPartialUpload(int added, int failed);

  /// No description provided for @photosUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload photos. Check your connection.'**
  String get photosUploadFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
