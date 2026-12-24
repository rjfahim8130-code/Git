class Ep {
  Ep._();
  static const user = '/user';
  static const rateLimit = '/rate_limit';
  static String repos() => '/user/repos';
  static String repo(String o, String r) => '/repos/$o/$r';
  static String branches(String o, String r) => '/repos/$o/$r/branches';
  static String branchRef(String o, String r, String branch) =>
      '/repos/$o/$r/git/ref/heads/$branch';
  static String branchRefs(String o, String r) => '/repos/$o/$r/git/refs';
  static String commit(String o, String r, String sha) =>
      '/repos/$o/$r/git/commits/$sha';
  static String tree(String o, String r, String sha) =>
      '/repos/$o/$r/git/trees/$sha';
  static String blob(String o, String r) => '/repos/$o/$r/git/blobs';
  static String treeCreate(String o, String r) => '/repos/$o/$r/git/trees';
  static String commitCreate(String o, String r) => '/repos/$o/$r/git/commits';
  static String contents(String o, String r, String path) =>
      '/repos/$o/$r/contents/$path';
  static String commits(String o, String r) => '/repos/$o/$r/commits';
  static String commitsPage(String o, String r) => '/repos/$o/$r/commits';
}
