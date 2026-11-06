import 'package:material_ui/material_ui.dart';

extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [Locale('en'), Locale('hi')];

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appName': 'BTMS Mobile App',
      'home': 'Home',
      'duty': 'Duty',
      'leaves': 'Leaves',
      'profile': 'Profile',
      'goodMorningFieldStaff': 'GOOD MORNING, FIELD STAFF',
      'upcomingDuties': 'UPCOMING DUTIES',
      'seeMore': 'See More',
      'noUpcomingDuties': 'No other upcoming duties',
      'todaysAssignment': 'TODAY\'S ASSIGNMENT',
      'scheduled': 'SCHEDULED',
      'busRegistration': 'Bus Registration:',
      'scheduledRoute': 'Scheduled Route:',
      'totalKmIndex': 'Total KM Index:',
      'peerPartner': 'Peer Partner:',
      'timeline': 'TIMELINE',
      'expense': 'EXPENSE',
      'tickets': 'TICKETS',
      'cashBox': 'CASH BOX',
      'cash': 'CASH',
      'selectLanguage': 'Select Language',
      'chooseLanguage': 'Choose your preferred language',
      'english': 'English',
      'hindi': 'Hindi (हिंदी)',
      'cancel': 'Cancel',
      'apply': 'Apply',
      'welcomeBack': 'Welcome back',
      'enterMobile': 'Enter your mobile number to receive an OTP',
      'mobileNumber': 'Mobile Number',
      'sendOtp': 'Send OTP',
      'onlyRegisteredLogin': 'Only registered Drivers & Conductors can log in',
      'otpVerification': 'OTP Verification',
      'enterCodeSentTo': 'Enter the 6-digit code sent to',
      'verifyProceed': 'Verify & Proceed',
      'resendOtp': 'Resend OTP',
      'myDuties': 'My Duties',
      'assignedTripsRoutes': 'Your assigned trips & routes',
      'upcoming': 'Upcoming',
      'past': 'Past',
      'all': 'All',
      'noUpcomingDutiesTab': 'No upcoming duties',
      'noPastDuties': 'No past duties',
      'noDutiesAssigned': 'No duties assigned yet',
      'allAssignments': 'All Assignments',
      'viewDutyHistory': 'View your duty history & upcoming trips',
      'dutyTimeline': 'Duty Timeline',
      'stopListSchedule': 'STOP LIST & SCHEDULE',
      'myLeaves': 'My Leaves',
      'trackLeaveRequests': 'Track your leave requests',
      'applyLeave': 'Apply Leave',
      'noLeaveRequests': 'No leave requests yet',
      'leaveType': 'Leave Type',
      'startDate': 'Start Date',
      'endDate': 'End Date',
      'reason': 'Reason',
      'description': 'Description',
      'emergencyLeave': 'Emergency Leave',
      'submit': 'Submit',
      'pending': 'Pending',
      'approved': 'Approved',
      'rejected': 'Rejected',
      'accountDetails': 'Account details',
      'userId': 'User ID',
      'mobile': 'Mobile',
      'role': 'Role',
      'email': 'Email',
      'appearance': 'Appearance',
      'systemDefault': 'System default',
      'light': 'Light',
      'dark': 'Dark',
      'logout': 'Logout',
      'areYouSureLogout': 'Are you sure you want to logout?',
      'notifications': 'Notifications',
      'updatesAndAlerts': 'Updates & alerts',
      'noNotifications': 'No notifications',
      'ticketIssuances': 'Ticket Issuances',
      'ticketBooksIssued': 'Ticket books issued to you',
      'noTicketBooks': 'No ticket books issued',
      'language': 'Language',
      'expenseDateWarning':
          'Expenses can only be submitted on or after the duty date.',
      'totalKm': 'Total KM',
      'retry': 'Retry',
      'submitExpenseLabel': 'SUBMIT EXPENSE',
      'hideRouteStops': 'Hide Route Stops',
      'viewRouteStops': 'View Route Stops',
      'stops': 'stops',
      'applyForLeave': 'Apply for Leave',
      'reasonForLeave': 'Reason for leave',
      'descriptionOptional': 'Description (optional)',
      'emergencyLeaveSubtitle': 'Skips the 10-day advance notice rule',
      'attachDocuments': 'Attach documents (optional)',
      'submitApplication': 'Submit Application',
      'select': 'Select',
      'loginFailed': 'Login failed',
      'verificationFailed': 'Verification failed',
      'enterVerificationCode': 'Enter verification code',
      'codeSentTo': 'Code sent to',
      'verifyAndLogin': 'Verify & Login',
      'monthlyViewRange': 'MONTHLY VIEW RANGE',
      'somethingWentWrong': 'Something went wrong',
      'failedToLoadDuties': 'Failed to load duties',
      'upcomingTripsAppearHere': 'Your upcoming trips will appear here.',
      'dutyHistoryAppearHere': 'Your duty history will appear here.',
      'assignedTripsAppearHere': 'Your assigned trips will appear here.',
      'noStopsDefined': 'No stops defined for this route',
      'bus': 'Bus',
      'date': 'Date',
      'distance': 'Distance',
      'sequence': 'Sequence',
      'driver': 'Driver',
      'conductor': 'Conductor',
      'dateTbd': 'Date TBD',
      'activeStatus': 'Active',
      'completedStatus': 'Completed',
      'cancelledStatus': 'Cancelled',
      'unknownStatus': 'Unknown',
      'accessDenied': 'Access Denied',
      'onlyConductorsAccessCashBox': 'Only conductors can access the Cash Box.',
      'recordDailyCashDeposit': 'Record daily cash deposit',
      'cashCollections': 'Cash Collections',
      'denominationLogging': 'DENOMINATION LOGGING',
      'systemLabel': 'SYSTEM',
      'grandTotalSum': 'GRAND TOTAL SUM:',
      'recordDepositEntry': 'RECORD DEPOSIT ENTRY',
      'enterAtLeastOneDenomination': 'Enter at least one denomination',
      'submitted': 'Submitted',
      'submissionFailed': 'Submission failed',
      'fileOutOfPocketExpense': 'File Out-of-Pocket Expense',
      'submitSecureExpenseClaim': 'SUBMIT SECURE EXPENSE CLAIM',
      'pleaseEnterAtLeastOneExpense':
          'Please enter at least one expense amount',
      'expenseSubmittedSuccessfully': 'Expense submitted successfully',
      'failedToSubmitExpense': 'Failed to submit expense',
      'addOtherCustomCategory': 'ADD OTHER / CUSTOM CATEGORY',
      'category': 'CATEGORY',
      'amountInr': 'AMOUNT (INR)',
      'enterAmountInr': 'Enter amount ₹',
      'additionalDescription': 'ADDITIONAL DESCRIPTION',
      'egTollFuel': 'e.g. Extra toll or fuel',
      'addCustomClaimRow': 'ADD CUSTOM CLAIM ROW',
      'scannedReceiptCapture': 'SCANNED RECEIPT CAPTURE:',
      'receiptAdded': 'Receipt Added',
      'noReceipt': 'No Receipt',
      'retake': 'Retake',
      'cameraPick': 'Camera Pick',
      'egTollReceipt': 'e.g. Toll cash receipt',
      'onlyConductorsViewTickets':
          'Only conductors can view issued ticket books.',
      'booksForAssignment': 'Books for Assignment',
      'noBooksFoundAssignment': 'No books found for this specific assignment.',
      'issuedBooksAppearHere': 'Issued ticket books will appear here.',
      'book': 'Book',
      'serials': 'Serials',
      'dailyCashReports': 'Daily Cash Reports',
      'collectionDepositSummary': 'Collection & deposit summary',
      'noCashReportsYet': 'No cash reports yet',
      'submittedCashReportsAppearHere':
          'Submitted cash reports will appear here.',
      'dailyReport': 'Daily Report',
      'busesOperated': 'Buses Operated',
      'grossCollection': 'Gross Collection',
      'totalExpenses': 'Total Expenses',
      'srtTax': 'SRT Tax',
      'netBalance': 'Net Balance',
      'denominationBreakdown': 'Denomination Breakdown',
      'denominationMismatch': 'Denomination mismatch',
      'youAreAllCaughtUp': 'You are all caught up.',
      'leaveApplicationsAppearHere':
          'Your leave applications will show up here.',
      'normal': 'Normal',
      'docs': 'Docs',
      'selectStartEndDates': 'Select start and end dates',
      'leaveSubmitted': 'Leave application submitted',
      'reasonIsRequired': 'Reason is required',
      'egMedicalFamily': 'e.g. Medical, Family Function',
      'provideMoreDetails': 'Provide more details if needed...',
      'remove': 'Remove',
      'failedToLoadProfile': 'Failed to load profile',
      'editProfile': 'Edit Profile',
      'secondaryMobile': 'Secondary Mobile',
      'licenseNumber': 'License Number',
      'licenseExpiryDate': 'License Expiry Date',
      'aadhaarNumber': 'Aadhaar Number',
      'emergencyContact': 'Emergency Contact',
      'employeeId': 'Employee ID',
      'status': 'Status',
      'address': 'Address',
      'joiningDate': 'Joining Date',
      'personalInformation': 'Personal Information',
      'workInformation': 'Work Information',
      'contactInformation': 'Contact Information',
      'saveChanges': 'Save Changes',
      'profileUpdatedSuccessfully': 'Profile updated successfully',
      'notProvided': 'Not Provided',
      'primaryMobile': 'Primary Mobile (Mobile 1)',
      'completed': 'Completed',
      'submitCash': 'Submit Cash',
      'submitExpense': 'Submit Expense',
      'editCash': 'Edit Cash',
      'editExpense': 'Edit Expense',
      'financeSubmissions': 'Finance Submissions',
      'cashCollectionLabel': 'Cash Collection',
      'expensesLabel': 'Expenses',
      'routeFares': 'Route Fares',
      'items': 'items',
      'item': 'item',
    },
    'hi': {
      'appName': 'एनपीबीएस मोबाइल ऐप',
      'home': 'होम',
      'duty': 'ड्यूटी',
      'leaves': 'छुट्टियां',
      'profile': 'प्रोफाइल',
      'goodMorningFieldStaff': 'शुभ प्रभात, फील्ड स्टाफ',
      'upcomingDuties': 'आगामी ड्यूटी',
      'seeMore': 'और देखें',
      'noUpcomingDuties': 'कोई अन्य आगामी ड्यूटी नहीं',
      'todaysAssignment': 'आज की ड्यूटी',
      'scheduled': 'अनुसूचित',
      'busRegistration': 'बस पंजीकरण:',
      'scheduledRoute': 'निर्धारित रूट:',
      'totalKmIndex': 'कुल किमी इंडेक्स:',
      'peerPartner': 'साथी कर्मचारी:',
      'timeline': 'टाइमलाइन',
      'expense': 'खर्च',
      'tickets': 'टिकट',
      'cashBox': 'कैश बॉक्स',
      'cash': 'कैश',
      'selectLanguage': 'भाषा चुनें',
      'chooseLanguage': 'अपनी पसंदीदा भाषा चुनें',
      'english': 'English',
      'hindi': 'Hindi (हिंदी)',
      'cancel': 'रद्द करें',
      'apply': 'लागू करें',
      'welcomeBack': 'वापस आपका स्वागत है',
      'enterMobile': 'ओटीपी प्राप्त करने के लिए अपना मोबाइल नंबर दर्ज करें',
      'mobileNumber': 'मोबाइल नंबर',
      'sendOtp': 'ओटीपी भेजें',
      'onlyRegisteredLogin':
          'केवल पंजीकृत चालक और परिचालक ही लॉग इन कर सकते हैं',
      'otpVerification': 'ओटीपी सत्यापन',
      'enterCodeSentTo': 'पर भेजा गया 6-अंकों का कोड दर्ज करें',
      'verifyProceed': 'सत्यापित करें और आगे बढ़ें',
      'resendOtp': 'ओटीपी पुनः भेजें',
      'myDuties': 'मेरी ड्यूटी',
      'assignedTripsRoutes': 'आपकी सौंपी गई यात्राएं और रूट',
      'upcoming': 'आगामी',
      'past': 'पिछली',
      'all': 'सभी',
      'noUpcomingDutiesTab': 'कोई आगामी ड्यूटी नहीं',
      'noPastDuties': 'कोई पिछली ड्यूटी नहीं',
      'noDutiesAssigned': 'अभी तक कोई ड्यूटी नहीं दी गई है',
      'allAssignments': 'सभी सौंपी गई ड्यूटी',
      'viewDutyHistory': 'अपनी ड्यूटी का इतिहास और आगामी यात्राएं देखें',
      'dutyTimeline': 'ड्यूटी टाइमलाइन',
      'stopListSchedule': 'स्टॉप सूची और समय सारणी',
      'myLeaves': 'मेरी छुट्टियां',
      'trackLeaveRequests': 'अपने छुट्टी आवेदनों को ट्रैक करें',
      'applyLeave': 'छुट्टी का आवेदन करें',
      'noLeaveRequests': 'अभी तक कोई छुट्टी का आवेदन नहीं है',
      'leaveType': 'छुट्टी का प्रकार',
      'startDate': 'प्रारंभ तिथि',
      'endDate': 'अंतिम तिथि',
      'reason': 'कारण',
      'description': 'विवरण',
      'emergencyLeave': 'आपातकालीन छुट्टी',
      'submit': 'सबमिट करें',
      'pending': 'लंबित',
      'approved': 'स्वीकृत',
      'rejected': 'अस्वीकृत',
      'accountDetails': 'खाता विवरण',
      'userId': 'उपयोगकर्ता आईडी',
      'mobile': 'मोबाइल',
      'role': 'भूमिका',
      'email': 'ईमेल',
      'appearance': 'थीम',
      'systemDefault': 'सिस्टम डिफ़ॉल्ट',
      'light': 'लाइट',
      'dark': 'डार्क',
      'logout': 'लॉग आउट',
      'areYouSureLogout': 'क्या आप निश्चित रूप से लॉग आउट करना चाहते हैं?',
      'notifications': 'सूचनाएं',
      'updatesAndAlerts': 'अपडेट और अलर्ट',
      'noNotifications': 'कोई सूचना नहीं',
      'ticketIssuances': 'टिकट जारी करना',
      'ticketBooksIssued': 'आपको जारी की गई टिकट पुस्तकें',
      'noTicketBooks': 'कोई टिकट पुस्तक जारी नहीं की गई',
      'language': 'भाषा',
      'expenseDateWarning':
          'खर्च केवल ड्यूटी की तारीख पर या उसके बाद ही जमा किए जा सकते हैं।',
      'totalKm': 'कुल किमी',
      'retry': 'पुनः प्रयास करें',
      'submitExpenseLabel': 'खर्च दर्ज करें',
      'hideRouteStops': 'रूट स्टॉप छिपाएं',
      'viewRouteStops': 'रूट स्टॉप देखें',
      'stops': 'स्टॉप',
      'applyForLeave': 'छुट्टी के लिए आवेदन करें',
      'reasonForLeave': 'छुट्टी का कारण',
      'descriptionOptional': 'विवरण (वैकल्पिक)',
      'emergencyLeaveSubtitle': '10 दिन के अग्रिम नोटिस नियम को छोड़ता है',
      'attachDocuments': 'दस्तावेज़ संलग्न करें (वैकल्पिक)',
      'submitApplication': 'आवेदन जमा करें',
      'select': 'चुनें',
      'loginFailed': 'लॉगिन विफल रहा',
      'verificationFailed': 'सत्यापन विफल रहा',
      'enterVerificationCode': 'सत्यापन कोड दर्ज करें',
      'codeSentTo': 'कोड इस पर भेजा गया:',
      'verifyAndLogin': 'सत्यापित करें और लॉगिन करें',
      'monthlyViewRange': 'मासिक विवरण सीमा',
      'somethingWentWrong': 'कुछ गलत हो गया',
      'failedToLoadDuties': 'ड्यूटी लोड करने में विफल',
      'upcomingTripsAppearHere': 'आपकी आगामी यात्राएं यहां दिखाई देंगी।',
      'dutyHistoryAppearHere': 'आपकी ड्यूटी का इतिहास यहां दिखाई देगा।',
      'assignedTripsAppearHere': 'आपकी सौंपी गई यात्राएं यहां दिखाई देंगी।',
      'noStopsDefined': 'इस रूट के लिए कोई स्टॉप निर्धारित नहीं है',
      'bus': 'बस',
      'date': 'तारीख',
      'distance': 'दूरी',
      'sequence': 'क्रम',
      'driver': 'चालक',
      'conductor': 'परिचालक',
      'dateTbd': 'तिथि तय नहीं',
      'activeStatus': 'सक्रिय',
      'completedStatus': 'पूर्ण',
      'cancelledStatus': 'रद्द',
      'unknownStatus': 'अज्ञात',
      'accessDenied': 'पहुंच अस्वीकृत',
      'onlyConductorsAccessCashBox':
          'केवल परिचालक ही कैश बॉक्स का उपयोग कर सकते हैं।',
      'recordDailyCashDeposit': 'दैनिक नकद जमा दर्ज करें',
      'cashCollections': 'नकद संग्रह',
      'denominationLogging': 'नोटों का विवरण दर्ज करें',
      'systemLabel': 'सिस्टम',
      'grandTotalSum': 'कुल योग:',
      'recordDepositEntry': 'नकद जमा प्रविष्टि दर्ज करें',
      'enterAtLeastOneDenomination': 'कम से कम एक मूल्य वर्ग दर्ज करें',
      'submitted': 'जमा कर दिया',
      'submissionFailed': 'जमा करना विफल रहा',
      'fileOutOfPocketExpense': 'अन्य खर्च दर्ज करें',
      'submitSecureExpenseClaim': 'सुरक्षित खर्च का दावा जमा करें',
      'pleaseEnterAtLeastOneExpense': 'कृपया कम से कम एक खर्च राशि दर्ज करें',
      'expenseSubmittedSuccessfully': 'खर्च सफलतापूर्वक जमा किया गया',
      'failedToSubmitExpense': 'खर्च जमा करने में विफल',
      'addOtherCustomCategory': 'अन्य / कस्टम श्रेणी जोड़ें',
      'category': 'श्रेणी',
      'amountInr': 'राशि (रुपये)',
      'enterAmountInr': 'राशि दर्ज करें ₹',
      'additionalDescription': 'अतिरिक्त विवरण',
      'egTollFuel': 'जैसे अतिरिक्त टोल या ईंधन',
      'addCustomClaimRow': 'कस्टम दावा पंक्ति जोड़ें',
      'scannedReceiptCapture': 'स्कैन की गई रसीद:',
      'receiptAdded': 'रसीद जोड़ी गई',
      'noReceipt': 'कोई रसीद नहीं',
      'retake': 'पुनः लें',
      'cameraPick': 'कैमरा से लें',
      'egTollReceipt': 'जैसे टोल की रसीद',
      'onlyConductorsViewTickets':
          'केवल कंडक्टर ही जारी की गई टिकट पुस्तकें देख सकते हैं।',
      'booksForAssignment': 'असाइनमेंट की टिकट पुस्तकें',
      'noBooksFoundAssignment':
          'इस विशिष्ट असाइनमेंट के लिए कोई पुस्तक नहीं मिली।',
      'issuedBooksAppearHere': 'जारी की गई टिकट पुस्तकें यहां दिखाई देंगी।',
      'book': 'पुस्तिका',
      'serials': 'क्रमांक',
      'dailyCashReports': 'दैनिक कैश रिपोर्ट',
      'collectionDepositSummary': 'संग्रह और जमा सारांश',
      'noCashReportsYet': 'अभी तक कोई कैश रिपोर्ट नहीं',
      'submittedCashReportsAppearHere':
          'जमा की गई कैश रिपोर्ट यहां दिखाई देंगी।',
      'dailyReport': 'दैनिक रिपोर्ट',
      'busesOperated': 'संचालित बसें',
      'grossCollection': 'कुल संग्रह',
      'totalExpenses': 'कुल खर्च',
      'srtTax': 'एसआरटी टैक्स',
      'netBalance': 'शुद्ध शेष',
      'denominationBreakdown': 'मूल्यवर्ग विवरण',
      'denominationMismatch': 'मूल्यवर्ग में अंतर',
      'youAreAllCaughtUp': 'सब कुछ अपडेटेड है।',
      'leaveApplicationsAppearHere': 'आपके छुट्टी के आवेदन यहां दिखाई देंगे।',
      'normal': 'सामान्य',
      'docs': 'दस्तावेज़',
      'selectStartEndDates': 'प्रारंभ और अंतिम तिथियां चुनें',
      'leaveSubmitted': 'छुट्टी का आवेदन जमा हो गया',
      'reasonIsRequired': 'कारण आवश्यक है',
      'egMedicalFamily': 'जैसे चिकित्सा, पारिवारिक कार्यक्रम',
      'provideMoreDetails': 'यदि आवश्यक हो तो अधिक विवरण प्रदान करें...',
      'remove': 'हटाएं',
      'failedToLoadProfile': 'प्रोफ़ाइल लोड करने में विफल',
      'editProfile': 'प्रोफ़ाइल संपादित करें',
      'secondaryMobile': 'द्वितीयक मोबाइल',
      'licenseNumber': 'लाइसेंस संख्या',
      'licenseExpiryDate': 'लाइसेंस समाप्ति तिथि',
      'aadhaarNumber': 'आधार संख्या',
      'emergencyContact': 'आपातकालीन संपर्क',
      'employeeId': 'कर्मचारी आईडी',
      'status': 'स्थिति',
      'address': 'पता',
      'joiningDate': 'कार्यग्रहण तिथि',
      'personalInformation': 'व्यक्तिगत जानकारी',
      'workInformation': 'कार्य जानकारी',
      'contactInformation': 'संपर्क जानकारी',
      'saveChanges': 'परिवर्तन सहेजें',
      'profileUpdatedSuccessfully': 'प्रोफ़ाइल सफलतापूर्वक अपडेट की गई',
      'notProvided': 'उपलब्ध नहीं',
      'primaryMobile': 'प्राथमिक मोबाइल (मोबाइल 1)',
      'completed': 'पूर्ण',
      'submitCash': 'कैश जमा करें',
      'submitExpense': 'खर्च जमा करें',
      'editCash': 'कैश संपादित करें',
      'editExpense': 'खर्च संपादित करें',
      'financeSubmissions': 'वित्त प्रविष्टियां',
      'cashCollectionLabel': 'नकद संग्रह',
      'expensesLabel': 'खर्च',
      'routeFares': 'रूट किराया',
      'items': 'मद',
      'item': 'मद',
    },
  };

  String _get(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }

  String get appName => _get('appName');
  String get home => _get('home');
  String get duty => _get('duty');
  String get leaves => _get('leaves');
  String get profile => _get('profile');
  String get goodMorningFieldStaff => _get('goodMorningFieldStaff');
  String get upcomingDuties => _get('upcomingDuties');
  String get seeMore => _get('seeMore');
  String get noUpcomingDuties => _get('noUpcomingDuties');
  String get todaysAssignment => _get('todaysAssignment');
  String get scheduled => _get('scheduled');
  String get busRegistration => _get('busRegistration');
  String get scheduledRoute => _get('scheduledRoute');
  String get totalKmIndex => _get('totalKmIndex');
  String get peerPartner => _get('peerPartner');
  String get timeline => _get('timeline');
  String get expense => _get('expense');
  String get tickets => _get('tickets');
  String get cashBox => _get('cashBox');
  String get cash => _get('cash');
  String get selectLanguage => _get('selectLanguage');
  String get chooseLanguage => _get('chooseLanguage');
  String get english => _get('english');
  String get hindi => _get('hindi');
  String get cancel => _get('cancel');
  String get apply => _get('apply');
  String get welcomeBack => _get('welcomeBack');
  String get enterMobile => _get('enterMobile');
  String get mobileNumber => _get('mobileNumber');
  String get sendOtp => _get('sendOtp');
  String get onlyRegisteredLogin => _get('onlyRegisteredLogin');
  String get otpVerification => _get('otpVerification');
  String get enterCodeSentTo => _get('enterCodeSentTo');
  String get verifyProceed => _get('verifyProceed');
  String get resendOtp => _get('resendOtp');
  String get myDuties => _get('myDuties');
  String get assignedTripsRoutes => _get('assignedTripsRoutes');
  String get upcoming => _get('upcoming');
  String get past => _get('past');
  String get all => _get('all');
  String get noUpcomingDutiesTab => _get('noUpcomingDutiesTab');
  String get noPastDuties => _get('noPastDuties');
  String get noDutiesAssigned => _get('noDutiesAssigned');
  String get allAssignments => _get('allAssignments');
  String get viewDutyHistory => _get('viewDutyHistory');
  String get dutyTimeline => _get('dutyTimeline');
  String get stopListSchedule => _get('stopListSchedule');
  String get myLeaves => _get('myLeaves');
  String get trackLeaveRequests => _get('trackLeaveRequests');
  String get applyLeave => _get('applyLeave');
  String get noLeaveRequests => _get('noLeaveRequests');
  String get leaveType => _get('leaveType');
  String get startDate => _get('startDate');
  String get endDate => _get('endDate');
  String get reason => _get('reason');
  String get description => _get('description');
  String get emergencyLeave => _get('emergencyLeave');
  String get submit => _get('submit');
  String get pending => _get('pending');
  String get approved => _get('approved');
  String get rejected => _get('rejected');
  String get accountDetails => _get('accountDetails');
  String get userId => _get('userId');
  String get mobile => _get('mobile');
  String get role => _get('role');
  String get email => _get('email');
  String get appearance => _get('appearance');
  String get systemDefault => _get('systemDefault');
  String get light => _get('light');
  String get dark => _get('dark');
  String get logout => _get('logout');
  String get areYouSureLogout => _get('areYouSureLogout');
  String get notifications => _get('notifications');
  String get updatesAndAlerts => _get('updatesAndAlerts');
  String get noNotifications => _get('noNotifications');
  String get ticketIssuances => _get('ticketIssuances');
  String get ticketBooksIssued => _get('ticketBooksIssued');
  String get noTicketBooks => _get('noTicketBooks');
  String get language => _get('language');
  String get expenseDateWarning => _get('expenseDateWarning');
  String get totalKm => _get('totalKm');
  String get retry => _get('retry');
  String get submitExpenseLabel => _get('submitExpenseLabel');
  String get hideRouteStops => _get('hideRouteStops');
  String get viewRouteStops => _get('viewRouteStops');
  String get stops => _get('stops');
  String get applyForLeave => _get('applyForLeave');
  String get reasonForLeave => _get('reasonForLeave');
  String get descriptionOptional => _get('descriptionOptional');
  String get emergencyLeaveSubtitle => _get('emergencyLeaveSubtitle');
  String get attachDocuments => _get('attachDocuments');
  String get submitApplication => _get('submitApplication');
  String get select => _get('select');
  String get loginFailed => _get('loginFailed');
  String get verificationFailed => _get('verificationFailed');
  String get enterVerificationCode => _get('enterVerificationCode');
  String get codeSentTo => _get('codeSentTo');
  String get verifyAndLogin => _get('verifyAndLogin');
  String get monthlyViewRange => _get('monthlyViewRange');
  String get somethingWentWrong => _get('somethingWentWrong');
  String get failedToLoadDuties => _get('failedToLoadDuties');
  String get upcomingTripsAppearHere => _get('upcomingTripsAppearHere');
  String get dutyHistoryAppearHere => _get('dutyHistoryAppearHere');
  String get assignedTripsAppearHere => _get('assignedTripsAppearHere');
  String get noStopsDefined => _get('noStopsDefined');
  String get bus => _get('bus');
  String get date => _get('date');
  String get distance => _get('distance');
  String get sequence => _get('sequence');
  String get driver => _get('driver');
  String get conductor => _get('conductor');
  String get dateTbd => _get('dateTbd');
  String get activeStatus => _get('activeStatus');
  String get completedStatus => _get('completedStatus');
  String get cancelledStatus => _get('cancelledStatus');
  String get unknownStatus => _get('unknownStatus');
  String get accessDenied => _get('accessDenied');
  String get onlyConductorsAccessCashBox => _get('onlyConductorsAccessCashBox');
  String get recordDailyCashDeposit => _get('recordDailyCashDeposit');
  String get cashCollections => _get('cashCollections');
  String get denominationLogging => _get('denominationLogging');
  String get systemLabel => _get('systemLabel');
  String get grandTotalSum => _get('grandTotalSum');
  String get recordDepositEntry => _get('recordDepositEntry');
  String get enterAtLeastOneDenomination => _get('enterAtLeastOneDenomination');
  String get submitted => _get('submitted');
  String get submissionFailed => _get('submissionFailed');
  String get fileOutOfPocketExpense => _get('fileOutOfPocketExpense');
  String get submitSecureExpenseClaim => _get('submitSecureExpenseClaim');
  String get pleaseEnterAtLeastOneExpense =>
      _get('pleaseEnterAtLeastOneExpense');
  String get expenseSubmittedSuccessfully =>
      _get('expenseSubmittedSuccessfully');
  String get failedToSubmitExpense => _get('failedToSubmitExpense');
  String get addOtherCustomCategory => _get('addOtherCustomCategory');
  String get category => _get('category');
  String get amountInr => _get('amountInr');
  String get enterAmountInr => _get('enterAmountInr');
  String get additionalDescription => _get('additionalDescription');
  String get egTollFuel => _get('egTollFuel');
  String get addCustomClaimRow => _get('addCustomClaimRow');
  String get scannedReceiptCapture => _get('scannedReceiptCapture');
  String get receiptAdded => _get('receiptAdded');
  String get noReceipt => _get('noReceipt');
  String get retake => _get('retake');
  String get cameraPick => _get('cameraPick');
  String get egTollReceipt => _get('egTollReceipt');
  String get onlyConductorsViewTickets => _get('onlyConductorsViewTickets');
  String get booksForAssignment => _get('booksForAssignment');
  String get noBooksFoundAssignment => _get('noBooksFoundAssignment');
  String get issuedBooksAppearHere => _get('issuedBooksAppearHere');
  String get book => _get('book');
  String get serials => _get('serials');
  String get dailyCashReports => _get('dailyCashReports');
  String get collectionDepositSummary => _get('collectionDepositSummary');
  String get noCashReportsYet => _get('noCashReportsYet');
  String get submittedCashReportsAppearHere =>
      _get('submittedCashReportsAppearHere');
  String get dailyReport => _get('dailyReport');
  String get busesOperated => _get('busesOperated');
  String get grossCollection => _get('grossCollection');
  String get totalExpenses => _get('totalExpenses');
  String get srtTax => _get('srtTax');
  String get netBalance => _get('netBalance');
  String get denominationBreakdown => _get('denominationBreakdown');
  String get denominationMismatch => _get('denominationMismatch');
  String get editCash => _get('editCash');
  String get editExpense => _get('editExpense');
  String get financeSubmissions => _get('financeSubmissions');
  String get cashCollectionLabel => _get('cashCollectionLabel');
  String get expensesLabel => _get('expensesLabel');
  String get routeFares => _get('routeFares');
  String get items => _get('items');
  String get item => _get('item');
  String get submitCash => _get('submitCash');
  String get submitExpense => _get('submitExpense');
  String get completed => _get('completed');
  String get leaveApplicationsAppearHere => _get('leaveApplicationsAppearHere');
  String get normal => _get('normal');
  String get docs => _get('docs');
  String get selectStartEndDates => _get('selectStartEndDates');
  String get leaveSubmitted => _get('leaveSubmitted');
  String get reasonIsRequired => _get('reasonIsRequired');
  String get egMedicalFamily => _get('egMedicalFamily');
  String get provideMoreDetails => _get('provideMoreDetails');
  String get remove => _get('remove');
  String get youAreAllCaughtUp => _get('youAreAllCaughtUp');
  String get profileUpdatedSuccessfully => _get('profileUpdatedSuccessfully');
  String get failedToLoadProfile => _get('failedToLoadProfile');
  String get contactInformation => _get('contactInformation');
  String get editProfile => _get('editProfile');
  String get workInformation => _get('workInformation');
  String get personalInformation => _get('personalInformation');
  String get secondaryMobile => _get('secondaryMobile');
  String get licenseNumber => _get('licenseNumber');
  String get licenseExpiryDate => _get('licenseExpiryDate');
  String get saveChanges => _get('saveChanges');
  String get notProvided => _get('notProvided');
  String get employeeId => _get('employeeId');
  String get status => _get('status');
  String get joiningDate => _get('joiningDate');
  String get primaryMobile => _get('primaryMobile');
  String get aadhaarNumber => _get('aadhaarNumber');
  String get emergencyContact => _get('emergencyContact');
  String get address => _get('address');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'hi'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
