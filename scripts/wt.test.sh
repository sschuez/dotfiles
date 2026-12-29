#!/usr/bin/env bash
# Which databases `wt rm` drops, in a throwaway repo. psql and docker are fakes
# on PATH: the fake psql lists databases and notes each DROP, so no real one is
# touched.
set -euo pipefail
wt="$(cd "$(dirname "$0")" && pwd)/wt"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/repo/config"

cat >"$tmp/bin/psql" <<'FAKE'
#!/usr/bin/env bash
sql="${*: -1}"
case "$sql" in
*pg_database*) printf '%s\n' repo_fix_development repo_fix_development_cache repo_fix_test repo_fix_test_0 \
  repo_fix_ii_development repo_fix_ii_test repo_fix_ii_test_0 ;;
DROP*) echo "$sql" | cut -d'"' -f2 >>"$DROPPED" ;;
esac
FAKE
printf '#!/usr/bin/env bash\nexit 1\n' >"$tmp/bin/docker"
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH" DROPPED="$tmp/dropped"

cd "$tmp/repo"
git init -q -b main
printf '.env\n.claude/worktrees/\n' >.gitignore
echo 'database: <%= ENV["POSTGRES_DB"] %> <%= ENV["POSTGRES_TEST_DB"] %>' >config/database.yml
git add . && git -c user.name=t -c user.email=t@example.com commit -qm init

fails=0
check() { # label, expected, actual
  if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1"; echo "  expected: $2"; echo "  actual:   $3"; fails=1; fi
}
dropped() { sort "$DROPPED" 2>/dev/null | paste -sd' ' -; }

"$wt" new fix >/dev/null 2>&1
"$wt" new fix-ii >/dev/null 2>&1
"$wt" rm fix >/dev/null 2>&1
check "wt rm fix keeps the databases of fix-ii" \
  "repo_fix_development repo_fix_development_cache repo_fix_test repo_fix_test_0" "$(dropped)"

rm -f "$DROPPED"
"$wt" rm fix-ii >/dev/null 2>&1
check "wt rm fix-ii drops its own" "repo_fix_ii_development repo_fix_ii_test repo_fix_ii_test_0" \
  "$(grep fix_ii "$DROPPED" | sort | paste -sd' ' -)"

"$wt" new Test >/dev/null 2>&1 && refused=no || refused=yes
check "a worktree cannot take the main checkout's database names" yes "$refused"
exit $fails
