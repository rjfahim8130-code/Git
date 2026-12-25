import 'package:flutter/widgets.dart';

class AppStrings {
  const AppStrings(this.locale);
  final Locale locale;

  bool get isBn => locale.languageCode == 'bn';

  // Settings & shell
  String get settings => isBn ? 'সেটিংস' : 'Settings';
  String get appearance => isBn ? 'চেহারা ও ভাষা' : 'Appearance & language';
  String get language => isBn ? 'ভাষা' : 'Language';
  String get accounts => isBn ? 'অ্যাকাউন্ট' : 'Accounts';
  String get manageAccounts => isBn ? 'অ্যাকাউন্ট পরিচালনা' : 'Manage accounts';
  String get storage => isBn ? 'স্টোরেজ' : 'Storage';
  String get downloads => isBn ? 'ডাউনলোড ইতিহাস' : 'Downloads history';
  String get clearCache => isBn ? 'ক্যাশ পরিষ্কার' : 'Clear cache';
  String get cacheCleared => isBn ? 'ক্যাশ পরিষ্কার করা হয়েছে' : 'Cache cleared';
  String get resetDatabase => isBn ? 'ডেটাবেস রিসেট' : 'Reset database';
  String get resetQuestion => isBn ? 'ডেটাবেস রিসেট করবেন?' : 'Reset database?';
  String get resetWarning => isBn
      ? 'লোকাল ক্যাশ ও ইতিহাস মুছে যাবে। GitHub টোকেন নিরাপদে থাকবে।'
      : 'Local cache and history will be deleted. GitHub tokens remain secure.';
  String get cancel => isBn ? 'বাতিল' : 'Cancel';
  String get reset => isBn ? 'রিসেট' : 'Reset';
  String get helpCenter => isBn ? 'সহায়তা কেন্দ্র' : 'Help Center';
  String get helpSubtitle => isBn
      ? 'নির্দেশিকা, সাধারণ প্রশ্ন ও সমস্যা সমাধান'
      : 'Guides, FAQs and troubleshooting';
  String get about => isBn ? 'অ্যাপ পরিচিতি' : 'About';
  String get noBackend => isBn
      ? 'কোনো নিজস্ব ব্যাকএন্ড নেই · সরাসরি GitHub API'
      : 'No app backend · Direct GitHub API';
  String get searchHelp => isBn ? 'সহায়তা খুঁজুন' : 'Search help';
  String get allTopics => isBn ? 'সব বিষয়' : 'All topics';
  String get gettingStarted => isBn ? 'শুরু করুন' : 'Getting started';
  String get repositories => isBn ? 'রিপোজিটরি' : 'Repositories';
  String get codeAndFiles => isBn ? 'কোড ও ফাইল' : 'Code & files';
  String get gitWorkflow => isBn ? 'Git ওয়ার্কফ্লো' : 'Git workflow';
  String get security => isBn ? 'নিরাপত্তা' : 'Security';
  String get troubleshooting => isBn ? 'সমস্যা সমাধান' : 'Troubleshooting';
  String get noResults => isBn ? 'কোনো ফল পাওয়া যায়নি' : 'No matching articles';
  String get theme => isBn ? 'থিম' : 'Theme';
  String get dark => isBn ? 'ডার্ক' : 'Dark';
  String get light => isBn ? 'লাইট' : 'Light';
  String get system => isBn ? 'সিস্টেম' : 'System';

  String get systemDefault => isBn ? 'সিস্টেম ডিফল্ট' : 'System default';
  String get bengali => isBn ? 'বাংলা' : 'Bengali';
  String get english => isBn ? 'ইংরেজি' : 'English';

  // Navigation
  String get navHome => isBn ? 'হোম' : 'Home';
  String get navRepos => isBn ? 'রিপো' : 'Repos';
  String get navPush => isBn ? 'পুশ' : 'Push';
  String get navExplore => isBn ? 'এক্সপ্লোর' : 'Explore';
  String get navBuilds => isBn ? 'বিল্ড' : 'Builds';
  String get files => isBn ? 'ফাইল' : 'Files';
  String get more => isBn ? 'আরও' : 'More';

  // Common
  String get retry => isBn ? 'আবার চেষ্টা' : 'Retry';
  String get save => isBn ? 'সংরক্ষণ' : 'Save';
  String get delete => isBn ? 'মুছুন' : 'Delete';
  String get create => isBn ? 'তৈরি করুন' : 'Create';
  String get search => isBn ? 'খুঁজুন' : 'Search';
  String get loading => isBn ? 'লোড হচ্ছে…' : 'Loading…';
  String get noAccount => isBn ? 'কোনো অ্যাকাউন্ট নেই' : 'No account';
  String get addAccount => isBn ? 'অ্যাকাউন্ট যোগ করুন' : 'Add account';
  String get noActiveRepo => isBn ? 'কোনো সক্রিয় রিপো নেই' : 'No active repo';
  String get selectRepoFirst => isBn
      ? 'আগে Repos ট্যাব থেকে একটি রিপোজিটরি বেছে নিন।'
      : 'Select a repository from the Repos tab first.';
  String get pullToRefresh => isBn ? 'রিফ্রেশ করতে টানুন' : 'Pull to refresh';
  String get syncNow => isBn ? 'এখনই সিঙ্ক' : 'Sync now';
  String get lastSync => isBn ? 'সর্বশেষ সিঙ্ক' : 'Last sync';
  String get offline => isBn ? 'অফলাইন' : 'Offline';
  String get cached => isBn ? 'ক্যাশড' : 'Cached';
  String get active => isBn ? 'সক্রিয়' : 'Active';
  String get privateRepo => isBn ? 'প্রাইভেট' : 'Private';
  String get publicRepo => isBn ? 'পাবলিক' : 'Public';

  // Dashboard
  String get goodMorning => isBn ? 'শুভ সকাল' : 'Good morning';
  String get goodAfternoon => isBn ? 'শুভ অপরাহ্ন' : 'Good afternoon';
  String get goodEvening => isBn ? 'শুভ সন্ধ্যা' : 'Good evening';
  String get activeSession => isBn ? 'সক্রিয় সেশন' : 'Active Session';
  String get rateLimit => isBn ? 'API রেট লিমিট' : 'API Rate Limit';
  String get remaining => isBn ? 'বাকি' : 'remaining';
  String get branch => isBn ? 'ব্রাঞ্চ' : 'Branch';

  // Upload
  String get push => isBn ? 'পুশ' : 'Push';
  String get pickZip => isBn ? 'ZIP বেছে নিন' : 'Pick ZIP';
  String get pickFiles => isBn ? 'ফাইল বেছে নিন' : 'Pick Files';
  String get reviewAndPush => isBn ? 'রিভিউ ও পুশ' : 'Review & Push';
  String get commitMessage => isBn ? 'কমিট মেসেজ' : 'Commit message';
  String get pushing => isBn ? 'পুশ হচ্ছে…' : 'Pushing…';

  // Git tools
  String get commits => isBn ? 'কমিট' : 'Commits';
  String get pullRequests => isBn ? 'পুল রিকোয়েস্ট' : 'Pull Requests';
  String get issues => isBn ? 'ইস্যু' : 'Issues';
  String get tags => isBn ? 'ট্যাগ' : 'Tags';
  String get releases => isBn ? 'রিলিজ' : 'Releases';
  String get compare => isBn ? 'তুলনা' : 'Compare';
  String get builds => isBn ? 'বিল্ড' : 'Builds';
  String get workflows => isBn ? 'ওয়ার্কফ্লো' : 'Workflows';
}

class AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'bn' || locale.languageCode == 'en';

  @override
  Future<AppStrings> load(Locale locale) async => AppStrings(locale);

  @override
  bool shouldReload(AppStringsDelegate old) => false;
}

extension AppStringsContext on BuildContext {
  AppStrings get strings {
    return Localizations.of<AppStrings>(this, AppStrings) ??
        const AppStrings(Locale('en'));
  }
}
