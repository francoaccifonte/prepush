function get_modified_files() {
  local default_main_name="main"
  local main_branch=$(git rev-parse --abbrev-ref origin/HEAD 2>/dev/null | sed 's|^origin/||')
  main_branch=${main_branch:-$default_main_name}
  local merge_base=$(git merge-base "$main_branch" HEAD)
  git diff --name-status "$merge_base" -- $@ | awk '$1 != "D" { if ($1 ~ /^R/) print $3; else print $2 }'
}

source /Users/francoaccifonte/hcp/prepush/scripts/rubocop.sh
source /Users/francoaccifonte/hcp/prepush/scripts/rspec.sh
source /Users/francoaccifonte/hcp/prepush/scripts/eslint.sh
source /Users/francoaccifonte/hcp/prepush/scripts/jest.sh
source /Users/francoaccifonte/hcp/prepush/scripts/packwerk.sh

PREPUSH_LOG_DIR="/tmp/prepush_logs"

function run_parallel_step() {
  local name=$1
  shift
  local logfile="${PREPUSH_LOG_DIR}/${name}.log"
  {
    echo "commit: $(git rev-parse HEAD)"
    echo "branch: $(git rev-parse --abbrev-ref HEAD)"
    echo "timestamp: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "---"
    "$@" 2>&1
  } > "$logfile"
  local exit_code=$?
  if [ $exit_code -ne 0 ]; then
    echo "=== $name FAILED ==="
    echo "full log: $logfile"
    local total_lines=$(wc -l < "$logfile" | tr -d ' ')
    if [ "$total_lines" -le 100 ]; then
      cat "$logfile"
    else
      head -n 50 "$logfile"
      echo "... ($((total_lines - 100)) lines truncated — see $logfile) ..."
      tail -n 50 "$logfile"
    fi
    echo "=== end $name (full log: $logfile) ==="
  else
    echo "=== $name passed ==="
  fi
  return $exit_code
}

function prepush() {
  local result=0

  # Clean up previous logs and recreate dir
  rm -rf "$PREPUSH_LOG_DIR"
  mkdir -p "$PREPUSH_LOG_DIR"

  # Run file-modifying steps first (auto-fix)
  prepush_rubocop || result=1
  prepush_eslint || result=1

  # Run read-only steps in parallel
  run_parallel_step rspec prepush_rspec &
  local rspec_pid=$!
  run_parallel_step packwerk prepush_packwerk &
  local packwerk_pid=$!
  run_parallel_step jest prepush_jest &
  local jest_pid=$!

  wait $rspec_pid || result=1
  wait $packwerk_pid || result=1
  wait $jest_pid || result=1

  return $result
}

function safepush() {
  prepush
  if [ $? -eq 0 ]; then
    if [ -n "$(git status --porcelain)" ]; then
      echo "There are uncommitted or unstaged changes. Please commit them before pushing."
      return 1
    else
      git push -o merge_request.create
    fi
  else
    echo "Prepush checks failed. Not pushing."
    return 1
  fi
}
