import 'package:flutter/material.dart';
import '../../core/localization/app_strings.dart';

class _HelpArticle {
  const _HelpArticle({
    required this.title,
    required this.category,
    required this.body,
    required this.keywords,
  });
  final String title;
  final String category;
  final String body;
  final List<String> keywords;
}

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final _search = TextEditingController();
  String _category = 'all';

  List<_HelpArticle> _articles(bool bn) => [
        _HelpArticle(
          title: bn ? 'Gito-তে GitHub অ্যাকাউন্ট যোগ' : 'Connect a GitHub account',
          category: 'start',
          keywords: ['account', 'token', 'login', 'অ্যাকাউন্ট', 'টোকেন'],
          body: bn
              ? 'Accounts থেকে Add account নির্বাচন করুন। GitHub Personal Access Token দিন এবং প্রয়োজনের তুলনায় বেশি permission দেবেন না। Token কেবল ডিভাইসের secure storage-এ রাখা হয়; SQLite বা সাধারণ cache-এ নয়।'
              : 'Open Accounts and choose Add account. Provide a GitHub Personal Access Token with only the scopes you need. The token is stored in device secure storage, never in SQLite or ordinary cache.',
        ),
        _HelpArticle(
          title: bn ? 'রিপোজিটরি রিফ্রেশ ও অফলাইন ডেটা' : 'Refresh repositories and offline data',
          category: 'repos',
          keywords: ['repository', 'repo', 'refresh', 'offline', 'রিপোজিটরি'],
          body: bn
              ? 'রিপোজিটরি স্ক্রিনে pull-to-refresh ব্যবহার করুন। আগে সংরক্ষিত তথ্য নেটওয়ার্ক না থাকলেও দেখা যেতে পারে; তবে ক্যাশের তথ্য পুরোনো হতে পারে। গুরুত্বপূর্ণ পরিবর্তনের আগে অনলাইনে রিফ্রেশ করুন।'
              : 'Pull down on the repository screen to refresh. Previously cached information may remain visible offline, but it can be stale. Refresh online before making important changes.',
        ),
        _HelpArticle(
          title: bn ? 'ফাইল দেখা, সম্পাদনা ও কমিট' : 'Browse, edit and commit files',
          category: 'code',
          keywords: ['file', 'editor', 'commit', 'ফাইল', 'এডিটর'],
          body: bn
              ? 'Repository ও branch নির্বাচন করে Explorer খুলুন। কোনো ফাইল খুলে সম্পাদনা করলে Draft সংরক্ষণ করুন। Commit করার আগে branch এবং পরিবর্তনের diff ভালোভাবে যাচাই করুন।'
              : 'Choose a repository and branch, then open Explorer. Save your work as a draft while editing. Review the target branch and diff carefully before committing.',
        ),
        _HelpArticle(
          title: bn ? 'ফাইল আপলোড ও বড় ফাইল' : 'Upload files and large files',
          category: 'code',
          keywords: ['upload', 'large', 'file', 'আপলোড'],
          body: bn
              ? 'Push/Upload থেকে ফাইল নির্বাচন করুন। বড় ফাইলের ক্ষেত্রে GitHub-এর file-size ও API সীমা প্রযোজ্য। Upload ব্যর্থ হলে নেটওয়ার্ক, repository permission এবং branch নির্বাচন যাচাই করুন।'
              : 'Select files from Push/Upload. GitHub file-size and API limits apply, especially for large files. If an upload fails, check connectivity, repository permissions and the selected branch.',
        ),
        _HelpArticle(
          title: bn ? 'Pull Request ও Issue পরিচালনা' : 'Work with pull requests and issues',
          category: 'git',
          keywords: ['pull request', 'pr', 'issue', 'review', 'ইস্যু'],
          body: bn
              ? 'সঠিক repository নির্বাচন করে Pull Requests বা Issues খুলুন। PR তৈরি করার আগে base ও compare branch মিলিয়ে নিন। Issue-তে সংক্ষিপ্ত title এবং পুনরুৎপাদনযোগ্য বিবরণ লিখুন।'
              : 'Open Pull Requests or Issues for the intended repository. Verify base and compare branches before creating a PR. Use a concise issue title and reproducible details.',
        ),
        _HelpArticle(
          title: bn ? 'GitHub API rate limit' : 'Understand GitHub API rate limits',
          category: 'trouble',
          keywords: ['rate', 'limit', '403', '429', 'api', 'রেট'],
          body: bn
              ? 'GitHub API-তে নির্দিষ্ট request quota থাকে। 403/429 বা rate-limit বার্তা পেলে কিছুক্ষণ অপেক্ষা করুন, অপ্রয়োজনীয় refresh বন্ধ রাখুন এবং সঠিক account সক্রিয় আছে কি না দেখুন।'
              : 'GitHub API requests have quotas. If you see 403/429 or a rate-limit message, wait before retrying, avoid repeated refreshes and verify the active account.',
        ),
        _HelpArticle(
          title: bn ? 'Token ও অ্যাকাউন্ট নিরাপত্তা' : 'Token and account security',
          category: 'security',
          keywords: ['token', 'security', 'permission', 'টোকেন', 'নিরাপত্তা'],
          body: bn
              ? 'Token কাউকে পাঠাবেন না বা screenshot-এ প্রকাশ করবেন না। প্রয়োজনীয় সর্বনিম্ন permission দিন। Token ফাঁস হলে GitHub settings থেকে revoke করে নতুন token যোগ করুন।'
              : 'Never share your token or expose it in screenshots. Grant the minimum required permissions. If a token is exposed, revoke it in GitHub settings and add a replacement.',
        ),
      ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bn = s.isBn;
    final categories = <String, String>{
      'all': s.allTopics,
      'start': s.gettingStarted,
      'repos': s.repositories,
      'code': s.codeAndFiles,
      'git': s.gitWorkflow,
      'security': s.security,
      'trouble': s.troubleshooting,
    };
    final query = _search.text.trim().toLowerCase();
    final articles = _articles(bn).where((a) {
      final inCategory = _category == 'all' || a.category == _category;
      final searchable = '${a.title} ${a.body} ${a.keywords.join(' ')}'.toLowerCase();
      return inCategory && (query.isEmpty || searchable.contains(query));
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(s.helpCenter)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: s.searchHelp,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: bn ? 'মুছুন' : 'Clear',
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              children: categories.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: _category == entry.key,
                    onSelected: (_) => setState(() => _category = entry.key),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: articles.isEmpty
                ? Center(
                    child: Text(
                      s.noResults,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: articles.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final article = articles[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: ExpansionTile(
                          leading: const Icon(Icons.menu_book_outlined),
                          title: Text(
                            article.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                article.body,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
