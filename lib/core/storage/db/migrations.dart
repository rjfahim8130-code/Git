class Migrations {
  Migrations._();
  static const List<String> v1 = [
    '''CREATE TABLE accounts (
      id TEXT PRIMARY KEY, label TEXT NOT NULL, login TEXT, avatar_url TEXT,
      created_at INTEGER NOT NULL, last_used_at INTEGER)''',
    '''CREATE TABLE repos (
      id INTEGER PRIMARY KEY, full_name TEXT NOT NULL UNIQUE, owner TEXT NOT NULL,
      name TEXT NOT NULL, private INTEGER NOT NULL, default_branch TEXT NOT NULL,
      description TEXT, favorite INTEGER DEFAULT 0, pushed_at INTEGER, updated_at INTEGER,
      cached_at INTEGER NOT NULL, account_id TEXT NOT NULL)''',
    'CREATE INDEX idx_repos_account ON repos(account_id)',
    'CREATE INDEX idx_repos_favorite ON repos(favorite)',
    'CREATE INDEX idx_repos_updated ON repos(updated_at DESC)',
    '''CREATE TABLE branches (
      repo_full_name TEXT NOT NULL, name TEXT NOT NULL, sha TEXT,
      protected INTEGER DEFAULT 0, cached_at INTEGER NOT NULL,
      PRIMARY KEY (repo_full_name, name))''',
    '''CREATE TABLE tree_items (
      repo_full_name TEXT NOT NULL, branch TEXT NOT NULL, tree_sha TEXT NOT NULL,
      path TEXT NOT NULL, type TEXT NOT NULL, sha TEXT, size INTEGER, mode TEXT,
      cached_at INTEGER NOT NULL,
      PRIMARY KEY (repo_full_name, branch, tree_sha, path))''',
    'CREATE INDEX idx_tree_repo_branch ON tree_items(repo_full_name, branch)',
    'CREATE INDEX idx_tree_path ON tree_items(repo_full_name, path)',
    '''CREATE TABLE file_cache (
      repo_full_name TEXT NOT NULL, branch TEXT NOT NULL, path TEXT NOT NULL,
      sha TEXT NOT NULL, content TEXT, size INTEGER, is_binary INTEGER DEFAULT 0,
      cached_at INTEGER NOT NULL, PRIMARY KEY (repo_full_name, branch, path))''',
    '''CREATE TABLE commits (
      repo_full_name TEXT NOT NULL, sha TEXT NOT NULL, message TEXT,
      author_name TEXT, author_login TEXT, author_avatar TEXT, date INTEGER,
      parent_shas TEXT, cached_at INTEGER NOT NULL,
      PRIMARY KEY (repo_full_name, sha))''',
    'CREATE INDEX idx_commits_date ON commits(repo_full_name, date DESC)',
    '''CREATE TABLE commit_files (
      repo_full_name TEXT NOT NULL, commit_sha TEXT NOT NULL, path TEXT NOT NULL,
      status TEXT, additions INTEGER, deletions INTEGER, changes INTEGER,
      patch TEXT, patch_truncated INTEGER DEFAULT 0,
      PRIMARY KEY (repo_full_name, commit_sha, path))''',
    '''CREATE TABLE uploads (
      id INTEGER PRIMARY KEY AUTOINCREMENT, repo_full_name TEXT NOT NULL,
      branch TEXT NOT NULL, commit_sha TEXT, message TEXT, file_count INTEGER,
      total_bytes INTEGER, source_type TEXT, source_name TEXT, status TEXT NOT NULL,
      error TEXT, created_at INTEGER NOT NULL, duration_ms INTEGER)''',
    'CREATE INDEX idx_uploads_date ON uploads(created_at DESC)',
    '''CREATE TABLE downloads (
      id INTEGER PRIMARY KEY AUTOINCREMENT, repo_full_name TEXT NOT NULL,
      run_id INTEGER, artifact_id INTEGER, artifact_name TEXT, file_path TEXT,
      size_bytes INTEGER, status TEXT, error TEXT, created_at INTEGER NOT NULL)''',
    '''CREATE TABLE activity (
      id INTEGER PRIMARY KEY AUTOINCREMENT, account_id TEXT, repo_full_name TEXT,
      type TEXT NOT NULL, title TEXT, detail TEXT, created_at INTEGER NOT NULL)''',
    'CREATE INDEX idx_activity_date ON activity(created_at DESC)',
    '''CREATE TABLE editor_drafts (
      repo_full_name TEXT NOT NULL, branch TEXT NOT NULL, path TEXT NOT NULL,
      content TEXT NOT NULL, base_sha TEXT, saved_at INTEGER NOT NULL,
      PRIMARY KEY (repo_full_name, branch, path))''',
    '''CREATE TABLE kv_cache (
      key TEXT PRIMARY KEY, value TEXT NOT NULL, expires_at INTEGER)''',
  ];
}
